extends "res://tests/chiodo_capture.gd"
## Chiodo's errands and the Soglia in play (needs a window): the kennel, lying by the
## first bed, barking at the glass, at the edge of the polished floor, yelping on it,
## sniffing Brando's charge, between Elia and Brando, and the filter: growling, the
## crossing, Elia burned, the shafts with no Chiodo. Frames in user://chiodo.
## Run: godot --audio-driver Dummy --path . res://tests/chiodo_atto4_capture.tscn


func _until(cond: Callable, limit := 400) -> void:
	for i in limit:
		if cond.call():
			return
		await _frames(1)


func _calm(id: String, door := "1") -> void:
	await _room(id, door)
	for n in main.room.get_children():
		if n is Enemy:
			n.queue_free()


func _run() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	DirAccess.make_dir_recursive_absolute(DIR)
	GameState.save_path = SAVE
	for k in RoomsData.DIALOGUES.keys():
		if k not in ["brando_meet", "dog_meet"]:
			GameState.memories_read[k] = true
	main = load("res://scenes/main.tscn").instantiate()
	main.show_title = false
	add_child(main)
	await _frames(200)
	p = main.player
	GameState.max_integrity = 99
	GameState.integrity = 99

	await _calm("sfioratore")
	await _frames(40)
	await _shot(Vector2.ZERO, "10_canile", true)
	GameState.memories_read["dog_meet"] = true
	await _calm("corsia")
	await _until(func() -> bool: return _dog()._doing == "lie")
	await _frames(20)
	await _shot(Vector2.ZERO, "11_letto", true)
	await _calm("settori")
	await _until(func() -> bool: return _dog()._doing == "bark" and _dog()._barks == 2)
	await _shot(Vector2.ZERO, "12_vetro", true)
	await _until(func() -> bool: return _dog()._barks >= Chiodo.BARKS)
	await _put(Vector2(370, 336))
	await _until(func() -> bool: return _dog()._doing == "wary")
	await _shot(Vector2.ZERO, "13_lucido", true)
	_dog().global_position = Vector2(390, 336)
	await _until(func() -> bool: return _dog()._yelp > 0.0)
	await _frames(4)
	await _shot(_mid(), "14_guaito")
	await _calm("avamposto", "2")
	await _put(Vector2(320, 336))
	await _until(func() -> bool: return _dog()._doing == "sniff")
	await _shot(Vector2.ZERO, "15_carica", true)
	await _calm("ascensore")
	await _until(func() -> bool: return _dog()._doing == "sit")
	await _frames(60)
	await _shot(Vector2.ZERO, "16_brando", true)
	await _close_dialogue()

	GameState.memories_read.erase("soglia_end")
	await _calm("soglia")
	await _put(Vector2(575, 336))
	var f: PurityFilter = get_tree().get_first_node_in_group("filter")
	await _until(func() -> bool: return _dog()._doing == "growl")
	await _shot(Vector2.ZERO, "17_ringhia", true)
	await _until(func() -> bool: return f.resting())
	await _until(func() -> bool: return _dog().global_position.x < 455.0)
	await _shot(Vector2.ZERO, "18_passa", true)
	await _until(func() -> bool: return f.burning())
	Input.action_press("move_left")
	await _until(func() -> bool: return f.caught_t > 0.0)
	Input.action_release("move_left")
	await _frames(6)
	await _shot(Vector2.ZERO, "19_bruciato", true)
	GameState.memories_read.erase("dog_meet")
	await _calm("soglia")
	await _until(func() -> bool: return get_tree().get_first_node_in_group("filter").burning())
	await _frames(20)
	await _shot(Vector2.ZERO, "20_senza_chiodo", true)
	DirAccess.remove_absolute(ProjectSettings.globalize_path(SAVE))
	print("CAPTURE done: ", ProjectSettings.globalize_path(DIR))
	get_tree().quit()
