class_name TitleLogo
extends Control
## The KINTSUGI logotype, made the way the hero is: chamfered capitals glazed like
## ceramic, broken along one crack and joined with gold. Built once into images at
## one view pixel per texel: the two shards (each with its outline, bevel and
## shadow) and the seam. On assemble() the shards of each letter come together,
## the crack shows dark, then the gold runs into it from left to right; after that
## a glint runs along the seam now and then. The gold is only where the glaze was
## broken: inside the letters, never across the gaps.

const WORD := "KINTSUGI"
const CAP := 44  ## letter height, px
const TRACK := 7  ## space between letters (room for both outlines and the shadow)
const PAD := 3  ## around the letters, for the outline and the shadow
const SEED := 1905
## Each letter: its width, then shapes in px, y down from the top of the letter. A
## shape of 4 numbers is a rectangle (x0, y0, x1, y1), more is a polygon; "cut"
## shapes take ink away (the chamfered corners).
const GLYPHS := {
	"K": {"w": 34, "ink": [[0, 0, 9, 44], [9, 16, 22, 0, 34, 0, 9, 31], [16, 20, 34, 44, 22, 44, 9, 27]]},
	"I": {"w": 9, "ink": [[0, 0, 9, 44]]},
	"N": {"w": 34, "ink": [[0, 0, 9, 44], [25, 0, 34, 44], [0, 0, 11, 0, 34, 44, 23, 44]]},
	"T": {"w": 35, "ink": [[0, 0, 35, 9], [13, 0, 22, 44]]},
	"S": {"w": 32, "ink": [[0, 0, 32, 9], [0, 0, 9, 26], [0, 17, 32, 26], [23, 17, 32, 44], [0, 35, 32, 44]],
		"cut": [[0, 0, 7, 0, 0, 7], [0, 26, 0, 19, 7, 26], [32, 17, 25, 17, 32, 24], [32, 44, 25, 44, 32, 37]]},
	"U": {"w": 34, "ink": [[0, 0, 9, 44], [25, 0, 34, 44], [0, 35, 34, 44]],
		"cut": [[0, 44, 0, 37, 7, 44], [34, 44, 27, 44, 34, 37]]},
	"G": {"w": 34, "ink": [[0, 0, 34, 9], [0, 0, 9, 44], [0, 35, 34, 44], [25, 21, 34, 44], [17, 21, 34, 29]],
		"cut": [[0, 0, 7, 0, 0, 7], [0, 44, 0, 37, 7, 44], [34, 44, 27, 44, 34, 37]]},
}
## Glaze, light to dark, and the dark outline.
const HI := Color("eef3ee")
const HI_SIDE := Color("dde5df")
const BASE := Color("c9d1cb")
const SHADE := Color("7d8a83")
const SHADE_DARK := Color("56625c")
const OUTLINE := Color("0b100f")
const SHADOW := Color(0, 0, 0, 0.55)

## Timeline of assemble(), s.
const JOIN_AT := 0.2
const JOIN_TIME := 0.7
const STAGGER := 0.06  ## between one letter and the next
const GOLD_AT := 1.5
const GOLD_TIME := 0.9
const GLINT_EVERY := 5.0
const GLINT_TIME := 0.8

static var _built: Dictionary = {}  ## the images, made once per run

var _t := 999.0  ## since assemble(): starts whole
var _upper: Texture2D
var _lower: Texture2D
var _seam: Texture2D
var _hot: Texture2D
var _letters: Array[Vector2i] = []  ## each letter's columns in the images: from, to
var _from: Array[Vector2] = []  ## where each shard starts: upper, lower, per letter
var _gold_sounded := false


func _ready() -> void:
	var b := build()
	_upper = ImageTexture.create_from_image(b["upper"])
	_lower = ImageTexture.create_from_image(b["lower"])
	_seam = ImageTexture.create_from_image(b["seam"])
	_hot = ImageTexture.create_from_image(b["hot"])
	_letters = b["letters"]
	size = Vector2(b["upper"].get_size())
	var rng := RandomNumberGenerator.new()
	rng.seed = SEED
	for i in _letters.size():
		_from.append(Vector2(rng.randi_range(-4, 4), -rng.randi_range(8, 14)))
		_from.append(Vector2(rng.randi_range(-4, 4), rng.randi_range(8, 14)))


