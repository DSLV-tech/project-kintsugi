class_name Chiodo
extends CharacterBody2D
## Chiodo, the companion: an old prototype dog of the Project, repaired with the
## same gold resin as Elia (docs/narrativa.md). In the Sfioratore ('c') he sits by
## the cradle; once flood_enter has played and Elia comes near, dog_meet plays and
## from then on he follows Elia: main puts him beside Elia in every room.
## He helps when he can, not always: an enemy on his level and close may get a
## growl and a leaping bite (1 damage), on his own time. Never a boss: with one in
## the room he hangs back, crouched and growling. Nothing hurts him and he blocks
## nothing; he keeps out of water. Left too far behind or stuck, he catches up
## where Elia last stood on safe ground.
## Some rooms call to him ("dog" in RoomsData, _errand): he barks at the armoured
## glass, sniffs Brando's charges, stands between Elia and Brando, lies down by the
## first bed. He will not set foot on polished floor ("polish"): he waits at its
## edge or jumps it. In the Soglia he leads Elia through the filter (_guide).
## Origin at the feet.

const HALF_H := 9.0  ## as tall as a hound
const GRAVITY := 900.0
const TROT := 80.0
const RUN := 150.0  ## a little quicker than Elia (140), so he keeps up
const JUMP := -300.0  ## about three tiles up
const HEEL := 26.0  ## he stays this far behind Elia
const AFRAID_HEEL := 64.0  ## and this far with a boss in the room
const MEET := 60.0  ## dog_meet when Elia comes this close
const BITE_RANGE := 90.0
const BITE_DY := 20.0
const GROWL := 0.4  ## before the leap, s
const LEAP := Vector2(170.0, -170.0)
const BITE_COOL := Vector2(4.0, 8.0)  ## between two tries, s
const BITE_CHANCE := 0.5  ## he does not always go
const CATCH_UP := 240.0  ## farther than this, he reappears behind Elia
const BARKS := 3  ## at the glass, then he follows again
const BARK_EVERY := 0.6
const EDGE := 13.0  ## he stops this far from polished floor
const GUIDE := 22.0  ## and this far from a shaft of the filter
const AIR_ACCEL := 900.0  ## in the air he only bends his flight: no stopping or turning short
const LANDING := 0.12  ## paws taking the ground, s
const STUCK := 1.5  ## or held back this long by a wall, a gap or water

var waiting := false
var dir := 1.0
var _t := 0.0
var _still := 0.0  ## how long he has stood at heel: then he sits
var _stuck := 0.0
var _cool := 2.0
var _growl := 0.0
var _leaping := false
var _bit := false
var _target: Variant  ## an Enemy, or a freed one
var _drop := 0.0  ## falling through a catwalk
var _hop := false  ## in the air over polished floor
var _yelp := 0.0  ## s left of the yelp
var _doing := ""  ## what he does where he stands: bark, sniff, lie, growl, wary
var _barks := 0
var _bark_t := 0.0
var _look := 1.0  ## the way he is drawn: he does not turn round in the air
var _air := 0.0  ## s off the ground
var _landed := 0.0  ## s left of the landing
var _rested := false  ## the filter was resting a moment ago


func _ready() -> void:
	add_to_group("companion")
	collision_layer = 0
	collision_mask = Layers.WORLD | Layers.ONEWAY
	floor_snap_length = 4.0
	var cs := CollisionShape2D.new()
	var s := RectangleShape2D.new()
	s.size = Vector2(18, HALF_H * 2.0)
	cs.shape = s
	cs.position = Vector2(0, -HALF_H)
	add_child(cs)
	add_child(Fx.make_light(Palette.GOLD, 0.15, 0.15))
	GameState.dialogue_requested.connect(_on_dialogue)


## A scene he has a part in ("scene" in the room's "dog"): he goes on moving while
## its lines hold the game still.
func _on_dialogue(id: String) -> void:
	var room := get_parent() as Room
	if room and id == String(room.info.get("dog", {}).get("scene", "")):
		process_mode = Node.PROCESS_MODE_ALWAYS


