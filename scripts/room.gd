class_name Room
extends Node2D
## Builds one room from its ASCII layout: merged collision rectangles,
## catwalks, hazards, barriers, doors and entities. Draws its own backdrop.

signal door_entered(target_room: String, target_door: String)

const TILE := 16
const GATE_NEAR := 48.0  # px from a shut gate at which its "gate_lines" play
const LEAK_FLUID_SURFACE := 5  # px from the top of a '^' tile to the painted water

var id := ""
var info: Dictionary = {}
var grid := PackedStringArray()
var width := 0
var height := 0
var spawns := {}
var door_rects := {}  ## digit -> the doorway, room px
var _shutters := {}  ## door digit -> its Shutter, while one is down
var _gated := false  ## the "gate" door is still shut
var _memory_at := Vector2.INF  ## where the memory will be, while it waits for "memory_after"
var _door_areas := {}  ## Area2D -> [target room, target door]

var backdrop: Backdrop  # painted, animated background (null: procedural one)
var flood: Flood = null  # the Piena's water, when the room's data has "flood"
var _decor_pipes: Array[Rect2] = []
var _decor_panels: Array[Rect2] = []
var _decor_stains: Array[Rect2] = []
var _decor_lamps: Array[Vector2] = []


func build(room_id: String, room_info: Dictionary) -> void:
	id = room_id
	info = room_info
	var rows: Array = info["layout"]
	height = rows.size()
	width = 0
	for r in rows:
		width = maxi(width, String(r).length())
	grid = PackedStringArray()
	for r in rows:
		grid.append(String(r).rpad(width))
	_build_solids()
	_build_bounds()
	_build_one_way()
	_build_flood()
	_build_runs()
	_build_doors()
	var gate: Array = info.get("gate", [])
	if gate and not _gate_open(gate):
		var beyond := String(info["doors"][gate[0]][0])
		_gated = not GameState.visited_rooms.has(beyond)  # a save from before the gate may be past it
		if _gated:
			_shut(String(gate[0]), true)
	_build_filter()
	_spawn_entities()
	_build_decor()
	_build_air_distance()
	var plate := Art.tex(String(info.get("backdrop", "")))
	if plate:
		backdrop = Backdrop.new()
		backdrop.setup(plate, pixel_size(), info.get("fx", []))
		if info.has("depth"):
			backdrop.max_speed = DepthLayer.WALL
		add_child(backdrop)
		if info.has("depth"):
			add_child(DepthLayer.new().setup(info["depth"], pixel_size(), backdrop))
	queue_redraw()


## A gated door opens once its beat has played, or (a number) once that many memories are found.
static func _gate_open(gate: Array) -> bool:
	if gate[1] is int:
		return GameState.memories.size() >= int(gate[1])
	return GameState.memories_read.has(String(gate[1]))


func pixel_size() -> Vector2:
	return Vector2(width, height) * TILE


func tile_at(cell: Vector2i) -> String:
	if cell.x < 0 or cell.y < 0 or cell.x >= width or cell.y >= height:
		return "#"
	return grid[cell.y][cell.x]


func tile_at_world(p: Vector2) -> String:
	return tile_at(Vector2i(floori(p.x / TILE), floori(p.y / TILE)))


func is_ground_at(p: Vector2) -> bool:
	var t := tile_at_world(p)
	return t == "#" or t == "="


## Door tiles (digits): walkers turn back there instead of leaving the room.
func is_door_at(p: Vector2) -> bool:
	var t := tile_at_world(p)
	return t >= "0" and t <= "9"


## Water that shorts out a Repaired body: electrified fluid, or under the flood.
func is_water_at(p: Vector2) -> bool:
	return tile_at_world(p) == "^" or (flood != null and flood.is_under(p))


## True when both feet stand on solid ground (used for hazard respawn points).
func is_safe_ground(feet: Vector2) -> bool:
	return is_ground_at(feet + Vector2(-5, 2)) and is_ground_at(feet + Vector2(5, 2))


func get_spawn(key: String) -> Vector2:
	if spawns.has(key):
		return spawns[key]
	for fallback in ["K", "P"]:
		if spawns.has(fallback):
			return spawns[fallback]
	return pixel_size() * 0.5


func _feet(x: int, y: int) -> Vector2:
	return Vector2((x + 0.5) * TILE, (y + 1) * TILE)


func _center(x: int, y: int) -> Vector2:
	return Vector2((x + 0.5) * TILE, (y + 0.5) * TILE)


func _runs(y: int, c: String) -> Array[Vector2i]:
	var out: Array[Vector2i] = []
	var x := 0
	while x < width:
		if grid[y][x] == c:
			var x0 := x
			while x < width and grid[y][x] == c:
				x += 1
			out.append(Vector2i(x0, x - 1))
		else:
			x += 1
	return out


func _add_rect_shape(body: CollisionObject2D, r: Rect2) -> void:
	var cs := CollisionShape2D.new()
	var shape := RectangleShape2D.new()
	shape.size = r.size
	cs.shape = shape
	cs.position = r.get_center()
	body.add_child(cs)


## Greedy merge: horizontal runs of '#' stacked into rectangles.
func _build_solids() -> void:
	var body := StaticBody2D.new()
	body.collision_layer = Layers.WORLD
	body.collision_mask = 0
	add_child(body)
	var rects: Array[Rect2i] = []
	var open := {}
	for y in height:
		var next_open := {}
		for run in _runs(y, "#"):
			if open.has(run):
				var r: Rect2i = open[run]
				r.size.y += 1
				next_open[run] = r
				open.erase(run)
			else:
				next_open[run] = Rect2i(run.x, y, run.y - run.x + 1, 1)
		for k in open:
			rects.append(open[k])
		open = next_open
	for k in open:
		rects.append(open[k])
	for r in rects:
		_add_rect_shape(body, Rect2(Vector2(r.position) * TILE, Vector2(r.size) * TILE))


