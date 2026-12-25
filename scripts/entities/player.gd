class_name Player
extends CharacterBody2D
## The repaired body. Origin at the feet (collision 10x22).

signal died

const RUN_SPEED := 140.0
const ACCEL := 1100.0
const AIR_ACCEL := 800.0
const FRICTION := 1400.0
const GRAVITY := 900.0
const FALL_GRAVITY := 1400.0
const MAX_FALL := 380.0
const JUMP_VELOCITY := -330.0
const JUMP_CUT := 0.45
const COYOTE := 0.1
## Jumping into the corner of a block this near its edge, px, he slides past it.
const CORNER := 5
const BUFFER := 0.12  ## a jump, blow or dash asked this early still comes, s
const DASH_SPEED := 380.0
const DASH_TIME := 0.16
const DASH_COOLDOWN := 0.35
const ATTACK_TIME := 0.14
const ATTACK_COOLDOWN := 0.28
const INVULN := 1.0
const REPAIR_HOLD := 1.0
## Filo d'oro: hold the key near a ring to swing from it. The wire leaves the
## lower fist of "hero_hang" (GRIP, from the feet); a far catch reels
## in to ROPE_REST, up and down climb the wire.
const GRAPPLE_RANGE := 120.0
const GRIP := Vector2(0, -43)
const ROPE_MIN := 28.0
const ROPE_REST := 64.0
const REEL_SPEED := 150.0
const CLIMB_SPEED := 80.0
const SWING_ACCEL := 520.0
const SWING_MAX := 420.0
## After letting go of the wire, speed above a run fades this slowly, until landing.
const FLING_DRAG := 240.0
## On an enemy (Enemy.can_yank) the wire lashes out from the fist for LASH_TIME
## and yanks it: a drone comes down, a plate comes off.
const LASH_TIME := 0.2
const FIST := Vector2(16, -28)
## The Piena's water (Flood) shorts out the resin body: in water (feet WADE px
## under the surface) Integrity −1 after SHORT_FIRST, then every SHORT_EVERY.
## Elia is slow there and sinks; jump is a stroke upwards.
const WADE := 6.0
const SHORT_FIRST := 0.2
const SHORT_EVERY := 1.0
const SWIM_SPEED := 95.0
const SWIM_GRAVITY := 380.0
const SWIM_MAX_FALL := 110.0
const SWIM_STROKE := -240.0
const STROKE_CD := 0.25
## Out of the water and on dry floor within this many s: the water runs off him
## ("emerge"). A stroke at the surface leaves the water too, but falls back in.
const EMERGE_TIME := 0.6
## Passing under the ring faster than this (px/s) makes the swing whoosh.
const SWING_WHOOSH := 150.0
## Pistola a resina: a drop from the fist (FIST) for RESIN_COST overclock; the
## punch frame shows for RESIN_POSE s, the pistola in the fist, kicked back for RESIN_KICK.
const RESIN_COST := 10.0
const RESIN_COOLDOWN := 0.3
const RESIN_POSE := 0.3
const RESIN_KICK := 0.09
const MUZZLE := Vector2(26, -30)  ## the end of its nozzle, from the feet
## Osteotomo: hold attack for CHARGE_TIME s (the tap punch has already landed),
## let go for a heavy strike: HEAVY_DAMAGE, a longer reach, and it opens the
## cracked walls (CrackedWall) it touches.
const CHARGE_TIME := 0.45
const HEAVY_DAMAGE := 3
const HEAVY_REACH := Vector2(44, 22)
## Innesco di trincea: attack pressed during the dash, or within TRENCH_TIME s after
## it, is a counter-blow: TRENCH_DAMAGE, with the osteotomo's reach.
const TRENCH_TIME := 0.3
const TRENCH_DAMAGE := 2
## Sintonizzatore di soglia: for PARRY_TIME s after the key, a cone of light that
## catches him from the front goes back to its source (parries).
const PARRY_TIME := 0.35
const PARRY_COOLDOWN := 0.6
## Guanto d'acido: it takes one acid burn in his place, then recharges this long, s (corrode).
const GLOVE_RECHARGE := 6.0

var room: Room
var facing := 1
var dead := false
var last_safe := Vector2.ZERO
var interactable: Interactable = null
var repair_t := 0.0

var coyote_t := 0.0
var buffer_t := 0.0
var _attack_buffer := 0.0
var _dash_buffer := 0.0
var dashing := false
var dash_t := 0.0
var dash_cd := 0.0
var can_air_dash := true
var attack_t := 0.0
var attack_cd := 0.0
var resin_cd := 0.0
var _resin_pose := 0.0
var charge_t := 0.0  ## how long attack has been held, with the osteotomo
var heavy := false  ## the strike under way is the charged one
var counter := false  ## the strike under way is the Innesco di trincea's
var trench_t := 0.0  ## a blow within this is a counter-blow, s left
var _trench_queued := false  ## attack pressed during the dash
var parry_t := 0.0
var _parry_cd := 0.0
var glove_cd := 0.0
var anchor: Anchor = null  ## the ring the wire holds
var rope_len := 0.0
var _target: Node2D = null  ## what the wire would catch now: an Anchor or an Enemy
var _lash_t := 0.0
var _lash_foe: Enemy = null
var _lash_to := Vector2.ZERO
var in_water := false
var _short_t := 0.0
var _stroke_cd := 0.0
var _emerge_t := 0.0
var _swing_side := 0.0  ## which side of the ring Elia is on; 0 just after grabbing it
var _flung := false
var attack_down := false
var invuln_t := 0.0
var _hurt_t := -1.0  ## since the last blow, s; < 0: no hit reaction showing
var _hurt_land := -1.0  ## _hurt_t when he came down after it
var _zap_t := 0.0  ## the electrocuted pose, s left
var _down_t := -1.0  ## since he fell for good (on the floor), s; < 0: not down
var _rise_t := 0.0  ## the getting-up pose after a revive, s left
var drop_t := 0.0
var kneeling := false  ## on his knees, about to knock on the floor (Answer)
var _knock_t := 0.0  ## the fist is down, s left
var _flare_t := 0.0  ## his cracks lit by a knock, s left
var hazard_cd := 0.0

var visual: Node2D
var rope: Node2D
var light: PointLight2D
var hitbox: Area2D
var hitbox_shape: CollisionShape2D
var sensor: Area2D

