class_name Washer
extends Enemy
## A Lavandaio ('L'): one of the Institute's cleaners, a Repaired body with an
## acid tank on its back. It walks its ledge slowly like a Reject; when Elia is
## ahead of it on its level it stops, winds up and lobs a glob of acid that
## leaves a burning puddle on the floor for ACID_TIME. Water dilutes the acid and
## shorts the cleaner, like every Repaired body (Enemy._shorted).
## Origin at the centre of the body: feet at +HALF_H.

const HALF_H := 17.0
const SPEED := 16.0
const GRAVITY := 800.0
const SIGHT := 104.0  ## how far ahead it sees Elia, px
const SIGHT_DY := 28.0  ## and how far above or below its feet
const WINDUP := 0.7  ## telegraph before the throw, s
const COOLDOWN := 2.2
const SPRAY_SHOW := 0.3  ## the spray pose after a throw
const NOZZLE := Vector2(21, 4)  ## the lance's tip in the spray pose, facing right
const FLIGHT := 0.5  ## time a glob takes to come down to the floor it stands on, s
const ACID := Color("b5c93a")
const ACID_DARK := Color("5d6b1d")
const ACID_HI := Color("e7f38a")

var dir := -1.0
var _t := 0.0
var _windup := 0.0
var _cool := 0.8
var _spray := 0.0


func _init() -> void:
	contact_size = Vector2(16, HALF_H * 2.0)
	aim_box = Rect2(-11, -26, 22, 43)  # head to feet


func _setup() -> void:
	hp = 4
	drop = 4
	collision_mask = Layers.WORLD | Layers.ONEWAY
	floor_snap_length = 4.0
	add_child(Fx.make_light(ACID, 0.3, 0.25))


func _defeated() -> void:
	GameState.story_beat.call_deferred("first_washer")


func _physics_process(delta: float) -> void:
	if _shorted() or _glued(delta):
		return
	var dt := delta * GameState.world_time_scale()
	_t += dt
	_cool = maxf(_cool - dt, 0.0)
	_spray = maxf(_spray - dt, 0.0)
	var room := get_parent() as Room
	var player := get_tree().get_first_node_in_group("player") as Player
	if _windup > 0.0:
		_windup -= dt
		if _windup <= 0.0:
			_throw(player)
	elif _cool <= 0.0 and _sees(player):
		_windup = WINDUP
		Sfx.play("pressure", 0.0)
	var walking := _windup <= 0.0 and _spray <= 0.0
	if walking and is_on_floor() and room:
		# Only a wall ahead turns it: knocked against one behind, it would turn every frame.
		if (is_on_wall() and get_wall_normal().x * dir < 0.0) or not room.is_ground_at(global_position + Vector2(dir * 10.0, HALF_H + 1.0)) \
				or room.is_door_at(global_position + Vector2(dir * 10.0, 0)):
			dir = -dir
	_kb = move_toward(_kb, 0.0, 600.0 * delta)
	velocity.x = (dir * SPEED * GameState.world_time_scale() if walking else 0.0) + _kb
	velocity.y = minf(velocity.y + GRAVITY * dt, 300.0)
	move_and_slide()
	_touch_player()


## Elia ahead of it, on its own level, in reach and in plain view.
func _sees(player: Player) -> bool:
	if player == null or player.dead:
		return false
	var d := player.global_position - (global_position + Vector2(0, HALF_H))
	if d.x * dir <= 0.0 or absf(d.x) > SIGHT or absf(d.y) > SIGHT_DY:
		return false
	var q := PhysicsRayQueryParameters2D.create(global_position, player.global_position + Vector2(0, -12), Layers.WORLD)
	return get_world_2d().direct_space_state.intersect_ray(q).is_empty()


## Lobs a glob that comes down on its own floor where Elia stood (not closer than
## a body length): standing there, he is hit; gone, a puddle is left.
func _throw(player: Player) -> void:
	_cool = COOLDOWN
	_spray = SPRAY_SHOW
	var reach := SIGHT * 0.5
	if player and not player.dead:
		reach = clampf(absf(player.global_position.x - global_position.x), 20.0, SIGHT)
	var g := Glob.new()
	g.position = global_position + Vector2(dir * NOZZLE.x, NOZZLE.y)
	var drop := HALF_H - NOZZLE.y  # from the lance down to the feet
	g.vel = Vector2(dir * (reach - NOZZLE.x) / FLIGHT, drop / FLIGHT - 0.5 * Glob.GRAVITY * FLIGHT)
	get_parent().add_child(g)
	Sfx.play("spray")


func _draw() -> void:
	var art := Art.tex("washer")
	if art:
		# Sheet: 4 walk frames, wind-up, spray, flinch. Painted facing left.
		draw_set_transform(Vector2.ZERO, 0.0, Vector2(-dir, 1.0))
		var f := int(_t * 5.0) % 4
		if _flash > 0.0 or broken:
			f = 6
		elif _spray > 0.0:
			f = 5
		elif _windup > 0.0:
			f = 4
		Art.draw_frame(self, art, 7, f, Vector2(0, HALF_H + Art.FLOOR_SINK), _tint(Color.WHITE), Art.CHARACTER)
		draw_set_transform(Vector2.ZERO)
		return
	# Placeholder on the texel grid: a hunched body, the tank on its back, the lance.
	var body := _tint(Color("6f6a55"))
	draw_rect(Rect2(-7, -HALF_H + 4, 14, HALF_H * 2.0 - 4), body)
	draw_rect(Rect2(-dir * 7 - 4, -HALF_H + 7, 6, 14), _tint(Color("55605c")))
	draw_rect(Rect2(dir * 4, -5, dir * 12, 2), _tint(Color("3a3f3c")))
	draw_rect(Rect2(-3 + dir * 2, -HALF_H + 6, 2, 2), Palette.HOSTILE)


