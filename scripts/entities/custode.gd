class_name Custode
extends Enemy
## The Custode Primario ('U'), boss of the Archivio Clinico at the end of Act I:
## the archive's head security drone. It teaches the Saldatura d'oro (the dash):
## Elia is untouchable while dashing.
## It hovers beside Elia and takes turns between two attacks (Elia on a catwalk, out
## of the swoop's way: always the slam). Its body hurts only in them:
## - the swoop: the lens charges (tell), then it dives along the floor at chest
##   height, too low to jump: dash through it;
## - the slam: arms up over Elia (tell), it stops following him for LOCK, then drops,
##   clamps first, and sparks run along the floor (dash out). It never drops into the
##   spikes. Then it lies dazed for DAZE: hit it.
## Struck while it hovers, it answers at once.
## At half health everything is quicker and the swoop comes back once. Beaten, it falls and stays a wreck;
## custode_end plays and it is gone for good.
## Flies through everything: it moves its position itself, no physics.
## Origin at the centre of the body; the painted sheet's bottom is at +ART_FEET.

enum State { HOVER, CHARGE, SWOOP, PULLUP, RAISE, SLAM, DAZED, BEATEN }

const HP := 12
const HOVER := 74.0  ## origin above the floor while hovering
const SWOOP_UP := 34.0  ## origin above the floor in the swoop: its box reaches 62 px, over a jump
const SWOOP_SPEED := 290.0
const SWOOP_RUN := 340.0  ## how far it dives past where it started, px
const CHARGE := 0.75  ## lens charging, s
const RAISE := 0.7  ## arms up over Elia, s
const LOCK := 0.2  ## it no longer follows Elia in the last of a tell, s
const BACK := 0.5  ## lens charging again before the swoop back, s
const DROP := 430.0  ## slam speed, px/s
const SPARK_REACH := 46.0  ## the slam's sparks hurt this far along the floor
const DAZE := 1.6
const COOLDOWN := 1.3
const NOTICE := 180.0
const ART_FEET := 33.0
## The wreck (B5) is painted with its claws splayed below the body: on the floor it
## sinks this much more, so the hull rests on the tiles and the claws lie flat.
const WRECK_SINK := 8.0
const TITLE := "Custode Primario"

var dir := -1.0
var state := State.HOVER
var _t := 0.0
var _state_t := 0.0
var _cool := 1.2
var _turn := 0  ## even: swoop next, odd: slam
var _floor_y := 0.0
var _left := 0.0
var _right := 0.0
var _swoop_from := 0.0
var _impact_t := 0.0  ## the clamps-on-the-floor pose after a slam, s left
var _hit_t := 0.0  ## the lamp-shattering pose after a blow, s left
var _fall_v := 0.0
var _again := false  ## angry: this swoop comes back once
var _angry := false
var _noticed := false


func _init() -> void:
	contact_size = Vector2(44, 56)
	aim_box = Rect2(-26, -30, 52, 60)
	impact = "ram"


## Placed at its feet on the floor ('U'); it lifts to its hovering height.
func _setup() -> void:
	hp = HP
	drop = 16
	collision_mask = 0  # flies through walls; still on the ENEMY layer, for Elia's blows
	_floor_y = position.y
	position.y -= HOVER
	var room := get_parent() as Room
	if room:
		_left = Room.TILE * 3.0
		_right = room.width * Room.TILE - Room.TILE * 3.0
	else:
		_left = position.x - 300.0
		_right = position.x + 300.0
	add_child(Fx.make_light(Palette.HOSTILE, 0.45, 0.5))
	add_to_group("boss")


