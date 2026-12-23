class_name KeyBinds
## The player's own keys. GameState._setup_input binds the starting ones; from the Comandi
## page (PauseMenu) an action takes another key or button, one per device, kept in the
## options file. Whatever had that key gets the old one in exchange, so no action is ever
## left without. Directions and the pause are fixed: they work the menus.

## What can be given another key.
const ACTIONS := ["jump", "interact", "attack", "overdrive", "repair", "dash", "grapple",
	"resin", "parry", "map", "help"]
const FIXED := ["move_left", "move_right", "move_up", "move_down", "pause"]
const SECTION := {false: "keys", true: "pad"}  ## in the options file, by "is a gamepad's"
const AXIS := 1000  ## a trigger is saved as its axis plus this, apart from the buttons

static var _start := {}  ## action -> its starting events


## A key, a button or a pulled trigger, that Keys can write.
static func usable(event: InputEvent) -> bool:
	if event is InputEventKey:
		return event.pressed and not event.echo and event.physical_keycode != KEY_NONE
	if event is InputEventJoypadButton:
		return event.pressed and Keys.PAD_BUTTONS.has(event.button_index)
	return event is InputEventJoypadMotion and event.axis in [JOY_AXIS_TRIGGER_LEFT, JOY_AXIS_TRIGGER_RIGHT] \
		and event.axis_value >= Keys.PUSH


## Gives `action` that key, on that device; false if it belongs to a direction or the
## pause, or if its owner would be left with none.
static func assign(action: String, event: InputEvent) -> bool:
	_remember()
	var pad := not event is InputEventKey
	var code := _code(event)
	for other: String in FIXED:
		if code in _codes(other, pad):
			return false
	var before := _codes(action, pad)
	if code in before:
		_bind(action, pad, [code])
		return true
	for other: String in ACTIONS:
		if before.is_empty() and _codes(other, pad) == [code]:
			return false
	for other: String in ACTIONS:
		var theirs := _codes(other, pad)
		if code in theirs:
			theirs.erase(code)
			_bind(other, pad, before.slice(0, 1) if theirs.is_empty() else theirs)
	_bind(action, pad, [code])
	return true


## True once any action's keys are not the starting ones.
static func changed() -> bool:
	for action: String in _start:
		for pad in [false, true]:
			if _codes(action, pad) != _codes_of(_start[action], pad):
				return true
	return false


static func reset() -> void:
	for action: String in _start:
		for pad in [false, true]:
			_bind(action, pad, _codes_of(_start[action], pad))


static func save_to(cfg: ConfigFile) -> void:
	for action: String in _start:
		for pad: bool in SECTION:
			if _codes(action, pad) != _codes_of(_start[action], pad):
				cfg.set_value(SECTION[pad], action, _codes(action, pad))


static func load_from(cfg: ConfigFile) -> void:
	_remember()
	reset()
	for action: String in ACTIONS:
		for pad: bool in SECTION:
			var saved: Variant = cfg.get_value(SECTION[pad], action, [])
			if saved is Array and not saved.is_empty() and saved.all(func(code: Variant) -> bool: return code is int):
				_bind(action, pad, saved)


static func _remember() -> void:
	if _start.is_empty():
		for action: String in ACTIONS:
			_start[action] = InputMap.action_get_events(action)


static func _codes(action: String, pad: bool) -> Array:
	return _codes_of(InputMap.action_get_events(action), pad)


## The events of one device, as the numbers the options file keeps.
static func _codes_of(events: Array, pad: bool) -> Array:
	return events.filter(func(e: InputEvent) -> bool: return (not e is InputEventKey) == pad).map(_code)


static func _code(event: InputEvent) -> int:
	if event is InputEventKey:
		return event.physical_keycode
	return event.button_index if event is InputEventJoypadButton else AXIS + event.axis


## Replaces the action's events of one device; the other's stay.
static func _bind(action: String, pad: bool, codes: Array) -> void:
	for event in InputMap.action_get_events(action):
		if (not event is InputEventKey) == pad:
			InputMap.action_erase_event(action, event)
	for code: int in codes:
		var event: InputEvent
		if not pad:
			event = InputEventKey.new()
			event.physical_keycode = code
		elif code >= AXIS:
			event = InputEventJoypadMotion.new()
			event.axis = code - AXIS
			event.axis_value = 1.0
		else:
			event = InputEventJoypadButton.new()
			event.button_index = code
		if pad:
			event.device = -1  # any gamepad, not only the first
		InputMap.action_add_event(action, event)