## A glob of acid in flight: it burns Elia on contact and leaves a Puddle where
## it lands; into water it just fizzles out.
class Glob extends Area2D:
	const GRAVITY := 600.0
	var vel := Vector2.ZERO
	var life := 2.0

	func _ready() -> void:
		collision_layer = 0
		collision_mask = Layers.PLAYER
		monitorable = false
		var cs := CollisionShape2D.new()
		var s := CircleShape2D.new()
		s.radius = 2.5
		cs.shape = s
		add_child(cs)
		body_entered.connect(_on_body)

	func _physics_process(delta: float) -> void:
		var dt := delta * GameState.world_time_scale()
		life -= dt
		vel.y += GRAVITY * dt
		position += vel * dt
		var room := get_parent() as Room
		if life <= 0.0 or room == null:
			queue_free()
			return
		if room.is_water_at(position):
			Sfx.play("splash")
			Fx.drops(room, position, Washer.ACID, 5, 40.0)
			queue_free()
		elif vel.y > 0.0 and room.is_ground_at(position):
			var p := Puddle.new()
			# On the texel grid, on top of the block it hit.
			p.position = Vector2(snappedf(position.x, 1.0 / Art.SCALE), floorf(position.y / Room.TILE) * Room.TILE)
			room.add_child(p)
			Sfx.play("sizzle")
			queue_free()
		queue_redraw()

	func _on_body(body: Node2D) -> void:
		if body is Player:
			body.corrode(1, global_position)
			Fx.drops(get_parent(), global_position, Washer.ACID, 6, 40.0)
			queue_free()

	func _draw() -> void:
		var art := Art.tex("acid_glob")
		if art:
			# Painted flying right with its trail behind: turned along its flight.
			var size := Vector2(art.get_size()) / Art.SCALE
			draw_set_transform(Vector2.ZERO, vel.angle())
			draw_texture_rect(art, Rect2(Vector2(-size.x * 0.7, -size.y * 0.5), size), false)
			draw_set_transform(Vector2.ZERO)
			return
		draw_circle(Vector2.ZERO, 2.5, Washer.ACID_DARK)
		draw_circle(Vector2(-0.5, -0.5), 1.5, Washer.ACID)
		draw_rect(Rect2(-1, -1.5, 0.5, 0.5), Washer.ACID_HI)


## Acid on the floor: burns whoever stands in it until it dries out after
## ACID_TIME (it blinks in its last second). Water washes it away at once. It
## spreads up to HALF_W each way, but only over the floor it fell on.
class Puddle extends Area2D:
	const ACID_TIME := 4.0
	const HALF_W := 12.0
	var life := ACID_TIME
	var left := -HALF_W
	var right := HALF_W
	var _t := 0.0

	func _ready() -> void:
		var room := get_parent() as Room
		if room:
			left = _reach(room, -1.0)
			right = _reach(room, 1.0)
		if right - left < 4.0:  # it hit the side of a block: nothing to spread on
			queue_free()
			return
		collision_layer = 0
		collision_mask = Layers.PLAYER
		monitorable = false
		var cs := CollisionShape2D.new()
		var s := RectangleShape2D.new()
		s.size = Vector2(maxf(right - left - 4.0, 2.0), 6.0)
		cs.shape = s
		cs.position = Vector2((left + right) * 0.5, -3)
		add_child(cs)
		var l := Fx.make_light(Washer.ACID, 0.35, 0.3)
		l.position = Vector2((left + right) * 0.5, -2)
		add_child(l)

	## How far it spreads towards `side`, a texel at a time: floor below, air above.
	func _reach(room: Room, side: float) -> float:
		var x := 0.0
		var step := 1.0 / Art.SCALE
		while absf(x) < HALF_W:
			var nx := x + side * step
			if not room.is_ground_at(position + Vector2(nx, 1)) or room.is_ground_at(position + Vector2(nx, -1)):
				break
			x = nx
		return x

	func _physics_process(delta: float) -> void:
		var dt := delta * GameState.world_time_scale()
		life -= dt
		_t += dt
		var room := get_parent() as Room
		if life <= 0.0 or (room and room.is_water_at(position + Vector2(0, -2))):
			queue_free()
			return
		for b in get_overlapping_bodies():
			if b is Player:
				b.corrode(1, global_position)
		queue_redraw()

	func _draw() -> void:
		if life < 1.0 and fmod(life, 0.2) < 0.08:
			return
		var art := Art.tex("acid_puddle")
		if art:
			# Stretched over the floor it spread on, flat bottom on the floor's top.
			var h := art.get_height() / Art.SCALE
			draw_texture_rect(art, Rect2(Vector2(left, -h), Vector2(right - left, h)), false)
			return
		# A flat pool one texel row at a time, thinner towards the ends, with
		# bubbles that rise and pop along its surface.
		var l := int(left * Art.SCALE)
		var r := int(right * Art.SCALE)
		var half := maxf((r - l) * 0.5, 1.0)
		for x in range(l, r):
			var edge := minf(x - l + 1, r - x) / half
			var h := 1 + int(clampf(edge, 0.0, 1.0) * 3.0)
			for y in h:
				Art.texel(self, Vector2i(x, -1 - y), Washer.ACID if y == h - 1 else Washer.ACID_DARK)
		for i in 4:
			var ph := fmod(_t * 1.3 + i * 0.37, 1.0)
			var bx := l + 3 + int((0.5 + 0.5 * sin(i * 12.9)) * maxf(r - l - 6, 0))
			Art.texel(self, Vector2i(bx, -4 - int(ph * 4.0)), Washer.ACID_HI if ph < 0.8 else Washer.ACID)