func _physics_process(delta: float) -> void:
	var dt := delta * GameState.world_time_scale()
	_t += dt
	_impact_t = maxf(_impact_t - dt, 0.0)
	_hit_t = maxf(_hit_t - dt, 0.0)
	if state == State.BEATEN:
		_beaten(dt)
		return
	var player := get_tree().get_first_node_in_group("player") as Player
	if player == null:
		return
	if not _noticed:
		position.y = _floor_y - HOVER + sin(_t * 2.0) * 3.0
		if global_position.distance_to(player.global_position) < NOTICE:
			_noticed = true
			GameState.story_beat.call_deferred("custode_intro")
			_seal(true)
			Sfx.play("charge")
		return
	if _glue_t > 0.0:
		_glue_t -= dt
		return
	var quick := 0.7 if _angry else 1.0
	var px := player.global_position.x
	_state_t -= dt
	match state:
		State.HOVER:
			_face(px)
			# Keeps off to one side of Elia, above jumping height.
			var side := -1.0 if position.x < px else 1.0
			_fly_to(Vector2(px + side * 90.0, _floor_y - HOVER + sin(_t * 2.0) * 3.0), 110.0, dt)
			_cool -= dt
			if _cool <= 0.0 and not player.dead:
				_turn += 1
				if player.is_on_floor() and player.global_position.y < _floor_y - SWOOP_UP:
					_turn = 2  # up on a catwalk: the slam, then the swoop again
				if _turn % 2 == 1:
					_again = _angry
					_enter(State.CHARGE, CHARGE * quick)
					Sfx.play("charge")
				else:
					_enter(State.RAISE, RAISE * quick)
		State.CHARGE:
			# Shudders as the lens charges; before the swoop back it is still low, and rises.
			position.y = move_toward(position.y, _floor_y - HOVER + sin(_t * 30.0), 160.0 * dt)
			if _state_t > LOCK:
				_face(px)
			if _state_t <= 0.0:
				_swoop_from = position.x
				_enter(State.SWOOP, 0.0)
				Sfx.play("dash")
		State.SWOOP:
			position.x += dir * SWOOP_SPEED * (1.2 if _angry else 1.0) * dt
			position.y = move_toward(position.y, _floor_y - SWOOP_UP, 260.0 * dt)
			if absf(position.x - _swoop_from) > SWOOP_RUN or position.x < _left or position.x > _right:
				position.x = clampf(position.x, _left, _right)
				if _again:
					_again = false
					_enter(State.CHARGE, BACK)
					Sfx.play("charge")
				else:
					_enter(State.PULLUP, 0.5)
		State.PULLUP:
			position.y = move_toward(position.y, _floor_y - HOVER, 160.0 * dt)
			if _state_t <= 0.0:
				_back_to_hover(quick)
		State.RAISE:
			if _state_t > LOCK:
				_fly_to(Vector2(_footing(px), _floor_y - HOVER - 6.0), 170.0, dt)
				if _footing(position.x) != position.x:  # still over the spikes: on to the floor first
					_state_t = maxf(_state_t, LOCK + dt * 2.0)
			if _state_t <= 0.0:
				_enter(State.SLAM, 0.0)
		State.SLAM:
			position.y += DROP * dt
			if position.y >= _floor_y - ART_FEET:
				position.y = _floor_y - ART_FEET
				_slam()
				_enter(State.DAZED, DAZE * (0.8 if _angry else 1.0))
		State.DAZED:
			if _state_t <= 0.0:
				_enter(State.PULLUP, 0.6)
	position.x = clampf(position.x, _left, _right)
	if state == State.SWOOP or state == State.SLAM:
		_touch_player()


func _face(px: float) -> void:
	if absf(px - position.x) > 6.0:
		dir = signf(px - position.x)


## The x nearest to `x` with solid floor under the whole body: no slam in the spikes.
func _footing(x: float) -> float:
	var room := get_parent() as Room
	if room == null:
		return x
	var solid := func(at: float) -> bool: return room.tile_at_world(Vector2(at, _floor_y + 8.0)) == "#"
	var half := contact_size.x * 0.5
	for off in range(0, int(_right - _left), 4):
		for at: float in [x - off, x + off]:
			if at >= _left and at <= _right and solid.call(at - half) and solid.call(at) and solid.call(at + half):
				return at
	return x


func _fly_to(to: Vector2, speed: float, dt: float) -> void:
	position = position.move_toward(to, speed * dt)


func _enter(s: State, time: float) -> void:
	state = s
	_state_t = time


func _back_to_hover(quick: float) -> void:
	_enter(State.HOVER, 0.0)
	_cool = COOLDOWN * quick


