extends Node
## The player's own keys (KeyBinds and the Comandi page), and what the controls forgive:
## a blow or a dash asked too early, a jump into the edge of a block.
## Run: godot --headless --audio-driver Dummy --path . res://tests/comandi_test.tscn
## With a window and `-- --capture` it saves the page in user://comandi.

const OPTIONS := "user://comandi_test.cfg"
const DIR := "user://comandi"

var fails := 0
var capture := false
var main: Node
var pm: PauseMenu


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	capture = "--capture" in OS.get_cmdline_user_args()
	_run.call_deferred()


func _check(cond: bool, msg: String) -> void:
	print(("  ok   " if cond else "  FAIL ") + msg)
	if not cond:
		fails += 1


func _frames(n: int) -> void:
	for i in n:
		await get_tree().process_frame


func _physics(n: int) -> void:
	for i in n:
		await get_tree().physics_frame


func _send(event: InputEvent) -> void:
	await get_tree().process_frame
	Input.parse_input_event(event)
	Input.flush_buffered_events()
	await _frames(3)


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
		e.button_index = button
		e.pressed = down
		await _send(e)


func _trigger(value: float) -> void:
	var e := InputEventJoypadMotion.new()
	e.axis = JOY_AXIS_TRIGGER_RIGHT
	e.axis_value = value
	await _send(e)


func _shot(name: String) -> void:
	if capture:
		await _frames(3)
		RenderingServer.force_draw(false)
		get_viewport().get_texture().get_image().save_png("%s/%s.png" % [DIR, name])


func _caps(action: String, pad := false) -> String:
	var was := Keys.pad
	Keys.pad = pad
	var out := ",".join(Keys.caps([action]))
	Keys.pad = was
	return out


func _run() -> void:
	DirAccess.make_dir_recursive_absolute(DIR)
	GameState.options_path = OPTIONS
	DirAccess.remove_absolute(ProjectSettings.globalize_path(OPTIONS))
	GameState.load_options()
	for id: String in RoomsData.DIALOGUES:
		GameState.memories_read[id] = true
	main = load("res://scenes/main.tscn").instantiate()
	main.show_title = false
	main.start_room = "lab"
	add_child(main)
	pm = main.pause_menu
	while not main._started:
		await get_tree().process_frame
	await _keys()
	await _pad()
	await _forgiving()
	KeyBinds.reset()
	DirAccess.remove_absolute(ProjectSettings.globalize_path(OPTIONS))
	print("RESULT: %s (%d failures)" % ["PASS" if fails == 0 else "FAIL", fails])
	get_tree().quit(1 if fails else 0)


func _keys() -> void:
	print("== The Comandi page, keyboard")
	await _key(KEY_F1)
	_check(pm.page == "help" and pm._key_sel == "jump", "F1 opens it, on Salta (%s)" % pm._key_sel)
	await _shot("pagina")
	await _key(KEY_DOWN)
	await _key(KEY_DOWN)
	_check(pm._key_sel == "attack", "down, past the second row of the jump: Attacca (%s)" % pm._key_sel)
	await _key(KEY_ENTER)
	_check(pm._asking, "Enter asks for the new key")
	await _shot("chiede")
	await _key(KEY_ESCAPE)
	_check(not pm._asking and pm.page == "help" and _caps("attack") == "J,X", "Esc keeps the old ones")
	await _key(KEY_ENTER)
	await _key(KEY_D)
	_check(pm._asking and _caps("attack") == "J,X", "a direction's key is refused")
	await _key(KEY_H)
	_check(not pm._asking and _caps("attack") == "H" and pm.page == "help", "H: the attack is there now")
	await _key(KEY_ENTER)
	await _key(KEY_SPACE)
	_check(_caps("attack") == "Spazio" and _caps("jump") == "H", "Space, the jump's: they swap (jump %s)" % _caps("jump"))
	await _key(KEY_ENTER)
	await _key(KEY_L)
	_check(_caps("attack") == "L" and _caps("overdrive") == "Q", "one of two keys: its owner keeps the other")
	_check(Keys.fill("{attack}") == "L", "the game's texts follow")
	var reached := {}
	for i in ControlsPage.choices().size():
		reached[pm._key_sel] = true
		await _key(KEY_DOWN)
	_check(reached.size() == ControlsPage.choices().size() and reached.has(ControlsPage.RESET), "down goes round them all, the starting keys too")
	await _shot("cambiati")
	KeyBinds.reset()
	GameState.load_options()
	_check(_caps("attack") == "L" and _caps("jump") == "H" and _caps("overdrive") == "Q", "read back at the next start")
	pm._select_key(ControlsPage.RESET)
	await _key(KEY_ENTER)
	_check(not KeyBinds.changed() and _caps("attack") == "J,X" and _caps("jump") == "Spazio", "Tasti di partenza puts them back")
	GameState.load_options()
	_check(not KeyBinds.changed(), "for good")
	var bad := ConfigFile.new()
	bad.set_value("keys", "jump", "ciao")
	bad.set_value("keys", "attack", [])
	bad.save(OPTIONS)
	GameState.load_options()
	_check(not KeyBinds.changed(), "a spoilt file changes nothing")
	await _key(KEY_F1)
	_check(pm.page == "", "F1 closes it")


