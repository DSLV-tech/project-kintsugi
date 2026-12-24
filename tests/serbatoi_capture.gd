extends Node
## The five Serbatoi rooms for a visual check: each one whole (camera zoomed out to
## fit, for review only) dry and flooded, plus a few views at the game's zoom with
## the HUD on. Writes PNGs to user://serbatoi. Not part of the build.

const DIR := "user://serbatoi"
const TILE := 16.0

var main: Node
var p: Player


func _ready() -> void:
	DirAccess.make_dir_recursive_absolute(DIR)
	GameState.unlock("dash")
	for beat in ["intro", "first_reject", "first_cradle", "first_repair", "dash_unlock", "flood_enter", "voce_2"]:
		GameState.memories_read[beat] = true
	main = load("res://scenes/main.tscn").instantiate()
	main.show_title = false
	main.start_room = "sfioratore"
	add_child(main)
	await get_tree().create_timer(2.0).timeout
	p = main.player
	for id in ["sfioratore", "vasca", "pompe", "calata", "galleria", "cisterna"]:
		GameState.visited_rooms[id] = true

	await _room("sfioratore")
	await _whole("sfioratore_dry")
	await _water(14)
	await _whole("sfioratore_full")
	await _view("sfioratore_valve", Vector2(36, 14))
	await _view("sfioratore_catwalks", Vector2(20, 14))
	# The Rejects the water shorted: wrecks under water, then on the drained floor.
	await _hold(2.5)
	await _look("wreck_water", _first(Crawler))
	await _water(20)
	await _hold(1.5)
	await _look("wreck_dry", _first(Crawler))

	await _room("vasca")
	await _whole("vasca_dry")
	await _view("vasca_step", Vector2(17, 20))
	# The armoured Reject shorts out when it steps into the water, then sinks.
	# Elia held still: the water would float him out of the door.
	var arm := _first(Crawler) as Crawler
	p.process_mode = Node.PROCESS_MODE_DISABLED
	await _water(7)
	await _wait_for(func() -> bool: return arm.broken and arm.is_on_floor(), 12.0)
	p.process_mode = Node.PROCESS_MODE_INHERIT
	await _look("wreck_armoured", arm)
	await _whole("vasca_full")
	await _view("vasca_bridge", Vector2(19, 6.8))

	await _room("pompe")
	await _whole("pompe")
	await _view("pompe_altar", Vector2(18, 19))
	GameState.unlock("grapple")
	await _view("pompe_pump", Vector2(8, 16))

	await _room("calata")
	await _whole("calata")

	await _room("galleria")
	await _whole("galleria")
	await _view("galleria_pit2", Vector2(44, 12))
	await _view("galleria_shelf", Vector2(7, 12))
	# The Lavandaio on the exit ledge: walking, winding up, the glob, the puddle.
	await _view("washer_walk", Vector2(9.2, 12))
	await _wait_for(func() -> bool: return _first(Washer) != null and (_first(Washer) as Washer)._windup > 0.3, 10.0)
	await _shot("washer_windup")
	await _wait_for(func() -> bool: return _first(Washer.Glob) != null, 4.0)
	await _shot("washer_glob")
	# Out of its way, and no second throw: the glob lands where Elia stood.
	(_first(Washer) as Washer)._cool = 99.0
	p.global_position = Vector2(1.5, 12) * TILE
	await _wait_for(func() -> bool: return _first(Washer.Puddle) != null, 4.0)
	await get_tree().create_timer(0.3).timeout
	await _shot("washer_puddle")

	await _room("cisterna")
	await _whole("cisterna_dry")
	await _view("cisterna_top", Vector2(30, 9))
	await _view("cisterna_climb", Vector2(14, 21))
	await _water(10)
	await _whole("cisterna_full")
	get_tree().quit()


func _room(id: String) -> void:
	main._load_room(id, "1", false)
	await get_tree().create_timer(0.5).timeout


func _water(row: float) -> void:
	main.room.flood.level = row * TILE
	main.room.flood.target = row * TILE
	await get_tree().create_timer(0.3).timeout


## The whole room in one picture, HUD off.
func _whole(name: String) -> void:
	var size: Vector2 = main.room.pixel_size()
	var cam: Camera2D = main.camera
	var z := minf(640.0 / size.x, 360.0 / size.y)
	main.hud.visible = false
	cam.zoom = Vector2(z, z)
	p.global_position = size * 0.5
	p.invuln_t = 99.0
	cam.reset_smoothing()
	await get_tree().create_timer(0.4).timeout
	await _shot(name)
	cam.zoom = Vector2(2, 2)
	main.hud.visible = true


## At the game's zoom with the HUD, Elia standing at `tile` (feet).
func _view(name: String, tile: Vector2) -> void:
	p.global_position = tile * TILE
	p.velocity = Vector2.ZERO
	p.invuln_t = 99.0
	main.camera.reset_smoothing()
	await get_tree().create_timer(0.6).timeout
	await _shot(name)


## Lets the room run for `seconds` with Elia held still, so no exit takes him.
func _hold(seconds: float) -> void:
	p.process_mode = Node.PROCESS_MODE_DISABLED
	await get_tree().create_timer(seconds).timeout
	p.process_mode = Node.PROCESS_MODE_INHERIT


## At the game's zoom, the camera on `n` (Elia hidden and held still), HUD on.
func _look(name: String, n: Node) -> void:
	if n == null:
		print("nothing to look at for ", name)
		return
	p.process_mode = Node.PROCESS_MODE_DISABLED
	p.visible = false
	p.global_position = (n as Node2D).global_position + Vector2(0, 20)
	await get_tree().process_frame
	main.camera.reset_smoothing()
	await get_tree().create_timer(0.4).timeout
	await _shot(name)
	p.visible = true
	p.process_mode = Node.PROCESS_MODE_INHERIT


func _first(type: Variant) -> Node:
	for n in main.room.get_children():
		if is_instance_of(n, type):
			return n
	return null


func _wait_for(cond: Callable, seconds: float) -> void:
	var t := 0.0
	while t < seconds and not cond.call():
		await get_tree().process_frame
		t += get_process_delta_time()


func _shot(name: String) -> void:
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("%s/%s.png" % [DIR, name])
