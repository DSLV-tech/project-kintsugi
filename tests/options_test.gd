extends Node
## The menus, driven by raw keyboard and gamepad events (a second gamepad, so not
## only the first one works): options from the title and from the pause, their file
## read back as at the next start, credits, stick and triggers. Uses its own files.
## Run: godot --headless --audio-driver Dummy --path . res://tests/options_test.tscn

const OPTIONS := "user://options_test.cfg"
const SAVE := "user://options_test_save.json"
const PAD := 1

var fails := 0
var main: Node


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_run.call_deferred()


func _check(cond: bool, msg: String) -> void:
	print(("  ok   " if cond else "  FAIL ") + msg)
	if not cond:
		fails += 1


func _frames(n: int) -> void:
	for i in n:
		await get_tree().process_frame


func _until(cond: Callable, seconds: float) -> bool:
	var end := Time.get_ticks_msec() + int(seconds * 1000.0)
	while Time.get_ticks_msec() < end and not cond.call():
		await get_tree().process_frame
	return cond.call()


func _send(event: InputEvent) -> void:
	await get_tree().process_frame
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


func _at(menu: MenuList) -> String:
	return String(menu.items[menu.selected]["id"])


func _credits(under: Node) -> Credits:
	for n in under.get_children():
		if n is Credits and not n.is_queued_for_deletion():
			return n
	return null


func _db(bus: String) -> float:
	return AudioServer.get_bus_volume_db(AudioServer.get_bus_index(bus))


