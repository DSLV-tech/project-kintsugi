extends Node
## The keys the interface names (Keys): they follow the last device touched, come from
## the InputMap, and fill the texts of rooms_data.gd; the Comandi page lists only the
## grafts Elia owns and holds in its area on both devices.
## Run: godot --headless --audio-driver Dummy --path . res://tests/keys_test.tscn
## With a window and `-- --capture` it saves the HUD and the page in user://keys.

const PAD := 1
const DIR := "user://keys"
const NO_PAD := ["map"]  ## actions a gamepad reaches from the pause menu instead
const GRAFTS := ["dash", "grapple", "resin", "chisel", "glove", "tuner", "trench"]

var fails := 0
var capture := false
var main: Node


func _ready() -> void:
	capture = "--capture" in OS.get_cmdline_user_args()
	_run.call_deferred()


func _check(cond: bool, msg: String) -> void:
	print(("  ok   " if cond else "  FAIL ") + msg)
	if not cond:
		fails += 1


func _frames(n: int) -> void:
	for i in n:
		await get_tree().process_frame


func _send(event: InputEvent) -> void:
	Input.parse_input_event(event)
	Input.flush_buffered_events()
	await _frames(2)


func _key(code: Key) -> void:
	for down in [true, false]:
		var e := InputEventKey.new()
		e.keycode = code
		e.physical_keycode = code
		e.pressed = down
		await _send(e)


func _button(button: JoyButton) -> void:
	for down in [true, false]:
		var e := InputEventJoypadButton.new()
		e.device = PAD
		e.button_index = button
		e.pressed = down
		await _send(e)


func _axis(axis: JoyAxis, value: float) -> void:
	var e := InputEventJoypadMotion.new()
	e.device = PAD
	e.axis = axis
	e.axis_value = value
	await _send(e)


func _mouse(event: InputEventMouse) -> void:
	event.position = Vector2(300, 200)
	if event is InputEventMouseButton:
		event.button_index = MOUSE_BUTTON_LEFT
		event.pressed = true
	await _send(event)


func _shot(name: String) -> void:
	if capture:
		RenderingServer.force_draw(false)
		get_viewport().get_texture().get_image().save_png("%s/%s.png" % [DIR, name])


func _run() -> void:
	DirAccess.make_dir_recursive_absolute(DIR)
	await _devices()
	_names()
	_texts()
	_page()
	await _game()
	print("RESULT: %s (%d failures)" % ["PASS" if fails == 0 else "FAIL", fails])
	get_tree().quit(1 if fails else 0)


func _devices() -> void:
	print("== The last device touched")
	_check(not Keys.pad and Keys.cap("jump") == "Spazio", "keyboard to start with")
	await _axis(JOY_AXIS_LEFT_X, 0.2)
	await _axis(JOY_AXIS_TRIGGER_RIGHT, 0.1)
	_check(not Keys.pad, "a drifting stick and a resting trigger change nothing")
	await _button(JOY_BUTTON_X)
	_check(Keys.pad and Keys.cap("jump") == Keys.glyph("A"), "a button: gamepad")
	await _mouse(InputEventMouseMotion.new())
	_check(Keys.pad, "a nudged mouse changes nothing")
	await _key(KEY_J)
	_check(not Keys.pad, "a key: keyboard")
	await _axis(JOY_AXIS_LEFT_X, -0.9)
	_check(Keys.pad, "a pushed stick: gamepad")
	await _axis(JOY_AXIS_LEFT_X, 0.0)
	await _mouse(InputEventMouseButton.new())
	_check(not Keys.pad, "a click: keyboard")
	await _axis(JOY_AXIS_TRIGGER_RIGHT, 1.0)
	_check(Keys.pad, "a pulled trigger: gamepad")
	await _axis(JOY_AXIS_TRIGGER_RIGHT, 0.0)
	get_tree().paused = true
	await _key(KEY_K)
	_check(not Keys.pad, "under a pause too")
	get_tree().paused = false


func _names() -> void:
	print("== Names from the InputMap")
	var game := Array(InputMap.get_actions()).filter(func(a: StringName) -> bool: return not a.begins_with("ui_"))
	for on_pad in [false, true]:
		Keys.pad = on_pad
		var line := game.map(func(a: StringName) -> String: return "%s %s" % [a, "/".join(Keys.caps([a]))])
		var bad := game.filter(func(a: StringName) -> bool:
			return Keys.caps([a]).has("?") or (Keys.cap(a) == "") != (on_pad and String(a) in NO_PAD))
		_check(bad.is_empty() and Keys.cap("ui_cancel") == (Keys.glyph("B") if on_pad else "Esc"),
			"%s: %s %s" % ["gamepad" if on_pad else "keyboard", ", ".join(line), bad])
	Keys.pad = false
	_check(Keys.caps(["move_left", "move_right"]) == PackedStringArray(["A", "D", "Frecce"]), "left and right: A, D, Frecce")
	Keys.pad = true
	_check(Keys.caps(["move_left", "move_right"]) == PackedStringArray([Keys.glyph("D-pad"), Keys.glyph("Levetta")]), "or D-pad, Levetta")


