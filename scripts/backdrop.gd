class_name Backdrop
extends Node2D
## Painted room background with parallax and ambient animation layered on top:
## flickering lamps, pulsing alarms, drips and streams, sparks, tank bubbles,
## electric arcs, dust motes and drifting fog. Effect positions are given in
## plate UV (0..1 across the painting), so they stay glued to what is painted.

const PARALLAX := 0.6  # 0 = fixed to the screen, 1 = moves with the world
const DIM := Color(0.82, 0.85, 0.84)  # pushes the plate behind gameplay
const FOG_SHADER := preload("res://shaders/fog.gdshader")
const CAUSTICS_SHADER := preload("res://shaders/caustics.gdshader")

var texture: Texture2D
var plate_size := Vector2.ZERO
var _view := Vector2(640, 360)
var _room_size := Vector2.ZERO
var _lights: Array = []  # [PointLight2D, Sprite2D glow, kind, base energy, phase]
var _arcs: Array = []  # [Line2D, PointLight2D, origin, length, timer]
var _t := 0.0


var _effects: Array = []


## Call before adding to the tree; layout happens in _ready, once the camera
## (and so the visible part of the room) is known.
func setup(tex: Texture2D, room_size: Vector2, effects: Array) -> void:
	texture = tex
	_room_size = room_size
	_effects = effects
	z_index = -10


func _ready() -> void:
	var cam := get_viewport().get_camera_2d()
	if cam:
		_view = get_viewport().get_visible_rect().size / cam.zoom
	# The plate must cover the view plus the part of the room the parallax reveals.
	var need := _view + (_room_size - _view).max(Vector2.ZERO) * (1.0 - PARALLAX) + Vector2(0, 8)
	# Plates are painted at Art.SCALE texels per world pixel, like the sprites. Only
	# whole multiples of that are allowed: a fractional scale makes texels uneven.
	var base := Vector2(texture.get_size()) / Art.SCALE
	var k := ceilf(maxf(need.x / base.x, need.y / base.y))
	plate_size = base * k
	for e in _effects:
		_add_effect(e)
	queue_redraw()


func _draw() -> void:
	draw_texture_rect(texture, Rect2(Vector2.ZERO, plate_size), false, DIM)


func _process(delta: float) -> void:
	_t += delta
	var cam := get_viewport().get_camera_2d()
	if cam:
		var center := cam.get_screen_center_position()
		var view_origin := center - _view * 0.5
		var slack := plate_size - _view
		var room_slack := (_room_size - _view).max(Vector2.ONE)
		var progress := (view_origin / room_slack).clamp(Vector2.ZERO, Vector2.ONE)
		position = (view_origin - slack * progress).round()
	for l in _lights:
		_animate_light(l)
	for a in _arcs:
		_animate_arc(a, delta)


func _uv(uv: Array) -> Vector2:
	return Vector2(float(uv[0]), float(uv[1])) * plate_size


# --- Effects ------------------------------------------------------------------

func _add_effect(e: Dictionary) -> void:
	match String(e["type"]):
		"lamp", "alarm", "fire", "screen":
			_add_light(e)
		"drip", "stream":
			var a := _uv(e["at"])
			var to_y := _uv([0.0, float(e.get("to", float(e["at"][1]) + 0.1))]).y
			var water := WaterFx.new().setup(String(e["type"]), a, to_y)
			water.modulate = DIM  # same dimming as the painted plate it falls on
			add_child(water)
		"sparks":
			_add_particles(e, "sparks")
		"bubbles":
			_add_particles(e, "bubbles")
		"dust":
			_add_particles(e, "dust")
		"arc":
			_add_arc(e)
		"fog":
			_add_fog(e)
		"anim", "leds":
			var node: Node2D = PlateAnim.new().setup(e) if e["type"] == "anim" else PlateLeds.new().setup(e)
			node.position = _uv(e["at"]).round()
			node.scale = Vector2.ONE * (plate_size.x / texture.get_width())  # the node draws in plate texels
			if e["type"] == "anim" and not e.get("lit", false):
				node.modulate = DIM
			add_child(node)
		"steam":
			_add_particles(e, "steam")
		"caustics":  # rippling light thrown on the wall by water nearby
			_add_shader_rect(e, CAUSTICS_SHADER, Color(0.45, 0.8, 0.85), 0.25)
		"flames":  # rect [x, y, w, h] over a painted hearth, bottom edge on the coals
			var r: Array = e["rect"]
			var a := _uv([r[0], r[1]])
			var b := _uv([float(r[0]) + float(r[2]), float(r[1]) + float(r[3])])
			var cell := 4.0 * plate_size.x / texture.get_width()  # the plate's pixel size
			var fire := FireFx.new().setup(b - a, cell)
			fire.position = Vector2(a.x, b.y).round()
			add_child(fire)


