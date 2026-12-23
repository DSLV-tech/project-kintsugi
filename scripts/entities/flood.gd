class_name Flood
extends Node2D
## The Piena's water in a room (its data's "flood"): a surface at `level` (world y)
## that moves towards `target` at SPEED, after DELAY when a valve sends it. Below
## the surface every Repaired body shorts out (Player, Enemy._shorted).
## Drawn over the room and the bodies in it, only on open cells, on the texel grid.
## While the water moves it gurgles (Sfx "gurgle"), lower when it moves slower.

const SPEED := 28.0
const DELAY := 0.8
const WATER := Color(0.07, 0.2, 0.22, 0.62)
const SURFACE := Color("5f9c95")
const GLINT := Color("b4e0d6")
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


func setup(room: Room, y: float) -> void:
	_room = room
	level = y
	target = y
	z_index = 1
	_gurgle = AudioStreamPlayer.new()
	_gurgle.stream = Sfx.loop("gurgle")
	_gurgle.bus = &"Effetti"
	add_child(_gurgle)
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
	queue_redraw()


func _draw() -> void:
	var tile := float(Room.TILE)
	var top := snappedf(level, 1.0 / Art.SCALE)
	var row0 := maxi(floori(top / tile), 0)
	for r in range(row0, _room.height):
		var y0 := maxf(top, r * tile)
		for run: Vector2i in _open[r]:
			draw_rect(Rect2(run.x * tile, y0, (run.y - run.x + 1) * tile, (r + 1) * tile - y0), WATER)
	if row0 >= _room.height:
		return
	# Surface: a texel line that lifts a texel where a slow wave crests, with
	# glints drifting along it.
	var ty := int(top * Art.SCALE)
	var drift := int(_t * 6.0)
	for run: Vector2i in _open[row0]:
		for k in range(int(run.x * tile * Art.SCALE), int((run.y + 1) * tile * Art.SCALE)):
			var crest := sin(k * 0.21 + _t * 2.2) + sin(k * 0.07 - _t * 1.3) > 1.2
			var glint := posmod(k + drift, 29) == 0 or (crest and posmod(k - drift, 5) == 0)
			Art.texel(self, Vector2i(k, ty - (1 if crest else 0)), GLINT if glint else SURFACE)
