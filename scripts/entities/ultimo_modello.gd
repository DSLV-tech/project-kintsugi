class_name UltimoModello
extends Boss
## The ultimo modello dell'Aurea ('M'), boss of the Sala di Collaudo in Act IV:
## Moretti's answer to Project Kintsugi, Elia's own size and moves with no cracks.
## It copies him with no delay: it jumps when he jumps, and a blow from the front
## meets its guard and its counter-punch at once. It does not know why he moves,
## though: it turns round late (TURN), so a dash through it opens its back, and it
## leaves itself open after its own punch and dash (RECOVER). Never for more than POISE
## blows, though, or one opening in the Overdrive would be the whole fight: then it
## faces him, on guard again.
## Its own moves: the punch (fist drawn back, then a lunge), the dash across the
## room, the leap (a punch thrown up at him when he stands on a catwalk), and while its shoulder turrets work, two bolts at Elia. At half health
## Brando's blast from below shuts the turrets off for good, and it turns quicker.
## Beaten, it kneels, cracking, and shatters; last_model_end plays, leaving the Saldatura completa
## (GameState.BEAT_GRAFTS), it is gone for good.

enum State { STALK, WIND, PUNCH, COUNTER, DASH_TELL, DASH, AIM, RECOVER, LEAP }

const HALF_H := 18.0
const RUN := 96.0
const KEEP := 40.0  ## how close it stalks, px
const TURN := 0.45  ## how long it takes to notice Elia behind it, s
const COOLDOWN := 1.0
const WIND := 0.4
const PUNCH := 0.18
const PUNCH_REACH := 34.0
const LUNGE := 170.0
const COUNTER := 0.12  ## no delay to speak of: its counter-punch lands with his blow
const DASH_TELL := 0.35
const DASH := 330.0
const DASH_TIME := 0.5
const AIM := 0.5
const RECOVER := 0.75
const POISE := 3
const JUMP := -330.0
const BOLT_SPEED := 170.0
const TURRETS := Vector2(4, -14)  ## the shoulder pods, from the origin, facing right

var state := State.STALK
var turrets := true  ## until Brando's blast
var _cool := 1.0
var _turn := 0
var _behind_t := 0.0  ## Elia behind it this long, s
var _was_air := true  ## Elia off the floor last step
var _dash_from := 0.0
var _leaping := false  ## the fist drawn back is for a leap
var _across := 0.0  ## the leap's speed across, px/s
var _hit_done := false  ## this punch or dash has hurt Elia already
var _visor: PointLight2D


func _init() -> void:
	HP = 18
	TITLE = "Ultimo modello dell'Aurea"
	half_h = HALF_H
	intro_beat = "last_model_intro"
	end_beat = "last_model_end"
	poise = POISE
	spark = Palette.TEXT
	wake_sound = "model_on"
	down_sound = "model_down"
	contact_size = Vector2(12, HALF_H * 2.0)
	aim_box = Rect2(-12, -24, 24, 42)


func _setup() -> void:
	super._setup()
	drop = 30
	_visor = Fx.make_light(Palette.HOSTILE, 0.35, 0.3)
	_visor.position = Vector2(0, -16)  # on the visor line, not the hips
	add_child(_visor)