func _texts() -> void:
	print("== Texts")
	var text := "Muovi: {move_left/move_right} · tieni {repair} · {jump}, {jump}"
	Keys.pad = false
	_check(Keys.fill(text) == "Muovi: A/D · tieni R · Spazio, Spazio", Keys.fill(text))
	Keys.pad = true
	var drawn := [Keys.glyph("D-pad"), Keys.glyph("LB"), Keys.glyph("A")]
	_check(Keys.fill(text) == "Muovi: {0} · tieni {1} · {2}, {2}".format(drawn), "on a gamepad, its buttons")
	_check(Keys.tag("jump") == Keys.glyph("A"), "a prompt needs no brackets round one")
	Keys.pad = false
	_check(Keys.tag("jump") == "[Spazio]", "a key has them")
	Keys.pad = true
	_makes()
	_check(Keys.fill("Nessun tasto.") == "Nessun tasto.", "a text without slots stays as it is")
	# Every slot in the game's texts names a real action with a key on every device, and
	# the filled line still holds in the dialogue box's two rows.
	var texts := []
	for rooms: Dictionary in [RoomsData.ROOMS, RoomsData.PROTOTYPES]:
		for id: String in rooms:
			texts.append(String(rooms[id].get("tip", "")))
	var tips := texts.size()
	for id: String in RoomsData.DIALOGUES:
		for line: Array in RoomsData.DIALOGUES[id]:
			texts.append(String(line[1]))
	var bad := []
	var filled := 0
	for i in texts.size():
		if not texts[i].contains("{"):
			continue
		filled += 1
		for m in RegEx.create_from_string("[a-z_]+(?=[^{]*\\})").search_all(texts[i]):
			if not InputMap.has_action(m.get_string()):
				bad.append(m.get_string())
		for device in ["keys", "pad", "touch"]:
			Keys.pad = device == "pad"
			Keys.touch = device == "touch"
			var s := Keys.fill(texts[i])
			var size := Fonts.body().get_multiline_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, 640 if i < tips else 532, Fonts.BODY)
			if s.contains("{") or s.contains("?") or size.y > Fonts.body().get_height(Fonts.BODY) * (1 if i < tips else 2):
				bad.append(s)
	Keys.touch = false
	_check(bad.is_empty(), "%d texts with slots, all filled and in their rows %s" % [filled, bad])


## Each make's buttons are in the font, and gamepads are told apart by their names.
func _makes() -> void:
	var lost := []
	for make: Keys.Make in Keys.Make.values():
		Keys.make = make
		for name: String in Keys.PAD_NAMES:
			if not Fonts.body().has_char(Keys.glyph(name).unicode_at(0)):
				lost.append([make, name])
	for name: String in Keys.PAD_BUTTONS.values() + Keys.PAD_AXES.values():
		if not Keys.PAD_NAMES.has(name):
			lost.append(name)
	Keys.make = Keys.Make.XBOX
	_check(lost.is_empty(), "every make's buttons are in the font %s" % [lost])
	var names := {
		"Xbox Series X Controller": Keys.Make.XBOX, "8BitDo Ultimate Wireless": Keys.Make.XBOX, "": Keys.Make.XBOX,
		"PS5 Controller": Keys.Make.PLAYSTATION, "Sony DualSense": Keys.Make.PLAYSTATION,
		"Wireless Controller (STANDARD GAMEPAD Vendor: 054c Product: 09cc)": Keys.Make.PLAYSTATION,
		"Nintendo Switch Pro Controller": Keys.Make.NINTENDO,
		"Pro Controller (STANDARD GAMEPAD Vendor: 057e Product: 2009)": Keys.Make.NINTENDO}
	var wrong := names.keys().filter(func(n: String) -> bool: return Keys.make_of(n) != names[n])
	_check(wrong.is_empty(), "Xbox, PlayStation and Nintendo by name %s" % [wrong])


