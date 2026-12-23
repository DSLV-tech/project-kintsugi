class_name PlateAnim
extends Node2D
## A painted strip laid on a room's backdrop, in plate texels, centred on its "at".
## {"type": "anim", "tex": name in assets/art, "at": [u, v], "frames": n (1: still),
##  "fps": 6, "rest": [min, max] s of stillness on frame 0 between loops,
##  "move": [x, y] texels it travels in "period" s, then starts again (fades at both ends),
##  "flip": mirrored, "lit": true if it shines and must not be dimmed with the wall}

var _tex: Texture2D
var _frames := 1
var _fps := 6.0
var _rest: Array = []
var _move := Vector2.ZERO
var _period := 1.0
var _flip := false
var _t := 0.0
var _wait := 0.0
var _travel := 0.0
var _frame := 0


func setup(e: Dictionary) -> PlateAnim:
	_tex = Art.tex(String(e["tex"]))
	_frames = int(e.get("frames", 1))
	_fps = float(e.get("fps", 6.0))
	_rest = e.get("rest", [])
	var m: Array = e.get("move", [0, 0])
	_move = Vector2(m[0], m[1])
	_period = float(e.get("period", 10.0))
	_flip = e.get("flip", false)
	_travel = randf() * _period
	if _rest:
		_wait = randf_range(0.0, _rest[1])
	else:
		_t = randf() * _frames / _fps  # twins side by side are out of step
	set_process(_frames > 1 or _move != Vector2.ZERO)
	return self


func _process(delta: float) -> void:
	var old := _frame
	if _wait > 0.0:
		_wait -= delta
	else:
		_t += delta
		if _t * _fps >= _frames:
			_t = fmod(_t, _frames / _fps)
			if _rest:
				_t = 0.0
				_wait = randf_range(_rest[0], _rest[1])
	_frame = int(_t * _fps) % _frames
	if _move != Vector2.ZERO:
		_travel = fmod(_travel + delta, _period)
		queue_redraw()
	elif _frame != old:
		queue_redraw()


func _draw() -> void:
	if _tex == null:
		return
	var cell := Vector2(_tex.get_width() / _frames, _tex.get_height())
	var k := _travel / _period
	var at := (_move * k - cell * 0.5).round()
	var fade := clampf(minf(k, 1.0 - k) * 8.0, 0.0, 1.0) if _move != Vector2.ZERO else 1.0
	var size := Vector2(-cell.x, cell.y) if _flip else cell  # a negative width mirrors it
	draw_texture_rect_region(_tex, Rect2(at, size), Rect2(Vector2(_frame * cell.x, 0), cell), Color(1, 1, 1, fade))
