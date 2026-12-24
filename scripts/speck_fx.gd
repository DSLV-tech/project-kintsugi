class_name SpeckFx
extends Node2D
## What flies off a thing, by what it is made of. Everything sits on the texel grid, fades by
## losing texels (never by going transparent) and meets the room's floor and walls:
##   SPARK  hot streaks as long as they are fast, white, then their colour, then an ember;
##          they bounce. A flash where they start; many of them light the room for a moment.
##   DUST   puffs that swell and come apart, with a few chips that fall and bounce.
##   DROP   round drops with a glint, stretched as they fall; they land in a small splat.
##   MOTE   slow light rising: healing, grafts, memories.
## Made by Fx (burst, dust, drops, motes), which is what everything else calls.

enum Kind { SPARK, DUST, DROP, MOTE }

const TX := 1.0 / Art.SCALE  ## one texel, px
const GRAVITY := {Kind.SPARK: 260.0, Kind.DUST: -14.0, Kind.DROP: 420.0, Kind.MOTE: -26.0}
const CHIP_GRAVITY := 380.0
const FLASH := 0.07  ## s the burst's star shows
const GLOW := 0.16  ## s its light lasts
const GLOW_FROM := 12  ## sparks at least, to light the room
const SPLAT := 0.22  ## s a landed drop stays
const PUFF := 11  ## texels of a puff's cell
const PUFF_STEPS := 6
const PUFF_SHAPES := 3

class Speck:
	var at := Vector2.ZERO  ## from the node, px
	var vel := Vector2.ZERO
	var t := 0.0
	var life := 0.5
	var shape := 0
	var chip := false  ## of the dust: a solid bit
	var landed := false  ## of the drops

var kind := Kind.SPARK
var color := Palette.GOLD
var _specks: Array[Speck] = []
var _room: Room
var _t := 0.0
var _star := 0  ## the flash's radius, texels
var _light: PointLight2D
var _glow := 0.0
static var _puffs: Texture2D


static func play(parent: Node, pos: Vector2, what: Kind, tint: Color, amount: int, speed: float, toward: Vector2) -> void:
	if parent == null or not parent.is_inside_tree() or amount <= 0:
		return
	var fx := SpeckFx.new()
	fx.kind = what
	fx.color = tint
	fx.position = pos
	fx._room = parent as Room
	fx._throw(amount, speed, toward)
	parent.add_child(fx)


func _throw(amount: int, speed: float, toward: Vector2) -> void:
	if kind == Kind.SPARK or kind == Kind.MOTE:  # they are light: the room's dark is not on them
		material = Fx.unlit()
	if kind == Kind.SPARK:
		_star = clampi(2 + amount / 3, 3, 9)
		if amount >= GLOW_FROM:
			_glow = minf(0.5 + amount * 0.02, 1.2)
			_light = Fx.make_light(color, _glow, 0.5 + amount * 0.012)
			add_child(_light)
	for i in amount:
		var s := Speck.new()
		var way := Vector2.from_angle(randf() * TAU)
		if toward != Vector2.ZERO and i % 4 != 0:  # with the blow, but for a few
			way = toward.normalized().rotated(randf_range(-0.9, 0.9))
		var pace := speed * randf_range(0.4, 1.0)
		s.shape = randi() % PUFF_SHAPES
		match kind:
			Kind.SPARK:
				s.life = randf_range(0.28, 0.6)
			Kind.DUST:
				s.chip = i % 3 == 2
				if s.chip:
					way.y = -absf(way.y)
					s.life = randf_range(0.5, 0.8)
				else:
					way.y *= 0.35
					s.at = way * 3.0
					s.life = randf_range(0.4, 0.85)
			Kind.DROP:
				way.y = -absf(way.y) if randf() < 0.7 else way.y
				s.life = 1.2
			Kind.MOTE:
				s.at = way * randf_range(2.0, 12.0)
				pace *= 0.3
				s.life = randf_range(0.7, 1.4)
		s.vel = way * pace
		if kind == Kind.MOTE:
			s.vel.y -= randf_range(12.0, 34.0)  # it rises from the start
		_specks.append(s)


