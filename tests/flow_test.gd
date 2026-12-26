extends Node
## End to end, with main as the current scene like the real game: new game, pause
## menu, Torna al titolo, Continua. Saves to a test file, never the real one.
## Run: godot --headless --path . res://tests/flow_test.tscn

const SAVE := "user://flow_test_save.json"

var fails := 0


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_run.call_deferred()


func _frames(n: int) -> void:
	for i in n:
		await get_tree().process_frame


## Fades and tweens run on the clock: headless frames go much faster than that.
func _wait(seconds: float) -> void:
	await get_tree().create_timer(seconds, true, false, true).timeout


func _check(cond: bool, msg: String) -> void:
	print(("  ok   " if cond else "  FAIL ") + msg)
	if not cond:
		fails += 1


## Presses at the start of a frame: a press made after the nodes have processed
## (as when resuming from a timer) counts as "just pressed" for a frame nobody reads.
func _tap(action: String) -> void:
	await get_tree().process_frame
	Input.action_press(action)
	await _frames(2)
	Input.action_release(action)
	await _frames(2)


func _title() -> Title:
	for n in get_tree().current_scene.get_children():
		if n is Title:
			return n
	return null


func _run() -> void:
	GameState.save_path = SAVE
	DirAccess.remove_absolute(ProjectSettings.globalize_path(SAVE))
	var main: Node = load("res://scenes/main.tscn").instantiate()
	get_tree().root.add_child(main)
	get_tree().current_scene = main  # as when the game is launched
	await _wait(3.0)  # loading, then the title's fade-in

	print("== New game")
	var title := _title()
	_check(title != null and title._menu.items[1]["enabled"] == false, "title up, Continua off without a save")
	for i in 20:
		if title._word.whole():
			break
		await _wait(0.25)
	_check(title._word.whole(), "the logotype comes together and the gold runs into it")
	# Riattiva: the intro starts, its heart beats; then it is skipped, pressed
	# until the lab is loaded, since a busy machine stretches the fades.
	await _tap("ui_accept")
	for i in 40:
		if title._card and title._card._beat >= 1:
			break
		await _wait(0.25)
	_check(title._card != null and title._card._beat >= 1, "the intro plays: the monitor beats")
	for i in 30:
		if GameState.current_room == "lab":
			break
		await _tap("ui_accept")
		await _wait(0.5)
	_check(GameState.autosave and FileAccess.file_exists(SAVE), "new game saves on entering the lab")
	for i in 40:  # the wake-up fade, then the intro dialogue
		if main.get("_started"):
			break
		await _wait(0.25)
	for i in 30:
		if not get_tree().paused:
			break
		await _tap("interact")  # intro dialogue
	_check(not get_tree().paused and GameState.current_room == "lab", "playing in the lab")
	GameState.add_fragments(15)

	print("== Pause, Torna al titolo")
	await _tap("pause")
	_check(main.pause_menu.page == "main", "pause menu open")
	for i in 5:
		await _tap("ui_down")
	_check(main.pause_menu._menu.items[main.pause_menu._menu.selected]["id"] == "title", "Torna al titolo highlighted")
	await _tap("ui_accept")
	for i in 60:
		if get_tree().current_scene != null and get_tree().current_scene != main and _title() != null:
			break
		await _wait(0.1)
	_check(get_tree().current_scene != main and _title() != null, "back on the title screen")
	_check(GameState.fragments == 0 and GameState.visited_rooms.is_empty() and not GameState.autosave,
		"run state reset (frags %d, rooms %d)" % [GameState.fragments, GameState.visited_rooms.size()])

	print("== Continua")
	title = _title()
	_check(title._menu.items[1]["enabled"] and title._menu.selected == 1, "Continua on and highlighted")
	_check(title._menu.items[1]["detail"] == "Vasca di Risveglio", "Continua says where it leads")
	_check(not title._ready_for_input, "the title is still opening")
	for down in [true, false]:  # a real key: the title hears the event, the menu the action
		var enter := InputEventKey.new()
		enter.keycode = KEY_ENTER
		enter.pressed = down
		await get_tree().process_frame
		Input.parse_input_event(enter)
		await _frames(2)
	_check(title._ready_for_input and title._word.whole() and title._phase == "title", "a key cuts the opening short and picks nothing")
	await _tap("ui_up")
	await _tap("ui_accept")
	_check(title._phase == "title" and title._menu.items[0].get("warn", false), "Riattiva over a save asks first")
	await _tap("ui_down")
	_check(title._menu.items[0].get("detail", "") == "", "moving on takes the question back")
	await _tap("ui_accept")
	await _wait(2.5)
	_check(GameState.current_room == "lab" and GameState.fragments == 15, "Continua restores the run (frags %d)" % GameState.fragments)
	_check(not get_tree().paused, "no intro dialogue on Continua")

	DirAccess.remove_absolute(ProjectSettings.globalize_path(SAVE))
	print("\nRESULT: %s (%d failures)" % ["PASS" if fails == 0 else "FAIL", fails])
	get_tree().quit(1 if fails else 0)
