class_name WardCat
extends Enemy
## A gatto da corsia: a pet-therapy robot cat left behind in the ruins.
## A calm one ('F') sits and purrs; when Elia comes close it runs from him, and
## leaves by a door if it reaches one. It is no enemy: no blows, no wire, no harm.
## One with broken firmware ('Z') sits until Elia is on its level and near, then
## arches its back, hisses and leaps at him claws first.
## Origin at the centre of the body: feet at +HALF_H.

const HALF_H := 6.0
const GRAVITY := 800.0
const FLEE_SPEED := 78.0
const NEAR := Vector2(80.0, 40.0)  ## a calm cat runs when Elia is this close (dx, dy)
const NOTICE := 110.0  ## and plays first_cat the first time he comes this close
const CALM_AFTER := 1.2  ## seconds without Elia near before it sits again
const SIGHT := 96.0  ## a feral cat's reach ahead, px
const SIGHT_DY := 20.0
const HISS := 0.5  ## telegraph before the leap, s
const LEAP := Vector2(150.0, -170.0)
const COOLDOWN := 1.2

var feral := false
var dir := -1.0
var _t := 0.0
var _fleeing := 0.0
var _hiss := 0.0
var _cool := 0.6
var _leaping := false
var _noticed := false
var _phase := randf() * 5.0  ## so a row of cats does not flick its tails together
const TROT := [1, 8, 2, 9]
const REEL := 0.32  ## off its feet after a blow, s
var _reel := 0.0


func _init() -> void:
	contact_size = Vector2(14, HALF_H * 2.0)
	aim_box = Rect2(-9, -10, 18, 16)
	impact = "claw"
	impact_color = Palette.TEXT


func _setup() -> void:
	hp = 2
	drop = 2
	collision_mask = Layers.WORLD | Layers.ONEWAY
	floor_snap_length = 4.0
	if feral:
		add_child(Fx.make_light(Palette.HOSTILE, 0.2, 0.15))
	else:
		# A calm cat is not a foe: out of the blows, the wire and the contact.
		remove_from_group("enemy")
		collision_layer = 0
		contact.monitoring = false


func _physics_process(delta: float) -> void:
	if feral and (_shorted() or _glued(delta)):
		return
	var ts := GameState.world_time_scale()
	var dt := delta * ts
	_t += dt
	var room := get_parent() as Room
	var player := get_tree().get_first_node_in_group("player") as Player
	var speed := 0.0
	if feral:
		speed = _feral(dt, player, room)
	else:
		speed = _calm(dt, player, room)
		if is_queued_for_deletion():
			return
	_reel = maxf(_reel - dt, 0.0)
	if _reel > 0.0:
		speed = 0.0
	_kb = move_toward(_kb, 0.0, (250.0 if _reel > 0.0 else 600.0) * delta)
	if not _leaping:
		velocity.x = dir * speed + _kb / ts
	velocity.y = minf(velocity.y + GRAVITY * dt, 300.0)
	_slide_world(ts)
	if feral:
		_touch_player()


## Runs from Elia; out through a door if there is one ahead, else it turns.
func _calm(dt: float, player: Player, room: Room) -> float:
	if player == null or player.dead:
		return 0.0
	var d := player.global_position - global_position
	if not _noticed and d.length() < NOTICE:
		_noticed = true
		GameState.story_beat.call_deferred("first_cat")
	if absf(d.x) < NEAR.x and absf(d.y) < NEAR.y:
		if _fleeing <= 0.0:
			dir = -signf(d.x) if d.x != 0.0 else dir
			Sfx.play("mew", 0.12)
		_fleeing = CALM_AFTER
	elif _fleeing > 0.0:
		_fleeing -= dt
	if _fleeing <= 0.0 or not is_on_floor() or room == null:
		return 0.0
	if room.is_door_at(global_position + Vector2(dir * 8.0, 0)):
		queue_free()  # gone, into the next room
		return 0.0
	if _blocked(room):
		dir = -dir  # cornered: it slips past him instead
	return FLEE_SPEED


## Hisses at Elia on its level, then leaps at him; lands, waits, again.
func _feral(dt: float, player: Player, room: Room) -> float:
	_cool = maxf(_cool - dt, 0.0)
	if _reel > 0.0:
		return 0.0
	if _leaping:
		if is_on_floor() and velocity.y >= 0.0:
			_leaping = false
			_cool = COOLDOWN
		return 0.0
	if _hiss > 0.0:
		_hiss -= dt
		if _hiss <= 0.0 and is_on_floor():
			_leaping = true
			velocity = Vector2(dir * LEAP.x, LEAP.y)
		return 0.0
	if _cool <= 0.0 and _sees(player):
		var dx := player.global_position.x - global_position.x
		dir = signf(dx) if dx != 0.0 else dir
		_hiss = HISS
		Sfx.play("hiss", 0.1)
	return 0.0


## A blow lifts it off its paws, facing what struck it: the hiss or the leap is gone.
func hit(dmg: int, from: Vector2) -> bool:
	var landed := super(dmg, from)
	if landed:
		Fx.dust(get_parent(), global_position + Vector2(0, HALF_H), 4, 40.0)
		if not _dead and _glue_t <= 0.0:  # stuck in resin it takes the blow where it is
			dir = -signf(_kb) if _kb != 0.0 else dir
			_reel = REEL
			_hiss = 0.0
			_leaping = false
			_cool = COOLDOWN * 0.5
			velocity.y = -110.0
	return landed


