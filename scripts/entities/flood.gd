class_name Flood
extends Node2D
## The Piena's water in a room (its data's "flood"): a surface at `level` (world y)
## that moves towards `target` at SPEED, after DELAY when a valve sends it. Below
## the surface every Repaired body shorts out (Player, Enemy._shorted).
## Drawn over the room and the bodies in it, only on open cells, on the texel grid, by two
## shaders: the water (flood_body) and its surface (flood_skin). `disturb` ripples it.
## While the water moves it gurgles (Sfx "gurgle"), lower when it moves slower.

const SPEED := 28.0
const DELAY := 0.8
const SURFACE := Color("5f9c95")
const GLINT := Color("b4e0d6")
const BODY_SHADER := preload("res://shaders/flood_body.gdshader")
const SKIN_SHADER := preload("res://shaders/flood_skin.gdshader")
const SKIN_ROWS := 4  ## tiles the surface's light reaches
const WAVE := 2.5  ## px kept above the surface for its waves
const RIPPLES := 4  ## at once, as in SKIN_SHADER
const GURGLE_DB := -9.0

var level := 0.0
var target := 0.0
var _speed := SPEED
var _wait := 0.0
var _t := 0.0
var _loud := 0.0  ## of the gurgle, 0 to 1
var _gurgle: AudioStreamPlayer
var _room: Room
## Per row of the room, the runs of non-solid cells (Vector2i first, last column).
var _open: Array = []
var _body: Node2D  ## the water: what is behind it, seen through it
var _skin: Node2D  ## its surface, over that
var _drawn := -1.0  ## the level drawn, texels
var _ripples := PackedVector3Array()
var _next := 0
var _wake_t := 0.0


func setup(room: Room, y: float) -> void:
	_room = room
	level = y
	target = y
	z_index = 1
	_gurgle = AudioStreamPlayer.new()
	_gurgle.stream = Sfx.loop("gurgle")
	_gurgle.bus = &"Effetti"
	add_child(_gurgle)
	_ripples.resize(RIPPLES)
	_body = _quads(BODY_SHADER, _draw_body)
	_skin = _quads(SKIN_SHADER, _draw_skin)
	(_skin.material as ShaderMaterial).set_shader_parameter("surface", SURFACE)
	(_skin.material as ShaderMaterial).set_shader_parameter("glint", GLINT)
	for r in room.height:
		var runs: Array[Vector2i] = []
		var x := 0
		while x < room.width:
			if room.grid[r][x] == "#":
				x += 1
				continue
			var x0 := x
			while x < room.width and room.grid[r][x] != "#":
				x += 1
			runs.append(Vector2i(x0, x - 1))
		_open.append(runs)


## A valve turned (or a room's "rise"): after a gurgle the water heads for `y`.
func send(y: float, speed := SPEED) -> void:
	target = y
	_speed = speed
	_wait = DELAY
	Sfx.play("flow")


func is_under(p: Vector2) -> bool:
	return p.y > level


func _physics_process(delta: float) -> void:
	if _wait > 0.0:
		_wait -= delta
	else:
		level = move_toward(level, target, _speed * delta)
	# Swells from the valve on, dies away once the water has settled.
	var moving := level != target
	_loud = move_toward(_loud, 1.0 if moving else 0.0, delta / (0.6 if moving else 1.2))
	if _loud > 0.0 and not _gurgle.playing:
		_gurgle.pitch_scale = clampf(_speed / SPEED, 0.85, 1.0)
		_gurgle.play()
	elif _loud <= 0.0 and _gurgle.playing:
		_gurgle.stop()
	_gurgle.volume_db = linear_to_db(maxf(_loud, 0.001)) + GURGLE_DB


func _process(delta: float) -> void:
	_t += delta
	for i in RIPPLES:
		_ripples[i].y += delta
	_wake(delta)
	var top := roundf(level * Art.SCALE)
	for node in [_body, _skin]:
		var m := node.material as ShaderMaterial
		m.set_shader_parameter("t", _t)
		m.set_shader_parameter("level", top)
	(_skin.material as ShaderMaterial).set_shader_parameter("ripples", _ripples)
	if top != _drawn:
		_drawn = top
		_body.queue_redraw()
		_skin.queue_redraw()


## Something breaks the surface at world x: a ripple `height` texels high runs out both ways.
func disturb(x: float, height: float) -> void:
	_ripples[_next] = Vector3(x * Art.SCALE, 0.0, height)
	_next = (_next + 1) % RIPPLES


## Elia moving with his body across the surface leaves ripples behind him.
func _wake(delta: float) -> void:
	_wake_t -= delta
	var p := get_tree().get_first_node_in_group("player") as Player
	if _wake_t > 0.0 or p == null or p.velocity.length() < 20.0:
		return
	if is_under(p.global_position) and not is_under(p.global_position + Vector2(0, -44)):
		_wake_t = 0.3
		disturb(p.global_position.x, 1.6)


func _quads(shader: Shader, draws: Callable) -> Node2D:
	var node := Node2D.new()
	node.material = ShaderMaterial.new()
	(node.material as ShaderMaterial).shader = shader
	node.draw.connect(draws)
	add_child(node)
	return node


## Every open cell under the surface.
func _draw_body() -> void:
	var tile := float(Room.TILE)
	var top := _drawn / Art.SCALE
	for r in range(maxi(floori(top / tile), 0), _room.height):
		var y0 := maxf(top, r * tile)
		for run: Vector2i in _open[r]:
			_body.draw_rect(Rect2(run.x * tile, y0, (run.y - run.x + 1) * tile, (r + 1) * tile - y0), Color.WHITE)


## The open cells the surface runs through and the few under them; above it, room for the
## waves, but only over water and never over a wall.
func _draw_skin() -> void:
	var tile := float(Room.TILE)
	var top := _drawn / Art.SCALE
	var row0 := floori(top / tile)
	if row0 < 0 or row0 >= _room.height:
		return
	for r in range(row0, mini(row0 + SKIN_ROWS, _room.height)):
		var y0 := maxf(top - WAVE, r * tile)
		for run: Vector2i in _open[r]:
			_skin.draw_rect(Rect2(run.x * tile, y0, (run.y - run.x + 1) * tile, (r + 1) * tile - y0), Color.WHITE)
	if row0 > 0 and top - WAVE < row0 * tile:
		for run: Vector2i in _open[row0]:
			for over: Vector2i in _open[row0 - 1]:
				var x0 := maxi(run.x, over.x)
				var x1 := mini(run.y, over.y)
				if x1 >= x0:
					_skin.draw_rect(Rect2(x0 * tile, top - WAVE, (x1 - x0 + 1) * tile, row0 * tile - top + WAVE), Color.WHITE)