## Breaks the word and puts it back together (see the class doc).
func assemble() -> void:
	_t = 0.0
	_gold_sounded = false


## Whole at once, without the scene.
func finish() -> void:
	_t = maxf(_t, GOLD_AT + GOLD_TIME)


## Whether the gold has run all along the seam.
func whole() -> bool:
	return _t >= GOLD_AT + GOLD_TIME


func _process(delta: float) -> void:
	_t += delta
	if not _gold_sounded and _t >= GOLD_AT and _t < GOLD_AT + GOLD_TIME:
		_gold_sounded = true
		Sfx.play("repair", 0.0)
	queue_redraw()


func _draw() -> void:
	var h := size.y
	for i in _letters.size():
		var cols := _letters[i]
		var k := clampf((_t - JOIN_AT - i * STAGGER) / JOIN_TIME, 0.0, 1.0)
		var away := pow(1.0 - k, 3.0)
		for half in 2:
			var tex := _upper if half == 0 else _lower
			var at := (_from[i * 2 + half] * away).round()
			var src := Rect2(cols.x, 0, cols.y - cols.x, h)
			draw_texture_rect_region(tex, Rect2(at + Vector2(cols.x, 0), src.size), src)
	var gold := clampf((_t - GOLD_AT) / GOLD_TIME, 0.0, 1.0)
	if gold <= 0.0:
		return
	var w := roundf(size.x * gold)
	var glow := Color(1, 1, 1).lerp(Color(1.12, 1.08, 1.0), 0.5 + 0.5 * sin(_t * 2.4))
	draw_texture_rect_region(_seam, Rect2(0, 0, w, h), Rect2(0, 0, w, h), glow)
	if gold < 1.0:  # the molten front
		_draw_hot(w - 4.0, 5.0)
	else:
		var g := fmod(_t - GOLD_AT - GOLD_TIME, GLINT_EVERY) / GLINT_TIME
		if g < 1.0:
			_draw_hot(roundf(lerpf(-8.0, size.x, g)), 8.0)


func _draw_hot(x: float, w: float) -> void:
	var a := maxf(x, 0.0)
	var b := minf(x + w, size.x)
	if b > a:
		draw_texture_rect_region(_hot, Rect2(a, 0, b - a, size.y), Rect2(a, 0, b - a, size.y))


# --- The images -----------------------------------------------------------------------

static func build() -> Dictionary:
	if not _built.is_empty():
		return _built
	# The word's ink, in image pixels.
	var word_w := 0
	for c in WORD:
		word_w += GLYPHS[c]["w"] + TRACK
	word_w -= TRACK
	var iw := word_w + PAD * 2 + 1
	var ih := CAP + PAD * 2 + 2
	var ink := PackedByteArray()
	ink.resize(iw * ih)
	var letters: Array[Vector2i] = []
	var x0 := 0
	for c in WORD:
		var g: Dictionary = GLYPHS[c]
		_stamp(ink, iw, x0 + PAD, PAD, g)
		letters.append(Vector2i(x0, x0 + g["w"] + PAD * 2 + 1))
		x0 += g["w"] + TRACK
	# The crack: short runs flat, at 45 degrees or steeper, two pixels thick (the
	# seam). Its rows stay clear of the top and bottom bars.
	var rng := RandomNumberGenerator.new()
	rng.seed = SEED
	var crack := PackedInt32Array()
	crack.resize(iw)
	var y := PAD + 14
	var target := y
	var run := 0
	for x in iw:
		if run <= 0:
			target = PAD + rng.randi_range(10, 31)
			run = rng.randi_range(2, 9)
		run -= 1
		var step := signi(target - y)
		if absi(target - y) > 3 and rng.randf() < 0.35:
			step *= 2
		y += step
		crack[x] = y
	# The seam (the main crack, and a few short branches off it, one pixel thick).
	var seam := PackedByteArray()
	seam.resize(iw * ih)
	for x in iw:
		for dy in 2:
			var i := (crack[x] + dy) * iw + x
			if ink[i]:
				seam[i] = 2 - dy  # 2 the upper row, 1 the lower
	for b in 6:
		var bx := rng.randi_range(PAD + 12, iw - PAD - 12)
		var by := crack[bx] + 1
		var down := rng.randf() < 0.5
		var dir := 1 if rng.randf() < 0.5 else -1
		for step in rng.randi_range(8, 16):
			by += 1 if down else -1
			if rng.randf() < 0.5:
				bx += dir
			if by < 0 or by >= ih or bx < 0 or bx >= iw:
				break
			var i := by * iw + bx
			if ink[i] and not seam[i]:
				seam[i] = 3
	# The shards: the ink above the seam and below it.
	var upper := PackedByteArray()
	var lower := PackedByteArray()
	upper.resize(iw * ih)
	lower.resize(iw * ih)
	for yy in ih:
		for x in iw:
			var i := yy * iw + x
			if ink[i] and seam[i] != 1 and seam[i] != 2:
				if yy < crack[x]:
					upper[i] = 1
				else:
					lower[i] = 1
	_built = {
		"upper": _shard(upper, iw, ih),
		"lower": _shard(lower, iw, ih),
		"seam": _gold(seam, iw, ih, false),
		"hot": _gold(seam, iw, ih, true),
		"letters": letters,
	}
	return _built