func _run() -> void:
	GameState.options_path = OPTIONS
	GameState.save_path = SAVE
	for f in [OPTIONS, SAVE]:
		DirAccess.remove_absolute(ProjectSettings.globalize_path(f))
	GameState.volume = 0.8
	GameState.screen_shake = true
	GameState.apply_volumes()
	main = load("res://scenes/main.tscn").instantiate()
	add_child(main)
	var title: Title = main.get_children().filter(func(n: Node) -> bool: return n is Title)[0]
	await _until(func() -> bool: return title._ready_for_input, 6.0)
	var menu := title._menu

	print("== Title, keyboard")
	await _key(KEY_DOWN)
	_check(_at(menu) == "options", "Down skips Continua and reaches Opzioni")
	await _key(KEY_ENTER)
	_check(title._phase == "options" and _at(menu) == "volume", "Enter opens the options")
	await _key(KEY_LEFT)
	_check(is_equal_approx(GameState.volume, 0.6), "Left lowers the volume")
	await _key(KEY_S)
	await _key(KEY_A)
	_check(is_equal_approx(GameState.music_volume, 0.8) and is_equal_approx(_db("Musica"), linear_to_db(0.8)),
		"S and A lower the music, on its bus")
	_check(is_equal_approx(_db("Effetti"), 0.0), "the effects stay as they are")
	await _key(KEY_ESCAPE)
	_check(title._phase == "title" and _at(menu) == "options", "Esc goes back")

	print("== Title, gamepad")
	await _button(JOY_BUTTON_A)
	_check(title._phase == "options", "A opens the options")
	await _button(JOY_BUTTON_DPAD_DOWN)
	await _button(JOY_BUTTON_DPAD_DOWN)
	_check(_at(menu) == "effects_volume", "the d-pad moves one line at a time")
	for i in 5:
		await _button(JOY_BUTTON_DPAD_LEFT)
	_check(GameState.effects_volume == 0.0 and AudioServer.is_bus_mute(AudioServer.get_bus_index("Effetti")),
		"effects down to silence, muted")
	for v in [0.3, 0.45, 0.6, 0.9, 0.0]:  # a slow push of the stick
		await _axis(JOY_AXIS_LEFT_Y, v)
	_check(_at(menu) == "fullscreen", "a slow push of the stick moves one line (%s)" % _at(menu))
	for v in [0.3, 0.0]:
		await _axis(JOY_AXIS_LEFT_X, v)
	_check(_at(menu) == "fullscreen" and not FileAccess.get_file_as_string(OPTIONS).is_empty(), "a light push does nothing")
	await _axis(JOY_AXIS_LEFT_Y, 1.0)
	await _axis(JOY_AXIS_LEFT_Y, 0.0)
	_check(_at(menu) == "shake", "a quick push moves one line")
	await _button(JOY_BUTTON_A)
	main._trauma = 0.0
	GameState.shake(1.0)
	_check(not GameState.screen_shake and main._trauma == 0.0, "shake off: a shake does not move the camera")
	await _button(JOY_BUTTON_B)
	_check(title._phase == "title", "B goes back")
	var texts := ""
	for id: String in GameState.VOLUMES:
		var was: float = GameState.get(id)
		for i in 6:
			GameState.set(id, i * GameState.VOLUME_STEP)
			texts += menu.label_of({"id": id})
		GameState.set(id, was)
	for line: Array in Credits.LINES:
		texts += line[0] + line[1]
	_check(not texts.contains("7"), "no 7 in the volumes or the credits")
	var missing := ""
	for ch in texts:
		if not Fonts.body().has_char(ch.unicode_at(0)):
			missing += ch
	_check(missing == "", "the font has all their characters (missing: '%s')" % missing)

	print("== Restart and new game")
	GameState.volume = 1.0
	GameState.music_volume = 1.0
	GameState.effects_volume = 1.0
	GameState.screen_shake = true
	GameState.apply_volumes()
	GameState.reset_run()
	GameState.load_options()
	_check(is_equal_approx(GameState.volume, 0.6) and is_equal_approx(GameState.music_volume, 0.8)
		and GameState.effects_volume == 0.0 and not GameState.screen_shake, "the options are read back from their file")
	_check(is_equal_approx(_db("Musica"), linear_to_db(0.8)), "and applied")
	var old := ConfigFile.new()
	old.set_value("audio", "volume", 0.7)
	old.save(OPTIONS)
	GameState.load_options()
	_check(roundi(GameState.volume * 100.0) in [60, 80], "a volume saved by an older version lands on a step")

	print("== Credits from the title")
	await _key(KEY_DOWN)
	await _key(KEY_ENTER)
	_check(_credits(title) != null and not menu.is_visible_in_tree(), "Crediti opens them")
	await _button(JOY_BUTTON_B)
	_check(_credits(title) == null and title._phase == "title" and _at(menu) == "credits", "B closes them")
	await _button(JOY_BUTTON_A)
	_check(_credits(title) != null, "A opens them")
	await _button(JOY_BUTTON_A)
	_check(_credits(title) == null and menu.active, "A closes them")
	main.queue_free()
	await _frames(2)

	print("== Pause, gamepad")
	get_tree().paused = false
	GameState.memories_read["intro"] = true
	main = load("res://scenes/main.tscn").instantiate()
	main.show_title = false
	main.start_room = "lab"
	add_child(main)
	await _until(func() -> bool: return main._started and not get_tree().paused, 6.0)
	var pm: PauseMenu = main.pause_menu
	await _button(JOY_BUTTON_START)
	_check(pm.page == "main", "Start pauses")
	await _button(JOY_BUTTON_DPAD_DOWN)
	await _button(JOY_BUTTON_A)
	_check(pm.page == "map", "Mappa")
	await _button(JOY_BUTTON_B)
	await _button(JOY_BUTTON_DPAD_DOWN)
	await _button(JOY_BUTTON_A)
	_check(pm.page == "memories", "Memorie")
	await _button(JOY_BUTTON_DPAD_RIGHT)
	_check(pm._mem_sel == 1, "the d-pad moves over the memories")
	await _button(JOY_BUTTON_B)
	await _button(JOY_BUTTON_DPAD_DOWN)
	await _button(JOY_BUTTON_A)
	_check(pm.page == "help", "Comandi")
	await _button(JOY_BUTTON_B)
	await _button(JOY_BUTTON_DPAD_DOWN)
	await _button(JOY_BUTTON_A)
	_check(pm.page == "options", "Opzioni")
	await _button(JOY_BUTTON_DPAD_DOWN)
	await _button(JOY_BUTTON_DPAD_LEFT)
	var cfg := ConfigFile.new()
	cfg.load(OPTIONS)
	_check(is_equal_approx(float(cfg.get_value("audio", "music_volume")), GameState.music_volume)
		and GameState.music_volume < 0.7, "a change is saved at once")
	await _button(JOY_BUTTON_B)
	_check(pm.page == "main" and _at(pm._menu) == "options", "B goes back")
	await _button(JOY_BUTTON_START)
	_check(pm.page == "" and not get_tree().paused, "Start resumes")
	await _button(JOY_BUTTON_BACK)
	_check(pm.page == "help" and get_tree().paused, "Back opens the help")
	await _button(JOY_BUTTON_BACK)
	_check(pm.page == "" and not get_tree().paused, "and closes it")

	print("== Triggers")
	for t in [[JOY_AXIS_TRIGGER_RIGHT, "grapple", "resin"], [JOY_AXIS_TRIGGER_LEFT, "resin", "grapple"]]:
		await _axis(t[0], 0.1)
		_check(not Input.is_action_pressed(t[1]), "%s: at rest, or nearly, does nothing" % t[1])
		await _axis(t[0], 1.0)
		_check(Input.is_action_pressed(t[1]) and not Input.is_action_pressed(t[2]), "%s: its trigger alone holds it" % t[1])
		await _axis(t[0], 0.0)
		_check(not Input.is_action_pressed(t[1]), "%s: let go" % t[1])

	print("== Hitstop, shake, bursts and bolts")
	var start := Time.get_ticks_msec()
	GameState.hitstop(0.04)
	GameState.hitstop(0.3)
	GameState.hitstop(0.04)
	await _until(func() -> bool: return Engine.time_scale == 1.0, 2.0)
	var froze := Time.get_ticks_msec() - start
	_check(froze > 250 and froze < 700 and Engine.time_scale == 1.0, "overlapping hitstops last as long as the longest (%d ms)" % froze)
	await _frames(2)
	var cam: Camera2D = main.camera
	main.set_process(false)
	main.player.global_position = Vector2(20, 330)  # the lab's bottom left corner
	cam.reset_smoothing()
	cam.offset = Vector2.ZERO
	await _frames(3)
	var turned: Vector2 = main._shake_inside(Vector2(-5, 5))
	_check(turned.x >= 0.0 and turned.y <= 0.0 and turned.length() > 5.0, "a shake in the room's corner stays in the room (%s)" % turned)
	main.set_process(true)
	Fx.burst(main.room, main.player.global_position, Color.WHITE, 4)
	var burst: Node = main.room.get_children().back()
	get_tree().paused = true
	await get_tree().create_timer(1.3).timeout
	_check(is_instance_valid(burst), "a burst waits while the game is paused")
	get_tree().paused = false
	await get_tree().create_timer(1.3).timeout
	_check(not is_instance_valid(burst), "and goes once it has played")
	var bolt := ShockFx.new(20.0)
	main.room.add_child(bolt)
	bolt.set_process(false)
	GameState.overdrive = true
	bolt.burst(0.14)
	bolt._process(0.2)
	_check(bolt.visible, "the Overdrive slows a hazard's bolt")
	GameState.overdrive = false
	bolt._process(0.2)
	_check(not bolt.visible, "at full speed it is over")
	bolt.free()

	for f in [OPTIONS, SAVE]:
		DirAccess.remove_absolute(ProjectSettings.globalize_path(f))
	print("RESULT: %s (%d failures)" % ["PASS" if fails == 0 else "FAIL", fails])
	get_tree().quit(1 if fails else 0)