func _fight(dt: float, player: Player) -> void:
	var quick := 0.75 if _angry else 1.0
	var dx := player.global_position.x - global_position.x
	var behind := signf(dx) != dir and absf(dx) > 4.0
	# It copies his jumps, with no delay.
	var air := not player.is_on_floor()
	if air and not _was_air and player.velocity.y < -150.0 and is_on_floor() \
			and state in [State.STALK, State.AIM]:
		velocity.y = JUMP
	_was_air = air
	if not turrets and fmod(_t, 0.9) < dt:  # the dead pods smoke now and then
		Fx.burst(get_parent(), global_position + Vector2(TURRETS.x * dir, TURRETS.y), Color(0.6, 0.6, 0.6, 0.5), 2, 20.0)
	if state in [State.STALK, State.DASH_TELL, State.AIM, State.RECOVER] and _pressed():
		_face(player)
		_back(quick)
	match state:
		State.STALK:
			_behind_t = _behind_t + dt if behind else 0.0
			if _behind_t > TURN * quick:
				dir = -dir
				_behind_t = 0.0
			if not behind and absf(dx) > KEEP:
				velocity.x = dir * RUN
			_cool -= dt
			if _cool <= 0.0 and is_on_floor() and not behind and not player.dead:
				_turn += 1
				_leaping = _above(player) and absf(dx) < 110.0 and (not turrets or _turn % 2 == 1)
				if _above(player) and not _leaping and turrets:
					_go(State.AIM, AIM * quick)
					Sfx.play("model_aim")
				elif absf(dx) < 70.0 or _leaping:
					_go(State.WIND, WIND * quick)
					Sfx.play("model_wind")
				elif turrets and _turn % 2 == 0:
					_go(State.AIM, AIM * quick)
					Sfx.play("model_aim")
				else:
					_go(State.DASH_TELL, DASH_TELL * quick)
		State.WIND:
			if _state_t <= 0.0:
				_hit_done = false
				if _leaping:
					_leap(player)
				else:
					_go(State.PUNCH, PUNCH)
				Sfx.play("model_punch")
		State.PUNCH, State.COUNTER:
			if state == State.PUNCH:
				velocity.x = dir * LUNGE
			_punch(player)
			if _state_t <= 0.0:
				if state == State.COUNTER:
					_back(quick * 0.6)
				else:
					_go(State.RECOVER, RECOVER * quick)
		State.LEAP:
			velocity.x = _across
			_punch(player)
			if velocity.y >= 0.0 and is_on_floor():
				_go(State.RECOVER, RECOVER * quick)
		State.DASH_TELL:
			if _state_t <= 0.0:
				_hit_done = false
				_dash_from = position.x
				_go(State.DASH, DASH_TIME)
				Sfx.play("model_dash")
		State.DASH:
			velocity.x = dir * DASH * (1.15 if _angry else 1.0)
			if not _hit_done and not player.dashing and absf(dx) < 14.0 \
					and absf(player.global_position.y - (global_position.y + HALF_H)) < 30.0:
				_hit_done = true
				_strike(player, "ram", Palette.ELECTRIC)
			var wall := position.x <= _left + 1.0 or position.x >= _right - 1.0
			if _state_t <= 0.0 or wall:
				_go(State.RECOVER, RECOVER * quick)
		State.AIM:
			_face(player)
			if not turrets:  # Brando's blast came while they took aim
				_back(quick)
			elif _state_t <= 0.0:
				_fire(player)
				_back(quick)
		State.RECOVER:
			if _state_t <= 0.0:
				_face(player)
				_back(quick)


## Up at Elia on his catwalk: as high as he stands, where he stood. It falls back to
## the floor (catwalks do not hold it), open.
func _leap(player: Player) -> void:
	_face(player)
	var up := clampf(global_position.y + HALF_H - player.global_position.y, 0.0, 110.0) + 8.0
	velocity.y = -sqrt(2.0 * GRAVITY * up)
	var dx := player.global_position.x - global_position.x
	_across = clampf(dx - dir * 18.0, -160.0, 160.0) * GRAVITY / -velocity.y
	_go(State.LEAP, 0.0)


func _go(s: State, time: float) -> void:
	state = s
	if s == State.RECOVER:
		_blows = 0  # each opening is worth the same, whatever he landed before it
	_enter_state(time)


func _back(quick: float) -> void:
	_go(State.STALK, 0.0)
	_cool = COOLDOWN * quick
	_behind_t = 0.0


## Contact only hurts in its punch and dash; otherwise it stands its ground.
func _touch_player() -> void:
	pass


