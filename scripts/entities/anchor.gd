class_name Anchor
extends Node2D
## A metal ring the Filo d'oro can catch ('o' in the layouts). It hangs from the
## ceiling on a rod when there is one close above. Placeholder art drawn here,
## on the texel grid, until the Gemini sprite exists.

const RING := 4.0  ## radius in world px
const BRASS := Color("9a7434")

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
		# Rod and ceiling plate, in the pipes' colours.
		draw_rect(Rect2(-1, -reach, 2, reach - RING), Palette.PIPE)
		draw_rect(Rect2(-1, -reach, 1, reach - RING), Palette.PIPE_HI)
		draw_rect(Rect2(-3, -reach, 6, 2), Palette.PIPE_HI)
	var ring := Palette.GOLD_HOT if held else (Palette.GOLD if targeted else BRASS)
	Art.texel_circle(self, Vector2(0, 0.5), RING, Color(0.05, 0.06, 0.06))  # shadow
	Art.texel_circle(self, Vector2.ZERO, RING, ring)
	Art.texel_circle(self, Vector2.ZERO, RING - 0.5, ring.darkened(0.35))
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
