class_name Leak
extends Node2D
## A leaking pipe hung from the ceiling, part of the level (it scrolls with the
## tiles, not with the parallax plate), with its water coming out of its opening:
##   "stream": the Gemini "pipe_elbow" sprite, whose outlet points right; the
##             "fx_arc" jet leaves it sideways, curves and falls.
##   "drip":   the Gemini "pipe_drip" sprite, dripping WaterFx drops from its nozzle.
## The origin is where the pipe meets the ceiling. `reach` is how far down the
## pipe must go: a longer pipe repeats one plain texel row of its shaft, so it
## stays crisp. `land` is where the water lands, below the origin, at the column
## fall_dx() away; the room measures both from the tiles.

const ART := {"stream": "pipe_elbow", "drip": "pipe_drip"}
## Texel row of plain shaft (fraction of the sprite height) repeated to lengthen it.
const SHAFT := {"stream": 0.3, "drip": 0.2}
## Where the opening is searched for: the band of the sprite on that side.
const OUTLET := {"stream": Vector2.RIGHT, "drip": Vector2.DOWN}
const BAND := 0.3
const HOLE_DARK := 0.16  # texels darker than this (luminance) are the hole
const HOLE_SHADOW := 0.24  # the hole's inner shading, cut out with it

var kind := "drip"
var reach := 0.0
var land := 64.0

var _tex: Texture2D
var _extra := 0  # texel rows added to the shaft
var _rim: Texture2D  # the far half of the outlet's rim, drawn over the water
var _rim_src := Rect2i()


func _ready() -> void:
	_tex = Art.tex(ART[kind])
	_extra = maxi(0, roundi((reach - pipe_height(kind)) * Art.SCALE))
	var hole := outlet(kind)
	hole.position.y += _extra / Art.SCALE
	var water := WaterFx.new()
	if kind == "stream":
		# The jet comes out of the opening toward us: it is drawn over the pipe, so
		# it runs out over the rim's near (right) lip, and the far (left) half of
		# the rim is drawn again on top of it, so the water starts inside the ring.
		# The hole itself is painted as the water inside the pipe.
		if not _opened.has(_tex):
			_opened[_tex] = _open_hole(_tex)
		var opened: Array = _opened[_tex]
		_tex = opened[0]
		_rim = opened[1]
		_rim_src = opened[2]
		water.setup(kind, Vector2(hole.position.x, hole.get_center().y).round(), land)
		add_child(water)
		var rim := Node2D.new()
		rim.draw.connect(func() -> void:
			rim.draw_texture_rect_region(_rim, Rect2(_rim_dst(), Vector2(_rim_src.size) / Art.SCALE), _rim_src))
		add_child(rim)
	else:
		water.setup(kind, hole.get_center().round(), land)
		add_child(water)


## Where the rim overlay goes: the pipe's own placement of those texel rows
## (below the repeated shaft row, so shifted down by the added rows).
func _rim_dst() -> Vector2:
	var left := roundf(-_tex.get_width() / Art.SCALE * 0.5)
	return Vector2(left + _rim_src.position.x / Art.SCALE, (_rim_src.position.y + _extra) / Art.SCALE)


## The same for every pipe of a sprite, so read once per sprite: [the opened
## sprite, the rim texture, the rim's source rect], see _open_hole().
static var _opened := {}


## A copy of the pipe sprite with its dark hole painted as water: the core texels
## (see outlet()) and the shading around them, up to the lit rim. Also returns
## a texture of the rim texels around the hole's left half, and their box.
static func _open_hole(tex: Texture2D) -> Array:
	var img := tex.get_image()
	var core := _hole_core(img, OUTLET["stream"])
	# Flood from the core through the dark and shadow texels inside the hole's
	# box, so the inner shading goes too; the lit rim stops the fill.
	var bounds := Rect2i()
	for p: Vector2i in core:
		bounds = bounds.merge(Rect2i(p, Vector2i.ONE)) if bounds.has_area() else Rect2i(p, Vector2i.ONE)
	bounds = bounds.grow(2)
	var clear := {}
	var todo: Array[Vector2i] = core.duplicate()
	while not todo.is_empty():
		var q: Vector2i = todo.pop_back()
		if clear.has(q) or not bounds.has_point(q):
			continue
		var c := img.get_pixelv(q)
		if c.a < 0.5 or c.get_luminance() >= HOLE_SHADOW:
			continue
		clear[q] = true
		todo.append_array([q + Vector2i.LEFT, q + Vector2i.RIGHT, q + Vector2i.UP, q + Vector2i.DOWN])
	# Filled with the jet's own deep tones, not cut out: water inside the pipe,
	# darker under the rim's shadow at the top, and no wall showing through.
	var deep := _water_tones()
	for q: Vector2i in clear:
		var top := q.y < bounds.position.y + bounds.size.y / 3
		img.set_pixelv(q, deep[0] if top else deep[1])
	# The hole sits near the sprite's left edge: keep the rim box inside the image.
	var near := bounds.grow(3).intersection(Rect2i(Vector2i.ZERO, img.get_size()))
	var rim_src := Rect2i(near.position, Vector2i(bounds.get_center().x - near.position.x, near.size.y))
	var rim := Image.create(img.get_width(), img.get_height(), false, Image.FORMAT_RGBA8)
	for y in range(rim_src.position.y, rim_src.end.y):
		for x in range(rim_src.position.x, rim_src.end.x):
			if not clear.has(Vector2i(x, y)):
				rim.set_pixel(x, y, img.get_pixel(x, y))
	return [ImageTexture.create_from_image(img), ImageTexture.create_from_image(rim), rim_src]


