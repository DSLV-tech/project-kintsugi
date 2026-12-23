class_name PlateLeds
extends Node2D
## A bank of small lights on the backdrop, each blinking on its own, in plate texels.
## {"type": "leds", "at": [u, v] of the first one, "grid": [columns, rows], "step": [x, y]
##  texels apart, "size": 2, "colors": [Color, ...], "rate": changes per second}

var _grid := Vector2i.ONE
var _step := Vector2.ONE
var _size := 2.0
var _colors: Array = []
var _rate := 3.0
var _on: Array[bool] = []
var _left := 0.0


func setup(e: Dictionary) -> PlateLeds:
	_grid = Vector2i(int(e["grid"][0]), int(e["grid"][1]))
	_step = Vector2(e["step"][0], e["step"][1])
	_size = float(e.get("size", 2))
	_colors = e.get("colors", [Palette.AMBER])
	_rate = float(e.get("rate", 3.0))
	for i in _grid.x * _grid.y:
		_on.append(randf() < 0.6)
	return self


func _process(delta: float) -> void:
	_left -= delta
	if _left > 0.0:
		return
	_left = randf_range(0.5, 1.5) / _rate
	var i := randi() % _on.size()
	_on[i] = not _on[i]
	queue_redraw()


func _draw() -> void:
	for i in _on.size():
		var c: Color = _colors[(i * 7 + i / _grid.x) % _colors.size()]
		draw_rect(Rect2(Vector2(i % _grid.x, i / _grid.x) * _step, Vector2.ONE * _size), c if _on[i] else c.darkened(0.75))
