class_name WaterFx
extends Node2D
## Falling water, drawn on the texel grid in the tones of the painted jet ("fx_arc"):
##   "stream": a pour that leaves a pipe's mouth at `from` to the right, bends, falls and
##             breaks into foam at `to_y` (shaders/pour.gdshader), with droplets off it.
##   "drip":   a drop swells at `from`, lets go, falls with gravity to `to_y` and bursts:
##             a few droplets and a ring that opens and thins away. Now and then a small one
##             follows it. On solid ground (`puddle`) it lands in a puddle that ripples.
## Neural Overdrive slows it, like the pits.

const SHADER := preload("res://shaders/pour.gdshader")
const TX := 1.0 / Art.SCALE  ## one texel, px
## The pour, texels and s: the same numbers as the shader's.
const V0 := 150.0
const GRAVITY := 420.0
const BEND := Vector2(45, 52)  ## the column falls BEND.x right of the mouth
const MOUTH := Vector2(2, 14)  ## the mouth's centre in the quad
const QUAD_W := 86.0
const DROPLET_RATE := 38.0  ## per second
const DROPLET_GRAVITY := 320.0  ## px/s2
## The drip.
const DROP_FORM := 0.9  ## s a drop takes to gather
const RING_TIME := 0.7
const PUDDLE := 15  ## texels, half its width

var kind := "drip"
var from := Vector2.ZERO
var to_y := 0.0
var puddle := false

var _t := 0.0
var _pour: Node2D
var _drops: Array = []  ## droplets: [pos, vel, size]
var _drop_clock := 0.0
var _timer := 0.0  ## the drip: s to the next drop
var _falling := false
var _small := false  ## the drop is one of the small ones that follow
var _y := 0.0
var _vy := 0.0
var _ring := 99.0  ## s since a drop landed
var _ring_small := false


func setup(k: String, a: Vector2, b_y: float) -> WaterFx:
	kind = k
	from = a.round()
	to_y = roundf(b_y)
	_timer = randf_range(0.3, 2.0)
	_t = randf() * 50.0  # no two pours alike
	return self


## How far right of the mouth the stream comes down, px.
static func fall_dx() -> float:
	return BEND.x * TX


func _ready() -> void:
	if kind != "stream":
		return
	var fall := (to_y - from.y) * Art.SCALE
	var quad := Vector2(QUAD_W, MOUTH.y + fall)
	var mat := ShaderMaterial.new()
	mat.shader = SHADER
	mat.set_shader_parameter("size", quad)
	mat.set_shader_parameter("mouth", MOUTH)
	mat.set_shader_parameter("fall", fall)
	mat.set_shader_parameter("v0", V0)
	mat.set_shader_parameter("g", GRAVITY)
	mat.set_shader_parameter("bend", BEND)
	mat.set_shader_parameter("tones", PackedColorArray(tones()))
	_pour = Node2D.new()
	_pour.material = mat
	_pour.show_behind_parent = true  # the droplets fly in front
	_pour.position = from - MOUTH * TX
	_pour.draw.connect(func() -> void: _pour.draw_rect(Rect2(Vector2.ZERO, quad * TX), Color.WHITE))
	add_child(_pour)


func _process(delta: float) -> void:
	delta *= GameState.world_time_scale()
	_t += delta
	if kind == "stream":
		(_pour.material as ShaderMaterial).set_shader_parameter("t", _t)
		_shed(delta)
	else:
		_drip(delta)
	for d in _drops:
		d[1].y += DROPLET_GRAVITY * delta
		d[0] += d[1] * delta
	_drops = _drops.filter(func(d: Array) -> bool: return d[0].y < to_y)
	queue_redraw()