var _was_on_floor := true
var _fall_speed := 0.0
var _anim_t := 0.0
var _squash := Vector2.ONE
## Painted hero: frames for take-off and landing replace squash and stretch,
## which would deform the pixel art. Timers count down to 0.
var _takeoff_t := 0.0
var _land_t := 0.0
var _ghost_t := 0.0
var _hit_ids := {}
## Standing still he is at ease; he raises his guard only with a reason: an enemy
## close by, or for a while after a blow given or taken.
## The Cantore's latency wave: left/right arrive LAG_FRAMES physics frames late.
const LAG_TIME := 2.5
const LAG_FRAMES := 18
var lag_t := 0.0
var _dir_past: Array[float] = []
const GUARD_TIME := 2.5
const KNOCK := 0.16
const FLARE := 0.35
const GUARD_RANGE := Vector2(110, 48)
## "hero_hurt" (hit reactions): flinch, knocked up, falling back, landed on a knee, getting up,
## electrocuted, collapsing, lying. A blow plays flinch -> air -> knee -> up within HURT_SHOW.
const HURT_SHOW := 0.75
const BREATH_ROW := 32  # texels from the top of the idle frames: the chest
var _guard_t := 0.0


func _ready() -> void:
	add_to_group("player")
	collision_layer = Layers.PLAYER
	collision_mask = Layers.WORLD | Layers.ONEWAY | Layers.BARRIER
	floor_snap_length = 4.0
	var body := CollisionShape2D.new()
	var rs := RectangleShape2D.new()
	rs.size = Vector2(10, 22)
	body.shape = rs
	body.position = Vector2(0, -11)
	add_child(body)

	visual = Node2D.new()
	add_child(visual)
	visual.draw.connect(_draw_visual)
	rope = Node2D.new()  # not flipped with the body
	add_child(rope)
	rope.draw.connect(_draw_rope)
	light = Fx.make_light(Palette.GOLD, 0.8, 1.1)
	light.position = Vector2(0, -14)
	add_child(light)

	hitbox = Area2D.new()
	hitbox.collision_layer = 0
	hitbox.collision_mask = Layers.ENEMY
	hitbox.monitorable = false
	hitbox_shape = CollisionShape2D.new()
	var hs := RectangleShape2D.new()
	hs.size = Vector2(24, 18)
	hitbox_shape.shape = hs
	hitbox.add_child(hitbox_shape)
	add_child(hitbox)

	sensor = Area2D.new()
	sensor.collision_layer = 0
	sensor.collision_mask = Layers.INTERACT
	sensor.monitorable = false
	var ss := CollisionShape2D.new()
	var srs := RectangleShape2D.new()
	srs.size = Vector2(16, 22)
	ss.shape = srs
	ss.position = Vector2(0, -11)
	sensor.add_child(ss)
	add_child(sensor)

	GameState.overload.connect(_on_overload)


func _physics_process(delta: float) -> void:
	if dead:
		return
	_tick(delta)
	var locked := GameState.input_locked()
	var dir := _lagged(0.0 if locked else Input.get_axis("move_left", "move_right"), delta)
	var on_floor := is_on_floor()
	_water(delta)
	if dead:
		return

	if anchor and not is_instance_valid(anchor):
		anchor = null  # the room changed under the wire
	_update_target()
	if on_floor:
		coyote_t = COYOTE
		can_air_dash = true
		_flung = false
		if room and room.is_safe_ground(global_position) and not in_water:
			last_safe = global_position
		if not _was_on_floor and _fall_speed > 120.0:
			_squash = Vector2(1.25, 0.8)
			_land_t = 0.16 if _fall_speed > 260.0 else 0.09
			Sfx.play("land")
			Fx.dust(get_parent(), global_position, 5, 40.0)

	if not locked:
		if Input.is_action_just_pressed("jump"):
			buffer_t = BUFFER
		if Input.is_action_just_released("jump") and velocity.y < 0.0 and not dashing and not in_water:
			velocity.y *= JUMP_CUT
		if Input.is_action_just_pressed("grapple"):
			_try_grapple()
		if anchor and Input.is_action_just_pressed("jump"):
			buffer_t = 0.0
			_release(true)
		if Input.is_action_just_pressed("dash"):
			_dash_buffer = BUFFER
		if _dash_buffer > 0.0 and _try_dash(dir):
			_dash_buffer = 0.0
		if Input.is_action_just_pressed("attack"):
			_attack_buffer = BUFFER
		if _attack_buffer > 0.0 and _try_attack():
			_attack_buffer = 0.0
		_charge(delta)
		if Input.is_action_just_pressed("resin"):
			_try_resin()
		if Input.is_action_just_pressed("parry"):
			_try_parry()
		if Input.is_action_just_pressed("overdrive"):
			GameState.toggle_overdrive()
		if Input.is_action_just_pressed("interact") and interactable:
			interactable.interact(self)
		if Input.is_action_just_pressed("repair") and not GameState.can_repair():
			_explain_no_repair()

	if anchor and (locked or not Input.is_action_pressed("grapple")):
		_release(false)
	if dashing:
		velocity = Vector2(DASH_SPEED * facing, 0.0)
		dash_t -= delta
		if dash_t <= 0.0 and not _inside_barrier():
			_end_dash()
	elif anchor:
		_swing(delta, dir, on_floor)
	else:
		var speed := SWIM_SPEED if in_water else RUN_SPEED
		var fling := _flung and not in_water and absf(velocity.x) > RUN_SPEED and dir * velocity.x >= 0.0
		if fling:
			# Thrown by the wire: keep the speed, fading slowly, unless steering back.
			velocity.x = move_toward(velocity.x, 0.0, FLING_DRAG * delta)
			if dir != 0.0:
				facing = 1 if dir > 0.0 else -1
		elif dir != 0.0:
			facing = 1 if dir > 0.0 else -1
			velocity.x = move_toward(velocity.x, dir * speed, (ACCEL if on_floor else AIR_ACCEL) * delta)
		else:
			velocity.x = move_toward(velocity.x, 0.0, FRICTION * delta)
		if buffer_t > 0.0:
			if in_water:
				if _stroke_cd <= 0.0:
					buffer_t = 0.0
					_stroke_cd = STROKE_CD
					velocity.y = SWIM_STROKE
					Sfx.play("splash")
			elif on_floor and Input.is_action_pressed("move_down") and _on_one_way():
				buffer_t = 0.0
				drop_t = 0.2
				set_collision_mask_value(7, false)
			elif coyote_t > 0.0:
				_jump()
		if in_water:
			velocity.y += SWIM_GRAVITY * delta
			if velocity.y > SWIM_MAX_FALL:
				velocity.y = move_toward(velocity.y, SWIM_MAX_FALL, 1500.0 * delta)
		else:
			var g := FALL_GRAVITY if velocity.y > 0.0 else GRAVITY
			velocity.y = minf(velocity.y + g * delta, MAX_FALL)

	_repair(delta, on_floor, dir)
	if attack_t <= 0.0:
		hitbox_shape.position = Vector2(facing * 14, -12)
	_was_on_floor = on_floor
	_fall_speed = velocity.y
	if velocity.y < 0.0 and not anchor:
		_round_corner(delta)
	move_and_slide()
	if anchor:
		_rope_pull()
	_attack_update()


