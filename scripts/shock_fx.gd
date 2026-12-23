class_name ShockFx
extends Node2D
## Electric discharge drawn from the Gemini "fx_shock" sheet (6 bolts painted on
## black), blended additively so the black disappears and the bolt glows.
## The bolt runs down from the node's origin for `length` px: longer than one
## bolt, frames are stacked; shorter, the bolt is cut. Rotate the node by a
## multiple of 90 degrees for other directions; it is never scaled.
##   burst(): flash for a few frames, then hide (arcs, sparks on water).
##   steady:  keep flickering through the frames (barriers).
## Neural Overdrive slows it, like the hazards it belongs to.

const FRAMES := 6
const FPS := 16.0

var length := 32.0
var steady := false
var _tex: Texture2D
var _frame := 0
var _clock := 0.0
var _life := 0.0


func _init(len := 32.0, always_on := false) -> void:
	length = len
	steady = always_on


func _ready() -> void:
	_tex = Art.tex("fx_shock")
	var m := CanvasItemMaterial.new()
	m.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	material = m
	visible = steady


func burst(duration := 0.14) -> void:
	_life = duration
	_frame = randi() % FRAMES
	visible = true


func _process(delta: float) -> void:
	if not visible:
		return
	delta *= GameState.world_time_scale()
	_clock += delta
	if _clock >= 1.0 / FPS:
		_clock = 0.0
		_frame = (_frame + 1 + randi() % (FRAMES - 1)) % FRAMES
		queue_redraw()
	if not steady:
		_life -= delta
		if _life <= 0.0:
			visible = false


## Per frame: [first opaque row, last opaque row, x of the top end, x of the
## bottom end], in texels. Measured once so stacked bolts join without gaps.
static var _ends: Array = []


static func _measure(tex: Texture2D) -> void:
	if not _ends.is_empty():
		return
	var img := tex.get_image()
	var cw := img.get_width() / FRAMES
	for f in FRAMES:
		var top := -1
		var bottom := -1
		var xt := 0.0
		var xb := 0.0
		for y in img.get_height():
			var xs := []
			for x in cw:
				if img.get_pixel(f * cw + x, y).a > 0.5:
					xs.append(x)
			if xs.is_empty():
				continue
			var mid: float = (xs.min() + xs.max()) * 0.5
			if top < 0:
				top = y
				xt = mid
			bottom = y
			xb = mid
		_ends.append([top, bottom, xt, xb])


func _draw() -> void:
	if _tex == null:
		return
	_measure(_tex)
	# The run is split into whole bolts (as many as fit best), and each bolt is
	# resampled row by row to its share of the length: both of its ends are kept,
	# so the discharge always starts and stops exactly on the electrodes. Dropping
	# or repeating single rows of a mostly vertical bolt keeps it crisp pixel art.
	var cw := _tex.get_width() / float(FRAMES)
	var bolt_h := float(_ends[0][1] - _ends[0][0] + 1) / Art.SCALE
	var pieces := maxi(1, roundi(length / bolt_h))
	var x := 0.0  # where the current bolt's top end must sit, in texels
	var f := _frame
	for p in pieces:
		var e: Array = _ends[f]
		var src_rows := int(e[1]) - int(e[0]) + 1
		var y0 := roundi(length * p / pieces * Art.SCALE)
		var out_rows := roundi(length * (p + 1) / pieces * Art.SCALE) - y0
		var left := x - float(e[2])
		for r in out_rows:
			var sr := int(e[0]) + mini(src_rows - 1, int(float(r) * src_rows / out_rows))
			draw_texture_rect_region(_tex,
				Rect2(Vector2(roundf(left), y0 + r) / Art.SCALE, Vector2(cw, 1) / Art.SCALE),
				Rect2(Vector2(cw * f, sr), Vector2(cw, 1)))
		x += float(e[3]) - float(e[2])
		f = (f + 3) % FRAMES
