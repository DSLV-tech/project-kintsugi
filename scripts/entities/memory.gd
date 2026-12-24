class_name Memory
extends Area2D
## ECO memory: a shard of the broken cup, hidden off the main path. Touching it
## plays one ECO line and one FIRMWARE line (docs/script.md, "Memorie di ECO").

## The memory's number in docs/script.md (1..16); its lines are "memory_<n>".
var index := 0
var _t := 0.0


func _ready() -> void:
	collision_layer = 0
	collision_mask = Layers.PLAYER
	monitorable = false
	var cs := CollisionShape2D.new()
	var s := CircleShape2D.new()
	s.radius = 8.0
	cs.shape = s
	add_child(cs)
	add_child(Fx.make_light(Color(1.0, 0.93, 0.8), 0.7, 0.4))
	body_entered.connect(_on_body)


func _process(delta: float) -> void:
	_t += delta
	queue_redraw()


func _on_body(body: Node2D) -> void:
	if not body is Player:
		return
	Sfx.play("unlock", 0.0)
	Fx.motes(get_parent(), global_position, Palette.GOLD_HOT, 16, 50)
	GameState.collect_memory(index)
	queue_free()


func _draw() -> void:
	var y := roundf(sin(_t * 1.8) * 2.0)
	var art := Art.tex("memory")
	if art:
		var frames := 6
		Art.draw_frame(self, art, frames, int(_t * 6.0) % frames, Vector2(0, 7 + y))
		return
	# Fallback: a white shard with a gold seam, drawn on the world pixel grid.
	var o := Vector2(0, y)
	draw_colored_polygon(PackedVector2Array([o + Vector2(-4, -5), o + Vector2(3, -6), o + Vector2(5, 2),
		o + Vector2(-2, 6), o + Vector2(-5, 1)]), Color(0.9, 0.88, 0.82))
	draw_line(o + Vector2(-3, -3), o + Vector2(3, 3), Palette.GOLD, 1.0)
