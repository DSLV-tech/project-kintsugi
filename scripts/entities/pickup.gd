class_name Pickup
extends Area2D
## Conductive fragment: currency for repairs.

const VALUE := 5

var key := ""
var _t := 0.0


func _ready() -> void:
	collision_layer = 0
	collision_mask = Layers.PLAYER
	monitorable = false
	var cs := CollisionShape2D.new()
	var s := CircleShape2D.new()
	s.radius = 7.0
	cs.shape = s
	add_child(cs)
	add_child(Fx.make_light(Palette.GOLD, 0.6, 0.35))
	_t = randf() * TAU
	body_entered.connect(_on_body)


func _process(delta: float) -> void:
	_t += delta
	queue_redraw()


func _on_body(body: Node2D) -> void:
	if not body is Player:
		return
	GameState.collected[key] = true
	GameState.add_fragments(VALUE)
	Sfx.play("pickup")
	Fx.motes(get_parent(), global_position, Palette.GOLD, 10, 60)
	queue_free()


func _draw() -> void:
	var y := roundf(sin(_t * 2.5) * 2.0)
	var art := Art.tex("fragments")
	if art:
		# "fragments": 6-frame spin painted by Gemini; each shard starts at its own phase.
		var frames := 6
		var f := (int(_t * 8.0) + absi(hash(key))) % frames
		Art.draw_frame(self, art, frames, f, Vector2(0, 7 + y))
		return
	var f := int(_t * 6.0) % 4
	Sprites.frame(self, Sprites.PICKUP, f, Sprites.PICKUP_SIZE, Sprites.PICKUP_OFFSET + Vector2(0, y))
