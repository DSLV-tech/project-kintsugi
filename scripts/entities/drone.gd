class_name Drone
extends Enemy
## Security drone: hovers, keeps distance and fires charged bolts on sight.
## The Filo d'oro yanks it out of the air: it crashes (one damage), lies stunned
## and harmless for STUN_TIME, then lifts off again. Water shorts it (Enemy._shorted).

const RANGE := 190.0
const LEASH := 140.0
const STUN_TIME := 2.5
const FALL_GRAVITY := 900.0

var home := Vector2.ZERO
var _t := 0.0
var _cool := 1.5
var _charge := 0.0
var stunned := false
var _stun_t := 0.0
var _crashed := false
var _recoil := 0.0  ## the kick of a shot, s
var _face := -1.0  ## towards Elia while it sees him, else the way it flies


func _init() -> void:
	contact_size = Vector2(14, 12)


func _setup() -> void:
	hp = 2
	drop = 4
	collision_mask = Layers.WORLD
	motion_mode = CharacterBody2D.MOTION_MODE_FLOATING
	home = position
	add_child(Fx.make_light(Palette.HOSTILE, 0.4, 0.3))


func _physics_process(delta: float) -> void:
	if _shorted() or _glued(delta):
		return
	var ts := GameState.world_time_scale()
	_t += delta * ts
	if stunned:
		_fall(delta, ts)
		return
	var player := get_tree().get_first_node_in_group("player") as Player
	var target := home + Vector2(sin(_t * 0.7) * 20.0, sin(_t * 1.9) * 5.0)
	var sees := false
	if player and not player.dead:
		var aim := player.global_position + Vector2(0, -12)
		var to := aim - global_position
		if to.length() < RANGE and _los(aim):
			sees = true
			if absf(to.x) > 4.0:
				_face = signf(to.x)
			var side := -1.0 if to.x > 0.0 else 1.0
			target = aim + Vector2(side * 80.0, -50.0)
			target = home + (target - home).limit_length(LEASH)
	_recoil = maxf(_recoil - delta * ts, 0.0)
	_kb = move_toward(_kb, 0.0, 500.0 * delta)
	velocity = ((target - global_position) * 1.5).limit_length(70.0) * ts + Vector2(_kb, 0)
	move_and_slide()
	if not sees and absf(velocity.x) > 25.0 * ts:
		_face = signf(velocity.x)
	if sees:
		if _charge > 0.0:
			_charge -= delta * ts
			if _charge <= 0.0:
				_fire(player)
				_cool = 2.0
				_recoil = 0.25
		else:
			_cool -= delta * ts
			if _cool <= 0.0:
				_charge = 0.6
				Sfx.play("charge")
	else:
		_charge = 0.0
	_touch_player()


func can_yank() -> bool:
	return not stunned and not _dead


func yank(from: Vector2) -> void:
	stunned = true
	_crashed = false
	_stun_t = STUN_TIME
	_charge = 0.0
	motion_mode = CharacterBody2D.MOTION_MODE_GROUNDED
	collision_mask = Layers.WORLD | Layers.ONEWAY
	velocity = Vector2(signf(from.x - global_position.x) * 60.0, 260.0)
	Sfx.play("overdrive_off")


## Pulled down: falls, crashes, lies there, then flies back up to its post.
func _fall(delta: float, ts: float) -> void:
	_kb = move_toward(_kb, 0.0, 500.0 * delta)
	velocity.y = minf(velocity.y + FALL_GRAVITY * delta * ts, 400.0)
	velocity.x = move_toward(velocity.x, 0.0, (600.0 if is_on_floor() else 60.0) * delta)
	var v := velocity
	velocity += Vector2(_kb, 0)
	move_and_slide()
	velocity = Vector2(v.x, velocity.y)
	if _shorted():
		return
	if not is_on_floor():
		return
	if not _crashed:
		_crashed = true
		GameState.shake(0.3)
		Sfx.play("land")
		hit(1, global_position)
		return
	if fmod(_t, 0.5) < delta * ts:
		Fx.burst(get_parent(), global_position + Vector2(randf_range(-6, 6), -2), Palette.ELECTRIC, 3, 40.0)
	_stun_t -= delta * ts
	if _stun_t <= 0.0:
		stunned = false
		motion_mode = CharacterBody2D.MOTION_MODE_FLOATING
		collision_mask = Layers.WORLD
		_cool = 1.5


func _los(to: Vector2) -> bool:
	var q := PhysicsRayQueryParameters2D.create(global_position, to, Layers.WORLD)
	return get_world_2d().direct_space_state.intersect_ray(q).is_empty()


func _fire(player: Player) -> void:
	var b := Bolt.new()
	b.position = global_position
	b.vel = (player.global_position + Vector2(0, -12) - global_position).normalized() * 120.0
	get_parent().add_child(b)
	Sfx.play("shoot")


func _draw() -> void:
	var art := Art.tex("warden")
	if art:
		# Sheets, painted facing left. A: 2 hover, 2 charge, damaged, projectile.
		# B (6-11): leaning ahead, braking, scanning, recoil, crashed on its side, getting up.
		var f := int(_t * 10.0) % 2
		if _flash > 0.0 or broken or (stunned and not _crashed):
			f = 4
		elif stunned:
			f = 10 if _stun_t > 0.6 else 11
		elif _charge > 0.0:
			f = 2 + int(_t * 12.0) % 2
		elif _recoil > 0.0:
			f = 9
		elif velocity.x * _face > 25.0:
			f = 6  # flying the way it faces it leans in
		elif velocity.x * _face < -25.0:
			f = 7
		elif fmod(_t, 3.2) < 0.6:
			f = 8
		draw_set_transform(Vector2.ZERO, 0.0, Vector2(-_face, 1.0))
		Art.draw_pose(self, art, Art.tex("warden_b"), f, [0, 1, 0, 4, 4, 4], Vector2(0, 14), _tint(Color.WHITE), Art.CHARACTER)
		draw_set_transform(Vector2.ZERO)
		return
	var f := int(_t * 20.0) % 2
	Sprites.frame(self, Sprites.DRONE, f, Sprites.DRONE_SIZE, Sprites.DRONE_OFFSET, _tint(Color.WHITE))
	var r := 1.5
	var eye := Palette.HOSTILE
	if _charge > 0.0:
		r = 1.5 + (0.6 - _charge) * 4.0
		eye = Palette.GOLD_HOT if fmod(_t, 0.12) < 0.06 else Palette.HOSTILE
	draw_circle(Vector2(0, 3), r, eye)