## The titles and texts the page shows now.
func _shown() -> Array:
	var out := []
	for side in [ControlsPage.LEFT, ControlsPage.RIGHT]:
		for group: Array in ControlsPage.groups(side):
			out.append(group[0])
			out.append_array(group.slice(1).map(func(row: Array) -> String: return row[2]))
	return out


func _page() -> void:
	print("== The Comandi page")
	GameState.abilities.clear()
	Keys.pad = false
	var shown := _shown()
	_check(not "Innesti" in shown and shown.size() == 14, "no graft, and nothing about them (%d lines)" % shown.size())
	GameState.unlock("grapple")
	GameState.unlock("glove")
	var one := _shown().filter(func(s: String) -> bool: return not s in shown)
	_check(one.size() == 2 and one[0] == "Innesti" and one[1].begins_with("Filo d'oro"), "the wire alone, the glove has no key: %s" % [one])
	for a: String in GRAFTS:
		GameState.unlock(a)
	_check(_shown().size() == shown.size() + 7, "all of them")
	for on_pad in [false, true]:
		Keys.pad = on_pad
		_check(("Mappa" in _shown()) != on_pad, "the map's key only where there is one")
		var worst := [0.0, 0.0, 0.0]  # keys' width, texts' right edge, bottom
		for side in 2:
			var y := ControlsPage.TOP
			for group: Array in ControlsPage.groups([ControlsPage.LEFT, ControlsPage.RIGHT][side]):
				y += ControlsPage.STEP * group.size() + ControlsPage.GROUP_GAP
				for row: Array in group.slice(1):
					var w := ControlsPage._width(row[1]) + 2
					for key in Keys.caps(row[0]):
						w += ControlsPage._width(key) + 11
					worst[0] = maxf(worst[0], w)
					worst[1] = maxf(worst[1], ControlsPage.COLUMNS[side] + ControlsPage.GAP + ControlsPage._width(row[2])
						- (ControlsPage.COLUMNS[1] - 150.0 if side == 0 else 632.0))
			worst[2] = maxf(worst[2], y - ControlsPage.GROUP_GAP - ControlsPage.STEP)
		_check(worst[0] <= 144.0 and worst[1] <= 0.0 and worst[2] <= 325.0,
			"%s: it fits (keys %d px wide, last row at %d)" % ["gamepad" if on_pad else "keyboard", worst[0], worst[2]])


## The prompts in the running game, and the captures.
func _game() -> void:
	print("== In the game")
	GameState.abilities.clear()
	GameState.save_path = "user://keys_test_save.json"
	GameState.options_path = "user://keys_test.cfg"
	for id: String in RoomsData.DIALOGUES:
		GameState.memories_read[id] = true
	main = load("res://scenes/main.tscn").instantiate()
	main.show_title = false
	main.start_room = "ducts"
	add_child(main)
	await get_tree().create_timer(1.2).timeout
	var hud: Hud = main.hud
	for on_pad in [false, true]:
		var device := "pad" if on_pad else "tastiera"
		GameState.abilities.clear()
		if on_pad:
			await _button(JOY_BUTTON_LEFT_STICK)
		else:
			await _key(KEY_F12)
		hud.show_room_name("Condotti di Drenaggio", RoomsData.ROOMS["ducts"]["tip"])
		await get_tree().create_timer(0.6).timeout
		_check(hud.tip_label.text.begins_with("Attacco: " + (Keys.glyph("X") if on_pad else "J")), "the tip: %s" % hud.tip_label.text)
		_shot("tip_" + device)
		main.pause_menu.open("help")
		await _frames(4)
		_shot("comandi_inizio_" + device)
		main.pause_menu.close()
		for a: String in GRAFTS:
			GameState.unlock(a)
		GameState.integrity = 2
		GameState.fragments = 24
		GameState.overclock = 80.0
		await _frames(20)
		_shot("hud_" + device)
		main.pause_menu.open("help")
		await _frames(4)
		_shot("comandi_tutti_" + device)
		main.pause_menu.close()
		await _frames(2)
		hud.open_dialogue("lab_log")
		hud._line_i = hud._lines.find_custom(func(l: Array) -> bool: return l[1].begins_with("Comandi"))
		hud._show_line()
		hud._chars = 999.0
		await _frames(4)
		_check(hud.text_label.text.contains("Salta: " + (Keys.glyph("A") if on_pad else "Spazio")), "the terminal: %s" % hud.text_label.text)
		_shot("terminale_" + device)
		if on_pad:  # the player goes back to the keyboard halfway through
			await _key(KEY_F12)
			await _frames(2)
			_check(hud.text_label.text.contains("Salta: Spazio"), "the keys change under his hands")
		hud._close_dialogue()