## Droplets off the frayed sides of the column, as fast as it falls there, and more thrown
## up where it lands.
func _shed(delta: float) -> void:
	var x := from.x + fall_dx()
	_drop_clock += delta * DROPLET_RATE
	while _drop_clock >= 1.0:
		_drop_clock -= 1.0
		var side := -1.0 if randf() < 0.5 else 1.0
		if randf() < 0.3:
			var y := lerpf(from.y + BEND.y * TX, to_y, sqrt(randf_range(0.1, 0.9)))  # more the lower
			var v := sqrt(V0 * V0 + 2.0 * GRAVITY * (y - from.y) * Art.SCALE) * TX
			_drops.append([Vector2(x + side * randf_range(1.5, 3.0), y), Vector2(side * randf_range(3, 12), v * 0.8), randi() % 2])
		else:
			_drops.append([Vector2(x + side * randf_range(0, 6), to_y - randf_range(2, 5)),
				Vector2(side * randf_range(8, 46), -randf_range(35, 105)), randi() % 3])


func _drip(delta: float) -> void:
	_ring += delta
	if not _falling:
		_timer -= delta
		if _timer <= 0.0:
			_falling = true
			_y = from.y
			_vy = 0.0
		return
	_vy += DROPLET_GRAVITY * delta
	_y += _vy * delta
	if _y < to_y:
		return
	_falling = false
	_ring = 0.0
	_ring_small = _small
	for i in (2 if _small else randi_range(5, 7)):
		var side := -1.0 if i % 2 == 0 else 1.0
		_drops.append([Vector2(from.x + side, to_y - 1.0), Vector2(side * randf_range(8, 34), -randf_range(30, 75)), randi() % 2])
	_small = not _small and randf() < 0.35
	_timer = 0.28 if _small else randf_range(1.4, 3.2)


func _draw() -> void:
	if kind == "drip":
		_draw_puddle()
		_draw_ring()
		if _falling:
			_draw_drop(_y, clampf(_vy / 90.0, 0.0, 2.5))
		elif _timer < DROP_FORM:
			_draw_gathering(1.0 - _timer / DROP_FORM)
	var c := tones()
	for d in _drops:
		var p := Vector2i((d[0] * Art.SCALE).round())
		match d[2]:
			0:
				_dot(p.x, p.y, 2, 2, c[4])
			1:  # drawn out by its speed
				_dot(p.x, p.y, 2, 2 + int(absf(d[1].y) / 60.0), c[3])
				_dot(p.x, p.y, 2, 2, c[4])
			_:  # round, with a glint
				_dot(p.x + 1, p.y, 2, 4, c[3])
				_dot(p.x, p.y + 1, 4, 2, c[3])
				_dot(p.x + 1, p.y + 1, 1, 1, c[4])


## At the nozzle: a film, then a bead that swells and hangs, its neck thinning at the last.
func _draw_gathering(k: float) -> void:
	var c := tones()
	var x := roundi(from.x * Art.SCALE)
	var y := roundi(from.y * Art.SCALE)
	if _small or k < 0.35:
		_dot(x - 2, y, 4, 1 + int(k * 4.0), c[3])
		return
	var hang := int((k - 0.35) / 0.65 * 5.0)
	_dot(x - 2, y, 4, 2, c[2])
	_dot(x - (2 if k < 0.8 else 1), y + 1, 4 if k < 0.8 else 2, hang + 1, c[2])
	_bead(x, y + hang, 0)


## Falling, its tail as long as it is fast.
func _draw_drop(y: float, stretch: float) -> void:
	var c := tones()
	var x := roundi(from.x * Art.SCALE)
	var top := roundi(y * Art.SCALE)
	if _small:
		_dot(x - 1, top, 2, 3 + int(stretch * 2.0), c[3])
		_dot(x - 1, top + 2 + int(stretch * 2.0), 2, 2, c[4])
		return
	var tail := 2 + int(stretch * 3.0)
	_dot(x, top, 1, tail, c[2])
	_dot(x - 1, top + tail / 2, 2, tail - tail / 2, c[3])
	_bead(x, top + tail, 1)