func _process(delta: float) -> void:
	_anim_t += delta
	_squash = _squash.lerp(Vector2.ONE, minf(delta * 12.0, 1.0))
	_takeoff_t -= delta
	_land_t -= delta
	_guard_t -= delta
	_zap_t -= delta
	_rise_t -= delta
	_knock_t -= delta
	_flare_t = maxf(_flare_t - delta, 0.0)
	if _down_t >= 0.0:
		_down_t += delta
	if _hurt_t >= 0.0:
		_hurt_t += delta
		var grounded := is_on_floor()
		if grounded and _hurt_t > 0.1 and _hurt_land < 0.0:
			_hurt_land = _hurt_t
		# Over, or cut short: he moves off once down, or never comes down (water, a wire).
		if _hurt_t > HURT_SHOW or dashing or anchor or (not grounded and _hurt_t > 0.5) \
				or (_hurt_land >= 0.0 and _hurt_t - _hurt_land > 0.1 and Input.get_axis("move_left", "move_right") != 0.0):
			_hurt_t = -1.0
	# Pixel art is never stretched: only the procedural fallback squashes.
	visual.scale = Vector2(facing, 1.0) if Art.tex("hero") else Vector2(_squash.x * facing, _squash.y)
	visual.modulate.a = 0.35 if invuln_t > 0.0 and not dead and fmod(_anim_t, 0.12) < 0.06 else 1.0
	light.energy = (1.25 if GameState.overdrive else 0.8 + 0.08 * GameState.open_cracks()) + 0.08 * sin(_anim_t * 3.0) + 1.6 * _flare_t / FLARE
	if dashing:
		_ghost_t -= delta
		if _ghost_t <= 0.0:
			_ghost_t = 0.025
			var g := Ghost.new()
			g.position = (global_position * Art.SCALE).round() / Art.SCALE
			g.scale.x = facing
			get_parent().add_child(g)
			get_parent().move_child(g, get_index())  # behind him, over the room
	_pick_interactable()
	visual.queue_redraw()
	rope.queue_redraw()


func _tick(delta: float) -> void:
	coyote_t -= delta
	buffer_t -= delta
	_attack_buffer -= delta
	_dash_buffer -= delta
	dash_cd -= delta
	attack_cd -= delta
	attack_t -= delta
	resin_cd -= delta
	_resin_pose -= delta
	trench_t -= delta
	parry_t -= delta
	_parry_cd -= delta
	glove_cd -= delta
	_lash_t -= delta
	_stroke_cd -= delta
	invuln_t -= delta
	hazard_cd -= delta
	if drop_t > 0.0:
		drop_t -= delta
		if drop_t <= 0.0:
			set_collision_mask_value(7, true)


func _jump() -> void:
	velocity.y = JUMP_VELOCITY
	buffer_t = 0.0
	coyote_t = 0.0
	_squash = Vector2(0.8, 1.2)
	_takeoff_t = 0.1
	_land_t = 0.0
	Sfx.play("jump")


## Rising with only the edge of his head under a block: he is moved out from under it, or the
## jump would die on a corner he meant to clear.
func _round_corner(delta: float) -> void:
	var up := Vector2(0, velocity.y * delta)
	if not test_move(global_transform, up):
		return
	for px in range(1, CORNER + 1):
		for side: float in [facing, -facing]:
			var aside := Vector2(px * side, 0)
			if not test_move(global_transform, aside) and not test_move(global_transform.translated(aside), up):
				position += aside
				return


func _on_one_way() -> bool:
	return room != null and room.tile_at_world(global_position + Vector2(0, 2)) == "="


## True if he dashes.
func _try_dash(dir: float) -> bool:
	if not GameState.has_ability("dash") or dashing or dash_cd > 0.0:
		return false
	if not is_on_floor():
		if not can_air_dash:
			return false
		can_air_dash = false
	if dir != 0.0:
		facing = 1 if dir > 0.0 else -1
	_release(false)
	dashing = true
	dash_t = DASH_TIME
	parry_t = 0.0
	_trench_queued = false
	set_collision_mask_value(4, false)
	_squash = Vector2(1.3, 0.75)
	Sfx.play("dash")
	GameState.shake(0.15)
	return true


func _end_dash() -> void:
	dashing = false
	set_collision_mask_value(4, true)
	dash_cd = DASH_COOLDOWN
	velocity.x = facing * RUN_SPEED
	if GameState.has_ability("trench"):
		trench_t = TRENCH_TIME
		if _trench_queued:
			_trench_queued = false
			_try_attack()


func _inside_barrier() -> bool:
	var q := PhysicsShapeQueryParameters2D.new()
	var s := RectangleShape2D.new()
	s.size = Vector2(10, 22)
	q.shape = s
	q.transform = Transform2D(0.0, global_position + Vector2(0, -11))
	q.collision_mask = Layers.BARRIER
	return not get_world_2d().direct_space_state.intersect_shape(q, 1).is_empty()


# --- Filo d'oro -------------------------------------------------------------------

## What the wire would catch: the best-placed ring (not below the hand) or enemy
## that can be yanked, within reach of the hand with nothing solid in between;
## the nearest, with targets ahead preferred to those behind.
func _find_target() -> Node2D:
	var best: Node2D = null
	var best_score := INF
	for n in get_tree().get_nodes_in_group("anchor"):
		var sc := _aim_score(n.global_position, true)
		if sc < best_score:
			best_score = sc
			best = n
	for n in get_tree().get_nodes_in_group("enemy"):
		var e := n as Enemy
		if not e.can_yank():
			continue
		var sc := _aim_score(e.global_position + e.hold, false)
		if sc < best_score:
			best_score = sc
			best = n
	return best


