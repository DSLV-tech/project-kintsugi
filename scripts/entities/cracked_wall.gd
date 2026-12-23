class_name CrackedWall
extends StaticBody2D
## A block of wall ('X'), two tiles wide, cracked along veins of gold: solid, it opens
## only to the osteotomo's charged strike (Player._heavy_strike). Opened, it falls
## to rubble and stays open for good (GameState.memories_read, keyed by room and
## cell). Origin at its top-left; size in px.

var size := Vector2(16, 48)
var key := ""  ## remembered as opened under this key
var _shape: CollisionShape2D


func _ready() -> void:
	add_to_group("cracked")
	collision_layer = Layers.WORLD
	collision_mask = 0
	_shape = CollisionShape2D.new()
	var s := RectangleShape2D.new()
	s.size = size
	_shape.shape = s
	_shape.position = size * 0.5
	add_child(_shape)
	var l := Fx.make_light(Palette.GOLD, 0.2, maxf(size.y / 140.0, 0.3))
	l.position = size * 0.5
	add_child(l)


func rect() -> Rect2:
	return Rect2(global_position, size)


func open() -> void:
	if not is_in_group("cracked"):
		return
	remove_from_group("cracked")
	GameState.memories_read[key] = true
	_shape.set_deferred("disabled", true)
	Sfx.play("wall_break", 0.05)
	GameState.shake(0.6)
	GameState.hitstop(0.06)
	var mid := global_position + size * 0.5
	Fx.burst(get_parent(), mid, Palette.CONCRETE_TOP, 24, 130.0)
	Fx.burst(get_parent(), mid, Palette.GOLD_HOT, 10, 100.0)
	queue_free()


## Painted four tiles tall; a lower wall shows the top of it.
func _draw() -> void:
	draw_texture_rect_region(Art.tex("cracked_wall"), Rect2(Vector2.ZERO, size), Rect2(Vector2.ZERO, size * Art.SCALE))