## The round of a drop, 6 texels wide, dark on one side and lit on the other.
func _bead(x: int, y: int, extra: int) -> void:
	var c := tones()
	_dot(x - 2, y, 4, 6 + extra, c[2])
	_dot(x - 3, y + 1, 6, 4 + extra, c[2])
	_dot(x + 1, y + 1, 1, 4 + extra, c[1])
	_dot(x - 1, y + 4 + extra, 3, 1, c[3])
	_dot(x - 2, y + 1, 2, 2 + extra, c[4])


func _draw_puddle() -> void:
	if not puddle:
		return
	var c := tones()
	var x := roundi(from.x * Art.SCALE)
	var y := roundi(to_y * Art.SCALE)
	_dot(x - PUDDLE + 2, y - 1, PUDDLE * 2 - 5, 1, c[1])
	_dot(x - PUDDLE, y, PUDDLE * 2, 2, c[1])
	_dot(x - PUDDLE + 4, y + 2, PUDDLE * 2 - 9, 1, c[0])
	var glint := int(sin(_t * 0.9) * 3.0)
	_dot(x - 9 + glint, y, 6, 1, c[2])
	_dot(x + 4 + glint, y + 1, 4, 1, c[2])


## Where it landed: a crown for a blink, then two rings running out, losing texels.
func _draw_ring() -> void:
	var life := RING_TIME * (0.6 if _ring_small else 1.0)
	if _ring >= life:
		return
	var c := tones()
	var x := roundi(from.x * Art.SCALE)
	var y := roundi(to_y * Art.SCALE)
	var k := _ring / life
	if _ring < 0.12 and not _ring_small:
		var h := 3 if _ring < 0.05 else 5
		_dot(x - 3, y - 2, 6, 2, c[3])
		_dot(x - 5, y - h, 2, h - 1, c[3])
		_dot(x + 3, y - h, 2, h - 1, c[3])
		_dot(x - 6, y - h - 1, 2, 2, c[4])
		_dot(x + 4, y - h - 1, 2, 2, c[4])
		return
	for ring in (1 if _ring_small else 2):
		var out := k - ring * 0.25
		if out <= 0.0:
			continue
		var half := int((8.0 if _ring_small else 17.0) * sqrt(out)) + 1
		for i in range(-half, half + 1):
			if Fx.bayer(x + i, ring) < k * k:
				continue
			var edge := absi(i) > half - 3
			_dot(x + i, y - (0 if absi(i) > half * 0.6 else 1), 1, 1, c[4] if edge else c[3])


func _dot(x: int, y: int, w: int, h: int, color: Color) -> void:
	draw_rect(Rect2(Vector2(x, y) * TX, Vector2(w, h) * TX), color)


## Five tones of the painted jet, dark to light, read once.
static var _tones: Array[Color] = []


static func tones() -> Array[Color]:
	if _tones.is_empty():
		_tones = _read_tones()
	return _tones


static func _read_tones() -> Array[Color]:
	var out: Array[Color] = [Color("2c5558"), Color("3f7072"), Color("568a8a"), Color("7fa8a6"), Color("86dcd2")]
	var tex := Art.tex("fx_arc")
	if tex == null:
		return out
	var img := tex.get_image()
	var cols: Array[Color] = []
	for y in range(0, 150, 2):  # above the painted foam
		for x in range(0, img.get_width() / 4, 2):
			var c := img.get_pixel(x, y)
			if c.a >= 0.5:
				cols.append(Color(c, 1.0))
	cols.sort_custom(func(a: Color, b: Color) -> bool: return a.get_luminance() < b.get_luminance())
	for i in 4:
		out[i] = cols[int(cols.size() * [0.04, 0.28, 0.6, 0.88][i])]
	cols.sort_custom(func(a: Color, b: Color) -> bool: return a.s * a.v < b.s * b.v)
	out[4] = cols[int(cols.size() * 0.995)].lightened(0.25)  # its glints: the brightest teal
	return out