## A wall just outside the left and right edges: a doorway is one tile deep and
## nobody goes past it, even while a room change is already under way.
func _build_bounds() -> void:
	var body := StaticBody2D.new()
	body.collision_layer = Layers.WORLD
	body.collision_mask = 0
	add_child(body)
	for x in [-TILE, width * TILE]:
		_add_rect_shape(body, Rect2(x, -TILE * 4, TILE, (height + 8) * TILE))


func _build_one_way() -> void:
	var body := StaticBody2D.new()
	body.collision_layer = Layers.ONEWAY
	body.collision_mask = 0
	add_child(body)
	for y in height:
		for run in _runs(y, "="):
			var cs := CollisionShape2D.new()
			var shape := RectangleShape2D.new()
			shape.size = Vector2((run.y - run.x + 1) * TILE, 6)
			cs.shape = shape
			cs.one_way_collision = true
			cs.position = Vector2((run.x + run.y + 1) * 0.5 * TILE, y * TILE + 3)
			body.add_child(cs)


## "flood": {"level": row, "valves": [row, ...], "rise": {"to": row, "speed": px/s}}:
## the water's surface starts at the top of `level`, or where a valve last sent it
## (GameState.flood_levels); the n-th 'V' in reading order sends it to the n-th row.
## With "rise", picking up the room's memory sets the water rising to `to`, and once
## the memory is found the room starts there.
func _build_flood() -> void:
	var data: Dictionary = info.get("flood", {})
	if data.is_empty():
		return
	var level := float(data["level"]) * TILE
	var rise: Dictionary = data.get("rise", {})
	var memory := int(info.get("memory", 0))
	if not rise.is_empty():
		if GameState.memories.has(memory):
			level = float(rise["to"]) * TILE
		else:
			GameState.memory_collected.connect(_on_memory_collected)
	flood = Flood.new()
	flood.setup(self, float(GameState.flood_levels.get(id, level)))
	add_child(flood)


func _on_memory_collected(n: int) -> void:
	var rise: Dictionary = (info["flood"] as Dictionary)["rise"]
	if n == int(info.get("memory", 0)) and flood:
		flood.send(float(rise["to"]) * TILE, float(rise["speed"]))


## Hazards and pontoons (horizontal runs of '^' and 'g') and barriers (vertical
## runs of 'B'). Cracked walls ('X') are the rectangles of 'X' cells.
func _build_runs() -> void:
	_build_cracked()
	for y in height:
		for run in _runs(y, "^"):
			var h := Hazard.new()
			h.size = Vector2((run.y - run.x + 1) * TILE, TILE)
			h.position = Vector2(run.x * TILE, y * TILE)
			add_child(h)
		for run in _runs(y, "g"):
			var g := Pontoon.new()
			g.width = (run.y - run.x + 1) * TILE
			g.rest = (y + 1) * TILE - Pontoon.DEPTH
			var top := y
			while top > 0 and _runs(top - 1, "#").all(func(r: Vector2i) -> bool: return r.y < run.x or r.x > run.y):
				top -= 1
			g.ceiling = top * TILE + Pontoon.HEADROOM
			g.flood = flood
			g.position = Vector2(run.x * TILE, g.rest)
			add_child(g)
	for x in width:
		var y := 0
		while y < height:
			if grid[y][x] == "B":
				var y0 := y
				while y < height and grid[y][x] == "B":
					y += 1
				var b := Barrier.new()
				b.size = Vector2(TILE, (y - y0) * TILE)
				b.position = Vector2(x * TILE, y0 * TILE)
				add_child(b)
			else:
				y += 1


func _build_doors() -> void:
	var cells := {}
	for y in height:
		for x in width:
			var c: String = grid[y][x]
			if c >= "0" and c <= "9":
				if not cells.has(c):
					cells[c] = Rect2i(x, y, 1, 1)
				else:
					var r: Rect2i = cells[c]
					cells[c] = r.expand(Vector2i(x, y)).expand(Vector2i(x + 1, y + 1))
	var links: Dictionary = info.get("doors", {})
	for digit in cells:
		var r: Rect2i = cells[digit]
		var px := Rect2(Vector2(r.position) * TILE, Vector2(r.size) * TILE)
		door_rects[digit] = px
		if r.position.x == 0:
			spawns[digit] = Vector2(px.end.x + 12, px.end.y)
		else:
			spawns[digit] = Vector2(px.position.x - 12, px.end.y)
		if not links.has(digit):
			continue
		var link: Array = links[digit]
		var area := Area2D.new()
		area.collision_layer = 0
		area.collision_mask = Layers.PLAYER
		area.monitorable = false
		_add_rect_shape(area, px)
		add_child(area)
		_door_areas[area] = [String(link[0]), String(link[1])]