func _physics_process(delta: float) -> void:
	_t += delta
	if process_mode == Node.PROCESS_MODE_ALWAYS and not get_tree().paused:
		process_mode = Node.PROCESS_MODE_INHERIT  # the scene is over
	_yelp = maxf(_yelp - delta, 0.0)
	_doing = ""
	var player := get_tree().get_first_node_in_group("player") as Player
	var room := get_parent() as Room
	var speed := 0.0
	if waiting:
		if player and not player.dead and GameState.memories_read.has("flood_enter") \
				and global_position.distance_to(player.global_position) < MEET:
			waiting = false
			dir = signf(player.global_position.x - global_position.x)
			GameState.story_beat.call_deferred("dog_meet")
	elif player and room:
		speed = _act(player, room, delta)
	_drop = maxf(_drop - delta, 0.0)
	collision_mask = Layers.WORLD if _drop > 0.0 else Layers.WORLD | Layers.ONEWAY
	if is_on_floor():
		_look = dir
	if is_on_floor() and velocity.y >= 0.0:
		if not _leaping and not _hop:
			velocity.x = dir * speed
	elif not _leaping and not _hop:
		velocity.x = move_toward(velocity.x, dir * speed, AIR_ACCEL * delta)
	elif velocity.x != 0.0:
		_look = signf(velocity.x)
	velocity.y = minf(velocity.y + GRAVITY * delta, 400.0)
	var grounded := is_on_floor()
	move_and_slide()
	_landed = maxf(_landed - delta, 0.0)
	if is_on_floor():
		if _air > 0.25:
			_landed = LANDING
			Fx.dust(get_parent(), global_position, 4, 30.0)
		_air = 0.0
	else:
		if grounded and velocity.y < 0.0:
			Fx.dust(get_parent(), global_position, 3, 30.0)
		_air += delta
	_still = _still + delta if speed == 0.0 and is_on_floor() and not _leaping and not _hop else 0.0
	queue_redraw()


## One step of following and helping; returns his running speed.
func _act(player: Player, room: Room, delta: float) -> float:
	if room.is_water_at(global_position + Vector2(0, -4)):
		_catch_up(player, room)
		return 0.0
	if _hop:
		_hop = not (is_on_floor() and velocity.y >= 0.0)
		return 0.0
	var polish: Array = room.info.get("polish", [])
	if polish and is_on_floor() and not _leaping \
			and global_position.x > float(polish[0]) and global_position.x < float(polish[1]):
		_cry()  # set down on it: off he goes, on the nearer side
		_growl = 0.0
		_jump_polish(signf(global_position.x - (float(polish[0]) + float(polish[1])) * 0.5))
		return 0.0
	if _leaping:
		_bite()
		if is_on_floor() and velocity.y >= 0.0:
			_leaping = false
			_target = null
			_cool = randf_range(BITE_COOL.x, BITE_COOL.y)
		return 0.0
	if _growl > 0.0:
		_growl -= delta
		if not _alive(_target):
			_growl = 0.0
		elif _growl <= 0.0 and is_on_floor():
			dir = signf(_target.global_position.x - global_position.x)
			_leaping = true
			_bit = false
			velocity = Vector2(dir * LEAP.x, LEAP.y)
			Sfx.play("dog_bark", 0.1)
		return 0.0
	var boss := _boss()
	var afraid := boss != null
	_cool -= delta
	if _cool <= 0.0 and not afraid and is_on_floor():
		_target = _prey()
		if _target and randf() < BITE_CHANCE:
			_growl = GROWL
			dir = signf(_target.global_position.x - global_position.x)
			Sfx.play("dog_growl", 0.1)
			return 0.0
		_cool = randf_range(1.5, 3.0)
	var to := player.global_position
	if global_position.distance_to(to) > CATCH_UP and player.is_on_floor():
		_catch_up(player, room)
		return 0.0
	# At heel behind Elia; with a boss, on Elia's far side from it. Where that is a
	# door or the room's edge (Elia just came in), on the other side of him.
	var side := -float(player.facing)
	var heel := HEEL
	if afraid:
		var away := signf(to.x - boss.global_position.x)
		side = away if away != 0.0 else side
		heel = AFRAID_HEEL
	if not _room_for(room, to.x + side * heel, to.y):
		side = -side
	var goal := to.x + side * heel
	var own := _errand(player, room)
	if not is_nan(own):  # somewhere of his own to be, on the room's floor
		goal = own
		to = Vector2(own, room.get_spawn("1").y)
	var wary := false
	if polish and goal > float(polish[0]) - EDGE and goal < float(polish[1]) + EDGE:
		wary = true  # Elia is on it: he waits at the edge, on the side he is on
		var right := global_position.x > (float(polish[0]) + float(polish[1])) * 0.5
		goal = float(polish[1]) + EDGE if right else float(polish[0]) - EDGE
	var dx := goal - global_position.x
	var below := to.y - global_position.y
	# Elia on a floor below, under a catwalk he stands on: he drops through.
	if below > 24.0 and is_on_floor() and absf(to.x - global_position.x) < 64.0 \
			and room.tile_at_world(global_position + Vector2(0, 2)) == "=":
		_drop = 0.25
	if absf(dx) < 6.0:
		_stuck = 0.0
		if not is_nan(own):
			_arrived(room)
		elif wary:
			_doing = "wary"
			dir = signf(player.global_position.x - global_position.x)
		return 0.0
	dir = signf(dx)
	var speed := RUN if absf(dx) > 80.0 else TROT
	var ahead := global_position + Vector2(dir * 12.0, 0)
	if polish and is_on_floor() and ahead.x > float(polish[0]) and ahead.x < float(polish[1]):
		_jump_polish(dir)
		return 0.0
	var held := room.is_water_at(ahead + Vector2(0, -4)) or room.tile_at_world(ahead + Vector2(0, 2)) == "^" \
			or room.tile_at_world(ahead + Vector2(0, -8)) == "B"
	var filter := _filter()
	if filter and not filter.resting() and filter.shaft_at(ahead.x) and not filter.shaft_at(global_position.x):
		return 0.0  # he never walks into the light while it burns
	if is_on_floor() and is_on_wall() and not held:
		# A step he can top (open three tiles up), or a door, a shutter, a high wall: he waits.
		held = room.is_ground_at(ahead + Vector2(0, -44)) or room.is_door_at(ahead + Vector2(0, -8)) \
				or not room.is_ground_at(ahead + Vector2(0, -8))
	if is_on_floor() and not held:
		if is_on_wall() or (-below > 24.0 and absf(to.x - global_position.x) < 56.0):
			velocity.y = JUMP  # a step or a ledge up, or Elia just above
		elif not room.is_ground_at(ahead + Vector2(0, 2)) and below <= 8.0 and player.is_on_floor():
			velocity.y = JUMP  # a gap with Elia across it
	if held:
		speed = 0.0
	_stuck = _stuck + delta if (held or absf(get_real_velocity().x) < 5.0) and absf(dx) > 40.0 else 0.0
	if _stuck > STUCK and player.is_on_floor():
		_catch_up(player, room)
		return 0.0
	return speed


