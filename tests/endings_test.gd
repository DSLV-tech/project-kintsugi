extends Node
## The final choice and the endings, from Moretti already beaten (direzione):
## the heap lies there with no boss bar; [E] at the intercom plays final_choice, then the two answers;
## each answer leads to the right ending (memories, gold welds), its lines, its card
## and its name, then the credits; the save made before the choice leads back to the lift.
## With "--capture" (after --) and a window it saves frames to user://endings.
## Run: godot --headless --audio-driver Dummy --path . res://tests/endings_test.tscn

const SAVE := "user://endings_test_save.json"
const SHOTS := "user://endings"

var main: Node
var p: Player
var fails := 0
var _capture := "--capture" in OS.get_cmdline_user_args()


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_run.call_deferred()


func _check(cond: bool, msg: String) -> void:
	print(("  ok   " if cond else "  FAIL ") + msg)
	if not cond:
		fails += 1


func _until(cond: Callable, seconds: float) -> bool:
	var end := Time.get_ticks_msec() + int(seconds * 1000.0)
	while Time.get_ticks_msec() < end:
		if cond.call():
			return true
		await get_tree().process_frame
	return cond.call()


func _tap(action: String) -> void:
	Input.action_press(action)
	await get_tree().physics_frame
	await get_tree().process_frame
	Input.action_release(action)
	await get_tree().physics_frame
	await get_tree().process_frame


func _shot(shot: String) -> void:
	if _capture:
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png("%s/%s.png" % [SHOTS, shot])
		await get_tree().process_frame  # a key pressed after the draw would miss its frame


## Reads the open dialogue to its last line; returns the lines it had.
func _read() -> Array:
	await _until(func() -> bool: return main.hud._dialog_open, 8.0)
	var lines: Array = main.hud._lines
	while main.hud._dialog_open and main.hud._lines == lines:
		await _tap("interact")
	return lines


## One ending from the intercom to its name. `down` presses reach the answer.
func _play(label: String, memories: int, repaired: bool, down: int, want: String) -> void:
	print("== " + label)
	GameState.reset_run()
	GameState.autosave = true
	GameState.checkpoint_room = "montacarichi"
	for beat in ["intro", "white_ward", "boss_intro", "boss_phase2", "boss_defeat", "valli_truth", "brando_radio",
			"moretti_intro", "moretti_form2", "moretti_form3", "moretti_end", "dog_meet"]:
		GameState.memories_read[beat] = true
	if repaired:
		GameState.memories_read["first_repair"] = true
	for n in memories:
		GameState.memories[n + 1] = true
	main = load("res://scenes/main.tscn").instantiate()
	main.show_title = false
	main.start_room = "direzione"
	add_child(main)
	await _until(func() -> bool: return main._started, 5.0)
	p = main.player
	var moretti: Moretti
	var phone: Moretti.Interphone
	for n in main.room.get_children():
		if n is Moretti:
			moretti = n
		elif n is Moretti.Interphone:
			phone = n
	_check(moretti != null and not moretti.boss_active(), "Moretti is there, beaten")
	p.global_position = Vector2(phone.global_position.x + 8.0, 21 * 16.0)
	p.velocity = Vector2.ZERO
	var near: bool = await _until(func() -> bool: return p.interactable == phone, 3.0)
	_check(near, "Elia can answer the intercom")
	await _shot(want + "_0_intercom")
	await _tap("interact")
	var asked := await _read()
	_check(asked == RoomsData.DIALOGUES["final_choice"], "final_choice plays")
	var ending: Ending
	for n in main.get_children():
		if n is Ending:
			ending = n
	_check(ending != null and is_instance_valid(ending.menu), "the two answers are up")
	await _tap("interact")
	_check(ending.id == "", "a key mashed through the lines does not answer")
	await _until(func() -> bool: return ending.menu.active, 3.0)
	await _shot(want + "_1_choice")
	for i in down:
		await _tap("move_down")
	await _tap("interact")
	await _until(func() -> bool: return main.hud._dialog_open, 3.0)
	_check(ending.id == want, "%d memories, repaired %s, answer %d: %s (got %s)" % [memories, repaired, down, want, ending.id])
	_check(GameState.gold_suppressed == (want == "ending_white"), "the gold is %s" % ("gone" if want == "ending_white" else "back"))
	await get_tree().create_timer(1.2).timeout
	await _shot(want + "_2_lines")
	if want == "ending_white" and down == 1:
		_check(await _read() == RoomsData.DIALOGUES["ending_faded"], "too little of him to hold the cracks: it is said")
		await _until(func() -> bool: return main.hud._dialog_open, 8.0)
	var said := await _read()
	_check(said == RoomsData.DIALOGUES[want], "its lines play")
	if RoomsData.DIALOGUES.has(want + "_card"):
		await _until(func() -> bool: return main.hud._dialog_open, 8.0)
		await get_tree().create_timer(0.5).timeout
		await _shot(want + "_3_card")
		_check(await _read() == RoomsData.DIALOGUES[want + "_card"], "lines over its card play")
	_check(await _until(func() -> bool: return ending._named, 10.0), "its name is up")
	_check(Art.tex(want) != null, "its card is painted")
	await _shot(want + "_4_name")
	# main reloads the current scene when it is over (here this test): only listen.
	for c in ending.finished.get_connections():
		ending.finished.disconnect(c["callable"])
	var over := [false]
	ending.finished.connect(func() -> void: over[0] = true)
	await _tap("interact")
	_check(not over[0] and ending.get_child(-1) is Credits, "a key goes on to the credits")
	await get_tree().create_timer(3.0 if _capture else 0.1).timeout
	await _shot(want + "_5_credits")
	await get_tree().process_frame  # a key pressed right after a timer is read by nobody
	await _tap("interact")
	_check(over[0], "a key ends the game")
	GameState.reset_run()
	_check(GameState.load_game() and GameState.memories_read.has("moretti_end")
		and not GameState.memories_read.has("final_choice") and GameState.checkpoint_room == "montacarichi",
		"Continua leads back before the choice")
	main.queue_free()
	get_tree().paused = false
	await get_tree().process_frame


func _run() -> void:
	GameState.save_path = SAVE
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(SHOTS))
	await _play("Oro", 12, true, 1, "ending_gold")
	await _play("Bianco, accepted", 16, true, 0, "ending_white")
	await _play("Bianco, too few memories", 11, true, 1, "ending_white")
	await _play("Crepa", 16, false, 1, "ending_crack")
	print("RESULT: %s (%d failures)" % ["PASS" if fails == 0 else "FAIL", fails])
	DirAccess.remove_absolute(ProjectSettings.globalize_path(SAVE))
	get_tree().quit(1 if fails else 0)
