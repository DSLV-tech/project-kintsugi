class_name Bolt
extends Area2D
## Drone projectile, slowed by Neural Overdrive.

var vel := Vector2.ZERO
var life := 4.0


func _ready() -> void:
	collision_layer = 0
	collision_mask = Layers.WORLD | Layers.PLAYER
	monitorable = false
	var cs := CollisionShape2D.new()
	var s := CircleShape2D.new()
	s.radius = 3.0
	cs.shape = s
	add_child(cs)
	add_child(Fx.make_light(Palette.HOSTILE, 0.6, 0.25))
	body_entered.connect(_on_body)


func _physics_process(delta: float) -> void:
	var ts := GameState.world_time_scale()
	position += vel * delta * ts
	life -= delta * ts
	if life <= 0.0:
		queue_free()


func _on_body(body: Node2D) -> void:
	if body is Player:
		body.hurt(1, global_position)
	Fx.burst(get_parent(), global_position, Palette.HOSTILE, 6, 50.0)
	queue_free()


func _draw() -> void:
	var art := Art.tex("warden")
	if art:
		# The Warden sheet's last frame is its energy orb.
		Art.draw_frame(self, art, 6, 5, Vector2(0, 3))
		return
	draw_circle(Vector2.ZERO, 3.0, Palette.HOSTILE)
	draw_circle(Vector2.ZERO, 1.5, Palette.GOLD_HOT)
