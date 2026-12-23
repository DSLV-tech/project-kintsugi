extends Node
## Checks where every enemy stands, in every room, as the game places it:
## - its body is not inside a wall;
## - a standing one has floor (or a catwalk) right under its feet, and a ledge
##   of at least MIN_LEDGE tiles to walk on;
## - it is not on top of a way in (a door's spawn or P): Elia must not be hit
##   the moment he walks in;
## - it is not under water (it would lie there as a wreck) unless meant to;
## - after SETTLE frames of play (Elia unhurtable at the spawn) it is still in
##   the room and out of the walls.
## Headless it only prints and fails; with a window it also saves one crop per
## enemy at its spawn into user://placement (tools/placement_sheet.py labels them).

const DIR := "user://placement"
const MIN_LEDGE := 3
const NEAR_DOOR := 80.0  ## px from a way in, on the same floor
const SETTLE := 180
const CROP := Vector2i(200, 120)
## Flying, hanging or sitting on the ceiling: no floor under them to check.
const AIRBORNE := ["Drone", "Custode", "Cantore"]
var main: Node
var fails := 0
var warns := 0
var lines: PackedStringArray = []


func _wait(k: int) -> void:
	for i in k:
		await get_tree().physics_frame
		if get_tree().paused:
			get_tree().paused = false


func _fail(msg: String) -> void:
	fails += 1
	lines.append("FAIL " + msg)


func _warn(msg: String) -> void:
	warns += 1
	lines.append("WARN " + msg)


func _name(e: Node) -> String:
	var n: String = e.get_script().get_global_name()
	if n == "":
		n = "Relay"
	if e is Crawler and e.armored:
		n += "(R)"
	if e is WardCat:
		n += "(feral)" if e.feral else "(calm)"
	return n


func _half(e: Node) -> float:
	return e.get_script().get_script_constant_map().get("HALF_H", 0.0)


func _body_rect(e: Enemy) -> Rect2:
	for c in e.get_children():
		if c is CollisionShape2D and c.shape is RectangleShape2D:
			var s: Vector2 = c.shape.size
			return Rect2(e.global_position + c.position - s * 0.5, s)
	return Rect2(e.global_position, Vector2.ZERO)


## Shrunk by a pixel so standing on the floor or against a wall is not "inside".
func _in_wall(e: Enemy) -> bool:
	var r := _body_rect(e).grow(-1.0)
	if r.size.x <= 0 or r.size.y <= 0:
		return false
	var q := PhysicsShapeQueryParameters2D.new()
	var s := RectangleShape2D.new()
	s.size = r.size
	q.shape = s
	q.transform = Transform2D(0, r.get_center())
	q.collision_mask = Layers.WORLD
	q.exclude = [e.get_rid()]
	return not e.get_world_2d().direct_space_state.intersect_shape(q, 1).is_empty()


## Pixels from the feet down to the first floor or catwalk; INF if none within 12.
func _floor_gap(e: Enemy) -> float:
	var feet := e.global_position + Vector2(0, _half(e))
	var q := PhysicsRayQueryParameters2D.create(feet + Vector2(0, -3), feet + Vector2(0, 12), Layers.WORLD | Layers.ONEWAY)
	q.exclude = [e.get_rid()]
	var hit := e.get_world_2d().direct_space_state.intersect_ray(q)
	return INF if hit.is_empty() else hit.position.y - feet.y


## Tiles of walkable floor the enemy stands on (solid or catwalk, open above).
func _ledge(room: Room, e: Enemy) -> int:
	var feet := e.global_position + Vector2(0, _half(e))
	var ty := int(round(feet.y / Room.TILE))
	var tx := int(feet.x / Room.TILE)
	var walk := func(x: int) -> bool:
		return room.tile_at(Vector2i(x, ty)) in ["#", "="] and not (room.tile_at(Vector2i(x, ty - 1)) in ["#"])
	if not walk.call(tx):
		return 0
	var n := 1
	var x := tx - 1
	while walk.call(x):
		n += 1
		x -= 1
	x = tx + 1
	while walk.call(x):
		n += 1
		x += 1
	return n


func _check_spawned(id: String, room: Room, e: Enemy) -> void:
	var tag := "%s %s at tile (%d,%d)" % [id, _name(e), int(e.global_position.x / 16), int(e.global_position.y / 16)]
	var cls: String = e.get_script().get_global_name()
	if not Rect2(Vector2.ZERO, room.pixel_size()).has_point(e.global_position):
		_fail(tag + ": outside the room")
	if _in_wall(e):
		_fail(tag + ": body inside a wall")
	if e.broken:
		_warn(tag + ": under water, placed as a wreck")
	if not cls in AIRBORNE and _half(e) > 0.0:
		var gap := _floor_gap(e)
		if gap == INF or absf(gap) > 1.0:
			_fail(tag + ": feet not on the floor (gap %s px)" % str(gap))
		var ledge := _ledge(room, e)
		if ledge < MIN_LEDGE and not e is Boss:
			_warn(tag + ": ledge only %d tiles" % ledge)
	var doors: Dictionary = RoomsData.ROOMS[id].get("doors", {})
	var ways: Array = doors.keys()
	ways.append("P")
	for d in ways:
		if not room.spawns.has(d):
			continue
		var sp: Vector2 = room.spawns[d]
		var feet := e.global_position + Vector2(0, _half(e))
		if absf(sp.x - feet.x) < NEAR_DOOR and absf(sp.y - feet.y) < 40.0:
			var msg := tag + ": %d px from the way in '%s'" % [int(absf(sp.x - feet.x)), d]
			if e is Boss or cls in ["Gorilla", "Cantore", "Custode", "LavandaioCapo"]:
				continue  # arenas: the shutters drop when they notice him
			if cls == "" or (e is WardCat and not e.feral):
				continue  # the Archivista's nodes and a calm cat do not hurt
			_warn(msg)


