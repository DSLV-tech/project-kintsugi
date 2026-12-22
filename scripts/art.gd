class_name Art
## Painted art processed by tools/process_gemini.py into assets/art/.
## Authored at SCALE texels per world unit and drawn with the project's nearest
## filter, so each texel stays a square pixel at the canvas_items render size. Missing files return null and
## callers fall back to the procedural sprites, so the game runs without them.

const SCALE := 2.0
## Characters are drawn larger than their hitboxes (feet stay on the ground),
## so they read at the camera's distance like in hand-drawn metroidvanias.
const CHARACTER := 1.0  # characters are baked at on-screen size
## How far a standing sprite's feet sink below its body's bottom: the floor tiles
## are painted with a dark lip on top, and feet set on the very edge read as floating.
const FLOOR_SINK := 3.0
const DIR := "res://assets/art/%s.png"

static var _cache := {}


static func tex(name: String) -> Texture2D:
	if not _cache.has(name):
		var path := DIR % name
		_cache[name] = load(path) if ResourceLoader.exists(path) else null
	return _cache[name]


## Draws frame `index` of a strip of equal cells, bottom-centre at `feet`.
static func draw_frame(ci: CanvasItem, t: Texture2D, frames: int, index: int, feet: Vector2,
		modulate := Color.WHITE, scale := 1.0) -> void:
	var cell := Vector2(t.get_width() / frames, t.get_height())
	var size := cell / SCALE * scale
	ci.draw_texture_rect_region(t, Rect2(feet - Vector2(size.x * 0.5, size.y), size),
		Rect2(Vector2(cell.x * (index % frames), 0), cell), modulate)


## A pose from two sheets of 6 frames (a 6-frame second sheet `b` drawn from `a`):
## index 0-5 is `a`, 6-11 is `b`. Without `b`, its poses fall back to `fallback[i - 6]` of `a`.
static func draw_pose(ci: CanvasItem, a: Texture2D, b: Texture2D, index: int, fallback: Array,
		feet: Vector2, modulate := Color.WHITE, scale := 1.0) -> void:
	if index < 6:
		draw_frame(ci, a, 6, index, feet, modulate, scale)
	elif b:
		draw_frame(ci, b, 6, index - 6, feet, modulate, scale)
	else:
		draw_frame(ci, a, 6, fallback[index - 6], feet, modulate, scale)


## Like draw_frame, but only the bottom `height` px of the cell: a tall effect
## (a column of current) cut to fit, its top edge simply cropped.
static func draw_frame_bottom(ci: CanvasItem, t: Texture2D, frames: int, index: int, feet: Vector2,
		height: float, modulate := Color.WHITE) -> void:
	var cell := Vector2(t.get_width() / frames, t.get_height())
	var rows := minf(roundf(height * SCALE), cell.y)
	var size := Vector2(cell.x, rows) / SCALE
	ci.draw_texture_rect_region(t, Rect2(feet - Vector2(size.x * 0.5, size.y), size),
		Rect2(Vector2(cell.x * (index % frames), cell.y - rows), Vector2(cell.x, rows)), modulate)


## Draws a whole texture bottom-centre at `feet`.
static func draw_at_feet(ci: CanvasItem, t: Texture2D, feet: Vector2, modulate := Color.WHITE) -> void:
	var size := Vector2(t.get_size()) / SCALE
	ci.draw_texture_rect(t, Rect2(feet - Vector2(size.x * 0.5, size.y), size), false, modulate)


## Code-drawn placeholders stay on the texel grid: one texel is 1 / SCALE px.
static func texel(ci: CanvasItem, at: Vector2i, color: Color) -> void:
	ci.draw_rect(Rect2(Vector2(at) / SCALE, Vector2.ONE / SCALE), color)


## The texels of a line from `a` to `b` (texel coordinates), Bresenham.
static func texel_line(a: Vector2i, b: Vector2i) -> Array[Vector2i]:
	var out: Array[Vector2i] = []
	var dx := absi(b.x - a.x)
	var dy := -absi(b.y - a.y)
	var sx := 1 if b.x > a.x else -1
	var sy := 1 if b.y > a.y else -1
	var err := dx + dy
	var p := a
	while true:
		out.append(p)
		if p == b:
			break
		var e2 := 2 * err
		if e2 >= dy:
			err += dy
			p.x += sx
		if e2 <= dx:
			err += dx
			p.y += sy
	return out


## A polyline (points in px) drawn one texel thick on the texel grid.
static func texel_path(ci: CanvasItem, pts: PackedVector2Array, color: Color, offset := Vector2i.ZERO) -> void:
	for i in pts.size() - 1:
		for t in texel_line(Vector2i((pts[i] * SCALE).round()), Vector2i((pts[i + 1] * SCALE).round())):
			texel(ci, t + offset, color)


## A one-texel circle outline of `radius` px around `center` (px), midpoint algorithm.
static func texel_circle(ci: CanvasItem, center: Vector2, radius: float, color: Color) -> void:
	var c := Vector2i((center * SCALE).round())
	var r := int(radius * SCALE)
	var x := r
	var y := 0
	var err := 1 - r
	while x >= y:
		for p: Vector2i in [Vector2i(x, y), Vector2i(y, x), Vector2i(-y, x), Vector2i(-x, y),
				Vector2i(-x, -y), Vector2i(-y, -x), Vector2i(y, -x), Vector2i(x, -y)]:
			texel(ci, c + p, color)
		y += 1
		if err < 0:
			err += 2 * y + 1
		else:
			x -= 1
			err += 2 * (y - x) + 1