static func _stamp(ink: PackedByteArray, iw: int, ox: int, oy: int, g: Dictionary) -> void:
	var rects: Array[Rect2] = []
	var polys: Array[PackedVector2Array] = []
	var cuts: Array[PackedVector2Array] = []
	for s: Array in g["ink"]:
		if s.size() == 4:
			rects.append(Rect2(s[0], s[1], s[2] - s[0], s[3] - s[1]))
		else:
			polys.append(_poly(s))
	for s: Array in g.get("cut", []):
		cuts.append(_poly(s))
	for y in CAP:
		for x in int(g["w"]):
			var p := Vector2(x + 0.5, y + 0.5)
			var hit := false
			for r in rects:
				if r.has_point(p):
					hit = true
					break
			if not hit:
				for poly in polys:
					if Geometry2D.is_point_in_polygon(p, poly):
						hit = true
						break
			for poly in cuts:
				if hit and Geometry2D.is_point_in_polygon(p, poly):
					hit = false
			if hit:
				ink[(oy + y) * iw + ox + x] = 1


static func _poly(s: Array) -> PackedVector2Array:
	var poly := PackedVector2Array()
	for i in range(0, s.size(), 2):
		poly.append(Vector2(s[i], s[i + 1]))
	return poly


## One shard: shadow, then outline, then the glaze with its bevel. The ink keeps
## PAD pixels clear of the image's edges, so its neighbours need no bounds checks.
static func _shard(m: PackedByteArray, iw: int, ih: int) -> Image:
	var near := PackedByteArray()  # ink, or next to it (the outline)
	near.resize(iw * ih)
	for y in range(1, ih - 1):
		for x in range(1, iw - 1):
			if m[y * iw + x]:
				for dy in range(-1, 2):
					for dx in range(-1, 2):
						near[(y + dy) * iw + x + dx] = 1
	var data := PackedByteArray()
	data.resize(iw * ih * 4)
	for y in ih:
		for x in iw:
			var i := y * iw + x
			var c := Color.TRANSPARENT
			if m[i]:
				c = BASE
				if not m[i - iw]:
					c = HI
				elif not m[i + iw]:
					c = SHADE_DARK
				elif not m[i + iw * 2]:
					c = SHADE
				elif not m[i - 1]:
					c = HI_SIDE
				elif not m[i + 1]:
					c = SHADE
			elif near[i]:
				c = OUTLINE
			elif x >= 1 and y >= 2 and near[i - iw * 2 - 1]:
				c = SHADOW
			else:
				continue
			data[i * 4] = c.r8
			data[i * 4 + 1] = c.g8
			data[i * 4 + 2] = c.b8
			data[i * 4 + 3] = c.a8
	return Image.create_from_data(iw, ih, false, Image.FORMAT_RGBA8, data)


## The seam in gold (upper row bright, lower row darker, branches plain), or all
## of it white-hot for the glint and the molten front.
static func _gold(seam: PackedByteArray, iw: int, ih: int, hot: bool) -> Image:
	var img := Image.create(iw, ih, false, Image.FORMAT_RGBA8)
	var colors := [Color.TRANSPARENT, Palette.AMBER, Palette.GOLD, Palette.GOLD]
	if hot:
		colors = [Color.TRANSPARENT, Palette.GOLD_HOT, Color("fff6dc"), Palette.GOLD_HOT]
	for y in ih:
		for x in iw:
			var s := seam[y * iw + x]
			if s:
				img.set_pixel(x, y, colors[s])
	return img
