class_name TouchPad
extends CanvasLayer
## The controls on a touchscreen: a stick on the left, buttons on the right. They press the
## same actions as the keys, so nothing in the game knows of them. Drawn only while the
## last device used is a touchscreen (Keys.touch) and Elia can be moved; a graft's button
## appears with the graft, Usa and Ripara when there is something to use or to mend.
## Everywhere else a tap is enough: the menus take it as a click, the lines and the
## pictures through the "ui_tap" action (Keys.hear).

## Each button: action, centre, half its side, the graft it needs ("" for none), icon.
const BUTTONS := [
	["jump", Vector2(599, 301), 33.0, "", ""],
	["attack", Vector2(532, 322), 32.0, "", ""],
	["dash", Vector2(606, 236), 22.0, "dash", "ui_dash"],
	["grapple", Vector2(542, 250), 23.0, "grapple", "ui_grapple"],
	["overdrive", Vector2(488, 268), 20.0, "", "ui_overdrive"],
	["resin", Vector2(478, 322), 20.0, "resin", "ui_resin"],
	["parry", Vector2(548, 198), 20.0, "tuner", "ui_tuner"],
	["interact", Vector2(606, 180), 22.0, "", ""],
	["repair", Vector2(176, 322), 20.0, "", "ui_fragment"],
	["pause", Vector2(400, 18), 14.0, "", ""],
]
const REACH := 10.0  ## a finger this far off a button still presses it
const PROMPT := Rect2(202, 306, 250, 48)  ## the HUD's prompt can be tapped too
const STICK_ZONE := Rect2(-400, 80, 670, 700)  ## the black bars beside the picture count
const STICK_HOME := Vector2(84, 284)
const STICK_REACH := 34.0
const DEAD := 8.0  ## px of travel before the stick means anything
## A direction counts from this share of the other one: eight ways, wider ones left and right.
const SIDE := 0.4
const TILT := 0.7

var player: Player
var can_move: Callable = func() -> bool: return true  ## main: the run has begun, nothing is open over it
var _pad: Control
var _stick := -1  ## the finger on the stick
var _from := STICK_HOME
var _at := STICK_HOME
var _fingers := {}  ## the others: finger -> the action under it, "" for none yet
var _down := {}  ## the actions these controls hold down


func _ready() -> void:
	layer = 12  # over the HUD, under the pause menu
	process_mode = Node.PROCESS_MODE_ALWAYS
	_pad = Control.new()
	_pad.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_pad.draw.connect(_draw_pad)
	add_child(_pad)


func _exit_tree() -> void:
	_hold({})


func _process(_delta: float) -> void:
	_apply()
	_pad.visible = active()
	_pad.queue_redraw()


func active() -> bool:
	return Keys.touch and not get_tree().paused and can_move.call()


func _input(event: InputEvent) -> void:
	if event is InputEventScreenTouch:
		_fingers.erase(event.index)
		if event.index == _stick:  # on a press too: the last lift may never have come
			_stick = -1
		if event.pressed and active():
			_put(event.index, event.position)
	elif event is InputEventScreenDrag:
		if event.index == _stick:
			_at = event.position
			_from = _at + (_from - _at).limit_length(STICK_REACH)  # the base follows a long pull
		elif _fingers.has(event.index):
			var under := _under(event.position)
			if under != "":  # off every button, the last one stays down
				_fingers[event.index] = under
	else:
		return
	_apply()


func _put(finger: int, at: Vector2) -> void:
	var under := _under(at)
	if under == "" and _stick < 0 and STICK_ZONE.has_point(at):
		_stick = finger
		_from = at
		_at = at
	else:
		_fingers[finger] = under


## The action of the nearest button there, or "".
func _under(at: Vector2) -> String:
	if _shown("interact") and PROMPT.has_point(at):
		return "interact"
	var best := ""
	var near := REACH
	for b: Array in BUTTONS:
		var off: Vector2 = (at - b[1]).abs()
		var gap: float = maxf(off.x, off.y) - b[2]
		if gap < near and _shown(b[0]):
			near = gap
			best = b[0]
	return best


func _shown(action: String) -> bool:
	match action:
		"interact":
			return player.interactable != null
		"repair":
			return GameState.can_repair()
	for b: Array in BUTTONS:
		if b[0] == action:
			return b[3] == "" or GameState.has_ability(b[3])
	return false


func _apply() -> void:
	var want := {}
	if active():
		for action: String in _fingers.values():
			if action != "":
				want[action] = true
		if _stick >= 0:
			for action in _directions(_at - _from):
				want[action] = true
	_hold(want)


static func _directions(pull: Vector2) -> Array[String]:
	var out: Array[String] = []
	if pull.length() < DEAD:
		return out
	if absf(pull.x) > absf(pull.y) * SIDE:
		out.append("move_left" if pull.x < 0.0 else "move_right")
	if absf(pull.y) > absf(pull.x) * TILT:
		out.append("move_up" if pull.y < 0.0 else "move_down")
	return out


## Presses and lets go only what changed: a key held meanwhile is not disturbed.
func _hold(want: Dictionary) -> void:
	for action: String in _down.keys():
		if not want.has(action):
			_down.erase(action)
			Input.action_release(action)
	for action: String in want:
		if not _down.has(action):
			_down[action] = true
			Input.action_press(action)


func _draw_pad() -> void:
	var held := _stick >= 0
	var base := _from if held else STICK_HOME
	var knob := base + (_at - _from).limit_length(STICK_REACH) if held else base
	_pad.draw_circle(base, STICK_REACH + 6.0, Color(Hud.OUTLINE, 0.35))
	_pad.draw_arc(base, STICK_REACH + 6.0, 0.0, TAU, 40, Color(Palette.GOLD, 0.8 if held else 0.45), 1.0)
	_pad.draw_circle(knob, 15.0, Color(Palette.GOLD, 0.6 if held else 0.3))
	for b: Array in BUTTONS:
		if _shown(b[0]):
			_draw_button(b)


func _draw_button(b: Array) -> void:
	var on := _down.has(b[0])
	var half: float = b[2]
	var r := Rect2(b[1] - Vector2(half, half), Vector2(half, half) * 2.0)
	_pad.draw_rect(r, Color(Palette.GOLD, 0.35) if on else Color(Hud.OUTLINE, 0.45))
	_pad.draw_rect(r, Color(Palette.GOLD_HOT, 0.95) if on else Color(Palette.GOLD, 0.55), false, 1.0)
	if b[0] == "pause":
		for x in [-5, 2]:
			_pad.draw_rect(Rect2(b[1] + Vector2(x, -5), Vector2(3, 10)), Palette.TEXT)
		return
	var foot: float = b[1].y + 7.0
	if b[4] != "":
		foot = r.end.y - 3.0
		Hud._icon(_pad, b[4], Rect2(b[1] - Vector2(12, 15), Vector2(24, 24)), Color(1, 1, 1, 0.9))
	Hud._ptext(_pad, Vector2(b[1].x, foot), Keys.TOUCH[b[0]], Palette.GOLD_HOT if on else Palette.TEXT, 1,
		Fonts.reading() if b[4] == "" else Fonts.BODY)