func _aim_score(at: Vector2, ring: bool) -> float:
	var grip := global_position + GRIP
	var d := at - grip
	if d.length() > GRAPPLE_RANGE or (ring and d.y > 8.0):
		return INF
	var q := PhysicsRayQueryParameters2D.create(grip, at, Layers.WORLD)
	if not get_world_2d().direct_space_state.intersect_ray(q).is_empty():
		return INF
	return d.length() + (48.0 if d.x * facing < -16.0 else 0.0)


func _update_target() -> void:
	var t: Node2D = null
	if GameState.has_ability("grapple") and not anchor and not dead:
		t = _find_target()
	if t != _target:
		if is_instance_valid(_target):
			_target.set("targeted", false)
		_target = t
		if t:
			t.set("targeted", true)


func _try_grapple() -> void:
	if not GameState.has_ability("grapple") or anchor or dashing:
		return
	if _target == null:
		Sfx.play("deny")
		return
	if _target is Enemy:
		_lash(_target as Enemy)
		return
	anchor = _target as Anchor
	anchor.held = true
	anchor.targeted = false
	_target = null
	rope_len = clampf((global_position + GRIP).distance_to(anchor.global_position), ROPE_MIN, GRAPPLE_RANGE)
	can_air_dash = true
	coyote_t = 0.0
	buffer_t = 0.0
	_flung = false
	Sfx.play("wire")
	Sfx.play("hook")
	GameState.shake(0.08)
	Fx.burst(get_parent(), anchor.global_position, Palette.GOLD, 8, 50.0)


## Wading is safe; deeper, the resin shorts out: a jolt soon after going in, then
## one every SHORT_EVERY until Elia gets out.
func _water(delta: float) -> void:
	var wet := room != null and room.flood != null and room.flood.is_under(global_position + Vector2(0, -WADE))
	if wet and not in_water:
		_short_t = SHORT_FIRST
		_flung = false
		_emerge_t = 0.0
		Sfx.play("splash")
		Fx.drops(get_parent(), Vector2(global_position.x, room.flood.level - 3.0), Flood.GLINT, 14, 130.0)
		room.flood.disturb(global_position.x, 4.0)
	elif in_water and not wet:
		_emerge_t = EMERGE_TIME
	in_water = wet
	if not in_water:
		if _emerge_t > 0.0:
			_emerge_t -= delta
			if is_on_floor():
				_emerge_t = 0.0
				Sfx.play("emerge")
		return
	_short_t -= delta
	if _short_t > 0.0:
		return
	_short_t = SHORT_EVERY
	_guard_t = GUARD_TIME
	GameState.damage(1)
	Sfx.play("zap")
	Sfx.play("hurt")
	_zap_t = 0.35
	GameState.shake(0.35)
	Fx.burst(get_parent(), global_position + Vector2(0, -12), Palette.ELECTRIC, 14, 90.0)
	if GameState.integrity <= 0:
		_die()


## The wire lashes from the fist and yanks the enemy towards the hand.
func _lash(e: Enemy) -> void:
	e.targeted = false
	_target = null
	_lash_foe = e
	_lash_to = e.global_position + e.hold
	_lash_t = LASH_TIME
	_guard_t = GUARD_TIME
	var ex := e.global_position.x - global_position.x
	if absf(ex) > 2.0:
		facing = 1 if ex > 0.0 else -1
	Sfx.play("wire")
	Sfx.play("hook")
	GameState.hitstop(0.05)
	GameState.shake(0.2)
	Fx.burst(get_parent(), e.global_position, Palette.GOLD, 8, 60.0)
	e.yank(global_position + Vector2(FIST.x * facing, FIST.y))


## Swinging: gravity and the push of left/right along the arc; the wire takes
## away any speed that would stretch it (_rope_pull mends what is left over).
func _swing(delta: float, dir: float, on_floor: bool) -> void:
	var to := global_position + GRIP - anchor.global_position
	var d := maxf(to.length(), 0.001)
	var n := to / d
	var climb := Input.get_axis("move_up", "move_down")
	if climb != 0.0:
		rope_len = clampf(rope_len + climb * CLIMB_SPEED * delta, ROPE_MIN, GRAPPLE_RANGE)
	elif rope_len > ROPE_REST:
		rope_len = maxf(rope_len - REEL_SPEED * delta, ROPE_REST)
	velocity.y += GRAVITY * delta
	if on_floor:
		velocity.x = move_toward(velocity.x, dir * RUN_SPEED, ACCEL * delta)
	else:
		velocity += Vector2(n.y, -n.x) * dir * SWING_ACCEL * delta
	var radial := velocity.dot(n)
	if d >= rope_len - 0.5 and radial > 0.0:
		velocity -= n * radial
	velocity = velocity.limit_length(SWING_MAX)
	# Face the ring, so the raised hands reach for it (a margin stops flicker under it).
	var ax := anchor.global_position.x - global_position.x
	if absf(ax) > 6.0:
		facing = 1 if ax > 0.0 else -1
	# A whoosh each time the arc carries him under the ring at speed.
	var side := signf(ax)
	if side != 0.0:
		if _swing_side != 0.0 and side != _swing_side and not on_floor and velocity.length() > SWING_WHOOSH:
			Sfx.play("swing", 0.1)
		_swing_side = side


## After moving: a wire longer than rope_len is pulled back, colliding as it goes.
func _rope_pull() -> void:
	var to := global_position + GRIP - anchor.global_position
	var d := to.length()
	if d > rope_len:
		move_and_collide(-to / d * (d - rope_len))


func _release(jump: bool) -> void:
	if anchor == null:
		return
	if is_instance_valid(anchor):
		anchor.held = false
	anchor = null
	_swing_side = 0.0
	_flung = true
	if jump:
		_jump()
	else:
		# Letting go of the key and pressing jump in the same instant still jumps:
		# the wire counts as ground for a moment, like the edge of a platform.
		coyote_t = COYOTE


