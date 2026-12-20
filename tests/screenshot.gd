extends Node
## Renders the game for real and saves screenshots (not part of the build).
## Output: the project's user data folder, screenshots/ (path printed at the end).

const DIR := "user://screenshots"


func _shot(name: String) -> void:
	# A background window may stop presenting frames: draw one now so the capture is current.
	RenderingServer.force_draw(false)
	get_viewport().get_texture().get_image().save_png("%s/%s.png" % [DIR, name])


func _ready() -> void:
	DirAccess.make_dir_recursive_absolute(DIR)
	var main: Node = load("res://scenes/main.tscn").instantiate()
	add_child(main)
	for i in 150: await get_tree().process_frame
	_shot("shot_title")
	var title: Title = main.get_children().filter(func(n: Node) -> bool: return n is Title)[0]
	title._start_intro()
	await get_tree().create_timer(3.4).timeout  # fade in + first caption typed
	_shot("shot_card")
	title._finish()
	for i in 400: await get_tree().process_frame
	_shot("shot_intro")
	main.hud._close_dialogue()
	for i in 30: await get_tree().process_frame
	_shot("shot_lab")
	main._load_room("ducts", "1", false)
	for i in 60: await get_tree().process_frame
	_shot("shot_ducts")
	main._load_room("contain", "2", false)
	main.player.global_position = Vector2(30 * 16, 19 * 16)
	for i in 60: await get_tree().process_frame
	_shot("shot_contain")
	GameState.overclock = 80.0
	GameState.toggle_overdrive()
	for i in 40: await get_tree().process_frame
	_shot("shot_overdrive")
	GameState.set_overdrive(false)
	GameState.unlock("dash")
	main._load_room("workshop", "4", false)
	main.player.global_position = Vector2(27 * 16, 19 * 16)
	for i in 60: await get_tree().process_frame
	_shot("shot_workshop")
	print("Screenshots: ", ProjectSettings.globalize_path(DIR))
	get_tree().quit()
