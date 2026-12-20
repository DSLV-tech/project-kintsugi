class_name Barrier
extends StaticBody2D
## Electric arc barrier: solid unless the player dashes with the golden weld.

var size := Vector2(16, 64)
var _arcs: Array[PackedVector2Array] = []
var _timer := 0.0


func _ready() -> void:
	collision_layer = Layers.BARRIER
	collision_mask = 0
	var cs := CollisionShape2D.new()
	var s := RectangleShape2D.new()
	s.size = size
	cs.shape = s
	cs.position = size * 0.5
	add_child(cs)
	var l := Fx.make_light(Palette.ELECTRIC, 0.8, maxf(size.y / 90.0, 0.5))
	l.position = size * 0.5
	add_child(l)
	if Art.tex("fx_shock"):
		# Painted emitters on ceiling and floor; the bolt runs tip to tip.
		var top := 4.0
		var bottom := size.y - 4.0
		var ceil_tex := Art.tex("barrier_ceiling")
		var floor_tex := Art.tex("barrier_floor")
		if ceil_tex and floor_tex:
			top = ceil_tex.get_height() / Art.SCALE - 1.0
			bottom = size.y - floor_tex.get_height() / Art.SCALE + 1.0
		var bolt := ShockFx.new(bottom - top, true)
		bolt.position = Vector2(size.x * 0.5, top).round()
		add_child(bolt)
		set_process(false)
		return
	_regen()


func _process(delta: float) -> void:
	_timer -= delta * GameState.world_time_scale()
	if _timer <= 0.0:
		_timer = 0.06
		_regen()
		queue_redraw()


func _regen() -> void:
	_arcs.clear()
	for a in 2:
		var pts := PackedVector2Array()
		var y := 4.0
		while y < size.y - 4.0:
			pts.append(Vector2(size.x * 0.5 + randf_range(-5, 5), y))
			y += 6.0
		pts.append(Vector2(size.x * 0.5, size.y - 4.0))
		_arcs.append(pts)


func _draw() -> void:
	var ceil_tex := Art.tex("barrier_ceiling")
	var floor_tex := Art.tex("barrier_floor")
	if ceil_tex and floor_tex:
		var cs := Vector2(ceil_tex.get_size()) / Art.SCALE
		draw_texture_rect(ceil_tex, Rect2(Vector2(size.x * 0.5 - cs.x * 0.5, 0).round(), cs), false)
		Art.draw_at_feet(self, floor_tex, Vector2(size.x * 0.5, size.y))
		return
	for i in _arcs.size():
		draw_polyline(_arcs[i], Color(Palette.ELECTRIC, 0.25), 3.0)
		draw_polyline(_arcs[i], Palette.ELECTRIC if i == 0 else Color(1, 1, 1, 0.8), 1.0)
	draw_rect(Rect2(2, 0, size.x - 4, 4), Palette.METAL)
	draw_rect(Rect2(2, size.y - 4, size.x - 4, 4), Palette.METAL)
	draw_rect(Rect2(6, 3, size.x - 12, 1), Palette.ELECTRIC)
	draw_rect(Rect2(6, size.y - 4, size.x - 12, 1), Palette.ELECTRIC)
