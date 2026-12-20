class_name WaterFx
extends Node2D
## Falling water on a backdrop plate, from the Gemini water sheets:
##   "stream": "fx_stream" (4 looping frames of a pouring stream with foam at its
##             foot). The body is stacked from `from` down to `to_y`, the foot sits
##             where the water lands.
##   "drip":   a drop ("fx_splash" frame 0) hangs at `from`, falls with gravity to
##             `to_y`, then the splash plays (frames 1-5); it waits and repeats.
## Sprites are drawn at their texel size, never stretched.

const STREAM_FRAMES := 4
const SPLASH_FRAMES := 6
const FOOT := 8.0  # world px of the stream frame that is the splash at its foot

var kind := "drip"
var from := Vector2.ZERO
var to_y := 0.0
var width := 0.0  # stream: as wide as the mouth it pours from, in side-by-side strands

var _stream: Texture2D
var _pour: Texture2D  # fx_arc or fx_pour: a whole pour from one opening
var _splash: Texture2D
var _t := 0.0
var _phase := "hang"
var _timer := 0.0
var _y := 0.0
var _vy := 0.0
var _splash_t := -1.0
var _drop := Rect2i()
var _column: Node2D  # the pour's rows below the calm head, drawn by COLUMN_SHADER
var _column_rect := Rect2()
var _light := Color(0, 0, 0, 0)
var _glint := Color(0, 0, 0, 0)


func setup(k: String, a: Vector2, b_y: float, w := 0.0) -> WaterFx:
	kind = k
	width = w
	from = a.round()
	to_y = roundf(b_y)
	_timer = randf_range(0.3, 2.0)
	return self


func _ready() -> void:
	_stream = Art.tex("fx_stream")
	_pour = Art.tex(_sheet())
	_splash = Art.tex("fx_splash")
	if kind == "stream" and _pour:
		var mat := ShaderMaterial.new()
		mat.shader = COLUMN_SHADER
		var sh: Dictionary = SHEETS[_sheet()]
		var band: Vector2i = sh["band"]
		mat.set_shader_parameter("sheet", _pour)
		mat.set_shader_parameter("spans", _spans_texture(_pour))
		mat.set_shader_parameter("calm", sh["calm"])
		mat.set_shader_parameter("head", sh["head"])
		mat.set_shader_parameter("band_start", band.x)
		mat.set_shader_parameter("band_len", band.y - band.x)
		mat.set_shader_parameter("thin", POUR_THIN)
		_column = Node2D.new()
		_column.material = mat
		_column.show_behind_parent = true  # under the droplets, like the rows it replaces
		_column.draw.connect(func() -> void: _column.draw_rect(_column_rect, Color.WHITE))
		add_child(_column)


func _process(delta: float) -> void:
	_t += delta
	if kind == "stream":
		_update_droplets(delta)
	if kind == "drip":
		match _phase:
			"hang":
				_timer -= delta
				if _timer <= 0.0:
					_phase = "fall"
					_y = from.y - 1.0
					_vy = 0.0
			"fall":
				_vy += 320.0 * delta
				_y += _vy * delta
				if _y + _drop_rect().size.y / Art.SCALE >= to_y:
					_phase = "hang"
					_timer = randf_range(1.4, 3.2)
					_splash_t = 0.0
		if _splash_t >= 0.0:
			_splash_t += delta
			if _splash_t > 0.45:
				_splash_t = -1.0
	queue_redraw()


func _draw() -> void:
	if kind == "stream":
		_draw_stream()
	else:
		_draw_drip()


## A stream wider than one painted strand is drawn as several strands across
## `width`, each with its own frame and joins, so the sheet of water ripples.
const STRAND := 3.0  # px between strand centres


func _draw_stream() -> void:
	if _pour:
		_draw_pour()
		return
	if _stream == null:
		return
	var n := maxi(1, roundi(width / STRAND))
	for i in n:
		var x := from.x + (i - (n - 1) * 0.5) * STRAND
		_draw_strand(x, i)


