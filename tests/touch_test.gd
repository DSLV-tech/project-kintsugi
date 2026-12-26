extends Node
## The on-screen controls (TouchPad): fingers walk, jump and hit like the keys, two at a
## time; a button follows its graft; the pad is there only for a touchscreen; a tap goes on
## through the lines and works the menus.
## Run: godot --headless --audio-driver Dummy --path . res://tests/touch_test.tscn
## With a window and `-- --capture` it saves what a phone shows in user://touch.

const DIR := "user://touch"
const LEFT := 0
const RIGHT := 1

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
		await get_tree().physics_frame
	await get_tree().process_frame  # the pad lets go in its own _process


## A finger down or up, in the 640x360 picture.
func _finger(finger: int, at: Vector2, down: bool) -> void:
	var e := InputEventScreenTouch.new()
	e.index = finger
	e.position = get_viewport().get_final_transform() * at
	e.pressed = down
	Input.parse_input_event(e)
	Input.flush_buffered_events()


func _drag(finger: int, at: Vector2) -> void:
	var e := InputEventScreenDrag.new()
	e.index = finger
	e.position = get_viewport().get_final_transform() * at
	Input.parse_input_event(e)
	Input.flush_buffered_events()


func _tap(at: Vector2) -> void:
	_finger(LEFT, at, true)
	await _frames(3)
	_finger(LEFT, at, false)
	await _frames(3)


## Down and up before the game draws a frame.
func _flick(at: Vector2) -> void:
	_finger(LEFT, at, true)
	_finger(LEFT, at, false)


func _key(code: Key) -> void:
	for down in [true, false]:
		var e := InputEventKey.new()
		e.physical_keycode = code
		e.pressed = down
		Input.parse_input_event(e)
		Input.flush_buffered_events()
		await _frames(2)


func _button(action: String) -> Vector2:
	for b: Array in TouchPad.BUTTONS:
		if b[0] == action:
			return b[1]
	return Vector2.ZERO


func _shot(name: String) -> void:
	if capture:
		await _frames(4)
		RenderingServer.force_draw(false)
		get_viewport().get_texture().get_image().save_png("%s/%s.png" % [DIR, name])


