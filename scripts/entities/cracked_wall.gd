class_name CrackedWall
extends StaticBody2D
## A block of wall ('X') cracked along veins of gold: solid like concrete, it opens
## only to the osteotomo's charged strike (Player._heavy_strike). Opened, it falls
## to rubble and stays open for good (GameState.memories_read, keyed by room and
## cell). Origin at its top-left; size in px.

var size := Vector2(16, 48)
var key := ""  ## remembered as opened under this key
var _veins: Array[PackedVector2Array] = []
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
	_make_veins()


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


## Cracks running down the block, top edge to bottom, with short branches: the
## same every time for a given wall (seeded by its key).
func _make_veins() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = hash(key)
	var n := maxi(1, int(size.x / 16.0))
	for i in n:
		var x := (i + rng.randf_range(0.3, 0.7)) * size.x / n
		var line := PackedVector2Array([Vector2(roundf(x), 0)])
		var y := 0.0
		while y < size.y:
			y = minf(y + rng.randf_range(3, 6), size.y)
			x = clampf(x + rng.randf_range(-3, 3), 2, size.x - 3)
			line.append(Vector2(roundf(x), roundf(y)))
			if rng.randf() < 0.18 and y < size.y - 6:
				var side := -1.0 if rng.randf() < 0.5 else 1.0
				var b := Vector2(roundf(x), roundf(y))
				_veins.append(PackedVector2Array([b, b + Vector2(side * rng.randf_range(3, 6), rng.randf_range(2, 5)).round()]))
		_veins.append(line)


## The concrete of '#' tiles, its seams lit gold: a repair to break open.
func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), Palette.CONCRETE_IN)
	draw_rect(Rect2(0, 0, 1, size.y), Palette.CONCRETE)
	draw_rect(Rect2(size.x - 1, 0, 1, size.y), Palette.CONCRETE_EDGE)
	for y in range(16, int(size.y), 16):
		draw_rect(Rect2(1, y, size.x - 2, 1), Palette.CONCRETE_EDGE)
	for line in _veins:
		draw_polyline(line, Color(Palette.GOLD, 0.25), 3.0)
		draw_polyline(line, Palette.GOLD, 1.0)
