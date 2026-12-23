class_name Anchor
extends Node2D
## A metal ring the Filo d'oro can catch ('o' in the layouts). It hangs from the
## ceiling on a rod when there is one close above. Painted: "ring" (dull brass),
## "ring_aim" (the wire would catch it), "ring_held", and "ring_rod".

const RING := 4.0  ## radius in world px
## "ring_rod", texel rows: the ceiling plate with the top of the rod, then the band
## at its foot repeated down to the ring.
const ROD_HEAD := 16
const ROD_BAND := 9

## px from the ring's centre up to the ceiling it hangs from; 0 = no rod.
var reach := 0.0
## Set by the player: this is the ring the wire would catch now / is holding.
var targeted := false
var held := false
var _t := 0.0


func _ready() -> void:
	add_to_group("anchor")
	add_child(Fx.make_light(Palette.GOLD, 0.3, 0.3))


func _process(delta: float) -> void:
	_t += delta
	queue_redraw()


func _draw() -> void:
	if reach > RING:
		var rod := Art.tex("ring_rod")
		var left := int((reach - RING) * Art.SCALE)
		var y := -reach
		var src := 0
		while left > 0:
			var rows := mini(ROD_HEAD if src == 0 else ROD_BAND, left)
			draw_texture_rect_region(rod, Rect2(-3, y, rod.get_width() / Art.SCALE, rows / Art.SCALE),
				Rect2(0, src, rod.get_width(), rows))
			y += rows / Art.SCALE
			left -= rows
			src = ROD_HEAD - ROD_BAND
	var ring := Art.tex("ring_held" if held else ("ring_aim" if targeted else "ring"))
	var size := Vector2(ring.get_size()) / Art.SCALE
	draw_texture_rect(ring, Rect2(-size * 0.5, size), false)
	if targeted and not held:
		draw_aim(self, Vector2(RING + 3.0, RING + 3.0), _t)


## The Filo d'oro's aim: four blinking corner brackets, `half` px from the centre
## (on the texel grid), both arms of each pointing back towards it. Rings and
## enemies the wire would catch are marked with it.
static func draw_aim(ci: CanvasItem, half: Vector2, t: float) -> void:
	if fmod(t, 0.5) >= 0.35:
		return
	for s: Vector2 in [Vector2(-1, -1), Vector2(1, -1), Vector2(1, 1), Vector2(-1, 1)]:
		var c := s * half  # outer corner
		var edge := Vector2(c.x - 0.5 if s.x > 0 else c.x, c.y - 0.5 if s.y > 0 else c.y)
		ci.draw_rect(Rect2(c.x - 2.0 if s.x > 0 else c.x, edge.y, 2, 0.5), Palette.GOLD_HOT)
		ci.draw_rect(Rect2(edge.x, c.y - 2.0 if s.y > 0 else c.y, 0.5, 2), Palette.GOLD_HOT)