## The last blow throws it: the body tumbles off and stays where it lands.
func _die() -> void:
	var body := Body.new()
	body.position = position
	body.dir = -signf(_kb) if _kb != 0.0 else dir
	body.velocity = Vector2(-body.dir * 95.0, -170.0)
	get_parent().add_child(body)
	super()


## Shorted by water it lies on its side by itself (sheet C): no quarter turn.
func _wreck_body() -> void:
	super()
	if Art.tex("ward_cat_c"):
		rotation = 0.0


func _sees(player: Player) -> bool:
	if player == null or player.dead:
		return false
	var d := player.global_position - global_position
	return absf(d.x) < SIGHT and absf(d.y) < SIGHT_DY + HALF_H


func _blocked(room: Room) -> bool:
	return is_on_wall() or not room.is_ground_at(global_position + Vector2(dir * 8.0, HALF_H + 1.0))


func _draw() -> void:
	var art := Art.tex("ward_cat")
	if art == null:
		draw_rect(Rect2(-6, -HALF_H, 12, HALF_H * 2.0), _tint(Color("8a8f8c")))
		return
	# Sheets, painted facing left. A: sit, trot A, trot B, hiss, leap, hit.
	# B (6-11): sit flicking its tail, sit looking round, trot C, trot D, landing, falling.
	var f := 0
	var c := Art.tex("ward_cat_c")  # reeling, thrown, upside down, on the floor, broken open, switched off
	if c and (broken or _reel > 0.0):
		draw_set_transform(Vector2.ZERO, 0.0, Vector2(-dir, 1.0))
		Art.draw_frame(self, c, 6, 5 if broken else 0, Vector2(0, HALF_H + Art.FLOOR_SINK), _tint(Color.WHITE), Art.CHARACTER)
		draw_set_transform(Vector2.ZERO)
		return
	if _flash > 0.0 or broken:
		f = 5
	elif _leaping:
		f = 4 if velocity.y < 0.0 else 11
	elif _hiss > 0.0:
		f = 3
	elif feral and _cool > COOLDOWN - 0.2:
		f = 10  # just landed
	elif absf(velocity.x) > 5.0:
		f = TROT[int(_t * 12.0) % 4]
	else:  # sitting: now and then a flick of the tail, a look round
		var p := fmod(_t + _phase, 5.0)
		f = 6 if p > 3.4 and p < 4.0 else (7 if p > 4.4 else 0)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2(-dir, 1.0))
	Art.draw_pose(self, art, Art.tex("ward_cat_b"), f, [0, 0, 1, 2, 3, 4], Vector2(0, HALF_H + Art.FLOOR_SINK), _tint(Color.WHITE), Art.CHARACTER)
	draw_set_transform(Vector2.ZERO)


## What the last blow leaves of it: thrown, turning over, a bounce, then on its side for good.
class Body extends CharacterBody2D:
	const BOUNCE := 0.35
	const OFF := 1.6  ## the lenses go dark this long after it lies still, s

	var dir := -1.0
	var _t := 0.0
	var _hits := 0  ## times it struck the floor
	var _rest := 0.0

	func _ready() -> void:
		collision_layer = 0
		collision_mask = Layers.WORLD | Layers.ONEWAY
		var cs := CollisionShape2D.new()
		var s := RectangleShape2D.new()
		s.size = Vector2(12, HALF_H * 2.0)
		cs.shape = s
		add_child(cs)

	func _physics_process(delta: float) -> void:
		var ts := GameState.world_time_scale()
		var dt := delta * ts
		_t += dt
		velocity.y = minf(velocity.y + GRAVITY * dt, 300.0)
		var fall := velocity.y
		velocity *= ts
		move_and_slide()
		velocity /= ts
		if is_on_wall() and _hits == 0:
			velocity.x = -velocity.x * BOUNCE
		if is_on_floor():
			velocity.x = move_toward(velocity.x, 0.0, 380.0 * dt)
			if fall > 60.0:
				_hits += 1
				Sfx.play("clank", 0.15)
				Fx.dust(get_parent(), global_position + Vector2(0, HALF_H), 4, 35.0)
				if _hits == 1:
					velocity.y = -fall * BOUNCE
					velocity.x *= 0.5
					Fx.burst(get_parent(), global_position, Palette.ELECTRIC, 5, 60.0)
			elif velocity.x == 0.0:
				_rest += dt
				if _rest > OFF + 0.4:
					set_physics_process(false)
		queue_redraw()

	func _draw() -> void:
		var turn := int(_t / 0.11) % 4  # on its back, head down, and the same two turned over
		var f := 1 + turn % 2
		if _hits > 0:
			f = 3 if _hits == 1 and not is_on_floor() else 4
			if _rest > OFF or (_rest > OFF - 0.6 and fmod(_rest, 0.2) < 0.1):  # flickering out
				f = 5
		if _hits == 0 and turn > 1:
			draw_set_transform(Vector2(0, -2), PI, Vector2(-dir, 1.0))
		else:
			draw_set_transform(Vector2.ZERO, 0.0, Vector2(-dir, 1.0))
		Art.draw_frame(self, Art.tex("ward_cat_c"), 6, f, Vector2(0, HALF_H + Art.FLOOR_SINK), Color.WHITE, Art.CHARACTER)
		draw_set_transform(Vector2.ZERO)
