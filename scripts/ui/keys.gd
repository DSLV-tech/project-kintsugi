class_name Keys
## What to press for an action, as the interface writes it: read from the InputMap,
## for the device the player touched last (keyboard until a gamepad speaks).

## A stick or a trigger counts as touched from here: at rest they drift.
const PUSH := 0.5
const KEYS := {KEY_SPACE: "Spazio", KEY_ESCAPE: "Esc", KEY_SHIFT: "Maiusc", KEY_ENTER: "Invio",
	KEY_LEFT: "Frecce", KEY_RIGHT: "Frecce", KEY_UP: "Frecce", KEY_DOWN: "Frecce"}
const PAD_BUTTONS := {JOY_BUTTON_A: "A", JOY_BUTTON_B: "B", JOY_BUTTON_X: "X", JOY_BUTTON_Y: "Y",
	JOY_BUTTON_LEFT_SHOULDER: "LB", JOY_BUTTON_RIGHT_SHOULDER: "RB",
	JOY_BUTTON_LEFT_STICK: "L3", JOY_BUTTON_RIGHT_STICK: "R3",
	JOY_BUTTON_START: "Start", JOY_BUTTON_BACK: "Back",
	JOY_BUTTON_DPAD_LEFT: "D-pad", JOY_BUTTON_DPAD_RIGHT: "D-pad",
	JOY_BUTTON_DPAD_UP: "D-pad", JOY_BUTTON_DPAD_DOWN: "D-pad"}
const PAD_AXES := {JOY_AXIS_TRIGGER_LEFT: "LT", JOY_AXIS_TRIGGER_RIGHT: "RT",
	JOY_AXIS_LEFT_X: "Levetta", JOY_AXIS_LEFT_Y: "Levetta"}

static var pad := false  ## the last device touched is a gamepad

static var _slots: RegEx


## Every input event passes here (GameState connects it to the window, so it hears
## them under a pause too).
static func hear(event: InputEvent) -> void:
	if event is InputEventJoypadButton and event.pressed \
			or event is InputEventJoypadMotion and absf(event.axis_value) >= PUSH:
		pad = true
	elif (event is InputEventKey or event is InputEventMouseButton) and event.pressed:
		pad = false


## The main key for `action`; "" when this device has none (the map, on a gamepad).
static func cap(action: String) -> String:
	var all := caps([action])
	return "" if all.is_empty() else all[0]


## All the keys for `actions`, each name once: first every action's main key, then the
## alternatives. Left and right give A, D, Frecce.
static func caps(actions: Array) -> PackedStringArray:
	var names := actions.map(_names)
	var out: PackedStringArray = []
	for k in names.map(func(n: Array) -> int: return n.size()).max():
		for n: Array in names:
			if k < n.size() and not out.has(n[k]):
				out.append(n[k])
	return out


## Writes the keys into a text: {jump} is that action's key, {move_left/move_right} the
## keys of both ("A/D", or "D-pad").
static func fill(text: String) -> String:
	if not text.contains("{"):
		return text
	if not _slots:
		_slots = RegEx.create_from_string("\\{([a-z_/]+)\\}")
	for m in _slots.search_all(text):
		var keys: PackedStringArray = []
		for action in m.get_string(1).split("/"):
			if not keys.has(cap(action)):
				keys.append(cap(action))
		text = text.replace(m.get_string(), "/".join(keys))
	return text


static func _names(action: String) -> Array:
	var out := []
	for ev in InputMap.action_get_events(action):
		if pad and ev is InputEventJoypadButton:
			out.append(PAD_BUTTONS.get(ev.button_index, "?"))
		elif pad and ev is InputEventJoypadMotion:
			out.append(PAD_AXES.get(ev.axis, "?"))
		elif not pad and ev is InputEventKey:
			var code: Key = ev.physical_keycode if ev.physical_keycode else ev.keycode
			out.append(KEYS.get(code, OS.get_keycode_string(code)))
	return out
