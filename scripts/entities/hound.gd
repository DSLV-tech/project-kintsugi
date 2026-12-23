class_name Hound
extends Enemy
## A cane da traccia ('H'): a new robot dog the Aurea sends down after Elia, in
## packs. It sniffs along its ledge; when Elia is on its level and in sight it
## gallops at him, crouches and lunges. It stops at the edge of its ledge.
## A machine like the rest: the water shorts it (Enemy._shorted).
## Origin at the centre of the body: feet at +HALF_H.

const HALF_H := 9.0
const PATROL := 22.0
const RUN := 92.0
const GRAVITY := 800.0
const SIGHT := 150.0  ## how far it sees Elia on its level, px
const SIGHT_DY := 24.0
const POUNCE_AT := 44.0  ## crouches when Elia is this close
const CROUCH := 0.35  ## telegraph before the lunge, s
const LUNGE := Vector2(190.0, -150.0)
const COOLDOWN := 0.9
const NOTICE := 170.0  ## first_hounds the first time Elia comes this close to one

var dir := -1.0
var _t := 0.0
var _crouch := 0.0
var _cool := 0.0
var _lunging := false
var _sniff := 0.0
var _noticed := false
const GALLOP := [1, 8, 2, 9]


func _init() -> void:
	contact_size = Vector2(22, HALF_H * 2.0)
	aim_box = Rect2(-16, -14, 32, 23)
	impact = "claw"


func _setup() -> void:
	hp = 3
	drop = 3
	collision_mask = Layers.WORLD | Layers.ONEWAY
	floor_snap_length = 4.0
	_sniff = randf_range(0.5, 2.0)
	add_child(Fx.make_light(Palette.HOSTILE, 0.25, 0.2))


func _physics_process(delta: float) -> void:
	if _shorted() or _glued(delta):
		return
	var ts := GameState.world_time_scale()
	var dt := delta * ts
	_t += dt
	_cool = maxf(_cool - dt, 0.0)
	var room := get_parent() as Room
	var player := get_tree().get_first_node_in_group("player") as Player
	if not _noticed and player and global_position.distance_to(player.global_position) < NOTICE:
		_noticed = true
		GameState.story_beat.call_deferred("first_hounds")
	var speed := 0.0
	if _lunging:
		if is_on_floor() and velocity.y >= 0.0:
			_lunging = false
			_cool = COOLDOWN
	elif _crouch > 0.0:
		_crouch -= dt
		if _crouch <= 0.0 and is_on_floor():
			_lunging = true
			velocity.y = LUNGE.y
			Sfx.play("bark", 0.1)
	elif _sees(player):
		var dx := player.global_position.x - global_position.x
		dir = signf(dx) if dx != 0.0 else dir
		if absf(dx) < POUNCE_AT and _cool <= 0.0:
			_crouch = CROUCH
			Sfx.play("growl", 0.1)
		elif not _blocked(room):
			speed = RUN
	elif is_on_floor() and room:
		_sniff -= dt
		if _sniff < 0.0:
			speed = PATROL  # trots on, then stops to sniff again
			if _sniff < -2.5:
				_sniff = randf_range(0.8, 2.0)
		if _blocked(room):
			dir = -dir
	_kb = move_toward(_kb, 0.0, 600.0 * delta)
	velocity.x = (dir * LUNGE.x if _lunging else dir * speed) + _kb / ts
	velocity.y = minf(velocity.y + GRAVITY * dt, 300.0)
	_slide_world(ts)
	_touch_player()


## Elia on its own level, ahead or behind, in reach.
func _sees(player: Player) -> bool:
	if player == null or player.dead:
		return false
	var d := player.global_position - global_position
	return absf(d.x) < SIGHT and absf(d.y) < SIGHT_DY + HALF_H


func _blocked(room: Room) -> bool:
	if room == null:
		return true
	return is_on_wall() or not room.is_ground_at(global_position + Vector2(dir * 12.0, HALF_H + 1.0)) \
		or room.is_door_at(global_position + Vector2(dir * 12.0, 0))


func _draw() -> void:
	var art := Art.tex("hound")
	if art == null:
		draw_rect(Rect2(-11, -HALF_H, 22, HALF_H * 2.0), _tint(Color("d8d2c4")))
		return
	# Sheets, painted facing left. A: sniff, gallop A, gallop B, crouch, lunge, hit.
	# B (6-11): nose to the floor, listening, gallop C, gallop D, skidding, growling.
	var f := 0
	if _flash > 0.0 or broken:
		f = 5
	elif _lunging:
		f = 4
	elif _crouch > 0.0:
		f = 3
	elif _cool > COOLDOWN - 0.2:
		f = 10  # skids to a stop after the lunge
	elif absf(velocity.x) > 40.0:
		f = GALLOP[int(_t * 14.0) % 4]
	elif absf(velocity.x) > 5.0:
		f = GALLOP[int(_t * 6.0) % 4]
	elif _cool > 0.0:
		f = 11  # growls, waiting to pounce again
	else:  # sniffing: nose down, up, an ear to listen
		var p := fmod(_t, 2.4)
		f = 6 if p < 1.0 else (0 if p < 1.8 else 7)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2(-dir, 1.0))
	Art.draw_pose(self, art, Art.tex("hound_b"), f, [0, 0, 1, 2, 4, 3], Vector2(0, HALF_H + Art.FLOOR_SINK), _tint(Color.WHITE), Art.CHARACTER)
	draw_set_transform(Vector2.ZERO)