## Asked every frame, not only on entering: a door touched while a room change
## or a death is still under way (the game ignores it then) leads on as soon as
## the game listens again, and Elia never stays stuck in the doorway.
func _physics_process(_delta: float) -> void:
	if _gated and _gate_open(info["gate"]):  # just now, in here: the way on opens at once
		_gated = false
		_raise(String(info["gate"][0]))
	if _memory_at.is_finite() and GameState.memories_read.has(String(info["memory_after"])):
		_place_memory(_memory_at)
		_memory_at = Vector2.INF
	var player := get_tree().get_first_node_in_group("player") as Player
	if player == null:
		return
	if _gated and info.has("gate_lines") and not player.dead:
		var way: Rect2 = door_rects[String(info["gate"][0])]
		if way.grow_individual(GATE_NEAR, 0, GATE_NEAR, 0).has_point(player.global_position - Vector2(0, 8)):
			GameState.story_beat(String(info["gate_lines"]))
	for area: Area2D in _door_areas:
		if area.overlaps_body(player):
			var link: Array = _door_areas[area]
			door_entered.emit(link[0], link[1])
			return


## Shuts every doorway behind a steel Shutter (a boss fight), or opens them again.
## The shutter stands one tile inside the room, so Elia never reaches the door.
func seal_doors(sealed: bool) -> void:
	if not sealed:
		for digit: String in _shutters.keys():
			if not (_gated and info.get("gate_holds", false) and digit == String(info["gate"][0])):
				_raise(digit)
		return
	for digit in door_rects:
		if not _shutters.has(digit):
			_shut(digit, false)


func _raise(digit: String) -> void:
	if _shutters.has(digit) and is_instance_valid(_shutters[digit]):
		_shutters[digit].open()
	_shutters.erase(digit)


## Whether a shutter stands at `at`, room px.
func shut_at(at: Vector2) -> bool:
	for sh: Shutter in _shutters.values():
		if Rect2(sh.position, sh.size).has_point(at):
			return true
	return false


## A shutter one tile inside door `digit`; `already` puts it down without the drop.
func _shut(digit: String, already: bool) -> void:
	var px: Rect2 = door_rects[digit]
	var sh := Shutter.new()
	sh.shut = already
	sh.size = px.size
	sh.position = px.position + Vector2(TILE if px.position.x == 0 else -TILE, 0)
	add_child(sh)
	_shutters[digit] = sh
	# Elia just in from that door stands where the shutter falls: it would shut
	# him inside the steel. He is set down on the room's side of it.
	if already or not is_inside_tree():
		return
	var player := get_tree().get_first_node_in_group("player") as Player
	if player and player.room == self:
		var body := Rect2(player.global_position - Vector2(5, 22), Vector2(10, 22))
		if body.intersects(Rect2(sh.position, sh.size)):
			player.global_position.x = sh.position.x + (sh.size.x + 6 if px.position.x == 0 else -6)


## Each rectangle of 'X' cells (as wide as its first row, as tall as that width
## holds) is one CrackedWall, left out once the osteotomo has opened it.
func _build_cracked() -> void:
	var done := {}
	for y in height:
		for x in width:
			if grid[y][x] != "X" or done.has(Vector2i(x, y)):
				continue
			var w := 0
			while x + w < width and grid[y][x + w] == "X":
				w += 1
			var h := 1
			while y + h < height and range(w).all(func(i: int) -> bool: return grid[y + h][x + i] == "X"):
				h += 1
			for j in h:
				for i in w:
					done[Vector2i(x + i, y + j)] = true
			var key := "cracked:%s:%d,%d" % [id, x, y]
			if GameState.memories_read.has(key):
				continue
			var c := CrackedWall.new()
			c.key = key
			c.size = Vector2(w, h) * TILE
			c.position = Vector2(x, y) * TILE
			add_child(c)


## "filter": the shafts of the Soglia (PurityFilter), until Elia has got past them.
func _build_filter() -> void:
	if not info.has("filter") or GameState.memories_read.has("soglia_end"):
		return
	var f := PurityFilter.new()
	f.shafts = info["filter"]
	f.floor_y = get_spawn("1").y
	add_child(f)


