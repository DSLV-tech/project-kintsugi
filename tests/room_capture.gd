extends Node
## One frame per room from three camera positions (left, middle, right), to
## check the plates against the tiles and props. Not part of the build.

const DIR := "user://rooms"
const ROOMS := [["lab", "1"], ["contain", "2"], ["workshop", "4"], ["archive", "5"], ["ducts", "1"]]


func _ready() -> void:
	DirAccess.make_dir_recursive_absolute(DIR)
	var main: Node = load("res://scenes/main.tscn").instantiate()
	add_child(main)
	for i in 30: await get_tree().process_frame
	var title: Title = main.get_children().filter(func(n: Node) -> bool: return n is Title)[0]
	title._start_intro()
	await get_tree().create_timer(1.0).timeout
	title._finish()
	for i in 400: await get_tree().process_frame
	main.hud._close_dialogue()
	main.hud.visible = false
	for room in ROOMS:
		main._load_room(room[0], room[1], false)
		for i in 60: await get_tree().process_frame
		var w: int = main.room.width
		for k in 3:
			main.player.global_position = Vector2((4 + k * (w - 8) / 2.0) * 16, main.player.global_position.y)
			main.player.velocity = Vector2.ZERO
			for i in 40: await get_tree().process_frame
			RenderingServer.force_draw(false)
			get_viewport().get_texture().get_image().save_png("%s/%s_%d.png" % [DIR, room[0], k])
	print("Rooms: ", ProjectSettings.globalize_path(DIR))
	get_tree().quit()
