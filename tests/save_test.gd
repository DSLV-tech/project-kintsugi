extends Node
## The save file: a beaten boss, a graft and a memory are in it at once, a write cut short
## leaves the last good save alone, and a damaged one is never written over.
## Run: godot --headless --audio-driver Dummy --path . res://tests/save_test.tscn

const SAVE := "user://save_test_save.json"
const CUT := '{"abilities":["dash","grapple"],"checkpoint":"pozzo","fragm'

var fails := 0


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_run.call_deferred()


func _check(cond: bool, msg: String) -> void:
	print(("  ok   " if cond else "  FAIL ") + msg)
	if not cond:
		fails += 1


func _until(cond: Callable, seconds: float) -> bool:
	var end := Time.get_ticks_msec() + int(seconds * 1000.0)
	while Time.get_ticks_msec() < end and not cond.call():
		await get_tree().process_frame
	return cond.call()


func _write(path: String, text: String) -> void:
	var file := FileAccess.open(path, FileAccess.WRITE)
	file.store_string(text)
	file.close()


func _saved(list: String) -> Array:
	return JSON.parse_string(FileAccess.get_file_as_string(SAVE))[list]


func _clean() -> void:
	for end in ["", ".tmp", ".damaged"]:
		if FileAccess.file_exists(SAVE + end):
			DirAccess.remove_absolute(SAVE + end)


func _title() -> Title:
	if get_tree().current_scene:
		for n in get_tree().current_scene.get_children():
			if n is Title and not n.is_queued_for_deletion():
				return n
	return null


func _run() -> void:
	GameState.save_path = SAVE
	_clean()

	print("== A boss, a graft, a memory: saved without leaving the room")
	GameState.autosave = true
	for id: String in RoomsData.DIALOGUES:
		if id not in ["first_android_end", "resin_unlock"] and not id.begins_with("memory_"):
			GameState.memories_read[id] = true
	var main: Node = load("res://scenes/main.tscn").instantiate()
	main.show_title = false
	main.start_room = "calata"
	add_child(main)
	await _until(func() -> bool: return main._started, 5.0)
	_check(not _saved("story").has("first_android_end"), "the Modello 1 stands")
	for n in main.room.get_children():
		if n is ModelloUno:
			n._die()
	await get_tree().process_frame
	await get_tree().process_frame
	_check(_saved("story").has("first_android_end"), "beaten: in the save, its last lines still on screen")
	_check(int(JSON.parse_string(FileAccess.get_file_as_string(SAVE))["fragments"]) == GameState.fragments, "with its fragments")
	var altar := Altar.new()
	altar.ability = "resin"
	main.room.add_child(altar)
	altar.interact(main.player)
	_check(_saved("abilities").has("resin"), "a graft")
	GameState.collect_memory(3)
	_check(_saved("memories").has(3.0), "a memory")
	_check(not FileAccess.file_exists(SAVE + ".tmp"), "nothing left beside it")
	main.queue_free()
	get_tree().paused = false
	await get_tree().process_frame

	print("== A write cut short")
	_write(SAVE + ".tmp", CUT)
	GameState.reset_run()
	_check(GameState.has_save() and GameState.load_game() and GameState.has_ability("resin"), "the last good save still loads")

	print("== A damaged save on the title")
	GameState.reset_run()
	_write(SAVE, CUT)
	main = load("res://scenes/main.tscn").instantiate()
	get_tree().root.add_child(main)
	get_tree().current_scene = main
	var item: Dictionary = _title()._menu.items[1]
	_check(not item["enabled"] and String(item["label"]).contains("illeggibile"), "Continua is off and says why")
	await _until(func() -> bool: return _title()._ready_for_input, 5.0)
	var first := main.get_instance_id()
	_title()._finish("continue")  # as if it broke after the menu was drawn
	var back: bool = await _until(func() -> bool:
		return get_tree().current_scene != null and get_tree().current_scene.get_instance_id() != first and _title() != null, 6.0)
	_check(back and GameState.current_room == "", "a save that will not load leads back to the title, not to a new game")
	_check(FileAccess.get_file_as_string(SAVE) == CUT, "the file is as it was")

	print("== Then a new game")
	GameState.autosave = true
	GameState.save_game()
	_check(GameState.has_save() and not GameState.save_damaged(), "it has a good save of its own")
	_check(FileAccess.get_file_as_string(SAVE + ".damaged") == CUT, "the damaged one is set aside")

	_clean()
	print("RESULT: %s (%d failures)" % ["PASS" if fails == 0 else "FAIL", fails])
	get_tree().quit(1 if fails else 0)
