class_name Bolt
extends Area2D
## Drone projectile, slowed by Neural Overdrive.

var vel := Vector2.ZERO
var life := 4.0
var _t := 0.0


func _ready() -> void:
	collision_layer = 0
	collision_mask = Layers.WORLD | Layers.PLAYER
	# Left monitorable: the engine treats an area that is not as static, and it would
	# never meet the walls (StaticBody2D). On no layer, nothing detects it anyway.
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
	_t += delta * ts
	queue_redraw()
	life -= delta * ts
	if life <= 0.0:
		queue_free()


func _on_body(body: Node2D) -> void:
	if body is Player:
		body.hurt(1, global_position)
	Fx.burst(get_parent(), global_position, Palette.HOSTILE, 6, 50.0)
	queue_free()


func _draw() -> void:
	_draw_wake()
	var art := Art.tex("warden")
	if art:
		# The Warden sheet's last frame is its energy orb.
		Art.draw_frame(self, art, 6, 5, Vector2(0, 3))
		return
	draw_circle(Vector2.ZERO, 3.0, Palette.HOSTILE)
	draw_circle(Vector2.ZERO, 1.5, Palette.GOLD_HOT)


## The energy it sheds: texels streaming off behind it, thinner and dimmer with
## distance, re-rolled as it flies.
func _draw_wake() -> void:
	if vel == Vector2.ZERO:
		return
	const LENGTH := 44  ## texels
	var back := -vel.normalized()
	var side := back.orthogonal()
	var step := int(_t * 24.0)
	for i in range(6, LENGTH):
		var k := 1.0 - float(i) / LENGTH
		var half := ceili(k * 6.0)
		for j in range(-half, half + 1):
			if hash(Vector3i(i + step * 3, j, 7)) % 100 > int(k * 95.0):
				continue
			var at := Vector2i((back * i + side * j).round())
			var c := Palette.HOSTILE.lerp(Color.WHITE, 0.5) if absi(j) <= 1 and k > 0.6 else Palette.HOSTILE
			Art.texel(self, at, Color(c, minf(k * 1.2, 0.9)))
