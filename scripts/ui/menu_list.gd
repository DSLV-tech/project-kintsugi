class_name MenuList
extends Control
## A vertical list of choices in the pixel font, shared by the title screen and
## the pause menu: keyboard, gamepad and mouse. The owner decides what each id does
## and handles going back. Also holds the options page both menus show.

signal chosen(id: String, dir: int)  ## dir: 0 accept, -1 / +1 left / right
signal moved  ## the highlighted item changed

const DETAIL_GAP := 12.0

## {"id": String, "label": String, "enabled": bool (optional, default true),
##  "detail": String (optional, in small after the label while it is chosen),
##  "warn": bool (optional, the detail is a warning)}
var items: Array[Dictionary] = []
var selected := 0
## LEFT: x = 0 is where the text starts. CENTER: x = 0 is the middle of the text.
var align := HORIZONTAL_ALIGNMENT_LEFT
var active := true
## The letters' size, in whole multiples, and the line height: the title wants them larger.
var times := 1
var step := 16.0
var _t := 0.0
var _input_from_frame := 0


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	mouse_filter = Control.MOUSE_FILTER_IGNORE


## Replaces the list. Input waits for the next frame, so the key that opened this
## page cannot also pick something on it.
func set_items(list: Array[Dictionary], sel := 0) -> void:
	items = list
	selected = clampi(sel, 0, items.size() - 1)
	if not _enabled(selected):
		_step(1, false)
	_input_from_frame = Engine.get_process_frames() + 1
	queue_redraw()


func _process(delta: float) -> void:
	_t += delta
	queue_redraw()
	if not active or not is_visible_in_tree() or items.is_empty() \
			or Engine.get_process_frames() < _input_from_frame:
		return
	if _just(["ui_up", "move_up"]):
		_step(-1)
	elif _just(["ui_down", "move_down"]):
		_step(1)
	elif _just(["ui_left", "move_left"]):
		chosen.emit(String(items[selected]["id"]), -1)
	elif _just(["ui_right", "move_right"]):
		chosen.emit(String(items[selected]["id"]), 1)
	elif _just(["ui_accept", "jump", "interact"]):
		chosen.emit(String(items[selected]["id"]), 0)


func _input(event: InputEvent) -> void:
	if not active or not is_visible_in_tree() or Engine.get_process_frames() < _input_from_frame:
		return
	var click: bool = event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT
	if not (event is InputEventMouseMotion or click):
		return
	var i := _item_at(make_input_local(event).position)
	if i < 0 or not _enabled(i):
		return
	_highlight(i)
	if click:
		chosen.emit(String(items[i]["id"]), 0)


## True when one of the actions was just pressed. A stick counts from halfway: the
## move_* actions start earlier than ui_*, and one push would move twice.
static func _just(actions: Array) -> bool:
	for a in actions:
		if InputMap.has_action(a) and Input.is_action_just_pressed(a):
			var push := Input.get_action_raw_strength(a)
			if push == 0.0 or push >= 0.5:  # 0: a tap already released this frame
				return true
	return false


func _enabled(i: int) -> bool:
	return bool(items[i].get("enabled", true))


func _step(dir: int, sound := true) -> void:
	var i := selected
	for k in items.size():
		i = wrapi(i + dir, 0, items.size())
		if _enabled(i):
			break
	if sound:
		_highlight(i)
	else:
		selected = i


func _highlight(i: int) -> void:
	if i == selected:
		return
	selected = i
	Sfx.play("blip", 0.05)
	moved.emit()


func label_of(item: Dictionary) -> String:
	match String(item["id"]):
		"volume":
			return "Volume  < %d%% >" % roundi(GameState.volume * 100.0)
		"music_volume":
			return "Musica  < %d%% >" % roundi(GameState.music_volume * 100.0)
		"effects_volume":
			return "Effetti  < %d%% >" % roundi(GameState.effects_volume * 100.0)
		"shake":
			return "Scossa dello schermo  < %s >" % ("sì" if GameState.screen_shake else "no")
		"vibration":
			return "Vibrazione del gamepad  < %s >" % ("sì" if GameState.vibration else "no")
		"fullscreen":
			return "Schermo intero  < %s >" % ("sì" if GameState.fullscreen else "no")
	return String(item["label"])


