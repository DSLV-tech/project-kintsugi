class_name Hazard
extends Area2D
## Electrified fluid: damages and sends the player back to safe ground.
## Painted: the Gemini "fx_pit" strip (4 frames) tiled across the pit, every other
## tile mirrored so the ends meet, with "fx_shock" bolts skimming the surface.
## Without the art it falls back to a pixel shader and drawn arcs.

const SHADER := preload("res://shaders/pit_water.gdshader")

var size := Vector2(16, 16)
var _t := 0.0
var _water: ColorRect
var _arc := PackedVector2Array()
var _arc_t := 0.0
var _next_arc := 0.8
var _pit: Texture2D
var _bolt: ShockFx


func _ready() -> void:
	collision_layer = 0
	collision_mask = Layers.PLAYER
	monitorable = false
	var cs := CollisionShape2D.new()
	var s := RectangleShape2D.new()
	s.size = Vector2(size.x - 2, size.y - 6)
	cs.shape = s
	cs.position = Vector2(size.x * 0.5, 6 + s.size.y * 0.5)
	add_child(cs)
	_pit = Art.tex("fx_pit")
	if _pit and Art.tex("fx_shock"):
		_bolt = ShockFx.new(16.0)
		_bolt.rotation = -PI * 0.5  # bolt runs left to right along the surface
		add_child(_bolt)
	var l0 := Fx.make_light(Palette.ELECTRIC, 0.55, maxf(size.x / 80.0, 0.4))
	l0.position = Vector2(size.x * 0.5, 4)
	add_child(l0)
	if _pit:
		return
	_water = ColorRect.new()
	_water.size = size
	_water.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var m := ShaderMaterial.new()
	m.shader = SHADER
	m.set_shader_parameter("size", size)
	_water.material = m
	_water.show_behind_parent = true
	add_child(_water)


func _physics_process(_delta: float) -> void:
	for b in get_overlapping_bodies():
		if b is Player:
			b.hazard_hit()


func _process(delta: float) -> void:
	var dt := delta * GameState.world_time_scale()
	_t += dt
	if _water:
		(_water.material as ShaderMaterial).set_shader_parameter("t", _t)
	_arc_t -= dt
	_next_arc -= dt
	if _next_arc <= 0.0:
		_next_arc = randf_range(0.6, 1.8)
		_arc_t = 0.14
		if _bolt:
			_bolt.length = float(randi_range(10, 24))
			_bolt.position = Vector2(randf_range(0.0, maxf(size.x - _bolt.length, 1.0)), 4.0).round()
			_bolt.burst()
		else:
			_make_arc()
	queue_redraw()


## A zigzag of whole-pixel steps skimming the surface.
func _make_arc() -> void:
	_arc.clear()
	var x := randf_range(2.0, maxf(size.x - 14.0, 3.0))
	var y := 3.0
	var end := minf(x + randf_range(8.0, 18.0), size.x - 2.0)
	while x < end:
		_arc.append(Vector2(roundf(x), y))
		x += float(randi_range(2, 3))
		y = clampf(y + float(randi_range(-2, 2)), 0.0, 6.0)


func _draw() -> void:
	if _pit:
		# Frame cells carry 1 texel of padding each side: skip it so tiles meet.
		var cell := Vector2(_pit.get_width() / 4.0, _pit.get_height())
		var src_w := cell.x - 2.0
		var w := src_w / Art.SCALE
		var f := int(_t * 6.0) % 4
		var x := 0.0
		var i := 0
		while x < size.x:
			var cut := minf(w, size.x - x)
			var flip := i % 2 == 1
			var sx := cell.x * f + 1.0 + (src_w - cut * Art.SCALE if flip else 0.0)
			var src := Rect2(sx, 0, cut * Art.SCALE, cell.y)
			var dst := Rect2(Vector2(x, 0), Vector2(cut, cell.y / Art.SCALE))
			if flip:
				draw_set_transform(Vector2(x * 2.0 + cut, 0), 0.0, Vector2(-1, 1))
			draw_texture_rect_region(_pit, dst, src)
			draw_set_transform(Vector2.ZERO)
			x += w
			i += 1
		return
	if _arc_t > 0.0 and _arc.size() > 1:
		for i in _arc.size() - 1:
			var a := _arc[i]
			var b := _arc[i + 1]
			draw_line(a, b, Color(Palette.ELECTRIC, 0.35), 2.0)
			draw_line(a, b, Color(0.9, 1.0, 1.0), 1.0)