## Whole-pour sheets, 4 frames each, every frame one painted pour:
##   "fx_arc":  the jet leaving a side outlet, curving and falling (elbow pipes);
##   "fx_pour": a straight column from a downward mouth (fallback).
## Per sheet, in texels of the processed frame: `anchor`, the point that sits on
## the pipe's opening; `head`, the rows drawn once below it; `band`, the rows that
## repeat and scroll down between head and foot (cut at the two rows that match
## best across all frames, measured on the sheet, so repeats join without a seam);
## `calm`, the rows drawn untouched (the jet still running sideways);
## `foot`, the first row of the foam drawn where the water lands; `fall_x`, the
## falling stream's centre column.
const SHEETS := {
	"fx_arc": {"anchor": Vector2(1, 10), "calm": 24, "head": 96, "band": Vector2i(96, 144), "foot": 158, "fall_x": 46},
	"fx_pour": {"anchor": Vector2(32, 0), "calm": 0, "head": 13, "band": Vector2i(26, 92), "foot": 122, "fall_x": 32},
}
const SHEET_FRAMES := 4
const POUR_SPEED := 70.0  # px/s the water runs down
const POUR_FPS := 6.0


static func _sheet() -> String:
	return "fx_arc" if Art.tex("fx_arc") else "fx_pour"


## How far right of the opening the falling stream is, in world px.
static func arc_fall_dx() -> float:
	var sh: Dictionary = SHEETS[_sheet()]
	return (float(sh["fall_x"]) - sh["anchor"].x) / Art.SCALE


func _draw_pour() -> void:
	var name := _sheet()
	var tex := Art.tex(name)
	var sh: Dictionary = SHEETS[name]
	var cw := tex.get_width() / float(SHEET_FRAMES)
	var ch := tex.get_height()
	var sx := cw * (int(_t * POUR_FPS) % SHEET_FRAMES)
	var w := cw / Art.SCALE
	var origin: Vector2 = from - sh["anchor"] / Art.SCALE
	var head: int = sh["head"]
	var band: Vector2i = sh["band"]
	var foot: int = sh["foot"]
	var foot_h := (ch - foot) / Art.SCALE
	var f := int(_t * POUR_FPS) % SHEET_FRAMES
	var scroll := int(_t * POUR_SPEED * Art.SCALE)
	# Head, on the opening: whole while the jet runs sideways.
	var calm: int = sh["calm"]
	_blit(tex, Rect2(origin, Vector2(w, calm / Art.SCALE)), Rect2(sx, 0, cw, calm))
	# Below it, the shader draws the rest of the head row by row, the ripple
	# fading in down the bend, then the body: texel rows of the band, scrolled
	# with the flow, the column thinning as it speeds up and each edge losing
	# 0-2 texels by a pattern that runs down with the water.
	var n_band := band.y - band.x
	var top := y_after_head(origin, head)
	var rows := maxi(0, roundi((to_y - foot_h - top) * Art.SCALE))
	var rect := Rect2(origin + Vector2(0, calm / Art.SCALE), Vector2(cw, head - calm + rows) / Art.SCALE)
	var mat := _column.material as ShaderMaterial
	if rect != _column_rect:
		_column_rect = rect
		mat.set_shader_parameter("size", Vector2(cw, head - calm + rows))
		mat.set_shader_parameter("rows", rows)
		_column.queue_redraw()
	mat.set_shader_parameter("frame", f)
	mat.set_shader_parameter("frame_x", int(sx))
	mat.set_shader_parameter("band_row", n_band - scroll % n_band)
	mat.set_shader_parameter("scroll", scroll)
	_draw_droplets()
	# Foot, where the water lands.
	_blit(tex, Rect2(Vector2(origin.x, to_y - foot_h), Vector2(w, foot_h)), Rect2(sx, foot, cw, ch - foot))


const POUR_THIN := 0.18  # share of the width each side loses by the foot
const COLUMN_SHADER := preload("res://shaders/pour_column.gdshader")


static func y_after_head(origin: Vector2, head: int) -> float:
	return origin.y + head / Art.SCALE