func _text_x(text: String) -> float:
	if align != HORIZONTAL_ALIGNMENT_CENTER:
		return 0.0
	return -roundf(_width(text) * 0.5)


func _width(text: String) -> float:
	return Fonts.body().get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, Fonts.BODY * times).x


func _item_rect(i: int) -> Rect2:
	var text := label_of(items[i])
	var wide := 30.0 if Keys.touch else 0.0  # a finger is no arrow
	return Rect2(Vector2(_text_x(text) - 12 - wide, i * step - roundf(step * 0.7)), Vector2(_width(text) + 16 + wide * 2.0, step))


## `p` in this control's own space, so it holds whatever the window size.
func _item_at(p: Vector2) -> int:
	for i in items.size():
		if _item_rect(i).has_point(p):
			return i
	return -1


func _draw() -> void:
	var f := Fonts.body()
	for i in items.size():
		var text := label_of(items[i])
		var pos := Vector2(_text_x(text), i * step)
		var col := Palette.TEXT_DIM if _enabled(i) else Color(Palette.TEXT_DIM, 0.35)
		if i == selected:
			col = Palette.GOLD_HOT
			# A gold seam marks the choice, breathing like the logo's.
			var a := 0.6 + 0.4 * sin(_t * 3.0)
			draw_rect(Rect2(pos + Vector2(-6 - 4 * times, -1 - 4 * times), Vector2(4 * times, 2)), Color(Palette.GOLD, a))
			var detail: String = items[i].get("detail", "")
			if detail != "":
				var at := pos + Vector2(_width(text) + DETAIL_GAP, 0)
				draw_string(f, at + Vector2.ONE, detail, HORIZONTAL_ALIGNMENT_LEFT, -1, Fonts.reading(), Color(0, 0, 0, 0.9))
				draw_string(f, at, detail, HORIZONTAL_ALIGNMENT_LEFT, -1, Fonts.reading(),
					Palette.HOSTILE if items[i].get("warn", false) else Palette.TEXT)
		if times > 1:  # large letters lie on a picture
			draw_string(f, pos + Vector2.ONE, text, HORIZONTAL_ALIGNMENT_LEFT, -1, Fonts.BODY * times, Color(0, 0, 0, 0.9 * col.a))
		draw_string(f, pos, text, HORIZONTAL_ALIGNMENT_LEFT, -1, Fonts.BODY * times, col)


# --- Options page -------------------------------------------------------------------

static func options_items() -> Array[Dictionary]:
	var mode := DisplayServer.window_get_mode()
	GameState.fullscreen = mode == DisplayServer.WINDOW_MODE_FULLSCREEN \
		or mode == DisplayServer.WINDOW_MODE_EXCLUSIVE_FULLSCREEN
	var list: Array[Dictionary] = [{"id": "volume"}, {"id": "music_volume"}, {"id": "effects_volume"},
		{"id": "shake"}, {"id": "vibration"}, {"id": "back", "label": "Indietro"}]
	if not OS.has_feature("web"):  # there the browser and itch.io have their own
		list.insert(3, {"id": "fullscreen"})
	return list


## Applies and saves a choice made on the options page; false if `id` is not an option.
static func change_option(id: String, dir: int) -> bool:
	match id:
		"volume", "music_volume", "effects_volume":
			var now: float = GameState.get(id)
			var step := GameState.VOLUME_STEP * (1 if dir >= 0 else -1)
			if dir == 0 and now >= 0.999:
				step = -1.0  # accept cycles: full volume wraps to silence
			GameState.set(id, clampf(snappedf(now + step, GameState.VOLUME_STEP), 0.0, 1.0))
			GameState.apply_volumes()
		"shake":
			GameState.screen_shake = not GameState.screen_shake
		"vibration":
			GameState.vibration = not GameState.vibration
		"fullscreen":
			GameState.fullscreen = not GameState.fullscreen
			GameState.apply_fullscreen()
		_:
			return false
	GameState.save_options()
	Sfx.play("blip", 0.0)
	return true