func _add_light(e: Dictionary) -> void:
	var color: Color = e.get("color", Palette.AMBER)
	var radius: float = e.get("radius", 60.0)
	var energy: float = e.get("energy", 0.8)
	var pos := _uv(e["at"])
	var light := Fx.make_light(color, energy, radius / 64.0)
	light.position = pos
	add_child(light)
	var glow := Sprite2D.new()
	glow.texture = Fx.light_texture()
	glow.position = pos
	glow.scale = Vector2.ONE * radius / 160.0
	glow.modulate = Color(color, 0.35)
	var mat := CanvasItemMaterial.new()
	mat.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	glow.material = mat
	add_child(glow)
	_lights.append([light, glow, String(e["type"]), energy, randf() * TAU])


func _animate_light(l: Array) -> void:
	var light: PointLight2D = l[0]
	var glow: Sprite2D = l[1]
	var base: float = l[3]
	var ph: float = l[4]
	var k := 1.0
	match String(l[2]):
		"lamp":  # mostly steady, with short dropouts
			var n := sin(_t * 23.0 + ph) * sin(_t * 7.3 + ph * 2.0)
			k = 0.2 if n > 0.93 else 0.92 + 0.08 * sin(_t * 50.0 + ph)
		"alarm":
			k = 0.15 + 0.85 * pow(0.5 + 0.5 * sin(_t * 4.0 + ph), 3.0)
		"fire":
			k = 0.8 + 0.12 * sin(_t * 9.0 + ph) + 0.08 * sin(_t * 23.0 + ph * 3.0)
		"screen":
			k = 0.75 + 0.1 * sin(_t * 3.0 + ph) + (0.3 if fmod(_t + ph, 2.7) < 0.06 else 0.0)
	light.energy = base * k
	glow.modulate.a = 0.35 * k


func _add_particles(e: Dictionary, kind: String) -> void:
	var p := CPUParticles2D.new()
	p.local_coords = false
	match kind:
		"drip":
			p.position = _uv(e["at"])
			p.amount = 3
			p.lifetime = 1.6
			p.gravity = Vector2(0, 260)
			p.initial_velocity_min = 0.0
			p.initial_velocity_max = 4.0
			p.direction = Vector2.DOWN
			p.scale_amount_min = 1.0
			p.scale_amount_max = 1.0
			p.color = Color(0.62, 0.85, 0.9, 0.7)
			p.randomness = 0.6
		"stream":
			p.position = _uv(e["at"])
			p.amount = 40
			p.lifetime = 0.9
			p.gravity = Vector2(0, 300)
			p.direction = Vector2.DOWN
			p.spread = 2.0
			p.initial_velocity_min = 10.0
			p.initial_velocity_max = 20.0
			p.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
			p.emission_rect_extents = Vector2(1.0, 0.5)
			p.color = Color(0.6, 0.82, 0.88, 0.45)
		"sparks":
			p.position = _uv(e["at"])
			p.amount = 14
			p.lifetime = 0.9
			p.gravity = Vector2(0, 120)
			p.direction = Vector2.UP
			p.spread = 50.0
			p.initial_velocity_min = 20.0
			p.initial_velocity_max = 50.0
			p.scale_amount_min = 1.0
			p.scale_amount_max = 1.0
			p.color = Palette.GOLD_HOT
			p.explosiveness = 0.2
		"steam":  # a leaking joint: "dir" is where it blows, [x, y]
			var d: Array = e.get("dir", [0, -1])
			p.position = _uv(e["at"])
			p.amount = 16
			p.lifetime = 1.8
			p.gravity = Vector2(0, -10)
			p.direction = Vector2(d[0], d[1])
			p.spread = 14.0
			p.initial_velocity_min = 8.0
			p.initial_velocity_max = 20.0
			p.damping_min = 6.0
			p.damping_max = 10.0
			p.scale_amount_min = 1.0
			p.scale_amount_max = 3.0
			p.color = e.get("color", Color(0.7, 0.8, 0.8, 0.16))
		"bubbles", "dust":
			var r: Array = e["rect"]
			var a := _uv([r[0], r[1]])
			var b := _uv([float(r[0]) + float(r[2]), float(r[1]) + float(r[3])])
			p.position = (a + b) * 0.5
			p.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
			p.emission_rect_extents = (b - a) * 0.5
			if kind == "bubbles":
				p.amount = 18
				p.lifetime = 2.5
				p.gravity = Vector2(0, -14)
				p.initial_velocity_max = 3.0
				p.color = e.get("color", Color(0.75, 0.8, 0.35, 0.6))
			else:
				p.amount = 30
				p.lifetime = 6.0
				p.gravity = Vector2(1.5, -0.6)
				p.initial_velocity_max = 2.0
				p.spread = 180.0
				p.color = Color(0.85, 0.9, 0.85, 0.35)
			p.scale_amount_min = 1.0
			p.scale_amount_max = 1.0
	add_child(p)


