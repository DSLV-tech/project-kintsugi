class_name Fx
## Small shared visual helpers: the pixel-art light texture, what flies off things (SpeckFx) and flashes.

const BAYER := [0, 8, 2, 10, 12, 4, 14, 6, 3, 11, 1, 9, 15, 7, 13, 5]
const RAYS := [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1),
	Vector2i(1, 1), Vector2i(-1, 1), Vector2i(1, -1), Vector2i(-1, -1)]

static var _light_tex: Texture2D
static var _unlit: CanvasItemMaterial


static func light_texture() -> Texture2D:
	# Banded radial light with ordered dithering between the bands, the way pixel
	# art paints a glow, instead of a smooth gradient. Used for lights and glows.
	if _light_tex == null:
		const N := 64
		const BANDS := 5
		var img := Image.create(N, N, false, Image.FORMAT_RGBA8)
		for y in N:
			for x in N:
				var d := Vector2(x + 0.5 - N * 0.5, y + 0.5 - N * 0.5).length() / (N * 0.5)
				var v := clampf(1.0 - d, 0.0, 1.0)
				v = v * v * BANDS
				var level := floorf(v)
				if v - level > bayer(x, y):
					level += 1.0
				img.set_pixel(x, y, Color(1, 1, 1, clampf(level / BANDS, 0.0, 1.0)))
		_light_tex = ImageTexture.create_from_image(img)
	return _light_tex


static func make_light(color: Color, energy: float, scale: float) -> PointLight2D:
	var l := PointLight2D.new()
	l.texture = light_texture()
	l.color = color
	l.energy = energy
	l.texture_scale = scale
	return l


## For what is light itself: the room's dark is not on it.
static func unlit() -> CanvasItemMaterial:
	if _unlit == null:
		_unlit = CanvasItemMaterial.new()
		_unlit.light_mode = CanvasItemMaterial.LIGHT_MODE_UNSHADED
	return _unlit


## Sparks: metal, current, a blow that lands. `toward` is the way the blow was going.
static func burst(parent: Node, pos: Vector2, color: Color, amount: int, speed: float = 90.0, toward := Vector2.ZERO) -> void:
	SpeckFx.play(parent, pos, SpeckFx.Kind.SPARK, color, amount, speed, toward)


## Dust and chips: concrete, smoke, steam.
static func dust(parent: Node, pos: Vector2, amount: int, speed: float = 90.0, color := Palette.CONCRETE_TOP) -> void:
	SpeckFx.play(parent, pos, SpeckFx.Kind.DUST, color, amount, speed, Vector2.ZERO)


## Drops: water, acid, resin.
static func drops(parent: Node, pos: Vector2, color: Color, amount: int, speed: float = 60.0) -> void:
	SpeckFx.play(parent, pos, SpeckFx.Kind.DROP, color, amount, speed, Vector2.ZERO)


## Light that rises: whatever mends or gives.
static func motes(parent: Node, pos: Vector2, color: Color, amount: int, speed: float = 60.0) -> void:
	SpeckFx.play(parent, pos, SpeckFx.Kind.MOTE, color, amount, speed, Vector2.ZERO)


## Ordered dither, 0..1: how pixel art thins a shape out.
static func bayer(x: int, y: int) -> float:
	return (BAYER[posmod(y, 4) * 4 + posmod(x, 4)] + 0.5) / 16.0


## A flash with tapered rays, texels: long on the axes, short between them. `inner` opens its
## middle, so the rays let go and run out. `lean` makes the rays that way longer.
static func star(ci: CanvasItem, at: Vector2i, radius: int, inner: int, hot: Color, tint: Color, lean := 0) -> void:
	for i in 8:
		var d: Vector2i = RAYS[i]
		var straight := i < 4
		var reach := radius if straight else radius / 2 + 1
		if lean != 0 and straight and signi(d.x) == signi(lean):
			reach += absi(lean)
		for r in range(inner, reach + 1):
			var half := int((1.0 - float(r) / (reach + 1)) * (radius - inner) / radius * (radius / 4.0 + 1.0)) if straight else 0
			var c := hot if r < reach * 2 / 3 else tint
			for w in range(-half, half + 1):
				Art.texel(ci, at + d * r + Vector2i(d.y, d.x) * w, c if absi(w) < half or half == 0 else tint)
