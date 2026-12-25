extends Node
## Title menu (with the idle ECO line and the options page), each ECO memory in
## its room and the pause pages, for a visual check. Not part of the build.

const DIR := "user://menu"


func _shot(name: String) -> void:
	RenderingServer.force_draw(false)
	get_viewport().get_texture().get_image().save_png("%s/%s.png" % [DIR, name])


func _ready() -> void:
	DirAccess.make_dir_recursive_absolute(DIR)
	GameState.options_path = "user://menu_capture.cfg"  # never the real options
	var main: Node = load("res://scenes/main.tscn").instantiate()
	add_child(main)
	for i in 150: await get_tree().process_frame
	var title: Title = main.get_children().filter(func(n: Node) -> bool: return n is Title)[0]
	while not title._ready_for_input or not title._word.whole(): await get_tree().process_frame
	await get_tree().create_timer(0.5).timeout
	_shot("title_menu")
	title._ask_again(true)  # Riattiva over a save
	title._menu.selected = 0
	for i in 3: await get_tree().process_frame
	_shot("title_confirm")
	title._ask_again(false)
	title._idle = Title.IDLE_LINE_AFTER
	await get_tree().create_timer(1.6).timeout
	_shot("title_idle")
	title._on_chosen("options", 0)
	for i in 10: await get_tree().process_frame
	_shot("title_options")
	title._leave_options()
	title._on_chosen("credits", 0)
	await get_tree().create_timer(3.0).timeout
	_shot("title_credits")
	title.get_child(-1)._leave()
	await get_tree().process_frame
	title._start_intro()
	await get_tree().create_timer(2.0).timeout
	title._finish()
	for i in 400: await get_tree().process_frame
	main.hud._close_dialogue()
	var spots := {"lab": Vector2(36, 12), "ducts": Vector2(3.5, 16), "contain": Vector2(12, 13),
		"workshop": Vector2(34, 19), "archive": Vector2(3, 17)}
	for room in spots:
		main._load_room(room, "P", false)
		for i in 30: await get_tree().process_frame
		main.player.global_position = spots[room] * 16.0
		main.player.velocity = Vector2.ZERO
		main.camera.reset_smoothing()
		for i in 60: await get_tree().process_frame
		_shot("memory_" + room)
		main.hud._close_dialogue()
	for n in [1, 2, 4]:
		GameState.memories[n] = true
	var pm: PauseMenu = main.pause_menu
	pm.open()
	await get_tree().create_timer(0.3).timeout
	_shot("pause_main")
	pm._on_chosen("map", 0)
	await get_tree().create_timer(0.3).timeout
	_shot("pause_map")
	pm._on_chosen("memories", 0)
	pm._select_memory(1)
	await get_tree().create_timer(0.3).timeout
	_shot("pause_memories")
	pm._select_memory(2)
	await get_tree().create_timer(0.3).timeout
	_shot("pause_memory_missing")
	pm._show_main("help")
	pm._on_chosen("help", 0)
	await get_tree().create_timer(0.3).timeout
	_shot("pause_help")
	pm._show_main("options")
	pm._on_chosen("options", 0)
	await get_tree().create_timer(0.3).timeout
	_shot("pause_options")
	pm.close()
	print("Menu: ", ProjectSettings.globalize_path(DIR))
	get_tree().quit()
