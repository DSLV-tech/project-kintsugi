class_name FireFx
extends Node2D
## Pixel fire for a painted hearth: cells of the plate's own pixel size,
## whose heat is a cone, taller in the middle, eroded by noise that scrolls
## upward, so the tongues rise and stay coherent from frame to frame. Heat is
## quantised to a fixed ember-to-white ramp and ticks at a low rate, so it reads
## as hand-animated pixel art rather than a smooth effect. It crackles ("forge"
## loop, heard near the hearth only).

const RAMP: Array[Color] = [
	Color("3a1a12"), Color("6b2a14"), Color("a8401a"), Color("d9681f"),
	Color("f29a32"), Color("ffc95a"), Color("fff0b0"),
]
const FPS := 12.0

const CRACKLE_DB := -4.0
const CRACKLE_REACH := 420.0  ## px, where it falls silent

const TONGUE := 4.0  # cells to a step of the noise: how broad the tongues are
const RISE := 9.0  # steps per second the noise climbs
const ERODE := 0.55  # how deep the noise bites into the cone

var _cell := 2.0
var _w := 1
var _h := 1
var _t := 0.0
var _acc := 0.0
var _noise := FastNoiseLite.new()


## size: the flame box in local px, its bottom edge on the coals; cell: px per fire pixel.
func setup(size: Vector2, cell: float) -> FireFx:
	_cell = cell
	_w = maxi(int(size.x / cell), 3)
	_h = maxi(int(size.y / cell), 3)
	_noise.seed = randi()
	_noise.frequency = 0.16
	_noise.fractal_octaves = 4
	var sound := Sfx.loop("forge")
	if sound:
		var crackle := AudioStreamPlayer2D.new()
		crackle.stream = sound
		crackle.bus = &"Effetti"
		crackle.volume_db = CRACKLE_DB
		crackle.max_distance = CRACKLE_REACH
		crackle.position = Vector2(size.x * 0.5, -size.y * 0.3)
		crackle.autoplay = true
		add_child(crackle)
	return self


func _process(delta: float) -> void:
	_t += delta
	_acc += delta
	if _acc < 1.0 / FPS:
		return
	_acc = fmod(_acc, 1.0 / FPS)
	queue_redraw()


func _draw() -> void:
	var c := (_w - 1) * 0.5
	for r in _h:
		var from := 0
		var last := -1
		for x in _w + 1:  # a row at a time, cells of one colour in one rect
			var i := _shade(x, r, c) if x < _w else -1
			if i == last:
				continue
			if last >= 0:
				draw_rect(Rect2(from * _cell, -(r + 1) * _cell, (x - from) * _cell, _cell), RAMP[last])
			from = x
			last = i


## Which colour of the ramp burns in a cell, -1 for none.
func _shade(x: int, r: int, c: float) -> int:
	var edge := absf(x - c) / maxf(c, 1.0)
	# It starts from between the coals, higher and lower, and at the sides it dies sooner.
	var up := r / TONGUE - 1.2 * edge * edge
	if up < 5.0 * absf(_noise.get_noise_2d(x * 0.6, 900.0)):
		return -1
	var tall := _h / TONGUE * (1.0 - 0.8 * edge * edge)
	var high := up / tall
	if high >= 1.4:
		return -1
	# Hottest a little above the coals, cooler at the sides.
	var v := (1.0 - high) * (0.72 + 0.28 * minf(up / 2.5, 1.0)) - 0.55 * edge * edge * edge
	# Stretched vertically so the gaps read as tongues, not holes.
	var sway := sin(_t * 1.7) * 0.8 * r / _h
	v += _noise.get_noise_2d((x / TONGUE + sway) * 1.6, (r / TONGUE - _t * RISE) * 0.7) * ERODE * (0.4 + high)
	v -= maxf(float(r) / _h - 0.75, 0.0) * 2.5  # no tongue is cut by the top of the box
	return clampi(int(v * RAMP.size()), 0, RAMP.size() - 1) if v > 0.06 else -1