## Per sheet, the first and last opaque column of every texel row of every
## frame (relative to the frame), for COLUMN_SHADER: x is the row, y the frame,
## red the first column and green the last + 1 (0 when the row is empty), /255.
## Read once per sheet, shared by all.
static var _spans_by_sheet := {}


static func _spans_texture(tex: Texture2D) -> ImageTexture:
	if _spans_by_sheet.has(tex):
		return _spans_by_sheet[tex]
	var img := tex.get_image()
	var cw := img.get_width() / SHEET_FRAMES
	assert(cw <= 255, "spans are stored in 8 bits")
	var spans := Image.create(img.get_height(), SHEET_FRAMES, false, Image.FORMAT_RG8)
	for f in SHEET_FRAMES:
		for y in img.get_height():
			var used := img.get_region(Rect2i(f * cw, y, cw, 1)).get_used_rect()
			if used.has_area():
				spans.set_pixel(y, f, Color8(used.position.x, used.end.x, 0))
	var t := ImageTexture.create_from_image(spans)
	_spans_by_sheet[tex] = t
	return t


## Droplets: a few break off the sides of the falling column and some bounce
## up from where it lands. Single texel-grid pixels in the jet's own light tone.
const DROPLET_RATE := 34.0  # per second
const DROPLET_GRAVITY := 320.0
var _drops: Array = []  # [pos, vel, size]
var _drop_clock := 0.0


func _update_droplets(delta: float) -> void:
	if not _pour:
		return
	var sh: Dictionary = SHEETS[_sheet()]
	var fall_x := from.x + arc_fall_dx()
	var top := y_after_head(from - sh["anchor"] / Art.SCALE, sh["head"])
	_drop_clock += delta * DROPLET_RATE
	while _drop_clock >= 1.0:
		_drop_clock -= 1.0
		var side := -1.0 if randf() < 0.5 else 1.0
		if randf() < 0.4:
			# Off the side of the column, drifting out as it falls.
			var y := randf_range(top, to_y - 10.0)
			_drops.append([Vector2(fall_x + side * randf_range(3, 5), y),
				Vector2(side * randf_range(6, 16), POUR_SPEED * 0.9), randi() % 2])
		else:
			# Thrown up where it lands, higher and wider.
			_drops.append([Vector2(fall_x + side * randf_range(0, 4), to_y - 2.0),
				Vector2(side * randf_range(10, 40), -randf_range(45, 110)), randi() % 3])
	for d in _drops:
		d[1].y += DROPLET_GRAVITY * delta
		d[0] += d[1] * delta
	_drops = _drops.filter(func(d: Array) -> bool: return d[0].y < to_y)


## Size 0: a 1 px fleck; 1: a 1x2 px drop; 2: a round 2x2 px blob with a glint.
func _draw_droplets() -> void:
	if _light.a == 0.0:
		_light = _tone(0.72)
		_glint = _tone(0.92)
	var px := 1.0 / Art.SCALE  # one texel
	for d in _drops:
		var p: Vector2 = (d[0] * Art.SCALE).round() / Art.SCALE
		match d[2]:
			0:
				draw_rect(Rect2(p, Vector2(2, 2) * px), _glint)
			1:
				draw_rect(Rect2(p, Vector2(2, 4) * px), _light)
				draw_rect(Rect2(p, Vector2(2, 2) * px), _glint)
			_:
				# 4x4 texels with the corners off, so it reads round.
				draw_rect(Rect2(p + Vector2(1, 0) * px, Vector2(2, 4) * px), _light)
				draw_rect(Rect2(p + Vector2(0, 1) * px, Vector2(4, 2) * px), _light)
				draw_rect(Rect2(p + Vector2(1, 1) * px, Vector2(1, 1) * px), _glint)


## A tone of the jet at a brightness quantile (0 = darkest opaque texel).
static var _tones := {}  # by sheet and quantile: the same for every jet


static func _tone(q: float) -> Color:
	var key := "%s %s" % [_sheet(), q]
	if not _tones.has(key):
		_tones[key] = _find_tone(q)
	return _tones[key]