func _pad() -> void:
	print("== The Comandi page, gamepad")
	await _button(JOY_BUTTON_BACK)
	await _button(JOY_BUTTON_A)
	_check(pm._asking, "A asks for the jump's new button")
	await _trigger(1.0)
	await _trigger(0.0)
	_check(_caps("jump", true) == Keys.glyph("RT") and _caps("grapple", true) == Keys.glyph("A") and _caps("jump") == "Spazio",
		"the right trigger: swapped with the wire, the keyboard untouched (%s)" % _caps("jump", true))
	pm._select_key("map")
	pm._change_key()
	await _frames(3)
	await _button(JOY_BUTTON_X)
	_check(_caps("attack", true) == Keys.glyph("X") and pm._asking, "nothing is left without a button")
	await _button(JOY_BUTTON_START)
	_check(not pm._asking and pm.page == "help", "Start gives up")
	KeyBinds.reset()
	await _button(JOY_BUTTON_B)
	_check(pm.page == "" and not get_tree().paused, "B leaves the page")


func _forgiving() -> void:
	print("== What the controls forgive")
	var player: Player = main.player
	player.global_position = Vector2(400, 336)
	GameState.abilities["dash"] = true
	await get_tree().create_timer(0.4).timeout
	Input.action_press("attack")
	await _physics(2)
	Input.action_release("attack")
	await _physics(10)  # 0.2 s of the 0.28 between blows
	_check(player.attack_t <= 0.0 and player.attack_cd > 0.0, "the first blow is over, the next not ready")
	Input.action_press("attack")
	await _physics(2)
	Input.action_release("attack")
	var struck := false
	for i in 8:
		await _physics(1)
		struck = struck or player.attack_t > 0.0
	_check(struck, "a blow asked just before comes by itself")
	await _physics(40)
	_check(player.attack_t <= 0.0, "once")
	var from := player.global_position.x
	Input.action_press("dash")
	await _physics(2)
	Input.action_release("dash")
	while player.dashing:
		await _physics(1)
	await _physics(16)
	_check(player.dash_cd > 0.0, "a dash, its rest not over")
	Input.action_press("dash")
	await _physics(2)
	Input.action_release("dash")
	var again := false
	for i in 8:
		await _physics(1)
		again = again or player.dashing
	_check(again, "a dash asked just before comes too (%d px)" % (player.global_position.x - from))
	await get_tree().create_timer(0.8).timeout

	player.global_position = Vector2(400, 336)
	await _physics(20)
	for case: Array in [[4.0, true], [7.9, false]]:  # px of his head under the block
		var wall := StaticBody2D.new()
		wall.collision_layer = Layers.WORLD
		var shape := CollisionShape2D.new()
		shape.shape = RectangleShape2D.new()
		shape.shape.size = Vector2(32, 16)
		wall.add_child(shape)
		player.velocity = Vector2.ZERO
		player.global_position.x = 400
		wall.position = Vector2(400 + 5 - case[0] + 16, 336 - 50)
		main.room.add_child(wall)
		await _physics(4)
		Input.action_press("jump")
		var top := 999.0
		for i in 40:
			await _physics(1)
			top = minf(top, player.global_position.y)
		Input.action_release("jump")
		await _physics(30)
		var cleared := 336.0 - top > 50.0
		_check(cleared == case[1], "%d px under a block's edge: the jump %s (%d px up)" % [case[0], "goes on" if case[1] else "stops", 336 - top])
		wall.free()