## Two dark tones of the jet (10th and 30th percentile by luminance).
static func _water_tones() -> Array[Color]:
	var tones: Array[Color] = [Color(0.06, 0.12, 0.13), Color(0.1, 0.2, 0.21)]
	var tex := Art.tex("fx_arc")
	if tex == null:
		return tones
	var img := tex.get_image()
	var cols: Array[Color] = []
	for y in range(0, img.get_height(), 2):
		for x in range(0, img.get_width() / 4, 2):
			var c := img.get_pixel(x, y)
			if c.a > 0.0:
				cols.append(c)
	if cols.size() < 10:
		return tones
	cols.sort_custom(func(a: Color, b: Color) -> bool: return a.get_luminance() < b.get_luminance())
	var a := cols[cols.size() / 10]
	var b := cols[cols.size() * 3 / 10]
	a.a = 1.0
	b.a = 1.0
	return [a, b]


func _draw() -> void:
	if _tex == null:
		return
	var h := _tex.get_height()
	var split := int(h * SHAFT[kind])
	var left := roundf(-_tex.get_width() / Art.SCALE * 0.5)
	# Above the shaft row, the repeated row, then the rest down to the outlet.
	_rows(0, split, left, 0)
	for i in _extra:
		_rows(split, 1, left, split + i)
	_rows(split, h - split, left, split + _extra)


func _rows(src_y: int, count: int, left: float, dst_y: int) -> void:
	var w := float(_tex.get_width())
	draw_texture_rect_region(_tex, Rect2(Vector2(left, dst_y / Art.SCALE), Vector2(w, count) / Art.SCALE),
		Rect2(0, src_y, w, count))


static func pipe_height(k: String) -> float:
	var tex := Art.tex(ART[k])
	return tex.get_height() / Art.SCALE if tex else 0.0


## How far right of the origin the water comes down (and lands).
static func fall_dx(k: String) -> float:
	var hole := outlet(k)
	return hole.position.x + WaterFx.arc_fall_dx() if k == "stream" else hole.get_center().x


## The opening in world px relative to the origin (before the shaft is
## lengthened): the box of the dark hole painted in the band on the outlet side.
## Only texels whose whole 3x3 neighbourhood is dark count, so the 1-2 texel dark
## outlines around every part of the sprite are left out.
static var _outlets := {}  # by kind: the scan is the same every time


static func outlet(k: String) -> Rect2:
	if not _outlets.has(k):
		_outlets[k] = _find_outlet(k)
	return _outlets[k]


static func _find_outlet(k: String) -> Rect2:
	var tex := Art.tex(ART[k])
	if tex == null:
		return Rect2(-1, 0, 2, 1)
	var img := tex.get_image()
	var w := img.get_width()
	var h := img.get_height()
	var box := Rect2i()
	var found := false
	for p: Vector2i in _hole_core(img, OUTLET[k]):
		var r := Rect2i(p, Vector2i.ONE)
		box = box.merge(r) if found else r
		found = true
	if found:
		box = box.grow(1)
	else:
		box = _lowest_tip(img)
	var px := Rect2(Vector2(box.position) - Vector2(w * 0.5, 0), Vector2(box.size))
	return Rect2(px.position / Art.SCALE, px.size / Art.SCALE)


## Texels in the band on the outlet side whose whole 3x3 neighbourhood is dark:
## the inside of the hole, without the 1-2 texel outlines around the sprite.
static func _hole_core(img: Image, side: Vector2) -> Array[Vector2i]:
	var w := img.get_width()
	var h := img.get_height()
	var x0 := int(w * (1.0 - BAND)) if side == Vector2.RIGHT else 1
	var y0 := int(h * (1.0 - BAND)) if side == Vector2.DOWN else 1
	var out: Array[Vector2i] = []
	for y in range(maxi(1, y0), h - 1):
		for x in range(maxi(1, x0), w - 1):
			var core := true
			for dy in range(-1, 2):
				for dx in range(-1, 2):
					var c := img.get_pixel(x + dx, y + dy)
					if c.a < 0.5 or c.get_luminance() >= HOLE_DARK:
						core = false
			if core:
				out.append(Vector2i(x, y))
	return out


## No painted hole (a plain nozzle): the opaque texels of the sprite's lowest
## row, where a drop gathers.
static func _lowest_tip(img: Image) -> Rect2i:
	for y in range(img.get_height() - 1, -1, -1):
		var x0 := -1
		var x1 := -1
		for x in img.get_width():
			if img.get_pixel(x, y).a >= 0.5:
				if x0 < 0:
					x0 = x
				x1 = x
		if x0 >= 0:
			return Rect2i(x0, y, x1 - x0 + 1, 1)
	return Rect2i(img.get_width() / 2 - 2, img.get_height() - 2, 4, 2)
