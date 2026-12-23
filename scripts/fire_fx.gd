class_name FireFx
extends Node2D
## Pixel fire for a painted hearth: chunky cells (the plate's own pixel size)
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

const RISE := 9.0  # cells per second the noise climbs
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
	_noise.fractal_octaves = 2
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
	var n := RAMP.size()
	var c := (_w - 1) * 0.5
	var sway := sin(_t * 1.7) * 0.8
	for x in _w:
		var edge := absf(x - c) / maxf(c, 1.0)
		var tall := _h * (1.0 - 0.7 * edge * edge)
		for r in _h:
			# Hottest a couple of cells above the coals, cooler at the sides.
			var v := (1.0 - r / tall) * (0.72 + 0.28 * minf(r / 2.5, 1.0)) - 0.3 * edge * edge
			# Stretched vertically so the gaps read as tongues, not holes.
			var e := _noise.get_noise_2d((x + sway * r / _h) * 1.6, (r - _t * RISE) * 0.7)
			v += e * ERODE * (0.4 + r / tall)
			if v <= 0.06:
				continue
			var i := clampi(int(v * n), 0, n - 1)
			draw_rect(Rect2(x * _cell, -(r + 1) * _cell, _cell, _cell), RAMP[i])
