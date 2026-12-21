class_name Shutter
extends StaticBody2D
## A steel shutter that drops in front of a door while a boss fights (Room.seal_doors),
## and rises again after. Solid like a wall; a red lamp on it while it is shut.
## Origin at the top-left of the doorway it closes.

const DROP := 0.25  ## s to fall shut
const RISE := 0.6  ## s to open again
const HEAD := 40  ## texel rows of the painted cell kept on top (frame and lamp)
const BAND := Vector2i(45, 80)  ## plain plank rows repeated when the door is taller than the painting

var size := Vector2(16, 48)
var shut := false  ## already down when it comes in (a gate), no drop
var _k := 0.0  ## how far down it is, 0..1
var _shape: CollisionShape2D
var _light: PointLight2D


func _ready() -> void:
	collision_layer = Layers.WORLD
	collision_mask = 0
	_shape = CollisionShape2D.new()
	var s := RectangleShape2D.new()
	s.size = size
	_shape.shape = s
	_shape.position = size * 0.5
	add_child(_shape)
	_light = Fx.make_light(Palette.HOSTILE, 0.5, 0.35)
	_light.position = Vector2(size.x * 0.5, 6)
	add_child(_light)
	if shut:
		_k = 1.0
		return
	var t := create_tween()
	t.tween_property(self, "_k", 1.0, DROP).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_QUAD)
	t.tween_callback(func() -> void:
		Sfx.play("clank", 0.0)
		GameState.shake(0.3))


## Rises into the ceiling and goes away; no longer solid from the start.
func open() -> void:
	_shape.set_deferred("disabled", true)
	_light.visible = false
	var t := create_tween()
	t.tween_property(self, "_k", 0.0, RISE).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_QUAD)
	t.tween_callback(queue_free)
	Sfx.play("clank", 0.0)


func _process(_delta: float) -> void:
	queue_redraw()


## A slab of riveted steel (Gemini sheet "shutter", lamp lit / off), smooth on its face:
## nothing on it reads as a foothold. The code-drawn slab is the fallback.
func _draw() -> void:
	var h := roundf(size.y * _k)
	if h <= 0.0:
		return
	var art := Art.tex("shutter")
	if art:
		var lit := _k >= 1.0 and fmod(Time.get_ticks_msec() / 1000.0, 1.0) < 0.6
		_draw_art(art, 0 if lit else 1, h)
		return
	draw_rect(Rect2(1, 0, size.x - 2, h), Palette.METAL.darkened(0.25))
	draw_rect(Rect2(1, 0, 2, h), Palette.METAL.lightened(0.1))  # lit from the left
	draw_rect(Rect2(size.x - 3, 0, 2, h), Palette.CONCRETE_EDGE)
	draw_rect(Rect2(1, h - 3, size.x - 2, 3), Palette.CONCRETE_EDGE)  # bottom lip
	for y in range(5, int(h) - 4, 12):
		draw_rect(Rect2(4, y, 1, 1), Palette.METAL.lightened(0.3))
		draw_rect(Rect2(size.x - 5, y, 1, 1), Palette.METAL.lightened(0.3))
	if _k >= 1.0:
		var on := fmod(Time.get_ticks_msec() / 1000.0, 1.0) < 0.6
		draw_rect(Rect2(size.x * 0.5 - 1, 5, 2, 2), Palette.HOSTILE if on else Palette.HOSTILE.darkened(0.6))


## The painted slab, as tall as the doorway: its head (lamp) on top, its foot (hazard
## stripe) at the bottom, and plain planks repeated between them when the door is
## taller than the painting. Only the part already down shows: the slab slides out of
## the ceiling, its bottom edge at `h`.
func _draw_art(t: Texture2D, frame: int, h: float) -> void:
	var cell := Vector2i(t.get_width() / 2, t.get_height())
	var total := int(roundf(size.y * Art.SCALE))
	var segments: Array[Vector2i] = [Vector2i(0, HEAD)]  # (first row, rows)
	var extra := total - cell.y
	while extra > 0:
		var n := mini(extra, BAND.y - BAND.x)
		segments.append(Vector2i(BAND.x, n))
		extra -= n
	segments.append(Vector2i(HEAD, cell.y - HEAD))
	var w := cell.x / Art.SCALE
	# Rows above y = 0 (still in the ceiling, or cropped when the door is shorter) are cut.
	var y := h * Art.SCALE - maxi(total, cell.y)
	for s in segments:
		var first := s.x + maxi(0, int(-y))
		var rows := s.y - (first - s.x)
		if rows > 0:
			var top := maxf(y, 0.0)
			draw_texture_rect_region(t, Rect2(size.x * 0.5 - w * 0.5, top / Art.SCALE, w, rows / Art.SCALE),
				Rect2(cell.x * frame, first, cell.x, rows))
		y += s.y