## True once the blow is thrown, or kept for the end of the dash (Innesco di trincea).
func _try_attack() -> bool:
	if dashing:
		_trench_queued = GameState.has_ability("trench")
		return _trench_queued
	if attack_cd > 0.0 and trench_t <= 0.0:
		return false
	counter = trench_t > 0.0
	trench_t = 0.0
	parry_t = 0.0
	attack_t = ATTACK_TIME
	attack_cd = ATTACK_COOLDOWN
	_guard_t = GUARD_TIME
	heavy = false
	attack_down = not is_on_floor() and Input.is_action_pressed("move_down")
	_hit_ids.clear()
	_hurt_t = -1.0  # striking back cuts the reaction short
	var rs := hitbox_shape.shape as RectangleShape2D
	if attack_down:
		hitbox_shape.position = Vector2(0, 6)
		rs.size = Vector2(20, 20)
	elif counter:
		hitbox_shape.position = Vector2(facing * (HEAVY_REACH.x * 0.5 + 4.0), -12)
		rs.size = HEAVY_REACH
		GameState.shake(0.25)
	else:
		hitbox_shape.position = Vector2(facing * 14, -12)
		rs.size = Vector2(24, 18)
	Sfx.play("attack")
	return true


## Osteotomo: charging while attack is held, the heavy strike on release.
func _charge(delta: float) -> void:
	if not GameState.has_ability("chisel") or dashing or anchor:
		charge_t = 0.0
		return
	if Input.is_action_pressed("attack"):
		var was := charge_t
		charge_t += delta
		if was < CHARGE_TIME and charge_t >= CHARGE_TIME:
			Sfx.play("chisel_ready", 0.0)
		return
	if charge_t >= CHARGE_TIME:
		_heavy_strike()
	charge_t = 0.0


func _heavy_strike() -> void:
	attack_t = ATTACK_TIME
	attack_cd = ATTACK_COOLDOWN
	_guard_t = GUARD_TIME
	attack_down = false
	heavy = true
	counter = false
	_hit_ids.clear()
	_hurt_t = -1.0
	var rs := hitbox_shape.shape as RectangleShape2D
	hitbox_shape.position = Vector2(facing * (HEAVY_REACH.x * 0.5 + 4.0), -12)
	rs.size = HEAVY_REACH
	Sfx.play("attack", 0.0)
	GameState.shake(0.35)
	var reach := Rect2(global_position + Vector2(0.0 if facing > 0 else -HEAVY_REACH.x - 8.0, -12 - HEAVY_REACH.y * 0.5),
		Vector2(HEAVY_REACH.x + 8.0, HEAVY_REACH.y))
	for w in get_tree().get_nodes_in_group("cracked"):
		if w.rect().intersects(reach):  # CrackedWall, Cantore.Cable
			w.open()


func _try_parry() -> void:
	if not GameState.has_ability("tuner") or _parry_cd > 0.0 or dashing or anchor:
		return
	parry_t = PARRY_TIME
	_parry_cd = PARRY_COOLDOWN
	attack_t = 0.0
	_hurt_t = -1.0
	_guard_t = GUARD_TIME
	Sfx.play("wire")


## Asked by a cone of light as it catches him: true if the parry is up and he faces
## `from`, and the light goes back to its source, which answers for what that does.
func parries(from: Vector2) -> bool:
	if dead or parry_t <= 0.0 or signf(from.x - global_position.x) != facing:
		return false
	parry_t = 0.0
	invuln_t = maxf(invuln_t, 0.3)
	Sfx.play("clank")
	Sfx.play("power_on")
	GameState.hitstop(0.09)
	GameState.shake(0.5)
	Fx.burst(get_parent(), global_position + Vector2(FIST.x * facing, FIST.y), Palette.GOLD_HOT, 20, 130.0, Vector2(facing, -0.3))
	return true


func _try_resin() -> void:
	if not GameState.has_ability("resin") or resin_cd > 0.0 or dashing or anchor or room == null:
		return
	if GameState.overclock < RESIN_COST:
		Sfx.play("deny")
		GameState.toast("Overclock insufficiente: colpisci per caricarlo")
		return
	GameState.add_overclock(-RESIN_COST)
	resin_cd = RESIN_COOLDOWN
	_resin_pose = RESIN_POSE
	_guard_t = GUARD_TIME
	var shot := ResinShot.new()
	shot.dir = facing
	# From his body at fist height: pressed to a wall, the fist is already inside it.
	shot.position = room.to_local(global_position + Vector2(0, FIST.y))
	room.add_child(shot)  # the drop finds walls and foes through its room
	SheetFx.play(get_parent(), global_position + Vector2((MUZZLE.x + 4.0) * facing, MUZZLE.y + ResinShot.FX_DROP), "resin_fx", 6, 0, 0, 16.0, facing < 0)
	Fx.drops(get_parent(), global_position + Vector2(MUZZLE.x * facing, MUZZLE.y), Palette.AMBER, 3, 45.0)
	Sfx.play("resin")


func _attack_update() -> void:
	if attack_t <= 0.0:
		return
	for b in hitbox.get_overlapping_bodies():
		if not b.has_method("hit") or _hit_ids.has(b.get_instance_id()):
			continue
		_hit_ids[b.get_instance_id()] = true
		var dmg := HEAVY_DAMAGE if heavy else (TRENCH_DAMAGE if counter else 1)
		if b.hit(dmg * 2 if GameState.overdrive else dmg, global_position):
			_landed(b)
		GameState.hitstop(0.09 if heavy else 0.045)
		GameState.shake(0.5 if heavy else 0.25)
		if attack_down:
			velocity.y = JUMP_VELOCITY * 0.85
			can_air_dash = true
		else:
			velocity.x = -facing * (40.0 if heavy else 80.0)


## The blow landed on `foe`: Overclock, more of it through open cracks, and gold runs
## out of them. The first time FIRMWARE explains it, never in the middle of a boss fight
## nor on a last blow, which has lines of its own.
func _landed(foe: Enemy) -> void:
	GameState.charge_from_blow()
	var cracks := GameState.open_cracks()
	if cracks == 0 or GameState.overdrive:
		return
	Fx.drops(get_parent(), global_position + Vector2(0, -28), Palette.GOLD, cracks * 2, 60.0)  # the crack on his chest
	var boss := get_tree().get_first_node_in_group("boss")
	if foe.hp > 0 and (boss == null or not boss.boss_active()):
		GameState.story_beat.call_deferred("open_cracks")


## Touched by the Cantore's latency wave: the controls come late for LAG_TIME.
func lag() -> void:
	if lag_t <= 0.0:
		GameState.toast("Latenza: i comandi arrivano in ritardo")
	lag_t = LAG_TIME
	Sfx.play("deny")