func _punch(player: Player) -> void:
	if _hit_done or player.dashing:
		return
	var ahead := (player.global_position.x - global_position.x) * dir
	if ahead > -4.0 and ahead < PUNCH_REACH and absf(player.global_position.y - (global_position.y + HALF_H)) < 30.0:
		_hit_done = true
		_strike(player, "punch", Palette.ELECTRIC)


## Two bolts from the shoulder pods, at Elia's chest.
func _fire(player: Player) -> void:
	Sfx.play("model_bolt")
	for i in 2:
		var b := Bolt.new()
		var from := global_position + Vector2(TURRETS.x * dir + (i * 2 - 1) * 5.0, TURRETS.y)
		b.position = get_parent().to_local(from)
		var to := player.global_position + Vector2(0, -14)
		b.vel = (to - from).normalized().rotated((i * 2 - 1) * 0.08) * BOLT_SPEED
		get_parent().add_child(b)


## A blow lands from behind, or while it recovers; from the front it meets the
## guard, and the counter-punch comes at once (not while the resin holds it).
func _takes_blow(from: Vector2) -> bool:
	if state in [State.RECOVER, State.WIND, State.AIM, State.DASH_TELL]:
		return true
	var front := signf(from.x - global_position.x) == dir
	if front and state == State.STALK and is_on_floor() and _glue_t <= 0.0:
		_hit_done = false
		_go(State.COUNTER, COUNTER)
		Sfx.play("model_punch")
	return not front


## Brando's blast from below: the turrets go dark.
func _on_angry() -> void:
	turrets = false
	Sfx.play("wall_break")
	Sfx.play("pound", 0.0)
	GameState.shake(1.0)
	GameState.toast("Il botto di Brando: torrette fuori uso")
	var room := get_parent() as Room
	var at := global_position + Vector2(TURRETS.x * dir, TURRETS.y)
	Fx.burst(get_parent(), at, Palette.HOSTILE, 12, 80.0)
	if room:
		Fx.burst(room, Vector2(room.width * Room.TILE * 0.5, global_position.y + HALF_H - 2.0), Palette.CONCRETE_TOP, 16, 120.0)


func _on_beaten() -> void:
	_visor.enabled = false
	_drop_shots(Bolt)


func _draw() -> void:
	var a := Art.tex("ultimo_modello")
	var b := Art.tex("ultimo_modello_b")
	if a == null or b == null:
		draw_rect(Rect2(-6, -HALF_H, 12, HALF_H * 2.0), _tint(Color("d6d8d4")))
		return
	# Sheet A (ultimo_modello.png): stance, run, dash with afterimage, punch, turrets firing, hit.
	# Sheet B (ultimo_modello_b.png): stance, second run, jump, fist drawn back, kneeling cracked,
	# shattered. Same scale and feet; both painted facing left.
	var sheet := a
	var f := 0
	if _beaten_t >= 0.0:
		sheet = b
		f = 4 if _beaten_t < 0.9 else 5
	elif state == State.LEAP and velocity.y < 60.0:  # going up, fist first
		f = 3
	elif not is_on_floor():
		sheet = b
		f = 2
	else:
		match state:
			State.WIND:
				sheet = b
				f = 3
			State.PUNCH, State.COUNTER:
				f = 3
			State.DASH_TELL:
				sheet = b
				f = 1
			State.DASH:
				f = 2
			State.AIM:
				f = 4 if _state_t < 0.15 or fmod(_t, 0.2) < 0.1 else 0
			State.RECOVER:
				f = 5 if _hit_t > 0.0 else 0
			_:
				if _hit_t > 0.0 or _clank_t > 0.0:
					f = 5 if _hit_t > 0.0 else 0
				elif absf(velocity.x) > 2.0:  # A1, B1
					var step := int(_t * 7.0) % 2
					sheet = b if step == 1 else a
					f = 1
				else:  # A0, B0: breathing in its stance
					sheet = b if int(_t * 2.0) % 2 == 1 else a
	_draw_pose(sheet, f, Vector2(0, HALF_H + Art.FLOOR_SINK), Palette.HOSTILE)
