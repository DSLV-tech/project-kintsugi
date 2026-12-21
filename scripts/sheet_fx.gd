class_name SheetFx
extends Node2D
## Plays frames [first, last] of a painted effects strip once, bottom-centre at the
## node, then frees itself. `flip` mirrors it (sheets are painted moving right).
## Additive for glows painted on black (current, sparks); normal for dust.

var tex: Texture2D
var frames := 1
var first := 0
var last := 0
var fps := 12.0
var flip := false
var scale_k := 1.0
var _t := 0.0


static func play(parent: Node, at: Vector2, name: String, frame_count: int, from: int, to: int,
		rate := 12.0, mirrored := false, additive := false, k := 1.0) -> void:
	var t := Art.tex(name)
	if t == null or parent == null or not parent.is_inside_tree():
		return
	var fx := SheetFx.new()
	fx.tex = t
	fx.frames = frame_count
	fx.first = from
	fx.last = to
	fx.fps = rate
	fx.flip = mirrored
	fx.scale_k = k
	if additive:
		var m := CanvasItemMaterial.new()
		m.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
		fx.material = m
	parent.add_child(fx)
	fx.global_position = at


func _process(delta: float) -> void:
	_t += delta
	if first + int(_t * fps) > last:
		queue_free()
		return
	queue_redraw()


func _draw() -> void:
	draw_set_transform(Vector2.ZERO, 0.0, Vector2(-1.0 if flip else 1.0, 1.0))
	Art.draw_frame(self, tex, frames, mini(first + int(_t * fps), last), Vector2.ZERO, Color.WHITE, scale_k)
