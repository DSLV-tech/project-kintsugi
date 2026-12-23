extends Node
## Rooms as played, to judge tiles and backdrops: for each room in ROOMS=lab,ducts (all
## without it) a grid of still camera views, <room>_<n>.png, and the first view again half a
## second later, <room>_t.png, to compare what moves. No HUD. OUT=folder (default user://wings).


func _ready() -> void:
	var dir := OS.get_environment("OUT")
	if dir == "":
		dir = "user://wings"
	DirAccess.make_dir_recursive_absolute(dir)
	GameState.save_path = "user://wing_capture_%d.json" % OS.get_process_id()
	GameState.memories_read["intro"] = true
	var rooms: Array = RoomsData.ROOMS.keys()
	if OS.get_environment("ROOMS") != "":
		rooms = Array(OS.get_environment("ROOMS").split(","))
	for r in rooms:
		GameState.memories_read[String(RoomsData.ROOMS[r].get("beat", ""))] = true
	var main: Node = load("res://scenes/main.tscn").instantiate()
	main.show_title = false
	main.start_room = "lab"  # a safe spawn: elsewhere Elia may fall and die, and reload the room
	add_child(main)
	await _wait(30)
	for r in rooms:
		main._load_room(r, "1", false)
		await _wait(20)
		main.hud.visible = false
		get_tree().paused = false
		main.player.process_mode = Node.PROCESS_MODE_DISABLED
		main.player.visible = false
		main.player.collision_layer = 0  # a hit or a death would reload the room mid-capture
		var cam := Camera2D.new()
		cam.zoom = get_viewport().get_camera_2d().zoom
		main.room.add_child(cam)
		cam.make_current()
		var view: Vector2 = get_viewport().get_visible_rect().size / cam.zoom
		var size: Vector2 = main.room.pixel_size()
		var n := Vector2i((size / (view * 0.95)).ceil())
		for i in n.x * n.y:
			var k := Vector2(i % n.x, i / n.x) / Vector2((n - Vector2i.ONE).max(Vector2i.ONE))
			cam.position = view * 0.5 + (size - view) * k
			await _wait(6)
			await _shot("%s/%s_%d.png" % [dir, r, i])
			if i == 0:
				await _wait(30)
				await _shot("%s/%s_t.png" % [dir, r])
		cam.free()
		main.player.collision_layer = Layers.PLAYER
		main.player.process_mode = Node.PROCESS_MODE_INHERIT
	print("Wings: ", ProjectSettings.globalize_path(dir))
	DirAccess.remove_absolute(ProjectSettings.globalize_path(GameState.save_path))
	get_tree().quit()


func _wait(n: int) -> void:
	for i in n:
		await get_tree().physics_frame


func _shot(path: String) -> void:
	get_tree().paused = false
	for i in 2:  # the backdrop follows the camera in _process, not in the physics frames
		await get_tree().process_frame
	RenderingServer.force_draw(false)
	get_viewport().get_texture().get_image().save_png(path)
