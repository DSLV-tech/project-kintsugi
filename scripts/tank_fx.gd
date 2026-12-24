class_name TankFx
extends Node2D
## Bubbles in a painted tank: they leave the bottom, sway, swell a little and burst at the
## liquid's surface. Never outside `size`, which is the liquid seen through the glass.
## On the texel grid; the origin is the liquid's top left corner.

const COUNT := 14
const BURST := 0.16  ## s its ring lies on the surface

var size := Vector2i.ZERO  ## texels
var color := Color.WHITE
var _bubbles: Array[Dictionary] = []


func setup(rect: Rect2, tint: Color) -> TankFx:
	position = rect.position.round()
	size = Vector2i((rect.size * Art.SCALE).round())
	color = tint
	for i in COUNT:
		_bubbles.append(_new_bubble(randf()))
	return self


func _new_bubble(risen: float) -> Dictionary:
	return {"x": randf_range(0.0, size.x), "y": size.y * (1.0 - risen), "speed": randf_range(14.0, 34.0),
		"width": [1, 2, 2, 3, 4][randi() % 5], "phase": randf() * TAU, "burst": -1.0}


func _process(delta: float) -> void:
	for i in _bubbles.size():
		var b := _bubbles[i]
		if b["burst"] >= 0.0:
			b["burst"] += delta
			if b["burst"] > BURST:
				_bubbles[i] = _new_bubble(-randf() * 0.4)  # after a while, from the bottom again
			continue
		b["y"] -= b["speed"] * delta
		b["phase"] += delta * 3.0
		if b["y"] <= 0.0:
			b["burst"] = 0.0
	queue_redraw()


func _draw() -> void:
	for b in _bubbles:
		var w: int = b["width"]
		var x := clampi(roundi(b["x"] + sin(b["phase"]) * 2.0), 3, size.x - w - 3)
		if b["burst"] >= 0.0:
			if w > 1:
				_dot(x - 2, 0, 2, 1, color)
				_dot(x + w, 0, 2, 1, color)
			continue
		var y := int(b["y"])
		if y + w > size.y:  # still under the bottom
			continue
		if w < 3:
			_dot(x, y, w, w, color)
			continue
		_dot(x + 1, y, w - 2, 1, color)
		_dot(x + 1, y + w - 1, w - 2, 1, color.darkened(0.25))
		_dot(x, y + 1, 1, w - 2, color)
		_dot(x + w - 1, y + 1, 1, w - 2, color.darkened(0.25))
		_dot(x + 1, y + 1, 1, 1, color.lightened(0.5))


func _dot(x: int, y: int, w: int, h: int, c: Color) -> void:
	draw_rect(Rect2(Vector2(x, y) / Art.SCALE, Vector2(w, h) / Art.SCALE), c)