## Where he has something of his own to do, x in the room, or NAN: at heel then.
func _errand(player: Player, room: Room) -> float:
	var filter := _filter()
	if filter:
		return _guide(player, filter)
	var spot: Dictionary = room.info.get("dog", {})
	if spot.is_empty() or absf(player.global_position.x - float(spot["at"])) > float(spot["near"]) \
			or (spot["do"] == "bark" and _barks >= BARKS):
		return NAN
	return float(spot["at"])


## Standing at his errand's place.
func _arrived(room: Room) -> void:
	var filter := _filter()
	if filter:
		var player := get_tree().get_first_node_in_group("player") as Player
		dir = signf(filter.next_shaft(player.global_position.x) - global_position.x)
		_doing = "bark" if filter.resting() else "growl"
		return
	var spot: Dictionary = room.info["dog"]
	dir = float(spot["look"])
	_doing = String(spot["do"])
	if _doing == "bark":
		_bark_t -= get_physics_process_delta_time()
		if _bark_t <= 0.0:
			_bark_t = BARK_EVERY
			_barks += 1
			Sfx.play("dog_bark", 0.1)


## In the Soglia: he waits before the next shaft on Elia's way, growling while it
## burns; when it rests he barks and, with Elia close behind, goes through and
## calls him from the other side.
func _guide(player: Player, filter: PurityFilter) -> float:
	var x := global_position.x
	var elia := player.global_position.x
	if filter.caught_t > 0.0 and _yelp <= 0.0:
		_cry()
	if filter.resting() != _rested:
		_rested = filter.resting()
		if absf(elia - x) < 160.0:
			Sfx.play("dog_bark" if _rested else "dog_growl", 0.1)
	var shaft := filter.next_shaft(elia)
	if is_nan(shaft):
		return NAN
	var clear := PurityFilter.HALF + GUIDE
	if x < shaft + PurityFilter.HALF or (filter.can_cross() and absf(elia - x) < 90.0):
		return shaft - clear
	return shaft + clear


func _filter() -> PurityFilter:
	var f := get_tree().get_first_node_in_group("filter") as PurityFilter
	return f if f and f.active() and not f.is_queued_for_deletion() and f.get_parent() == get_parent() else null


## A yelp: the light on Elia, or polished floor under his own paws.
func _cry() -> void:
	_yelp = 0.6
	Sfx.play("dog_yelp", 0.1)


func _jump_polish(toward: float) -> void:
	dir = toward if toward != 0.0 else dir
	_hop = true
	velocity = Vector2(dir * RUN, JUMP)