func _spawn_entities() -> void:
	var valves: Array = (info.get("flood", {}) as Dictionary).get("valves", [])
	var valve_n := 0
	for y in height:
		for x in width:
			var c: String = grid[y][x]
			match c:
				"P":
					spawns["P"] = _feet(x, y)
				"K":
					spawns["K"] = _feet(x, y) + Vector2(14, 0)
					_place(Cradle.new(), _feet(x, y))
				"T":
					if info.get("terminal") == "final_choice":
						_place(Moretti.Interphone.new(), _feet(x, y))
					else:
						var t := Terminal.new()
						t.terminal_id = String(info.get("terminal", ""))
						_place(t, _feet(x, y))
				"A":
					var a := Altar.new()
					a.ability = String(info.get("graft", "dash"))
					_place(a, _feet(x, y))
				"V":
					var v := Valve.new()
					v.flood = flood
					if valve_n < valves.size():
						v.level = float(valves[valve_n]) * TILE
					valve_n += 1
					_place(v, _feet(x, y))
				"C", "R":
					var cr := Crawler.new()
					cr.armored = c == "R"
					_place_enemy(cr, _feet(x, y) - Vector2(0, Crawler.HALF_H))
				"L":
					_place_enemy(Washer.new(), _feet(x, y) - Vector2(0, Washer.HALF_H))
				"F", "Z":
					var cat := WardCat.new()
					cat.feral = c == "Z"
					_place_enemy(cat, _feet(x, y) - Vector2(0, WardCat.HALF_H))
				"H":
					_place_enemy(Hound.new(), _feet(x, y) - Vector2(0, Hound.HALF_H))
				"c":
					if not GameState.memories_read.has("dog_meet"):  # met, he comes in with Elia
						var dog := Chiodo.new()
						dog.waiting = true
						dog.dir = 1.0  # toward the door Elia comes in by
						_place(dog, _feet(x, y))
				"G":
					if not GameState.memories_read.has("gorilla_end"):  # beaten, it is gone for good
						_place_enemy(Gorilla.new(), _feet(x, y) - Vector2(0, Gorilla.HALF_H))
				"Q":
					if not GameState.memories_read.has("cantore_end"):  # beaten, it is gone for good
						_place(Cantore.new(), _feet(x, y) - Vector2(0, Cantore.FLOOR_UP))
				"D":
					_place_enemy(Drone.new(), _center(x, y))
				"N":
					if not GameState.memories_read.has("lavandaio_end"):  # beaten, it is gone for good
						_place_enemy(LavandaioCapo.new(), _feet(x, y) - Vector2(0, LavandaioCapo.HALF_H))
				"U":
					if not GameState.memories_read.has("custode_end"):  # beaten, it is gone for good
						_place(Custode.new(), _feet(x, y))
				"S":
					if not GameState.memories_read.has("archivista_end"):  # beaten, it is gone for good
						_place_enemy(Archivista.new(), _feet(x, y) - Vector2(0, Archivista.HALF_H))
				"M":
					if not GameState.memories_read.has("last_model_end"):  # beaten, it is gone for good
						_place_enemy(UltimoModello.new(), _feet(x, y) - Vector2(0, UltimoModello.HALF_H))
				"O":
					if not GameState.memories_read.has("first_android_end"):  # beaten, it is gone for good
						_place_enemy(ModelloUno.new(), _feet(x, y) - Vector2(0, ModelloUno.HALF_H))
				"I":
					var valli := Valli.new()
					valli.kneeling = GameState.memories_read.has("boss_defeat")  # until the final choice
					_place_enemy(valli, _feet(x, y) - Vector2(0, Valli.HALF_H))
				"W":
					var moretti := Moretti.new()
					moretti.fallen = GameState.memories_read.has("moretti_end")  # until the final choice
					_place_enemy(moretti, _feet(x, y) - Vector2(0, Moretti.HALF_H))
				"b":
					if not GameState.memories_read.has(Brando.SCENE):  # then he has gone
						_place(Brando.new(), _feet(x, y))
				"E":
					if not GameState.memories_read.has("eco_zero_end"):  # beaten, it is gone for good
						_place_enemy(EcoZero.new(), _feet(x, y) - Vector2(0, EcoZero.HALF_H))
				"w", "v":
					_place_leak("stream" if c == "w" else "drip", x, y)
				"o":
					var a := Anchor.new()
					var top := y
					while top > 0 and y - top < 6 and tile_at(Vector2i(x, top - 1)) != "#":
						top -= 1
					if top > 0 and tile_at(Vector2i(x, top - 1)) == "#":
						a.reach = (y - top) * TILE + TILE * 0.5
					_place(a, _center(x, y))
				"m":
					var n := int(info.get("memory", 0))
					if n > 0 and not GameState.memories.has(n):
						if info.has("memory_after") and not GameState.memories_read.has(String(info["memory_after"])):
							_memory_at = _center(x, y)
						else:
							_place_memory(_center(x, y))
				"f":
					var key := "%s:%d:%d" % [id, x, y]
					if not GameState.collected.has(key):
						var p := Pickup.new()
						p.key = key
						_place(p, _center(x, y))


## 'w' / 'v' mark where a leaking pipe's mouth is; the pipe reaches up to the
## ceiling above it, and its water falls to the first floor, catwalk or fluid
## tile below. Fluid lands at its painted surface.
func _place_leak(kind: String, x: int, y: int) -> void:
	var leak := Leak.new()
	leak.kind = kind
	var top := y
	while top > 0 and tile_at(Vector2i(x, top - 1)) != "#":
		top -= 1
	var origin := Vector2(x * TILE + TILE * 0.5, top * TILE)
	var fx := floori((origin.x + Leak.fall_dx(kind)) / TILE)  # column the water falls in
	var ty := y
	while ty < height and not (tile_at(Vector2i(fx, ty)) in ["#", "=", "^"]):
		ty += 1
	leak.reach = (y + 1 - top) * TILE
	leak.land = (ty - top) * TILE + (LEAK_FLUID_SURFACE if tile_at(Vector2i(fx, ty)) == "^" else 0)
	leak.puddle = tile_at(Vector2i(fx, ty)) == "#"
	_place(leak, origin)


func _place_memory(pos: Vector2) -> void:
	var m := Memory.new()
	m.index = int(info["memory"])
	_place(m, pos)


func _place(node: Node2D, pos: Vector2) -> void:
	node.position = pos
	add_child(node)


## Under the water an enemy was shorted before Elia came back: it lies there broken.
func _place_enemy(e: Enemy, pos: Vector2) -> void:
	e.broken = is_water_at(pos)
	_place(e, pos)


func _build_decor() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = hash(id)
	var size := pixel_size()
	for i in rng.randi_range(4, 7):
		var w := float(rng.randi_range(4, 9))
		_decor_pipes.append(Rect2(rng.randf_range(16, size.x - 16), 0, w, size.y))
	for i in rng.randi_range(2, 4):
		var h := float(rng.randi_range(4, 7))
		_decor_pipes.append(Rect2(0, rng.randf_range(24, size.y - 64), size.x, h))
	var px := 0.0
	while px < size.x:
		var pw := rng.randf_range(80, 160)
		_decor_panels.append(Rect2(px + 4, rng.randf_range(20, 60), pw - 8, rng.randf_range(120, 220)))
		px += pw
	for i in rng.randi_range(8, 14):
		_decor_stains.append(Rect2(rng.randf_range(0, size.x), rng.randf_range(0, size.y * 0.5), rng.randf_range(2, 5), rng.randf_range(30, 140)))
	for i in rng.randi_range(2, 4):
		_decor_lamps.append(Vector2(rng.randf_range(32, size.x - 32), rng.randf_range(24, 120)))