func _add_arc(e: Dictionary) -> void:
	if Art.tex("fx_shock"):
		# Gemini bolt, flashed now and then from the arc's anchor point.
		var bolt := ShockFx.new(float(e.get("length", 18.0)))
		bolt.position = _uv(e["at"]).round()
		add_child(bolt)
		var l := Fx.make_light(Palette.ELECTRIC, 0.0, 0.5)
		l.position = bolt.position
		add_child(l)
		_arcs.append([bolt, l, bolt.position, bolt.length, randf() * 2.0])
		return
	var line := Line2D.new()
	line.width = 1.0
	line.default_color = Palette.ELECTRIC
	line.visible = false
	add_child(line)
	var light := Fx.make_light(Palette.ELECTRIC, 0.0, 0.5)
	light.position = _uv(e["at"])
	add_child(light)
	_arcs.append([line, light, _uv(e["at"]), float(e.get("length", 18.0)), randf() * 2.0])


func _animate_arc(a: Array, delta: float) -> void:
	if a[0] is ShockFx:
		var bolt: ShockFx = a[0]
		var l: PointLight2D = a[1]
		a[4] = float(a[4]) - delta
		l.energy = 0.9 if bolt.visible else 0.0
		if float(a[4]) <= 0.0:
			bolt.rotation = [0.0, PI * 0.5, -PI * 0.5, PI][randi() % 4]
			bolt.burst(0.18)
			a[4] = randf_range(1.5, 4.0)
		return
	var line: Line2D = a[0]
	var light: PointLight2D = a[1]
	a[4] = float(a[4]) - delta
	if float(a[4]) > 0.0:
		if line.visible and float(a[4]) < 1.4:
			line.visible = false
			light.energy = 0.0
		return
	# Strike: a jagged bolt for a few frames, then rest 1.5-4 s.
	var o: Vector2 = a[2]
	var length: float = a[3]
	var pts := PackedVector2Array()
	var dir := Vector2.from_angle(randf_range(0.6, 2.5))
	for i in 7:
		var p := o + dir * length * i / 6.0
		if i > 0 and i < 6:
			p += Vector2(randi_range(-2, 2), randi_range(-2, 2))
		pts.append(p.round() + Vector2(0.5, 0.5))  # centre of a pixel: crisp 1px line
	line.points = pts
	line.visible = true
	light.energy = 0.9
	a[4] = randf_range(1.5, 4.0)


func _add_fog(e: Dictionary) -> void:
	_add_shader_rect(e, FOG_SHADER, Color(0.55, 0.7, 0.68), 0.3)


func _add_shader_rect(e: Dictionary, shader: Shader, tint: Color, density: float) -> void:
	var r: Array = e["rect"]
	var a := _uv([r[0], r[1]])
	var b := _uv([float(r[0]) + float(r[2]), float(r[1]) + float(r[3])])
	var rect := ColorRect.new()
	rect.position = a
	rect.size = b - a
	rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var mat := ShaderMaterial.new()
	mat.shader = shader
	mat.set_shader_parameter("tint", e.get("color", tint))
	mat.set_shader_parameter("density", e.get("density", density))
	mat.set_shader_parameter("size", (b - a).round())
	rect.material = mat
	add_child(rect)
