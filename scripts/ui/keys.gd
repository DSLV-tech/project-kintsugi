class_name Keys
## What to press for an action, as the interface writes it: read from the InputMap,
## for the device the player touched last (keyboard until another speaks). A gamepad's
## buttons are drawn: characters of the body font (tools/make_font.py), as they look on
## that make of gamepad.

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
## Every name above and below, in the order the font has them; 16 codes for each make.
const PAD_NAMES := ["A", "B", "X", "Y", "LB", "RB", "LT", "RT", "L3", "R3", "Start", "Back", "D-pad", "Levetta"]
const PAD_CODE := 0xE000
## What the buttons on a touchscreen say (TouchPad). An action with none is not named.
const TOUCH := {"move_left": "Levetta", "move_right": "Levetta", "move_up": "Levetta", "move_down": "Levetta",
	"jump": "Salta", "attack": "Colpo", "dash": "Scatto", "overdrive": "Overdrive", "grapple": "Filo",
	"resin": "Resina", "parry": "Parata", "interact": "Usa", "repair": "Ripara",
	"pause": "Pausa", "help": "Pausa"}  # the Comandi page is in the pause menu
enum Make { XBOX, PLAYSTATION, NINTENDO }
## What gives a make away in the name a gamepad reports; the numbers are the makers' USB ids.
const MAKES := {
	Make.PLAYSTATION: ["playstation", "dualshock", "dualsense", "sony", "ps3", "ps4", "ps5", "054c"],
	Make.NINTENDO: ["nintendo", "switch", "joy-con", "pro controller", "057e"],
}
const PAD_AXES := {JOY_AXIS_TRIGGER_LEFT: "LT", JOY_AXIS_TRIGGER_RIGHT: "RT",
	JOY_AXIS_LEFT_X: "Levetta", JOY_AXIS_LEFT_Y: "Levetta"}

static var pad := false  ## the last device touched is a gamepad
static var touch := false  ## it is a touchscreen; never both
static var make := Make.XBOX  ## and the make of the last gamepad touched

static var _device := -1  ## whose make that is

static var _slots: RegEx


## Every input event passes here (GameState connects it to the window, so it hears
## them under a pause too).
static func hear(event: InputEvent) -> void:
	if event is InputEventScreenTouch:
		pad = false
		touch = true
		if event.pressed:
			Input.action_press("ui_tap")
		else:
			Input.action_release("ui_tap")
	elif event is InputEventJoypadButton and event.pressed \
			or event is InputEventJoypadMotion and absf(event.axis_value) >= PUSH:
		pad = true
		touch = false
		if event.device != _device:
			_device = event.device
			make = make_of(_pad_name(_device))
	elif (event is InputEventKey or event is InputEventMouseButton) and event.pressed \
			and event.device != InputEvent.DEVICE_ID_EMULATION:  # a finger is also sent as a click
		pad = false
		touch = false


## A gamepad came or went: the next one touched is asked its make again.
static func forget() -> void:
	_device = -1


## The make a gamepad's name tells; the usual letters for any other.
static func make_of(name: String) -> Make:
	for m: Make in MAKES:
		if MAKES[m].any(func(word: String) -> bool: return name.to_lower().contains(word)):
			return m
	return Make.XBOX


## In a browser Godot calls every gamepad the same: the page knows its real name.
static func _pad_name(device: int) -> String:
	if OS.has_feature("web"):
		return str(JavaScriptBridge.eval("(navigator.getGamepads()[%d] || {}).id || ''" % device))
	return "%s %s" % [Input.get_joy_name(device), Input.get_joy_info(device).get("raw_name", "")]


## Changes whenever the keys on screen must be written again.
static func look() -> int:
	return make if pad else (-2 if touch else -1)


## A gamepad button's picture, by its name in PAD_NAMES.
static func glyph(name: String) -> String:
	return char(PAD_CODE + make * 16 + PAD_NAMES.find(name))


## An action's key as a prompt shows it: [E], or the button's picture.
static func tag(action: String) -> String:
	return cap(action) if pad else "[%s]" % cap(action)


## The same for the key that goes on where there is nothing else to press: there a finger
## taps anywhere.
static func go() -> String:
	return "Tocca:" if touch else tag("interact")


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
## keys of both ("A/D", or the D-pad).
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
	if touch:
		return [TOUCH[action]] if TOUCH.has(action) else []
	var out := []
	for ev in InputMap.action_get_events(action):
		if pad and ev is InputEventJoypadButton:
			out.append(glyph(PAD_BUTTONS[ev.button_index]) if PAD_BUTTONS.has(ev.button_index) else "?")
		elif pad and ev is InputEventJoypadMotion:
			out.append(glyph(PAD_AXES[ev.axis]) if PAD_AXES.has(ev.axis) else "?")
		elif not pad and ev is InputEventKey:
			var code: Key = ev.physical_keycode if ev.physical_keycode else ev.keycode
			out.append(KEYS.get(code, OS.get_keycode_string(code)))
	return out