## Filled while drawing the tiles, flushed after them: untextured commands
## between the textured ones would break the batch at every tile.
var _joints: Array[Rect2] = []
var _shade_points := PackedVector2Array()
var _shade_colors := PackedColorArray()


func _draw() -> void:
	if not backdrop:
		_draw_procedural_backdrop()
	_joints.clear()
	_shade_points.clear()
	_shade_colors.clear()
	# Tiles.
	for y in height:
		for x in width:
			var c: String = grid[y][x]
			if c == "#":
				_draw_block(x, y)
			elif c == "=":
				_draw_catwalk(x, y)
	_draw_decals()
	for p: Array in info.get("props", []):  # painted scenery: [texture, x, y of its foot], px
		var art := Art.tex(String(p[0]))
		if art:
			Art.draw_at_feet(self, art, Vector2(p[1], p[2]))
	# Each joint and shade covers only its own tile, so drawing them after all
	# the tiles gives the same picture.
	for j in _joints:
		draw_rect(j, MITRE_JOINT)
	if not _shade_points.is_empty():
		var indices := PackedInt32Array()
		indices.resize(_shade_points.size())
		for i in indices.size():
			indices[i] = i
		RenderingServer.canvas_item_add_triangle_array(get_canvas_item(), indices, _shade_points, _shade_colors)


func _draw_procedural_backdrop() -> void:
	var size := pixel_size()
	# Darker towards the top, panels, pipes, damp stains.
	draw_rect(Rect2(Vector2.ZERO, size), Palette.BG)
	for i in 6:
		var band := Rect2(0, size.y * i / 6.0, size.x, size.y / 6.0)
		draw_rect(band, Color(1, 1, 1, 0.008 * i))
	for p in _decor_panels:
		draw_rect(p, Palette.BG_PANEL)
		draw_rect(p, Palette.PIPE, false, 1.0)
	for s in _decor_stains:
		draw_rect(s, Color(0.05, 0.08, 0.07, 0.35))
	for p in _decor_pipes:
		draw_rect(p, Palette.PIPE)
		if p.size.x < p.size.y:
			draw_rect(Rect2(p.position, Vector2(1, p.size.y)), Palette.PIPE_HI)
			var jy := fmod(p.position.x * 7.0, 48.0)
			while jy < p.size.y:
				draw_rect(Rect2(p.position.x - 1, jy, p.size.x + 2, 3), Palette.PIPE_HI)
				jy += 72.0
		else:
			draw_rect(Rect2(p.position, Vector2(p.size.x, 1)), Palette.PIPE_HI)
	for l in _decor_lamps:
		draw_rect(Rect2(l - Vector2(3, 1), Vector2(6, 3)), Palette.AMBER.darkened(0.55))


func _draw_block(x: int, y: int) -> void:
	# Open-side mask: up 1, right 2, down 4, left 8.
	var mask := 0
	if tile_at(Vector2i(x, y - 1)) != "#":
		mask |= 1
	if tile_at(Vector2i(x + 1, y)) != "#":
		mask |= 2
	if tile_at(Vector2i(x, y + 1)) != "#":
		mask |= 4
	if tile_at(Vector2i(x - 1, y)) != "#":
		mask |= 8
	var tint := _tile_tint(x, y, mask)
	var terrain := _terrain_tex()
	if terrain:
		_draw_terrain(terrain, x, y, mask, Color.WHITE)
		_draw_inner_corners(terrain, x, y)
		_draw_depth_shade(x, y)
		return
	var variant := absi(hash(Vector2i(x, y))) % 3
	draw_texture_rect_region(Sprites.TILES, Rect2(x * TILE, y * TILE, TILE, TILE),
		Rect2(mask * TILE, variant * TILE, TILE, TILE), tint)


## The Gemini "terrain" sprite is one whole chunk of ground: lip on top, pillars
## at the sides, underside at the bottom, bricks inside. A tile's half on an open
## side comes from that border of the chunk; the rest from the bricks, sampled
## at the tile's place in the world, wrapping on the bricks' own repeat, so the
## courses run on from tile to tile. Values in texels of the processed sprite.
const TERRAIN_TOP := 3       # first row of the lip
const TERRAIN_BOTTOM := 110  # first row of the underside band
const TERRAIN_LEFT := 2      # first column of the left pillar
const TERRAIN_RIGHT := 257   # first column of the right pillar band
const TERRAIN_BRICKS := Rect2i(63, 27, 125, 32)  # one repeat of the bricks (measured)
const TERRAIN_PHASE := Vector2i(0, 8)  # lines the courses up under the lip
const TERRAIN_HEIGHT := 127  # one chunk; a wing's sheet stacks several, all with these measures

## Each wing's own masonry, written by tools/wings/<slug>.py. All optional:
##   terrain_<slug>  chunks like "terrain" stacked downwards; every repeat of the bricks picks one
##   face_<slug>     strip of FACE cells set into the blocks (2x2 tiles, all solid)
##   hang_<slug>     strip of HANG cells hanging from ceilings and undersides
##   tuft_<slug>     strip of TUFT cells standing on the floor's edge
const WINGS := {
	"Ala di Risveglio": "risveglio",
	"Serbatoi della Piena": "serbatoi",
	"Serra dei Tessuti": "serra",
	"Centralino": "centralino",
	"Ala di Rianimazione": "rianimazione",
	"Settori di Servizio": "settori",
	"Reparto Bianco": "bianco",
	"Direzione": "settori",
}
const FACE := Vector2i(64, 64)  # texels
const HANG := Vector2i(32, 48)
const TUFT := Vector2i(32, 16)