func _enemies(room: Room) -> Array[Enemy]:
	var out: Array[Enemy] = []
	for c in room.get_children():
		if c is Enemy:
			out.append(c)
	return out


func _crop(e: Enemy, id: String, idx: int) -> void:
	# Elia frozen and hidden where the enemy is (a drone's spot is mid-air: he would
	# fall), so the camera on him frames it.
	var p: Player = main.player
	p.process_mode = Node.PROCESS_MODE_DISABLED
	p.visible = false
	p.global_position = e.global_position + Vector2(0, _half(e)) - main.CAMERA_AT
	var vp := e.get_viewport()
	var cam := vp.get_camera_2d()
	cam.process_mode = Node.PROCESS_MODE_ALWAYS
	cam.offset = Vector2.ZERO
	# Until the camera has arrived (it stops short at the room's edges).
	var last := Vector2.INF
	for i in 40:
		cam.reset_smoothing()
		await get_tree().process_frame
		var c := cam.get_screen_center_position()
		if c.distance_to(last) < 0.5:
			break
		last = c
	RenderingServer.force_draw(false)
	var img := vp.get_texture().get_image()
	p.visible = true
	p.process_mode = Node.PROCESS_MODE_INHERIT
	var k := float(img.get_width()) / vp.get_visible_rect().size.x
	var sp := ((e.global_position - cam.get_screen_center_position()) * cam.zoom + vp.get_visible_rect().size * 0.5) * k
	var size := Vector2i(Vector2(CROP) * k / 3.0 * cam.zoom.x)
	var r := Rect2i(Vector2i(sp) - size / 2, size)
	r.position = r.position.clamp(Vector2i.ZERO, Vector2i(img.get_width(), img.get_height()) - size)
	var crop := img.get_region(r)
	crop.resize(CROP.x, CROP.y, Image.INTERPOLATE_NEAREST)
	crop.save_png("%s/%s__%02d__%s.png" % [DIR, id, idx, _name(e)])
	if OS.get_environment("PLACEMENT_FULL") != "":
		var full := img.duplicate()
		full.fill_rect(Rect2i(Vector2i(sp) - Vector2i(3, 3), Vector2i(6, 6)), Color.MAGENTA)
		full.save_png("%s/full_%s_%02d_%s.png" % [DIR, id, idx, _name(e)])
		print("CROP ", id, " ", _name(e), " pos=", e.global_position, " cam=", cam.get_screen_center_position(), " vis=", e.is_visible_in_tree(), " z=", e.z_index, " broken=", e.broken)


func _ready() -> void:
	var visual := DisplayServer.get_name() != "headless"
	if visual:
		DirAccess.make_dir_recursive_absolute(DIR)
		for f in DirAccess.get_files_at(DIR):
			DirAccess.remove_absolute(DIR + "/" + f)
	GameState.save_path = "user://placement_check_save.json"
	for id in RoomsData.DIALOGUES:
		GameState.memories_read[id] = true  # no dialogue in the way
	for id in ["custode_end", "gorilla_end", "cantore_end", "lavandaio_end", "first_android_end", "archivista_end", "last_model_end", "boss_defeat", "eco_zero_end", "moretti_end"]:
		GameState.memories_read.erase(id)  # the bosses still spawn
	main = load("res://scenes/main.tscn").instantiate()
	main.show_title = false
	main.start_room = "lab"
	add_child(main)
	await _wait(30)
	var total := 0
	for id: String in RoomsData.ROOMS:
		var doors: Dictionary = RoomsData.ROOMS[id].get("doors", {})
		if doors.is_empty():
			continue
		main._load_room(id, doors.keys()[0], false)
		var room: Room = main.room
		# Frozen where the room put them, before any frame of play.
		for e in _enemies(room):
			e.process_mode = Node.PROCESS_MODE_DISABLED
		main.player.process_mode = Node.PROCESS_MODE_DISABLED
		await _wait(3)
		main.hud.visible = false
		var list := _enemies(room)  # relays arrive a frame late
		for e in list:
			e.process_mode = Node.PROCESS_MODE_DISABLED
			_check_spawned(id, room, e)
		if visual:
			main.player.process_mode = Node.PROCESS_MODE_INHERIT
			for i in list.size():
				if is_instance_valid(list[i]):
					await _crop(list[i], id, i)
		total += list.size()
		# A while of play with Elia at the spawn, unhurtable: nobody falls out or into a wall.
		main.player.process_mode = Node.PROCESS_MODE_INHERIT
		main.player.global_position = room.get_spawn(doors.keys()[0])
		main.player.velocity = Vector2.ZERO
		for e in list:
			if is_instance_valid(e):
				e.process_mode = Node.PROCESS_MODE_INHERIT
		for i in SETTLE:
			main.player.invuln_t = 999.0
			await _wait(1)
		for e in list:
			if not is_instance_valid(e) or e._dead:
				continue  # a calm cat leaves by a door
			var tag := "%s %s after play at (%d,%d)" % [id, _name(e), int(e.global_position.x), int(e.global_position.y)]
			if not Rect2(Vector2.ZERO, room.pixel_size()).has_point(e.global_position):
				_fail(tag + ": left the room")
			elif _in_wall(e):
				_fail(tag + ": stuck in a wall")
		lines.append("ok   %s: %d enemies" % [id, list.size()])
	for l in lines:
		print(l)
	print("PLACEMENT %d enemies, %d fails, %d warnings" % [total, fails, warns])
	if visual:
		print("CAPTURES ", ProjectSettings.globalize_path(DIR))
	get_tree().quit(1 if fails > 0 else 0)
