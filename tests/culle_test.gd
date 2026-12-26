extends Node
## The network of cradles: resting, the page a cradle opens, the journey, the save, and
## Eco-0's room reached from the end of the game.
## Run: godot --headless --audio-driver Dummy --path . res://tests/culle_test.tscn
## With a window and `-- --capture` it saves the pages and the new cradles in user://culle.

const SAVE := "user://culle_test_save.json"
const DIR := "user://culle"
const DIRS := [Vector2.LEFT, Vector2.RIGHT, Vector2.UP, Vector2.DOWN]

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


func _until(cond: Callable, seconds: float) -> bool:
	var end := Time.get_ticks_msec() + int(seconds * 1000.0)
	while Time.get_ticks_msec() < end and not cond.call():
		await get_tree().process_frame
	return cond.call()


func _tap(action: String) -> void:
	await get_tree().process_frame
	Input.action_press(action)
	await get_tree().physics_frame
	await get_tree().physics_frame
	await _frames(2)
	Input.action_release(action)
	await _frames(2)


func _shot(name: String) -> void:
	if capture:
		await _frames(3)
		RenderingServer.force_draw(false)
		get_viewport().get_texture().get_image().save_png("%s/%s.png" % [DIR, name])


func _ready_to_act() -> bool:
	return not main._busy and not GameState.input_locked() and main.player.is_on_floor()


## Presses interact on the cradle Elia stands at: this room's, not the one of the room he just left.
func _use() -> void:
	await _until(func() -> bool:
		var at: Variant = main.player.interactable
		return _ready_to_act() and is_instance_valid(at) and at is Cradle and main.room.is_ancestor_of(at), 4.0)
	await _tap("interact")


func _in(id: String) -> bool:
	return await _until(func() -> bool: return GameState.current_room == id and _ready_to_act(), 5.0)


## The cradles the page's arrows reach from `from`.
func _reached(from: String, only: Array) -> int:
	var seen := {from: true}
	var queue := [from]
	while not queue.is_empty():
		var at: String = queue.pop_front()
		for dir: Vector2 in DIRS:
			var to := MapView.step(at, dir, only)
			if not seen.has(to):
				seen[to] = true
				queue.append(to)
	return seen.size()