func _process(delta: float) -> void:
	_t += delta
	if _light:
		_light.energy = _glow * ceilf(maxf(1.0 - _t / GLOW, 0.0) * 4.0) / 4.0  # in steps, like its bands
		if _t >= GLOW:
			_light.queue_free()
			_light = null
	var left: Array[Speck] = []
	for s in _specks:
		s.t += delta
		if s.t < s.life:
			_move(s, delta)
			left.append(s)
	_specks = left
	if _specks.is_empty():
		queue_free()
		return
	queue_redraw()


func _move(s: Speck, delta: float) -> void:
	if s.landed:
		return
	s.vel.y += (CHIP_GRAVITY if s.chip else float(GRAVITY[kind])) * delta
	if kind == Kind.DUST and not s.chip:
		s.vel *= exp(-6.0 * delta)
	elif kind == Kind.MOTE:
		s.vel.x = s.vel.x * exp(-3.0 * delta) + sin((s.t + s.shape) * 5.0) * 40.0 * delta
	var step := s.vel * delta
	if _room == null or kind == Kind.MOTE or _solid(s.at, s.at):  # it starts inside something: let it out
		s.at += step
		return
	if _solid(s.at + Vector2(step.x, 0.0), s.at):
		s.vel.x *= -0.4
	else:
		s.at.x += step.x
	if not _solid(s.at + Vector2(0.0, step.y), s.at):
		s.at.y += step.y
		if kind == Kind.DROP and step.y > 0.0 and _room.flood and _room.flood.is_under(position + s.at):
			s.life = s.t  # back in the water
		return
	if step.y > 0.0:  # down on the floor, exactly on its edge
		s.at.y = floorf((position.y + s.at.y + step.y) / Room.TILE) * Room.TILE - position.y - TX
		if kind == Kind.DROP:
			s.landed = true
			s.life = s.t + SPLAT
	s.vel = Vector2(s.vel.x * 0.6, s.vel.y * -0.35)


## A block; or a catwalk, for what comes down on it `from` the cell above.
func _solid(at: Vector2, from: Vector2) -> bool:
	var tile := _room.tile_at_world(position + at)
	return tile == "#" or (tile == "=" and floorf((position.y + at.y) / Room.TILE) > floorf((position.y + from.y) / Room.TILE))


# --- Drawing -----------------------------------------------------------------------

func _draw() -> void:
	if _star > 0 and _t < FLASH:
		Fx.star(self, Vector2i.ZERO, _star, 0 if _t < FLASH * 0.5 else _star / 2, color.lerp(Color.WHITE, 0.75), color)
	for s in _specks:
		var k := s.t / s.life
		match kind:
			Kind.SPARK:
				_spark(s, k)
			Kind.DUST:
				if s.chip:
					_dot(_texel(s.at), Vector2i(2, 2) if s.shape == 0 else Vector2i(2, 1), color if k < 0.7 else color.darkened(0.35))
				else:
					_puff(s, k)
			Kind.DROP:
				_drop(s)
			Kind.MOTE:
				_mote(s, k)


func _texel(at: Vector2) -> Vector2i:
	return Vector2i(((position + at) * Art.SCALE).floor() - (position * Art.SCALE).floor())


func _dot(at: Vector2i, size: Vector2i, c: Color) -> void:
	draw_rect(Rect2(Vector2(at) * TX, Vector2(size) * TX), c)


func _spark(s: Speck, k: float) -> void:
	if k > 0.75 and int(s.t * 40.0) % 2 == 0:  # it gutters
		return
	var head := _texel(s.at)
	var c := color.lerp(Color.WHITE, 0.7) if k < 0.25 else color
	if k > 0.6:
		c = color.darkened(0.4)
		_dot(head, Vector2i.ONE, c)
		return
	var tail := _texel(s.at - s.vel * lerpf(0.05, 0.02, k))
	var line := Art.texel_line(head, tail)
	for i in mini(line.size(), 9):
		_dot(line[i], Vector2i.ONE, c if i * 2 < line.size() else color.darkened(0.25))
	_dot(head, Vector2i(2, 2) if k < 0.3 else Vector2i.ONE, c)