func _wing_tex(kind: String) -> Texture2D:
	return Art.tex("%s_%s" % [kind, WINGS.get(RoomsData.area_of(info), "")])


func _terrain_tex() -> Texture2D:
	var own := _wing_tex("terrain")
	return own if own else Art.tex("terrain")


## First row of the chunk used at world texel (gx, gy): one choice for each repeat of
## the bricks, the plain first chunk most often. The chunks agree along the repeat's edges.
func _chunk_row(tex: Texture2D, gx: int, gy: int) -> int:
	var n := tex.get_height() / TERRAIN_HEIGHT
	if n < 2:
		return 0
	var cx := floori(float(gx + TERRAIN_PHASE.x) / TERRAIN_BRICKS.size.x)
	var cy := floori(float(gy + TERRAIN_PHASE.y) / TERRAIN_BRICKS.size.y)
	var chunk := _chunk_pick(cx, cy, n)
	# The same detail twice in a row reads as a pattern: the second one is plain.
	return 0 if chunk == _chunk_pick(cx - 1, cy, n) or chunk == _chunk_pick(cx, cy - 1, n) else chunk * TERRAIN_HEIGHT


## hash() alone runs in step along a row; the generator scrambles it.
func _chunk_pick(cx: int, cy: int, n: int) -> int:
	var r := rand_from_seed(hash(Vector3i(cx, cy, hash(id))))[0]
	return 0 if r % 5 < 2 else 1 + (r / 5) % (n - 1)


func _solid(x: int, y: int) -> bool:
	return tile_at(Vector2i(x, y)) == "#"


## Seeded by the room, so a room always looks the same. Never on doors, catwalks or
## objects: hangers and tufts only take empty tiles.
func _draw_decals() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = hash(id)
	_last_decal.clear()
	var face := _wing_tex("face")
	if face:
		var used := {}
		for y in height - 1:
			for x in width - 1:
				if rng.randf() > 0.16 or used.has(Vector2i(x, y)) or used.has(Vector2i(x + 1, y)) \
						or used.has(Vector2i(x, y + 1)) or used.has(Vector2i(x + 1, y + 1)):
					continue
				if not (_solid(x, y) and _solid(x + 1, y) and _solid(x, y + 1) and _solid(x + 1, y + 1)):
					continue
				if _air_at(x + 1, y + 1) > SHADE_FROM + SHADE_SPAN * 0.7:
					continue  # lost in the dark
				for cy in range(y - 1, y + 3):  # and a tile of plain wall around it
					for cx in range(x - 1, x + 3):
						used[Vector2i(cx, cy)] = true
				_draw_decal(face, FACE, rng, Vector2(x, y) * TILE)
	var hang := _wing_tex("hang")
	var tuft := _wing_tex("tuft")
	for y in range(1, height):
		for x in width:
			if hang and _solid(x, y - 1) and rng.randf() < 0.2 \
					and range(4).all(func(i: int) -> bool: return tile_at(Vector2i(x, y + i)) == " "):
				_draw_decal(hang, HANG, rng, Vector2(x, y) * TILE)
			if tuft and _solid(x, y) and tile_at(Vector2i(x, y - 1)) == " " and rng.randf() < 0.22:
				_draw_decal(tuft, TUFT, rng, Vector2(x, y) * TILE - Vector2(0, TUFT.y / Art.SCALE))


var _last_decal := {}


func _draw_decal(tex: Texture2D, cell: Vector2i, rng: RandomNumberGenerator, at: Vector2) -> void:
	var n := tex.get_width() / cell.x
	var i := rng.randi() % n
	if i == _last_decal.get(tex, -1):  # never the same one twice in a row
		i = (i + 1) % n
	_last_decal[tex] = i
	draw_texture_rect_region(tex, Rect2(at, Vector2(cell) / Art.SCALE), Rect2(Vector2(i * cell.x, 0), cell))


## Deep inside the ground the bricks sink into shadow: a smooth fade by the true
## distance to the nearest open tile, in any direction. Measured at tile corners
## and blended across each tile, so neither tile steps nor hard vertical edges
## show: the ground under a pillar or a pedestal darkens gradually, as one mass.
const SHADE_FROM := 20.0  # px inside the surface where the fade starts
const SHADE_SPAN := 72.0  # px over which it reaches SHADE_MAX
const SHADE_MAX := 0.8
const SHADE := Color(0.02, 0.03, 0.03)

## px from each tile corner to the nearest open (non-'#') tile, capped where the
## shade is full. Index y * (width + 1) + x; corners touching open air are 0.
var _air := PackedFloat32Array()


func _build_air_distance() -> void:
	var cap := SHADE_FROM + SHADE_SPAN
	var reach := ceili(cap / TILE) + 1
	_air.resize((width + 1) * (height + 1))
	for y in height + 1:
		for x in width + 1:
			var best := 0.0
			if tile_at(Vector2i(x - 1, y - 1)) == "#" and tile_at(Vector2i(x, y - 1)) == "#" \
					and tile_at(Vector2i(x - 1, y)) == "#" and tile_at(Vector2i(x, y)) == "#":
				best = cap
				for cy in range(maxi(0, y - reach), mini(height, y + reach)):
					for cx in range(maxi(0, x - reach), mini(width, x + reach)):
						if grid[cy][cx] == "#":
							continue
						var dx := float(maxi(maxi(cx - x, x - cx - 1), 0) * TILE)
						var dy := float(maxi(maxi(cy - y, y - cy - 1), 0) * TILE)
						best = minf(best, sqrt(dx * dx + dy * dy))
			_air[y * (width + 1) + x] = best