func _run() -> void:
	DirAccess.make_dir_recursive_absolute(DIR)
	GameState.save_path = SAVE
	var with_cradle := RoomsData.ROOMS.keys().filter(func(id: String) -> bool: return MapView.plan(id).has("cradle"))

	print("== The page's arrows")
	for id: String in RoomsData.ROOMS:
		GameState.visited_rooms[id] = true
	_check(_reached("lab", with_cradle) == with_cradle.size(), "every cradle can be picked (%d)" % with_cradle.size())
	seed(12)
	var lost := 0
	for i in 12:
		var some := with_cradle.duplicate()
		some.shuffle()
		some = some.slice(0, randi_range(2, some.size()))
		for from: String in some:
			if _reached(from, some) != some.size():
				lost += 1
	_check(lost == 0, "from any of them, whichever he knows (%d lost)" % lost)

	print("== Resting")
	GameState.visited_rooms.clear()
	for id: String in RoomsData.DIALOGUES:
		if id != "cradle_network":
			GameState.memories_read[id] = true
	GameState.autosave = true
	main = load("res://scenes/main.tscn").instantiate()
	main.show_title = false
	main.start_room = "lab"
	add_child(main)
	await _until(func() -> bool: return main._started, 5.0)
	var player: Player = main.player
	var pm: PauseMenu = main.pause_menu
	player.global_position = main.room.get_spawn("K")
	await _use()
	_check(GameState.cradles.keys() == ["lab"] and GameState.overclock == 100.0, "the first cradle")
	await _use()
	_check(pm.page == "", "alone, it leads nowhere: he only rests again")
	GameState.visited_rooms["workshop"] = true
	GameState.cradles["workshop"] = true
	GameState.integrity = 3
	await _use()
	_check(GameState.integrity == 5 and get_tree().paused and GameState.memories_read.has("cradle_network"), "hurt, he rests first; with a second one FIRMWARE explains")
	while main.hud._dialog_open:
		await _tap("interact")
	await _until(func() -> bool: return player.interactable != null, 1.0)
	_check(player.interactable.prompt_text == "Raggiungi un'altra culla", "then the prompt offers the others")
	await _shot("invito")

	print("== The journey")
	await _use()
	_check(pm.page == "travel" and get_tree().paused and pm._map_sel == "lab", "the page opens on this cradle")
	await _tap("interact")
	_check(pm.page == "travel", "this one is no journey")
	await _tap("ui_right")
	_check(pm._map_sel == "workshop", "right: the Officina, past the rooms without (%s)" % pm._map_sel)
	await _shot("rete_due")
	await _tap("ui_cancel")
	_check(pm.page == "" and not get_tree().paused and GameState.current_room == "lab", "going back leaves him here")
	await _use()
	await _tap("ui_right")
	await _tap("interact")
	_check(await _in("workshop"), "he gets up in the Officina")
	_check(player.global_position.distance_to(main.room.get_spawn("K")) < 12.0 and GameState.checkpoint_room == "workshop",
		"at its cradle, now his checkpoint")

	print("== The last one, before the choice")
	GameState.visited_rooms["montacarichi"] = true
	for given: Array in [[11, true, true], [12, true, false], [11, false, false]]:
		GameState.memories.clear()
		for n: int in given[0]:
			GameState.memories[n + 1] = true
		GameState.memories_read.erase("missing_pieces")
		if given[1]:
			GameState.memories_read["first_repair"] = true
		else:
			GameState.memories_read.erase("first_repair")
		main._load_room("montacarichi", "K", false)
		await _in("montacarichi")
		await _use()
		_check(main.hud._dialog_open == given[2] and GameState.memories_read.has("missing_pieces") == given[2],
			"%d memories, repaired %s: %s" % [given[0], given[1], "ECO misses some" if given[2] else "nothing to say"])
		if given[2]:
			await _shot("mancano")
		while main.hud._dialog_open:
			await _tap("interact")
		await _until(func() -> bool: return player.interactable != null, 1.0)
		await _use()
		_check(pm.page == "travel", "then it leads to the others")
		await _tap("ui_cancel")
	GameState.memories_read["first_repair"] = true
	GameState.memories_read["missing_pieces"] = true

	print("== Nora's voicemails")
	GameState.memories_read.erase("switchboard")
	for given: Array in [["varco", "nora_1"], ["avamposto", "nora_2"], ["atrio_bianco", "nora_3"], ["montacarichi", "nora_4"]]:
		GameState.memories_read.erase(given[1])
		main._load_room(given[0], "K", false)
		await _in(given[0])
		if given[0] == "varco":
			await _use()
			_check(not main.hud._dialog_open, "before the switchboard the cradle is silent")
			GameState.memories_read["switchboard"] = true
		await _use()
		_check(main.hud._dialog_open and main.hud._lines == RoomsData.DIALOGUES[given[1]], "%s: %s plays" % given)
		if given[0] == "varco":
			await _shot("messaggio")
		while main.hud._dialog_open:
			await _tap("interact")
		await _until(func() -> bool: return player.interactable != null, 1.0)
		await _use()
		_check(not main.hud._dialog_open and pm.page == "travel", "%s: once only" % given[0])
		await _tap("ui_cancel")
	# The last cradle can have two things to say: the voicemail, then the missing pieces.
	GameState.memories.erase(11)
	for beat: String in ["nora_4", "missing_pieces"]:
		GameState.memories_read.erase(beat)
	main._load_room("lab", "K", false)
	await _in("lab")
	main._load_room("montacarichi", "K", false)
	await _in("montacarichi")
	await _use()
	var heard := []
	while main.hud._dialog_open:
		if heard.is_empty() or heard[-1] != main.hud._lines:
			heard.append(main.hud._lines)
		await _tap("interact")
	_check(heard == [RoomsData.DIALOGUES["nora_4"], RoomsData.DIALOGUES["missing_pieces"]] and not get_tree().paused,
		"one rest, both: her last message, then ECO misses some (%d)" % heard.size())

	print("== From the end of the game to Eco-0")
	for id: String in RoomsData.ROOMS:
		if id != "scarti":
			GameState.visited_rooms[id] = true
	for id: String in with_cradle:
		GameState.cradles[id] = true
	for n in GameState.MEMORY_TOTAL:
		GameState.memories[n + 1] = true
	main._load_room("montacarichi", "K", false)
	await _in("montacarichi")
	await _use()  # rests
	await _use()
	_check(pm.page == "travel", "the last cradle opens the page")
	await _shot("rete_tutte")
	pm._select_room("workshop")
	await _tap("interact")
	_check(await _in("workshop") and Room._gate_open(["3", 16]), "back at the Officina, its last door open")
	for id: String in with_cradle:
		main._travel(id)
		if not await _in(id) or player.in_water or GameState.integrity < 5:
			_check(false, "%s: he arrives dry and whole (at %s, integrity %d, busy %s, page %s, dialog %s, floor %s)" % [id, player.global_position, GameState.integrity, main._busy, pm.page, main.hud._dialog_open, player.is_on_floor()])
	_check(true, "every cradle receives him")

	print("== The two new ones")
	for id: String in ["linee", "ascensore"]:
		main._load_room(id, "K", false)
		await _in(id)
		player.invuln_t = 99.0
		GameState.integrity = 5
		await get_tree().create_timer(1.5).timeout
		var at: Vector2 = main.room.get_spawn("K")
		_check(player.global_position.distance_to(at) < 4.0, "%s: he stands by it" % id)
		player.invuln_t = 0.0
		await get_tree().create_timer(5.0).timeout
		_check(GameState.integrity == 5, "%s: nothing reaches him there" % id)
		await _shot(id)

	print("== The save")
	GameState.save_game()
	var kept := GameState.cradles.size()
	GameState.reset_run()
	_check(GameState.cradles.is_empty(), "a new game forgets them")
	GameState.load_game()
	_check(GameState.cradles.size() == kept, "Continua remembers them (%d)" % GameState.cradles.size())
	var data: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(SAVE))
	data.erase("cradles")
	data["visited"] = ["lab", "ducts", "contain", "workshop"]
	var file := FileAccess.open(SAVE, FileAccess.WRITE)
	file.store_string(JSON.stringify(data))
	file.close()
	GameState.load_game()
	_check(GameState.cradles.keys() == ["lab", "workshop"], "an older save: the cradles of the rooms he has seen (%s)" % [GameState.cradles.keys()])
	DirAccess.remove_absolute(ProjectSettings.globalize_path(SAVE))
	print("RESULT: %s (%d failures)" % ["PASS" if fails == 0 else "FAIL", fails])
	get_tree().quit(1 if fails else 0)
