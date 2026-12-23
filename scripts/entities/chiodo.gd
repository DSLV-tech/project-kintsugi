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


func _physics_process(delta: float) -> void:
	_t += delta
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
	if not _leaping:
		velocity.x = dir * speed
	velocity.y = minf(velocity.y + GRAVITY * delta, 400.0)
	move_and_slide()
	_still = _still + delta if speed == 0.0 and is_on_floor() and not _leaping else 0.0
	queue_redraw()


## One step of following and helping; returns his running speed.
func _act(player: Player, room: Room, delta: float) -> float:
	if room.is_water_at(global_position + Vector2(0, -4)):
		_catch_up(player, room)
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
	var dx := to.x + side * heel - global_position.x
	var below := to.y - global_position.y
	# Elia on a floor below, under a catwalk he stands on: he drops through.
	if below > 24.0 and is_on_floor() and absf(to.x - global_position.x) < 64.0 \
			and room.tile_at_world(global_position + Vector2(0, 2)) == "=":
		_drop = 0.25
	if absf(dx) < 6.0:
		_stuck = 0.0
		return 0.0
	dir = signf(dx)
	var speed := RUN if absf(dx) > 80.0 else TROT
	var ahead := global_position + Vector2(dir * 12.0, 0)
	var held := room.is_water_at(ahead + Vector2(0, -4)) or room.tile_at_world(ahead + Vector2(0, 2)) == "^" \
			or room.tile_at_world(ahead + Vector2(0, -8)) == "B"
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
	# Painted facing right: sitting, trot A, trot B, crouched growling, leaping bite, yelping.
	var f := 0
	if _leaping:
		f = 4
	elif _growl > 0.0:
		f = 3
	elif absf(velocity.x) > 5.0 or not is_on_floor():
		f = 1 + int(_t * (12.0 if absf(velocity.x) > TROT + 10.0 else 7.0)) % 2
	elif waiting or _still > 0.6:
		f = 3 if _boss_near() else 0
	else:
		f = 1
	draw_set_transform(Vector2.ZERO, 0.0, Vector2(dir, 1.0))
	Art.draw_frame(self, art, 6, f, Vector2(0, Art.FLOOR_SINK), Color.WHITE, Art.CHARACTER)
	draw_set_transform(Vector2.ZERO)