func _air_at(x: int, y: int) -> float:
	return _air[y * (width + 1) + x]


func _draw_depth_shade(x: int, y: int) -> void:
	var corners := [Vector2i(x, y), Vector2i(x + 1, y), Vector2i(x + 1, y + 1), Vector2i(x, y + 1)]
	var cols := PackedColorArray()
	var total := 0.0
	for c: Vector2i in corners:
		var a := clampf((_air_at(c.x, c.y) - SHADE_FROM) / SHADE_SPAN, 0.0, 1.0) * SHADE_MAX
		cols.append(Color(SHADE, a))
		total += a
	if total <= 0.0:
		return
	# Four triangles around the centre: a close match to a bilinear blend, so the
	# fade has no diagonal seam where one corner is darker than the others.
	var mid := (Vector2(x, y) + Vector2(0.5, 0.5)) * TILE
	var mid_col := Color(SHADE, total / 4.0)
	for i in 4:
		var j := (i + 1) % 4
		_shade_points.append_array([Vector2(corners[i]) * TILE, Vector2(corners[j]) * TILE, mid])
		_shade_colors.append_array([cols[i], cols[j], mid_col])


func _draw_terrain(tex: Texture2D, x: int, y: int, mask: int, tint: Color) -> void:
	var half := TILE * Art.SCALE / 2  # texels in half a tile
	var cols := _terrain_spans(x * half * 2, mask & 8, mask & 2, TERRAIN_LEFT, TERRAIN_RIGHT,
		TERRAIN_BRICKS.position.x, TERRAIN_BRICKS.size.x, TERRAIN_PHASE.x)
	var rows := _terrain_spans(y * half * 2, mask & 1, mask & 4, TERRAIN_TOP, TERRAIN_BOTTOM,
		TERRAIN_BRICKS.position.y, TERRAIN_BRICKS.size.y, TERRAIN_PHASE.y)
	var origin := Vector2(x, y) * TILE
	for r in rows:
		for c in cols:
			draw_texture_rect_region(tex,
				Rect2(origin + Vector2(c[0], r[0]) / Art.SCALE, Vector2(c[2], r[2]) / Art.SCALE),
				Rect2(c[1], r[1] + _chunk_row(tex, x * half * 2 + c[0], y * half * 2 + r[0]), c[2], r[2]), tint)


## Inside corners, where a floor meets a wall going up (or a ceiling one going
## down): the wall's pillar and the floor's lip would both stop square at the
## corner and leave a notch of bricks. Here they meet on a 45° mitre, like the
## corner of a frame, cut as a staircase of whole texels.
func _draw_inner_corners(tex: Texture2D, x: int, y: int) -> void:
	for q: Vector2i in [Vector2i(1, -1), Vector2i(-1, -1), Vector2i(1, 1), Vector2i(-1, 1)]:
		if tile_at(Vector2i(x + q.x, y)) == "#" and tile_at(Vector2i(x, y + q.y)) == "#" \
				and tile_at(Vector2i(x + q.x, y + q.y)) != "#":
			_draw_mitre(tex, x, y, q)


## One quarter of the tile, the one towards the open diagonal `q`. Texels nearer
## the wall take the pillar that runs on from it, the rest the lip that runs on
## from the floor; both are sampled where they would be, so they continue.
const MITRE_JOINT := Color(0.06, 0.08, 0.08, 0.7)


func _draw_mitre(tex: Texture2D, x: int, y: int, q: Vector2i) -> void:
	var half := int(TILE * Art.SCALE) / 2
	var g := Vector2i(x, y) * half * 2 + Vector2i(half if q.x > 0 else 0, half if q.y > 0 else 0)
	var pillar_col := TERRAIN_RIGHT if q.x > 0 else TERRAIN_LEFT
	var lip_row := TERRAIN_TOP if q.y < 0 else TERRAIN_BOTTOM
	for r in half:
		var k := r if q.y < 0 else half - 1 - r  # texels from the lip's open face
		# The pillar keeps half - k texels on the wall's side of the row.
		var p0 := 0 if q.x > 0 else k
		var p1 := half - k if q.x > 0 else half
		var brick_row := TERRAIN_BRICKS.position.y + posmod(g.y + r + TERRAIN_PHASE.y, TERRAIN_BRICKS.size.y)
		_blit_row(tex, g + Vector2i(p0, r), Vector2i(pillar_col + p0, brick_row + _chunk_row(tex, g.x, g.y + r)), p1 - p0)
		var l0 := p1 if q.x > 0 else 0
		var l1 := half if q.x > 0 else p0
		var c := l0
		while c < l1:  # the lip wraps through the brick repeat, like _terrain_spans
			var src := posmod(g.x + c + TERRAIN_PHASE.x, TERRAIN_BRICKS.size.x)
			var n := mini(l1 - c, TERRAIN_BRICKS.size.x - src)
			_blit_row(tex, g + Vector2i(c, r),
				Vector2i(TERRAIN_BRICKS.position.x + src, lip_row + r + _chunk_row(tex, g.x + c, g.y)), n)
			c += n
		# The joint: one dark texel per row on the lip's side of the cut, like the
		# joints between the lip's slabs.
		var joint := l0 if q.x > 0 else l1 - 1
		if l1 > l0:
			_joints.append(Rect2(Vector2(g + Vector2i(joint, r)) / Art.SCALE, Vector2.ONE / Art.SCALE))