func _lagged(dir: float, delta: float) -> float:
	_dir_past.push_back(dir)
	if _dir_past.size() > LAG_FRAMES + 1:
		_dir_past.pop_front()
	if lag_t <= 0.0:
		return dir
	lag_t -= delta
	return _dir_past[0]


## Acid and black resin: like hurt, but the Guanto d'acido takes the burn if it is charged.
func corrode(amount: int, from: Vector2) -> bool:
	if not GameState.has_ability("glove") or glove_cd > 0.0 or dead or invuln_t > 0.0 or dashing:
		return hurt(amount, from)
	glove_cd = GLOVE_RECHARGE
	invuln_t = INVULN
	Sfx.play("sizzle")
	Fx.burst(get_parent(), global_position + Vector2(FIST.x * facing, FIST.y), Palette.GOLD_HOT, 12, 70.0)
	return false


## True if the blow landed (not dead, dashing or still flashing from the last one).
func hurt(amount: int, from: Vector2) -> bool:
	if dead or invuln_t > 0.0 or dashing:
		return false
	GameState.damage(amount)
	_release(false)
	invuln_t = INVULN
	_guard_t = GUARD_TIME
	var away := signf(global_position.x - from.x)
	if away == 0.0:
		away = -facing
	facing = -away  # the reactions are painted taking the blow from the front
	_hurt_t = 0.0
	_hurt_land = -1.0
	velocity = Vector2(away * 160.0, -180.0)
	GameState.lock_input(0.2)
	Sfx.play("hurt")
	GameState.hitstop(0.08)
	GameState.shake(0.5)
	Fx.burst(get_parent(), global_position + Vector2(0, -12), Palette.GOLD, 12, 90.0, Vector2(away, -0.5))
	if GameState.integrity <= 0:
		_die()
	return true


func hazard_hit() -> void:
	# Overlap lists refresh one physics step after the teleport: ignore repeats.
	if dead or hazard_cd > 0.0:
		return
	hazard_cd = 0.3
	_release(false)
	_flung = false
	GameState.damage(1)
	Sfx.play("zap")
	Sfx.play("hurt")
	_zap_t = 0.35
	GameState.shake(0.5)
	Fx.burst(get_parent(), global_position, Palette.ELECTRIC, 16, 120.0)
	if GameState.integrity <= 0:
		_die()
		return
	if dashing:
		_trench_queued = false
		_end_dash()
	global_position = last_safe
	velocity = Vector2.ZERO
	invuln_t = INVULN
	GameState.lock_input(0.35)


func _on_overload() -> void:
	if dead:
		return
	GameState.damage(1)
	GameState.lock_input(0.6)
	velocity.x = 0.0
	Sfx.play("overload")
	_zap_t = 0.5
	GameState.shake(0.6)
	GameState.toast("SOVRACCARICO · Integrità −1")
	Fx.burst(get_parent(), global_position + Vector2(0, -14), Palette.ELECTRIC, 20, 100.0)
	if GameState.integrity <= 0:
		_die()


func _die() -> void:
	_release(false)
	dead = true
	dashing = false
	# _tick stops here: what he was doing would stay drawn on the body, and go on after the revive.
	attack_t = 0.0
	charge_t = 0.0
	parry_t = 0.0
	repair_t = 0.0
	trench_t = 0.0
	_trench_queued = false
	_attack_buffer = 0.0
	_dash_buffer = 0.0
	_resin_pose = 0.0
	_lash_t = 0.0
	_update_target()  # lets go of the aim brackets
	set_collision_mask_value(4, true)
	velocity = Vector2.ZERO
	GameState.set_overdrive(false)
	Sfx.play("death", 0.0)
	Fx.burst(get_parent(), global_position + Vector2(0, -12), Palette.GOLD, 40, 140.0)
	# On the floor he collapses and lies there (hero_hurt 6, 7); anywhere else he is gone.
	if is_on_floor() and Art.tex("hero_hurt"):
		_down_t = 0.0
	else:
		visual.visible = false
	await get_tree().create_timer(1.0).timeout
	died.emit()


func revive() -> void:
	dead = false
	lag_t = 0.0  # a latency wave does not outlive him
	_dir_past.clear()
	visual.visible = true
	_down_t = -1.0
	_hurt_t = -1.0
	repair_t = 0.0
	rise()


## Kneeling, his knuckles on the floor: once.
func knock() -> void:
	_knock_t = KNOCK
	flare()
	Fx.dust(get_parent(), global_position + Vector2(facing * 4.0, -1), 4, 35.0)


## A knock, his or Brando's, lights his cracks for a moment.
func flare() -> void:
	_flare_t = FLARE


## Getting up from a cradle, or off his knees.
func rise() -> void:
	kneeling = false
	_rise_t = 0.4
	invuln_t = INVULN
	velocity = Vector2.ZERO


func _repair(delta: float, on_floor: bool, dir: float) -> void:
	if Input.is_action_pressed("repair") and on_floor and dir == 0.0 and not dashing \
			and not GameState.input_locked() and GameState.can_repair():
		if repair_t == 0.0:
			Sfx.play("charge", 0.0)
		repair_t += delta
		velocity.x = 0.0
		if repair_t >= REPAIR_HOLD:
			repair_t = 0.0
			GameState.repair()
			GameState.story_beat("first_repair")
			Sfx.play("repair", 0.0)
			Fx.motes(get_parent(), global_position + Vector2(0, -22), Palette.GOLD, 24, 80.0)
			_squash = Vector2(0.85, 1.15)
			GameState.toast("Frattura saldata · Integrità +1")
	else:
		repair_t = 0.0


func _explain_no_repair() -> void:
	Sfx.play("deny")
	if GameState.integrity >= GameState.max_integrity:
		GameState.toast("Integrità già completa")
	else:
		GameState.toast("Servono %d frammenti conduttivi" % GameState.REPAIR_COST)


func _pick_interactable() -> void:
	interactable = null
	var best := INF
	for a in sensor.get_overlapping_areas():
		if a is Interactable and a.can_interact():
			var d: float = a.global_position.distance_to(global_position)
			if d < best:
				best = d
				interactable = a