func _drop(s: Speck) -> void:
	var at := _texel(s.at)
	var glint := color.lerp(Color.WHITE, 0.55)
	if s.landed:  # it spreads, then dries from the ends
		var k := 1.0 - (s.life - s.t) / SPLAT
		var half := 2 + s.shape if k < 0.6 else 1
		_dot(at - Vector2i(half, 0), Vector2i(half * 2 + 1, 1), color)
		if k < 0.4:
			_dot(at + Vector2i(-half - 1, -1), Vector2i.ONE, glint)
			_dot(at + Vector2i(half + 1, -1), Vector2i.ONE, glint)
		return
	if s.shape == 0:
		_dot(at, Vector2i(1, 2), color)
		return
	var long := 3 + clampi(int(absf(s.vel.y) / 70.0), 0, 2)
	_dot(at + Vector2i(-1, 1 - long), Vector2i(3, long), color)
	_dot(at + Vector2i(0, -long), Vector2i.ONE, color)
	_dot(at + Vector2i(-1, 1 - long), Vector2i.ONE, glint)
	_dot(at + Vector2i(1, 0), Vector2i.ONE, color.darkened(0.3))


func _mote(s: Speck, k: float) -> void:
	if k > 0.7 and int(s.t * 14.0) % 2 == 0:
		return
	var at := _texel(s.at)
	var hot := color.lerp(Color.WHITE, 0.6)
	_dot(at, Vector2i(2, 2) if s.shape == 0 and k < 0.6 else Vector2i.ONE, hot if k < 0.5 else color)
	if s.shape > 0 and absf(k - 0.35) < 0.1:  # it twinkles once
		for d in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
			_dot(at + d, Vector2i.ONE, color)


func _puff(s: Speck, k: float) -> void:
	if _puffs == null:
		_puffs = _paint_puffs()
	var cell := Vector2(PUFF, PUFF)
	draw_texture_rect_region(_puffs, Rect2((Vector2(_texel(s.at)) - Vector2(PUFF / 2, PUFF / 2)) * TX, cell * TX),
		Rect2(Vector2(mini(int(k * PUFF_STEPS), PUFF_STEPS - 1), s.shape) * PUFF, cell), color.lightened(0.2))


## The first shape alone, for a CPUParticles2D that plays its steps.
static func puff_strip() -> Texture2D:
	if _puffs == null:
		_puffs = _paint_puffs()
	return ImageTexture.create_from_image(_puffs.get_image().get_region(Rect2i(0, 0, PUFF * PUFF_STEPS, PUFF)))


## The puffs, one row a shape and one column a step: a lumpy ball lit from above, that swells
## and then opens in holes, by ordered dither. Drawn once, tinted when used.
static func _paint_puffs() -> Texture2D:
	var img := Image.create(PUFF * PUFF_STEPS, PUFF * PUFF_SHAPES, false, Image.FORMAT_RGBA8)
	var rng := RandomNumberGenerator.new()
	rng.seed = 12
	for shape in PUFF_SHAPES:
		var lumps: Array[Vector3] = []  # x, y, share of the radius
		for i in 3:
			lumps.append(Vector3(rng.randf_range(-1.6, 1.6), rng.randf_range(-1.2, 1.2), rng.randf_range(0.6, 0.9)))
		for step in PUFF_STEPS:
			var r := lerpf(2.0, 5.0, sqrt(float(step) / (PUFF_STEPS - 1)))
			var gone := maxf(step - 1.5, 0.0) / (PUFF_STEPS - 1)
			for y in PUFF:
				for x in PUFF:
					var at := Vector2(x - PUFF / 2, y - PUFF / 2)
					var inside := lumps.any(func(l: Vector3) -> bool: return (at - Vector2(l.x, l.y) * r / 5.0).length() <= r * l.z)
					if not inside or Fx.bayer(x, y) < gone + 0.25 * gone * at.length() / r:
						continue
					var shade := 1.0 if at.y < -r * 0.3 else (0.58 if at.y > r * 0.35 else 0.8)
					img.set_pixel(step * PUFF + x, shape * PUFF + y, Color(shade, shade, shade))
	return ImageTexture.create_from_image(img)
