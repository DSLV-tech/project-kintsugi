extends Node
## Every door of every room: the link goes somewhere real and comes back, and
## where Elia arrives he stands free (not in a wall, a shutter or another door)
## with a floor under his feet, facing into the room.
## $G --headless --audio-driver Dummy --path . res://tests/doors_test.tscn

const PLAYER := Vector2(10, 22)  # Player's body, feet at its origin
const FALL_TILES := 12  # a floor this far below the arrival point at most

var fails := 0


func _fail(msg: String) -> void:
	fails += 1
	print("FAIL ", msg)


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	var all := {}
	for id in RoomsData.ROOMS:
		all[id] = RoomsData.ROOMS[id]
	for id in RoomsData.PROTOTYPES:
		all[id] = RoomsData.PROTOTYPES[id]
	var rooms := {}
	for id in all:
		var r := Room.new()
		r.build(id, all[id])
		add_child(r)
		rooms[id] = r
	await get_tree().physics_frame
	for id in rooms:
		_check_room(rooms, id)
		rooms[id].queue_free()
	await _turn_back()
	print("RESULT: %s (%d)" % ["PASS" if fails == 0 else "FAIL", fails])
	get_tree().quit(1 if fails else 0)


## Through a door and straight back while the screen is still fading in: Elia
## must end up in one of the two rooms, inside its walls, not past the doorway.
func _turn_back() -> void:
	GameState.save_path = "user://doors_test_save.json"
	for b in ["intro", "first_reject", "first_cat", "first_cradle"]:
		GameState.memories_read[b] = true
	var main: Node = load("res://scenes/main.tscn").instantiate()
	main.show_title = false
	main.start_room = "ducts"
	add_child(main)
	for i in 120:
		await _frame()
	GameState.abilities["dash"] = true
	var p: Player = main.player
	p.invuln_t = 999.0
	var door: Rect2 = main.room.door_rects["3"]
	p.global_position = Vector2(door.position.x - 40, door.end.y)
	p.velocity = Vector2.ZERO
	await _frame()
	Input.action_press("move_right")
	var turned := -1
	for i in 600:
		await _frame()
		if turned < 0 and main.room.id == "contain":
			Input.action_release("move_right")
			Input.action_press("move_left")
			Input.action_press("dash")
			turned = i
		if turned >= 0 and i - turned > 40:
			break
	Input.action_release("move_left")
	Input.action_release("dash")
	for i in 120:
		await _frame()
	var r: Room = main.room
	var inside := Rect2(Vector2.ZERO, r.pixel_size()).has_point(p.global_position)
	print("  turn back: in %s at %s (room %s)" % [r.id, p.global_position, r.pixel_size()])
	if turned < 0 or not inside:
		_fail("turning back through a door during the fade leaves Elia outside the room")
	main.queue_free()
	DirAccess.remove_absolute(GameState.save_path)


func _check_room(rooms: Dictionary, id: String) -> void:
	var r: Room = rooms[id]
	# Each digit is one solid block of door cells on the left or right edge.
	for digit in r.door_rects:
		var px: Rect2 = r.door_rects[digit]
		var cell := Rect2i(Vector2i(px.position / Room.TILE), Vector2i(px.size / Room.TILE))
		for y in range(cell.position.y, cell.end.y):
			for x in range(cell.position.x, cell.end.x):
				if r.grid[y][x] != digit:
					_fail("%s door %s: cell %d,%d inside its rect is '%s'" % [id, digit, x, y, r.grid[y][x]])
		if cell.position.x != 0 and cell.end.x != r.width:
			_fail("%s door %s is not on the left or right edge (x %d)" % [id, digit, cell.position.x])
		if cell.size.x != 1:
			_fail("%s door %s is %d tiles wide" % [id, digit, cell.size.x])
	var links: Dictionary = r.info.get("doors", {})
	for digit in links:
		var link: Array = links[digit]
		var to := String(link[0])
		var to_door := String(link[1])
		if not r.door_rects.has(digit):
			_fail("%s: door %s is linked but has no tiles" % [id, digit])
			continue
		if not rooms.has(to):
			_fail("%s door %s -> unknown room %s" % [id, digit, to])
			continue
		var t: Room = rooms[to]
		if not t.door_rects.has(to_door) and not t.spawns.has(to_door):
			_fail("%s door %s -> %s door %s, which does not exist" % [id, digit, to, to_door])
			continue
		var back: Array = t.info.get("doors", {}).get(to_door, [])
		if t.door_rects.has(to_door) and (back.is_empty() or String(back[0]) != id or String(back[1]) != digit):
			_fail("%s door %s -> %s door %s, which leads back to %s" % [id, digit, to, to_door, back])
		if t.door_rects.has(to_door):
			var from_left: bool = r.door_rects[digit].position.x == 0
			var to_left: bool = t.door_rects[to_door].position.x == 0
			if from_left == to_left:
				_fail("%s door %s and %s door %s are on the same side: Elia walks straight back in" % [id, digit, to, to_door])
	for key in r.spawns:
		_check_spawn(r, key)


func _check_spawn(r: Room, key: String) -> void:
	var feet: Vector2 = r.spawns[key]
	var body := Rect2(feet - Vector2(PLAYER.x * 0.5, PLAYER.y), PLAYER)
	var tag := "%s spawn %s at %s" % [r.id, key, feet]
	for y in range(floori(body.position.y / Room.TILE), floori((body.end.y - 0.01) / Room.TILE) + 1):
		for x in range(floori(body.position.x / Room.TILE), floori((body.end.x - 0.01) / Room.TILE) + 1):
			var c := r.tile_at(Vector2i(x, y))
			if c == "#" or c == "B" or c == "X":
				_fail("%s: body overlaps '%s' at %d,%d" % [tag, c, x, y])
	for digit in r.door_rects:
		if r.info.get("doors", {}).has(digit) and (r.door_rects[digit] as Rect2).intersects(body):
			_fail("%s: arrives inside door %s" % [tag, digit])
	var cx := floori(feet.x / Room.TILE)
	var cy := floori((feet.y - 1) / Room.TILE)
	var floor_y := -1
	for y in range(cy + 1, mini(cy + 1 + FALL_TILES, r.height)):
		var c := r.tile_at(Vector2i(cx, y))
		if c == "#" or c == "=":
			floor_y = y
			break
		if c == "^":
			_fail("%s: falls into the electrified fluid" % tag)
			break
	if floor_y < 0:
		_fail("%s: no floor within %d tiles" % [tag, FALL_TILES])


## One physics frame, with any dialogue box out of the way.
func _frame() -> void:
	await get_tree().physics_frame
	get_tree().paused = false