## Clamps on the floor: a shake, sparks, and they run along the floor both ways.
func _slam() -> void:
	_impact_t = 0.35
	Sfx.play("pound", 0.06)
	GameState.shake(0.6)
	GameState.hitstop(0.05)
	var feet := Vector2(global_position.x, _floor_y)
	Fx.burst(get_parent(), feet + Vector2(0, -2), Palette.ELECTRIC, 14, 120.0)
	Fx.burst(get_parent(), feet + Vector2(0, -2), Palette.CONCRETE_TOP, 8, 80.0)
	var player := get_tree().get_first_node_in_group("player") as Player
	if player and absf(player.global_position.x - feet.x) < SPARK_REACH \
			and player.global_position.y > _floor_y - 10.0:
		player.hurt(1, feet)


func _seal(sealed: bool) -> void:
	var room := get_parent() as Room
	if room:
		room.seal_doors(sealed)


## The HUD shows the boss bar from custode_intro until it is beaten.
func boss_active() -> bool:
	return _noticed and not _dead


func hit(dmg: int, from: Vector2) -> bool:
	if _dead:
		return false
	var landed := super.hit(dmg, from)
	_kb = 0.0  # it flies on its own: no knockback
	if _dead:
		return landed
	_hit_t = 0.25
	if state == State.HOVER:
		_cool = 0.0
	if not _angry and hp <= HP / 2:
		_angry = true
		Sfx.play("charge")
		GameState.shake(0.5)
	return landed


func _die() -> void:
	_dead = true
	_seal(false)
	_glue_t = 0.0
	state = State.BEATEN
	_fall_v = 0.0
	remove_from_group("enemy")
	collision_layer = 0  # the wreck takes no blows: they would still charge the Overclock
	contact.monitoring = false
	Sfx.play("kill")
	GameState.shake(0.8)
	GameState.add_fragments(drop)
	Fx.burst(get_parent(), global_position, Palette.HOSTILE, 16, 110.0)
	GameState.story_beat.call_deferred("custode_end")
	_flash = 0.0
	queue_redraw()  # the dialogue pauses the tree: draw it unflashed before that


## Falls with its rotors failing, crashes and stays there, a wreck.
func _beaten(dt: float) -> void:
	var rest := _floor_y - ART_FEET
	if position.y >= rest:
		return
	_fall_v = minf(_fall_v + 900.0 * dt, 400.0)
	position.y += _fall_v * dt
	if position.y >= rest:
		position.y = rest
		Sfx.play("land")
		GameState.shake(0.5)
		Fx.burst(get_parent(), Vector2(global_position.x, _floor_y - 4.0), Palette.CONCRETE_TOP, 12, 90.0)


func _draw() -> void:
	var a := Art.tex("custode")
	var b := Art.tex("custode_b")
	if a == null or b == null:
		draw_rect(Rect2(-22, -28, 44, 56), _tint(Color("5a6062")))
		draw_circle(Vector2(-6, -8), 6.0, Palette.HOSTILE)
		return
	# Sheet A (custode.png): hover, hover, lens charging, swoop, clamps slammed, hit.
	# Sheet B (custode_b.png): hover, arms up (tell), pulling up, dazed, falling, wrecked.
	# Same scale; bottoms at ART_FEET; both painted facing left.
	var sheet := a
	var f := 0
	var feet := ART_FEET
	match state:
		State.BEATEN:
			sheet = b
			f = 5 if position.y >= _floor_y - ART_FEET else 4
			if f == 5:
				feet += WRECK_SINK
		State.CHARGE:
			f = 2
		State.SWOOP:
			f = 3
		State.PULLUP:
			sheet = b
			f = 2
		State.RAISE, State.SLAM:
			sheet = b
			f = 1
		State.DAZED:
			if _impact_t > 0.0:
				f = 4
			else:
				sheet = b
				f = 3
		_:
			var loop := int(_t * 6.0) % 3  # A0, A1, B0: the rotors' blur
			sheet = b if loop == 2 else a
			f = 0 if loop == 2 else loop
	if _hit_t > 0.0 and state in [State.HOVER, State.DAZED, State.PULLUP]:
		sheet = a
		f = 5
	var glow := Color.WHITE
	if _angry and state != State.BEATEN:
		glow = Color.WHITE.lerp(Palette.HOSTILE, 0.12 + 0.1 * sin(_t * 8.0))
	draw_set_transform(Vector2.ZERO, 0.0, Vector2(-dir, 1.0))
	Art.draw_frame(self, sheet, 6, f, Vector2(0, feet), _tint(glow), Art.CHARACTER)
	draw_set_transform(Vector2.ZERO)