## `n` texels of one row of the terrain sprite, to world texel `at`.
func _blit_row(tex: Texture2D, at: Vector2i, src: Vector2i, n: int) -> void:
	if n > 0:
		draw_texture_rect_region(tex, Rect2(Vector2(at) / Art.SCALE, Vector2(n, 1) / Art.SCALE),
			Rect2(src, Vector2(n, 1)))


## Along one axis, the spans [dst offset, src start, length] in texels that make
## up a tile starting at world texel `g`: an open first or last half takes the
## chunk's border band, the rest wraps through the brick repeat.
static func _terrain_spans(g: int, open_a: int, open_b: int, border_a: int, border_b: int,
		start: int, period: int, phase: int) -> Array:
	var half := TILE * Art.SCALE / 2
	var spans := []
	var t := 0
	while t < half * 2:
		if t < half and open_a:
			spans.append([t, border_a + t, half])
			t = half
		elif t >= half and open_b:
			spans.append([t, border_b + t - half, half])
			t = half * 2
		else:
			var end := half if t < half and open_b else half * 2
			var src := posmod(g + t + phase, period)
			var n := mini(end - t, period - src)
			spans.append([t, start + src, n])
			t += n
	return spans


## Over a painted backdrop the tiles sink into shadow: surfaces stay readable,
## the mass of a wall fades towards black the further it is from open air.
func _tile_tint(x: int, y: int, mask: int) -> Color:
	if not backdrop:
		return Color.WHITE
	if mask & 1:
		return Color.WHITE
	if mask != 0:
		return Color(0.85, 0.87, 0.86)
	# Deep inside a wall the mass fades towards black, by distance to open air.
	var air := (_air_at(x, y) + _air_at(x + 1, y) + _air_at(x, y + 1) + _air_at(x + 1, y + 1)) / 4.0
	return Color(0.8, 0.82, 0.81).darkened(0.2 * clampi(floori(air / TILE), 0, 3))


## The Gemini "catwalk_strip" sprite is one whole catwalk: bolted plates at both
## ends, grated deck and truss between. Like the terrain, the end tiles take
## their outer half from the plates and the rest runs through one measured
## repeat of the truss, placed by world position so bays continue tile to tile.
## Only the deck top (the tile's top edge) collides; the truss hangs below it.
const CATWALK_ROWS := Vector2i(2, 37)   # first full deck row, end of the truss
const CATWALK_BAYS := Vector2i(46, 33)  # start and length of one truss bay (measured)
const CATWALK_TINT := Color(0.74, 0.76, 0.76)  # down to the terrain's lip brightness
## A wing's own catwalk, painted from catwalk_strip: [texture, rows, bays] measured on it
## as above. Wings not listed, or whose texture is missing, keep catwalk_strip.
const CATWALKS := {
	"Serbatoi della Piena": ["catwalk_serbatoi", Vector2i(2, 42), Vector2i(47, 34)],
	"Serra dei Tessuti": ["catwalk_serra", Vector2i(2, 45), Vector2i(63, 53)],
	"Centralino": ["catwalk_centralino", Vector2i(2, 46), Vector2i(45, 33)],
	"Ala di Rianimazione": ["catwalk_rianimazione", Vector2i(2, 40), Vector2i(46, 33)],
	"Settori di Servizio": ["catwalk_settori", Vector2i(2, 40), Vector2i(71, 66)],
	"Reparto Bianco": ["catwalk_bianco", Vector2i(2, 40), Vector2i(158, 33)],
	"Direzione": ["catwalk_settori", Vector2i(2, 40), Vector2i(71, 66)],
}


func _draw_catwalk(x: int, y: int) -> void:
	var style: Array = CATWALKS.get(RoomsData.area_of(info), [])
	var strip: Texture2D = Art.tex(String(style[0])) if style else null
	var rows: Vector2i = style[1] if strip else CATWALK_ROWS
	var bays: Vector2i = style[2] if strip else CATWALK_BAYS
	if strip == null:
		strip = Art.tex("catwalk_strip")
	if strip:
		var left_end := tile_at(Vector2i(x - 1, y)) != "="
		var right_end := tile_at(Vector2i(x + 1, y)) != "="
		var cols := _terrain_spans(x * TILE * Art.SCALE, int(left_end), int(right_end), 0,
			strip.get_width() - TILE * Art.SCALE / 2, bays.x, bays.y, 0)
		var h := rows.y - rows.x
		for c in cols:
			draw_texture_rect_region(strip,
				Rect2(Vector2(x * TILE + c[0] / Art.SCALE, y * TILE), Vector2(c[2], h) / Art.SCALE),
				Rect2(c[1], rows.x, c[2], h), CATWALK_TINT)
		return
	var art := Art.tex("catwalk")
	if art:
		# Grated deck plus a hanging truss (only the deck top collides).
		var part := 1
		if tile_at(Vector2i(x - 1, y)) != "=":
			part = 0
		elif tile_at(Vector2i(x + 1, y)) != "=":
			part = 2
		var cw := art.get_width() / 3.0
		draw_texture_rect_region(art, Rect2(x * TILE, y * TILE, TILE, art.get_height() / Art.SCALE),
			Rect2(part * cw, 0, cw, art.get_height()))
		return
	draw_texture(Sprites.CATWALK, Vector2(x * TILE, y * TILE), Color(0.75, 0.75, 0.72) if backdrop else Color.WHITE)