static func _find_tone(q: float) -> Color:
	var img := Art.tex(_sheet()).get_image()
	var cols: Array[Color] = []
	for y in range(0, img.get_height(), 3):
		for x in range(0, img.get_width() / SHEET_FRAMES, 2):
			var c := img.get_pixel(x, y)
			if c.a >= 0.5:
				cols.append(c)
	if cols.is_empty():
		return Color(0.6, 0.85, 0.85)
	cols.sort_custom(func(a: Color, b: Color) -> bool: return a.get_luminance() < b.get_luminance())
	var c := cols[mini(cols.size() - 1, int(q * cols.size()))]
	c.a = 1.0
	return c


func _draw_strand(cx: float, i: int) -> void:
	var cell := Vector2(_stream.get_width() / float(STREAM_FRAMES), _stream.get_height())
	var w := cell.x / Art.SCALE
	var full := cell.y / Art.SCALE
	var body := full - FOOT
	var f := (int(_t * 10.0) + i * 3) % STREAM_FRAMES
	var sx := cell.x * f
	var foot_y := to_y - FOOT
	var y := from.y
	# Body, stacked; each piece starts a little lower in the frame so joins vary.
	var off := fmod(i * 7.0, body * 0.5)
	while y < foot_y:
		var h := minf(body - off, foot_y - y)
		_blit(_stream, Rect2(Vector2(cx - w * 0.5, y), Vector2(w, h)), Rect2(sx, off * Art.SCALE, cell.x, h * Art.SCALE))
		y += h
		off = fmod(off + 13.0, body * 0.5)
	# Foot: the splash painted at the bottom of the frame.
	var top := maxf(foot_y, from.y)
	var fh := to_y - top
	_blit(_stream, Rect2(Vector2(cx - w * 0.5, top), Vector2(w, fh)),
		Rect2(sx, (full - fh) * Art.SCALE, cell.x, fh * Art.SCALE))


## The drop gathers at the nozzle (revealed from its top down, as if pushed
## out), lets go from that same spot and falls with gravity; its top is at `_y`.
const DROP_FORM := 0.7  # s the drop takes to gather before it falls


func _draw_drip() -> void:
	if _splash == null:
		return
	var drop := _drop_rect()
	if _phase == "hang" and _timer < DROP_FORM:
		var k := roundi((1.0 - _timer / DROP_FORM) * drop.size.y)
		_draw_drop(drop, from.y - 1.0, k)
	elif _phase == "fall":
		_draw_drop(drop, _y, drop.size.y)
	if _splash_t >= 0.0:
		_splash_frame(1 + mini(int(_splash_t * 11.0), SPLASH_FRAMES - 2), Vector2(from.x, to_y))


## The drop's opaque box in frame 0 of the splash sheet, in texels.
func _drop_rect() -> Rect2i:
	if _drop.has_area():
		return _drop
	var img := _splash.get_image()
	var cw := img.get_width() / SPLASH_FRAMES
	_drop = img.get_region(Rect2i(0, 0, cw, img.get_height())).get_used_rect()
	return _drop


func _draw_drop(drop: Rect2i, top: float, rows: int) -> void:
	if rows <= 0:
		return
	var size := Vector2(drop.size.x, rows) / Art.SCALE
	_blit(_splash, Rect2(Vector2(from.x - size.x * 0.5, top), size),
		Rect2(drop.position.x, drop.position.y, drop.size.x, rows))


func _splash_frame(i: int, feet: Vector2) -> void:
	var cell := Vector2(_splash.get_width() / float(SPLASH_FRAMES), _splash.get_height())
	var size := cell / Art.SCALE
	_blit(_splash, Rect2(feet - Vector2(size.x * 0.5, size.y), size), Rect2(cell.x * i, 0, cell.x, cell.y))


func _blit(tex: Texture2D, dst: Rect2, src: Rect2) -> void:
	if dst.size.y <= 0.0:
		return
	dst.position = (dst.position * Art.SCALE).round() / Art.SCALE  # on the texel grid
	draw_texture_rect_region(tex, dst, src)