func _run() -> void:
	DirAccess.make_dir_recursive_absolute(DIR)
	GameState.save_path = "user://touch_test_save.json"
	GameState.options_path = "user://touch_test_options.cfg"
	for b in ["intro", "first_reject", "first_cat", "first_cradle"]:
		GameState.memories_read[b] = true
	_apart()
	main = load("res://scenes/main.tscn").instantiate()
	main.show_title = false
	main.start_room = "lab"
	add_child(main)
	await _frames(60)
	var p: Player = main.player
	var pad: TouchPad = main.touch_pad
	p.invuln_t = 9999.0

	_check(not pad.active(), "no pad until a finger comes")
	var home := TouchPad.STICK_HOME
	_finger(LEFT, home, true)
	await _frames(2)
	_check(Keys.touch and pad.active(), "a finger brings it")
	_check(Keys.tag("jump") == "[Salta]" and Keys.fill("{move_left/move_right}") == "Levetta", "the texts name the buttons")
	var x := p.global_position.x
	await _frames(10)
	_check(absf(p.global_position.x - x) < 1.0, "a still finger moves nothing")
	_drag(LEFT, home + Vector2(30, 6))
	await _frames(20)
	_check(p.global_position.x > x + 10.0, "the stick walks him right")
	var y := p.global_position.y
	_finger(RIGHT, _button("jump"), true)
	await _frames(8)
	_check(p.global_position.y < y - 5.0 and Input.is_action_pressed("move_right"), "the other thumb makes him jump, still walking")
	await _shot("due_dita")
	_finger(RIGHT, _button("jump"), false)
	await _frames(2)
	_check(not Input.is_action_pressed("jump"), "and lets go")
	_drag(LEFT, home + Vector2(-60, 0))
	await _frames(3)
	_check(Input.is_action_pressed("move_left") and not Input.is_action_pressed("move_right"), "the stick turns back")
	_finger(LEFT, home, false)
	await _frames(40)
	_check(not Input.is_action_pressed("move_left"), "lifted, he stops")

	_finger(RIGHT, _button("attack"), true)
	await _frames(2)
	_check(p.attack_t > 0.0 if "attack_t" in p else Input.is_action_pressed("attack"), "Colpo hits")
	_drag(RIGHT, _button("jump"))
	await _frames(2)
	_check(Input.is_action_pressed("jump") and not Input.is_action_pressed("attack"), "a finger slides from a button to the next")
	_drag(RIGHT, Vector2(400, 200))
	await _frames(2)
	_check(Input.is_action_pressed("jump"), "off the buttons it keeps the last")
	_finger(RIGHT, Vector2(400, 200), false)
	await _frames(40)

	_check(pad._under(_button("dash")) != "dash", "no Scatto without the graft")
	GameState.abilities["dash"] = true
	_check(pad._under(_button("dash")) == "dash", "with it, its button")
	GameState.integrity = 3
	GameState.fragments = 10
	_check(pad._under(_button("repair")) == "repair", "Ripara comes when it can mend")
	_finger(RIGHT, _button("repair"), true)
	await _frames(150)
	_finger(RIGHT, _button("repair"), false)
	_check(GameState.integrity == 4, "held, it mends")

	# Lines: a tap types them out, then goes on, to the end.
	GameState.memories_read.erase("intro")
	GameState.story_beat("intro")
	await _frames(3)
	_check(get_tree().paused and not pad.active(), "no pad over the lines")
	var hud: Hud = main.hud
	_check(hud.text_label.get_theme_font_size("font_size") == Fonts.BODY * 2, "a phone reads them twice as large")
	var highest := 640.0
	for id: String in RoomsData.DIALOGUES:
		for line: Array in RoomsData.DIALOGUES[id]:
			hud._write(hud.text_label, String(line[1]))
			hud._fit_dialogue()
			highest = minf(highest, hud.dialog_box.position.y)
	_check(highest > 200.0, "and each fits in the lower half (%d)" % highest)
	hud._show_line()
	for i in 120:
		if not get_tree().paused:
			break
		await _tap(Vector2(320, 200))
	_check(not get_tree().paused, "taps lead through them")
	GameState.memories_read.erase("intro")
	GameState.story_beat("intro")
	await _frames(3)
	for i in 120:
		if not get_tree().paused:
			break
		_flick(Vector2(320, 200))
		await _frames(4)
	_check(not get_tree().paused, "taps shorter than a frame too")

	# On a slow phone a quick tap goes down and up between two frames: it still counts.
	await _frames(30)
	y = p.global_position.y
	_flick(_button("jump"))
	await _frames(6)
	_check(p.global_position.y < y - 2.0, "a tap shorter than a frame jumps")
	await _frames(60)
	_check(not Input.is_action_pressed("jump"), "and is over")
	_flick(_button("pause"))
	await _frames(4)
	_check(main.pause_menu.page == "main", "one on the pause button opens the menu")
	_flick(main.pause_menu._menu.position + Vector2(0, -4))
	await _frames(4)
	_check(main.pause_menu.page == "" and not get_tree().paused, "one on Riprendi closes it")
	await _frames(20)

	# Menus.
	var pm: PauseMenu = main.pause_menu
	await _frames(20)
	await _tap(_button("pause"))
	_check(pm.page == "main", "the pause button opens the menu")
	await _shot("pausa")
	await _tap(pm._menu.position + Vector2(0, pm._menu.step * 3 - 4))
	_check(pm.page == "help", "a tap opens Comandi")
	await _shot("comandi")
	await _tap(ControlsPage.choices()["jump"].get_center())
	_check(not pm._asking, "a finger asks for no key")
	await _tap(pm._back_rect().get_center())
	_check(pm.page == "main", "Indietro goes back")
	await _tap(pm._menu.position + Vector2(0, -4))
	_check(pm.page == "" and not get_tree().paused, "Riprendi resumes")
	await _frames(20)
	_check(p.velocity.y >= 0.0 and Input.is_action_pressed("jump") == false, "and he does not jump")

	for a in ["grapple", "resin", "tuner"]:
		GameState.abilities[a] = true
	GameState.integrity = 3
	GameState.fragments = 10
	var cradle: Vector2 = main.room.get_spawn("K")
	p.global_position = cradle
	await _frames(20)
	_check(p.interactable != null and pad._under(_button("interact")) == "interact", "Usa comes beside something to use")
	_check(pad._under(TouchPad.PROMPT.get_center()) == "interact", "and its prompt can be tapped")
	await _shot("tutti")

	_finger(LEFT, home, true)
	_drag(LEFT, home + Vector2(30, 0))
	await _frames(2)
	await _key(KEY_W)
	_check(not Keys.touch and not pad.active(), "a key takes the pad away")
	_check(hud.text_label.get_theme_font_size("font_size") == Fonts.BODY, "and the texts are small again")
	_check(not Input.is_action_pressed("move_right"), "and what it held")
	for f in [GameState.save_path, GameState.options_path]:
		if FileAccess.file_exists(f):
			DirAccess.remove_absolute(f)
	print("RESULT: %s (%d failures)" % ["PASS" if fails == 0 else "FAIL", fails])
	get_tree().quit(1 if fails else 0)


## No two buttons touch each other: every finger has one of its own.
func _apart() -> void:
	var ok := true
	for i in TouchPad.BUTTONS.size():
		for j in i:
			var a: Array = TouchPad.BUTTONS[i]
			var b: Array = TouchPad.BUTTONS[j]
			var off: Vector2 = (a[1] - b[1]).abs()
			if maxf(off.x, off.y) < a[2] + b[2]:
				print("  ", a[0], " over ", b[0])
				ok = false
	_check(ok, "no button over another")
