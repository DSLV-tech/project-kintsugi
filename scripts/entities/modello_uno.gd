class_name ModelloUno
extends Boss
## The Androide Modello 1 ('O'), boss of the Camera di Calata in
## the Serbatoi: the first machine the Aurea built after the Piena, lowered down the
## shaft to time Elia. It reckons where he stands and never corrects a blow once it
## has started, so every attack it misses leaves it open:
## - the lunge: the blade unfolds (WIND), then a thrust across the floor; overreached
##   after it (OPEN). From half health it turns and lunges once more first;
## - the leap: it coils (CROUCH), jumps where Elia stood, and the blade sticks in the
##   floor (STUCK), the longest opening;
## - up close, a slash: the arm drawn back (RAISE), then a step and the blow (SLASH).
## On guard its shell turns blows away. The Filo d'oro pulls it off its feet (REEL),
## but not twice within WIRE_EVERY.
## Beaten, it kneels and collapses; first_android_end plays, it is gone for good.

enum State { GUARD, WIND, LUNGE, OPEN, CROUCH, LEAP, STUCK, RAISE, SLASH, REEL }

const HALF_H := 18.0
const RUN := 78.0
const KEEP := 34.0  ## how close it comes on guard, px
const CLOSE := 46.0  ## within this, it slashes
const COOLDOWN := 0.9
const WIND := 0.5
const LUNGE := 0.32
const LUNGE_SPEED := 360.0
const OPEN := 1.0
const CROUCH := 0.55
const JUMP := -360.0
const LEAP_MAX := 230.0  ## fastest across, px/s
const STUCK := 1.3
const RAISE := 0.42
const SLASH := 0.16
const SLASH_STEP := 90.0  ## it steps in with the slash: on guard it stops just out of reach, px/s
const SLASH_OPEN := 0.7
const REEL := 1.1
const REEL_SPEED := 130.0
const WIRE_EVERY := 6.0
const REACH := 32.0  ## the painted blade's tip, ahead of the origin, plus Elia's half width

var state := State.GUARD
var _cool := 0.8
var _turn := 0
var _again := false  ## angry: one more lunge before it is spent
var _hit_done := false  ## this blow has hurt Elia already
var _wire_t := 0.0  ## until the wire can catch it again, s
var _across := 0.0  ## across, in the air (px/s) or pulled by the wire (sign)
var _visor: PointLight2D


func _init() -> void:
	HP = 12
	TITLE = "Androide Modello 1"
	half_h = HALF_H
	intro_beat = "first_android"
	end_beat = "first_android_end"
	wake_sound = "uno_on"
	down_sound = "uno_down"
	spark = Palette.ELECTRIC
	contact_size = Vector2(12, HALF_H * 2.0)
	aim_box = Rect2(-12, -24, 24, 42)
	hold = Vector2(0, -8)


func _setup() -> void:
	super._setup()
	drop = 20
	_visor = Fx.make_light(Palette.HOSTILE, 0.35, 0.3)
	_visor.position = Vector2(0, -16)
	add_child(_visor)


func _fight(dt: float, player: Player) -> void:
	var quick := 0.8 if _angry else 1.0
	var dx := player.global_position.x - global_position.x
	_wire_t = maxf(_wire_t - dt, 0.0)
	match state:
		State.GUARD:
			_face(player)
			if absf(dx) > KEEP:
				velocity.x = dir * RUN
			_cool -= dt
			if _cool <= 0.0 and is_on_floor() and not player.dead:
				_attack(absf(dx), quick)
		State.WIND:
			if _state_t <= 0.0:
				_start(State.LUNGE, LUNGE, "uno_lunge")
		State.LUNGE:
			velocity.x = dir * LUNGE_SPEED
			_blade(player)
			var wall := position.x <= _left + 1.0 or position.x >= _right - 1.0 or is_on_wall()
			if _state_t <= 0.0 or wall:
				if _again:
					_again = false
					_face(player)
					_start(State.WIND, WIND * 0.8, "uno_blade")
				else:
					_go(State.OPEN, OPEN)
		State.CROUCH:
			if _state_t <= 0.0:
				_face(player)  # he may have gone past it while it coiled
				var air := -2.0 * JUMP / GRAVITY
				_across = clampf(dx / air, -LEAP_MAX, LEAP_MAX)
				velocity.y = JUMP
				_start(State.LEAP, air, "jump")
		State.LEAP:
			velocity.x = _across
			if velocity.y > 0.0:
				_blade(player, 16.0, 16.0)
			if velocity.y >= 0.0 and is_on_floor():
				_blade(player, 20.0, 20.0)
				_go(State.STUCK, STUCK)
				Sfx.play("uno_stick")
				GameState.shake(0.35)
				Fx.burst(get_parent(), global_position + Vector2(dir * 8.0, HALF_H - 2.0), Palette.CONCRETE_TOP, 10, 90.0)
		State.RAISE:
			if _state_t <= 0.0:
				_start(State.SLASH, SLASH, "uno_slash")
		State.SLASH:
			velocity.x = dir * SLASH_STEP
			_blade(player)
			if _state_t <= 0.0:
				_go(State.OPEN, SLASH_OPEN)
		State.REEL:
			velocity.x = _across * REEL_SPEED * clampf(_state_t - REEL + 0.35, 0.0, 0.35) / 0.35
			if _state_t <= 0.0:
				_on_guard(quick)
		State.OPEN, State.STUCK:
			if _state_t <= 0.0:
				_on_guard(quick)