## Whether he can stand at `x` on Elia's level: inside the room, not in a door.
func _room_for(room: Room, x: float, y: float) -> bool:
	var at := Vector2(x, y - 8.0)
	return x > Room.TILE and x < room.pixel_size().x - Room.TILE \
			and not room.is_door_at(at) and not room.is_ground_at(at)


## Reappears at heel where Elia last stood on safe ground.
func _catch_up(player: Player, room: Room) -> void:
	_stuck = 0.0
	_leaping = false
	_growl = 0.0
	var at := player.last_safe if player.last_safe != Vector2.ZERO else player.global_position
	var back := at - Vector2(player.facing * HEEL, 0)
	var spot := back if room.is_safe_ground(back) else at
	if room.is_water_at(spot + Vector2(0, -4)):
		return  # nowhere dry to stand yet
	global_position = spot
	velocity = Vector2.ZERO
	dir = float(player.facing)


func _bite() -> void:
	if _bit or not _alive(_target):
		return
	var mouth := global_position + Vector2(dir * 10.0, -HALF_H)
	if mouth.distance_to(_target.global_position) < 14.0 + _target.contact_size.x * 0.5:
		_bit = true
		_target.hit(1, global_position)


## The closest enemy on his level, ahead or behind, in reach: no boss.
func _prey() -> Enemy:
	var best: Enemy = null
	var best_d := BITE_RANGE
	for n in get_tree().get_nodes_in_group("enemy"):
		var e := n as Enemy
		if not _alive(e) or e.is_in_group("boss"):
			continue
		var d := e.global_position - (global_position + Vector2(0, -HALF_H))
		if absf(d.y) < BITE_DY + e.contact_size.y * 0.5 and absf(d.x) < best_d:
			best = e
			best_d = absf(d.x)
	return best


## Untyped: the target may have been freed (killed by the water, by Elia) mid-leap.
func _alive(e: Variant) -> bool:
	return is_instance_valid(e) and e is Enemy and not e._dead and not e.broken


## A boss still standing in the room, or null.
func _boss() -> Node2D:
	for b in get_tree().get_nodes_in_group("boss"):
		if is_instance_valid(b) and not (b is Enemy and (b as Enemy)._dead):
			return b
	return null


func _boss_near() -> bool:
	return _boss() != null


func _draw() -> void:
	var art := Art.tex("dog")
	if art == null:
		draw_rect(Rect2(-9, -HALF_H * 2.0, 18, HALF_H * 2.0), Color("5a5048"))
		return
	# Both sheets painted facing right. A: sitting, trot A, trot B, crouched growling, leaping bite,
	# yelping. B (6-11): standing, lying, lying with eyes shut, sniffing, barking, recoiling.
	# Jump: crouching, taking off, rising, at the top, coming down, landing.
	var f := 0
	var jump := -1
	if _air > 0.04:
		jump = 1 if velocity.y < -200.0 else (2 if velocity.y < -70.0 else (3 if velocity.y < 80.0 else 4))
	elif _landed > 0.0:
		jump = 5
	if _yelp > 0.0:
		f = 5
	elif _leaping and velocity.y > -110.0:  # jaws open once he is up
		f = 4
	elif jump >= 0 and Art.tex("dog_jump"):
		draw_set_transform(Vector2.ZERO, 0.0, Vector2(_look, 1.0))
		Art.draw_frame(self, Art.tex("dog_jump"), 6, jump, Vector2(0, Art.FLOOR_SINK), Color.WHITE, Art.CHARACTER)
		draw_set_transform(Vector2.ZERO)
		return
	elif _growl > 0.0:
		f = 3
	elif absf(velocity.x) > 5.0 or not is_on_floor():
		f = 1 + int(_t * (12.0 if absf(velocity.x) > TROT + 10.0 else 7.0)) % 2
	elif _doing == "lie":
		f = 8 if fmod(_t, 6.0) > 3.5 else 7
	elif _doing == "sniff":
		f = 9 if fmod(_t, 3.0) < 2.2 else 6
	elif _doing == "bark":
		f = 10 if fmod(_t, 0.6) < 0.35 else 6
	elif _doing == "growl":
		f = 3
	elif _doing == "wary":
		f = 11
	elif waiting or _still > 0.6:
		f = 3 if _boss_near() else 0
	else:
		f = 1
	draw_set_transform(Vector2.ZERO, 0.0, Vector2(_look, 1.0))
	Art.draw_pose(self, art, Art.tex("dog_b"), f, [1, 0, 0, 1, 5, 3], Vector2(0, Art.FLOOR_SINK), Color.WHITE, Art.CHARACTER)
	draw_set_transform(Vector2.ZERO)