func _draw_visual() -> void:
	var v := visual
	var crack := Palette.GOLD_HOT if GameState.overdrive else Palette.GOLD
	if in_water and fmod(_anim_t, 0.12) < 0.06:
		crack = Palette.ELECTRIC  # the resin seams arcing
	crack.a = 0.75 + 0.25 * sin(_anim_t * (9.0 if GameState.overdrive else 3.0))
	var hero := Art.tex("hero")
	if hero:
		if _resin_pose > 0.0 and _fist_out() and Art.tex("resin_gun"):
			# Under him, so the fist closes on its grip.
			var kick := _resin_pose > RESIN_POSE - RESIN_KICK
			Art.draw_frame(v, Art.tex("resin_gun"), 3, 1 if kick else 0, FIST + (Vector2(2.0, 4.5) if kick else Vector2(4, 5)))
		_draw_hero(v, hero, crack)
	else:
		var f := _player_frame()
		Sprites.frame(v, Sprites.PLAYER, f, Sprites.PLAYER_SIZE, Sprites.PLAYER_OFFSET)
		Sprites.frame(v, Sprites.PLAYER_CRACKS, f, Sprites.PLAYER_SIZE, Sprites.PLAYER_OFFSET, crack)

	if _hurt_t >= 0.0 or _zap_t > 0.0:
		pass  # taking a blow: the fist is not where these go
	elif attack_t > 0.0:
		var k := 1.0 - attack_t / ATTACK_TIME
		# Impact at the fist (measured on the punch and down-strike frames).
		_draw_impact(v, Vector2(0, 3) if attack_down else Vector2(30 if heavy or counter else 20, -28), k, crack)
	elif parry_t > 0.0:
		_draw_impact(v, FIST, 0.5, crack)  # the raised fist, lit while the parry holds
	elif charge_t > 0.12:
		_draw_charge(v, crack)

	if repair_t > 0.0:
		# A ring round him: dim marks all the way, gold as it fills clockwise from the top.
		const MARKS := 48
		var n := int(MARKS * repair_t / REPAIR_HOLD)
		for i in MARKS:
			var way := Vector2.from_angle(-PI * 0.5 + TAU * i / MARKS)
			var at := Vector2i((Vector2(0, -44) + Vector2(way.x * facing, way.y) * 50.0).round())  # `v` is mirrored
			if i == n:
				Fx.star(v, at, 3, 0, Color.WHITE, Palette.GOLD_HOT)
			elif i < n:
				v.draw_rect(Rect2(Vector2(at) / Art.SCALE, Vector2.ONE), Palette.GOLD_HOT if n - i < 5 else Palette.GOLD)
			elif i % 2 == 0:
				Art.texel(v, at, Palette.AMBER.darkened(0.3))


## Painted hero. "hero": on guard, at ease, jump, fall, punch, down strike, dash, hurt.
## "hero_run": 8-frame run cycle.
func _draw_hero(v: CanvasItem, hero: Texture2D, crack: Color) -> void:
	var feet := Vector2(0, Art.FLOOR_SINK)  # on the floor tiles' dark lip, like everyone else
	var glow := Color(1, 1, 1).lerp(crack, 0.35 if GameState.overdrive else 0.45 * _flare_t / FLARE)
	var run := Art.tex("hero_run")
	var jump := Art.tex("hero_jump")
	var f := _player_frame()
	var running := f >= Sprites.PlayerFrame.RUN and f < Sprites.PlayerFrame.JUMP
	var hurt_art := Art.tex("hero_hurt")
	var pose := _hurt_pose() if hurt_art else -1
	if pose >= 0:
		Art.draw_frame(v, hurt_art, 8, pose, feet, glow)
	elif not hurt_art and invuln_t > INVULN - 0.3 and not dashing:
		Art.draw_frame(v, hero, 8, 7, feet, glow)
	elif anchor:
		Art.draw_frame(v, Art.tex("hero_hang"), 1, 0, feet, glow)  # both fists on the wire
	elif _lash_t > 0.0:
		Art.draw_frame(v, hero, 8, 4, feet, glow)  # the punch: the wire leaves the fist
	elif jump and (f == Sprites.PlayerFrame.JUMP or f == Sprites.PlayerFrame.FALL or (_land_t > 0.0 and is_on_floor() and f < Sprites.PlayerFrame.ATTACK)):
		# "hero_jump": crouch, take-off, rise, apex, fall, landing, recover.
		var idx := 4
		if is_on_floor():
			idx = 5 if _land_t > 0.05 else 6
		elif _takeoff_t > 0.0:
			idx = 1
		elif velocity.y < -140.0:
			idx = 2
		elif velocity.y < 120.0:
			idx = 3
		Art.draw_frame(v, jump, 7, idx, feet, glow)
	elif running and run:
		Art.draw_frame(v, run, 8, int(_anim_t * 14.0) % 8, feet, glow)
	elif f < Sprites.PlayerFrame.RUN:
		_draw_idle(v, hero, feet, glow)
	else:
		var idx := int(_anim_t * 1.6) % 2
		match f:
			Sprites.PlayerFrame.JUMP: idx = 2
			Sprites.PlayerFrame.FALL: idx = 3
			Sprites.PlayerFrame.ATTACK: idx = 4
			Sprites.PlayerFrame.ATTACK_DOWN: idx = 5
			Sprites.PlayerFrame.DASH: idx = 6
		Art.draw_frame(v, hero, 8, idx, feet, glow)


## Which "hero_hurt" frame shows now, or -1.
func _hurt_pose() -> int:
	if _down_t >= 0.0:
		return 6 if _down_t < 0.35 else 7
	if dead:
		return -1
	if kneeling:
		return 3 if _knock_t > 0.0 else 6
	if _zap_t > 0.0:
		return 5
	if _hurt_t >= 0.0:
		if _hurt_t < 0.1:
			return 0
		if _hurt_land < 0.0:
			return 1 if velocity.y < 0.0 else 2
		return 3 if _hurt_t - _hurt_land < 0.2 else 4
	if _rise_t > 0.0:
		return 4
	return -1


## The Filo d'oro: hand to ring while swinging; fist to enemy while lashing, out
## at once and wound back in the second half.
func _draw_rope() -> void:
	if anchor and is_instance_valid(anchor):
		_draw_wire(GRIP + Vector2(3 * facing, 0), anchor.global_position - global_position)
	elif _lash_t > 0.0:
		if is_instance_valid(_lash_foe):
			_lash_to = _lash_foe.global_position + _lash_foe.hold
		var fist := Vector2(FIST.x * facing, FIST.y)
		var out := minf(_lash_t / LASH_TIME * 2.0, 1.0)
		_draw_wire(fist, fist.lerp(_lash_to - global_position, out))