## Close by it slashes; farther off the lunge and the leap take turns.
func _attack(gap: float, quick: float) -> void:
	if gap < CLOSE:
		_start(State.RAISE, RAISE * quick, "uno_blade")
		return
	_turn += 1
	if _turn % 2 == 1:
		_again = _angry
		_start(State.WIND, WIND * quick, "uno_blade")
	else:
		_start(State.CROUCH, CROUCH * quick, "uno_coil")


func _go(s: State, time: float) -> void:
	state = s
	_enter_state(time)


func _start(s: State, time: float, sound: String) -> void:
	_hit_done = false
	_go(s, time)
	Sfx.play(sound)


func _on_guard(quick: float) -> void:
	_go(State.GUARD, 0.0)
	_cool = COOLDOWN * quick


## Only the blade hurts, never its touch.
func _touch_player() -> void:
	pass


## The blade, `ahead` px in front and `back` px behind, hurts Elia once a blow.
func _blade(player: Player, ahead := REACH, back := 4.0) -> void:
	if _hit_done or player.dashing:
		return
	var dx := (player.global_position.x - global_position.x) * dir
	if dx > -back and dx < ahead and absf(player.global_position.y - (global_position.y + HALF_H)) < 30.0:
		_hit_done = _strike(player, "slash", Palette.ELECTRIC)


func _is_open() -> bool:
	return state in [State.OPEN, State.STUCK, State.REEL]


func _takes_blow(_from: Vector2) -> bool:
	return _is_open()


## The wire catches it on guard only.
func can_yank() -> bool:
	return _noticed and not _dead and state == State.GUARD and _wire_t <= 0.0


func yank(from: Vector2) -> void:
	_wire_t = WIRE_EVERY
	_across = signf(from.x - global_position.x)
	if _across != 0.0:
		dir = _across
	_go(State.REEL, REEL)
	_flash = 0.12
	Sfx.play("clank")


func _on_angry() -> void:
	super._on_angry()
	GameState.toast("Il Modello 1 raddoppia l'affondo")


func _on_beaten() -> void:
	_visor.enabled = false


func _draw() -> void:
	var a := Art.tex("android")
	var b := Art.tex("android_b")
	var c := Art.tex("android_c")
	var run := Art.tex("android_run")
	if a == null or b == null or c == null or run == null:
		draw_rect(Rect2(-6, -HALF_H, 12, HALF_H * 2.0), _tint(Color("d6d8d4")))
		return
	# Sheet A (android.png): standing, run, run, blade unfolding, lunge, hit.
	# Sheet B: standing, crouched, in the air, blade stuck in the floor, blade drawn back, slash.
	# Sheet C: two spare strides, overreached, pulled by the wire, kneeling, collapsed.
	# Sheet run: a four-step cycle.
	# Same scale and feet; all painted facing left.
	var sheet := a
	var f := 0
	if _beaten_t >= 0.0:
		sheet = c
		f = 4 if _beaten_t < 0.9 else 5
	elif _hit_t > 0.0:
		f = 5
	else:
		match state:
			State.WIND:
				f = 3
			State.LUNGE:
				f = 4
			State.OPEN:
				sheet = c
				f = 2
			State.CROUCH:
				sheet = b
				f = 1
			State.LEAP:
				sheet = b
				f = 2
			State.STUCK:
				sheet = b
				f = 3
			State.RAISE:
				sheet = b
				f = 4
			State.SLASH:
				sheet = b
				f = 5
			State.REEL:
				sheet = c
				f = 3
			_:
				if absf(velocity.x) > 2.0:
					sheet = run
					f = int(_t * 9.0) % 4
				else:  # A0, B0: breathing
					sheet = b if int(_t * 2.0) % 2 == 1 else a
	_draw_pose(sheet, f, Vector2(0, HALF_H + Art.FLOOR_SINK), Palette.HOSTILE, 4 if sheet == run else 6)
