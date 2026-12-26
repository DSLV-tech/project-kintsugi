extends Node
## A walk through the rooms that have depth pieces, each view shot with them and without:
## <dir>/<room>/con_000.jpg, senza_000.jpg. ROOM=vivaio,colture (default: every room with
## "depth"), STEP=px between views (default 80), OUT=folder (default user://depth). First the
## views along the bottom, then the ones above. The window must be visible.

var _main: Node


func _ready() -> void:
	var dir := OS.get_environment("OUT")
	if dir == "":
		dir = "user://depth"
	GameState.save_path = "user://depth_capture_%d.json" % OS.get_process_id()
	GameState.memories_read["intro"] = true
	var rooms := Array(OS.get_environment("ROOM").split(",", false))
	if rooms.is_empty():
		rooms = RoomsData.ROOMS.keys().filter(
				func(id: String) -> bool: return RoomsData.ROOMS[id].has("depth"))
	var step := OS.get_environment("STEP").to_float()
	if step < 1.0:
		step = 80.0
	_main = load("res://scenes/main.tscn").instantiate()
	_main.show_title = false
	_main.start_room = "lab"
	add_child(_main)
	await _wait(30)
	for id: String in rooms:
		await _shoot(id, step, dir.path_join(id))
	DirAccess.remove_absolute(ProjectSettings.globalize_path(GameState.save_path))
	get_tree().quit()


func _shoot(id: String, step: float, dir: String) -> void:
	DirAccess.make_dir_recursive_absolute(dir)
	var player: Node2D = _main.player
	player.process_mode = Node.PROCESS_MODE_DISABLED
	player.collision_layer = 0  # a hit would reload the room mid-capture
	_main._load_room(id, RoomsData.ROOMS[id]["doors"].keys()[0], false)
	await _wait(20)
	_main.hud.visible = false
	get_tree().paused = false
	var layers: Array = _main.room.get_children().filter(func(c: Node) -> bool: return c is DepthLayer)
	var cam := Camera2D.new()
	cam.zoom = Vector2(2, 2)
	_main.room.add_child(cam)
	cam.make_current()
	var view: Vector2 = get_viewport().get_visible_rect().size / cam.zoom
	var size: Vector2 = _main.room.pixel_size()
	var floor_y := player.position.y
	var n := 0
	var rows := ceili(size.y / view.y - 0.1)
	for r in rows:
		var y := lerpf(size.y - view.y * 0.5, view.y * 0.5, float(r) / (rows - 1))
		var x := view.x * 0.5
		while x <= size.x - view.x * 0.5:
			cam.position = Vector2(x, y)
			player.position = Vector2(x, floor_y)
			await get_tree().process_frame
			for on: bool in [true, false]:
				for l: Node2D in layers:
					l.visible = on
				await get_tree().process_frame
				RenderingServer.force_draw(false)
				get_viewport().get_texture().get_image().save_jpg(
						"%s/%s_%03d.jpg" % [dir, "con" if on else "senza", n], 0.95)
			n += 1
			x += step
	print("Depth: %s, %d layers, %d views" % [id, layers.size(), n])


func _wait(n: int) -> void:
	for i in n:
		await get_tree().physics_frame