## One texel wide on the texel grid (from, to: px from the feet), gold, with bright
## glints running up it like current.
func _draw_wire(from: Vector2, to: Vector2) -> void:
	var run := int(_anim_t * 90.0)
	var line := Art.texel_line(Vector2i((from * Art.SCALE).round()), Vector2i((to * Art.SCALE).round()))
	for i in line.size():
		Art.texel(rope, line[i], Palette.GOLD_HOT if posmod(i - run, 14) > 11 else Palette.GOLD)


## Standing: at ease (frame 1) or on guard (frame 0), breathing. On the in-breath
## the body above the chest rises one texel and the chest row is drawn twice, so
## nothing is scaled: a slow breath at ease, a quicker one on guard.
func _draw_idle(v: CanvasItem, hero: Texture2D, feet: Vector2, glow: Color) -> void:
	var guard := _on_guard()
	var period := 1.6 if guard else 3.2
	if fmod(_anim_t, period) >= period * 0.45:
		Art.draw_frame(v, hero, 8, 0 if guard else 1, feet, glow)
		return
	var cell := Vector2(hero.get_width() / 8, hero.get_height())
	var src_x := cell.x * (0 if guard else 1)
	var top := feet - Vector2(cell.x * 0.5, cell.y) / Art.SCALE
	var split := float(BREATH_ROW)
	v.draw_texture_rect_region(hero, Rect2(top + Vector2(0, split - 1.0) / Art.SCALE, Vector2(cell.x, cell.y - split + 1.0) / Art.SCALE),
		Rect2(src_x, split - 1.0, cell.x, cell.y - split + 1.0), glow)
	v.draw_texture_rect_region(hero, Rect2(top - Vector2(0, 1.0) / Art.SCALE, Vector2(cell.x, split) / Art.SCALE),
		Rect2(src_x, 0, cell.x, split), glow)


func _on_guard() -> bool:
	if _guard_t > 0.0:
		return true
	for e in get_tree().get_nodes_in_group("enemy"):
		var d: Vector2 = (e as Node2D).global_position - global_position
		if absf(d.x) < GUARD_RANGE.x and absf(d.y) < GUARD_RANGE.y:
			return true
	return false


## The osteotomo while it charges: a blade of light growing out of the fist, a glint
## running up it, white-hot and steady once the strike is ready.
func _draw_charge(v: CanvasItem, tint: Color) -> void:
	var k := clampf(charge_t / CHARGE_TIME, 0.0, 1.0)
	var ready := k >= 1.0
	var length := 6 + int(20.0 * k)
	var root := Vector2i(24, -53)
	var glint := int(_anim_t * 70.0) % (length + 8)
	for x in length:
		var half := mini((length - x) / 5, 2)  # it tapers to its point
		for y in range(-half, half + 1):
			var c := Color(tint, 1.0) if absi(y) == half and half > 0 else Palette.GOLD_HOT
			if absi(x - glint) < 2 or (ready and absi(y) < half):
				c = Color.WHITE
			Art.texel(v, root + Vector2i(x, y), c)
	if ready:
		Fx.star(v, root + Vector2i(length, 0), 5 if fmod(_anim_t, 0.16) < 0.08 else 3, 0, Color.WHITE, Palette.GOLD_HOT)


## His own blow in three beats: a hot flash at the fist, the flash opening forward, then
## loose texels running out. `k` 0 to 1, `at` px; bigger for the heavy strike.
func _draw_impact(v: CanvasItem, at: Vector2, k: float, tint: Color) -> void:
	var c := Vector2i((at * Art.SCALE).round())
	var big := 5 if heavy or counter else 0
	var gold := Color(tint, 1.0)
	if k < 0.3:
		Fx.star(v, c, 6 + big, 0, Color.WHITE, Palette.GOLD_HOT)
	elif k < 0.65:
		Fx.star(v, c, 10 + big, 3 + big / 2, Palette.GOLD_HOT, gold, 0 if attack_down else 5)
	else:
		var r := 11.0 + big + (k - 0.65) * 26.0
		for i in 8:
			var d := Vector2.from_angle(i * TAU / 8.0)
			var p := c + Vector2i((d * r * (1.25 if d.x > 0.5 else 1.0)).round())
			Art.texel(v, p, gold)
			if k < 0.85:
				Art.texel(v, p - Vector2i(d.round()), gold)


## Whether he is drawn with the fist out for the gun: not for a punch thrown right after the shot.
func _fist_out() -> bool:
	return _hurt_t < 0.0 and attack_t <= 0.0 and parry_t <= 0.0 and anchor == null and _player_frame() == Sprites.PlayerFrame.ATTACK


func _player_frame() -> int:
	if dashing:
		return Sprites.PlayerFrame.DASH
	if attack_t > 0.0:
		return Sprites.PlayerFrame.ATTACK_DOWN if attack_down else Sprites.PlayerFrame.ATTACK
	if _resin_pose > 0.0 or parry_t > 0.0:
		return Sprites.PlayerFrame.ATTACK
	if not is_on_floor():
		return Sprites.PlayerFrame.JUMP if velocity.y < 0.0 else Sprites.PlayerFrame.FALL
	if absf(velocity.x) > 15.0:
		return Sprites.PlayerFrame.RUN + int(_anim_t * 12.0) % Sprites.RUN_FRAMES
	return Sprites.PlayerFrame.IDLE + int(_anim_t * 1.6) % 2


## A gold copy of the dash pose left where he passed, coming apart (ghost.gdshader).
class Ghost extends Node2D:
	const LIFE := 0.25
	static var _mat: ShaderMaterial
	var _t := 0.0

	func _ready() -> void:
		if _mat == null:
			_mat = ShaderMaterial.new()
			_mat.shader = preload("res://shaders/ghost.gdshader")
		material = _mat

	func _process(delta: float) -> void:
		_t += delta
		if _t >= LIFE:
			queue_free()
		queue_redraw()

	func _draw() -> void:
		var hero := Art.tex("hero")
		if hero:
			Art.draw_frame(self, hero, 8, 6, Vector2(0, Art.FLOOR_SINK), Color(1, 1, 1, 0.75 * (1.0 - _t / LIFE)))
