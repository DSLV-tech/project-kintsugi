class_name Moretti
extends Boss
## Ettore Moretti ('W'), the last boss, in his office over the city (Direzione). He
## never mends what breaks, he replaces it: beaten, he casts the body off and goes on
## in the next one (Form), each with its own health bar and its own way to be read:
## - UOMO, the man in the suit: walks up calmly; the blade in his wrist is drawn back
##   (tell), then a straight thrust, open after it; or he points, and his monitors
##   discharge three times where Elia stands (Cantore.Column), on catwalks too;
## - MODELLO, the combat shell under the skin: a dash across the room, or a leap onto
##   Elia that sends a wave along the floor both ways (Gorilla.Shockwave) and leaves
##   the blades stuck, open;
## - VERSIONI, every body he threw away, at once: blows glance off its shell. It
##   strikes three times (fists, fists, the long arm low along the floor), then rests:
##   three beats and a pause, as Brando knocked on the glass. In the pause its chest
##   opens on the only thing he never replaced, Valli's gold weld: there it is hurt.
##   At half health Brando's charge goes off under the floor: a longer pause.
## The first two forms break away after POISE blows in a row outside their openings.
## Between the last two Elia answers Brando (Answer).
## Beaten, moretti_end plays and he stays there as a heap, also when the room reloads
## (`fallen`); the Interphone then gives the last choice.

enum Form { UOMO, MODELLO, VERSIONI }
enum State { WALK, SLIP, BLADE, THRUST, POINT, DASH_TELL, DASH, COIL, LEAP, STUCK, RAISE, SLAM, REACH, SWEEP, OPEN, MORPH }

const HALF_H := 20.0  ## of the man, as the room places him
## Per form: name on the bar, health, half height, body width, walk px/s, how close it comes.
const BODIES := [
	{"title": "Ettore Moretti", "hp": 10, "half_h": HALF_H, "w": 14.0, "walk": 36.0, "keep": 56.0},
	{"title": "Moretti, modello successivo", "hp": 12, "half_h": 18.0, "w": 14.0, "walk": 88.0, "keep": 60.0},
	{"title": "Moretti, tutte le versioni", "hp": 14, "half_h": 34.0, "w": 40.0, "walk": 40.0, "keep": 44.0},
]
const COOLDOWN := 0.9
const POISE := 4
const SLIP := 0.28
const SLIP_SPEED := 260.0
const MORPH := 1.5
const BLADE := 0.55
const THRUST := 0.3
const THRUST_SPEED := 300.0
const THRUST_REACH := 34.0  ## the painted blade's tip ahead of him, plus Elia's half width
const POINT := 1.5
const POINT_EVERY := 0.45  ## between the monitors' discharges, s
const DASH_TELL := 0.45
const DASH := 0.55
const DASH_SPEED := 350.0
const COIL := 0.5
const LEAP_MAX := 240.0
const STUCK := 1.2
const RAISE := 0.6
const SLAM := 0.3
const SLAM_REACH := 48.0
const SWEEP := 0.35
const SWEEP_REACH := 62.0
const SWEEP_H := 20.0  ## how high the long arm hurts: a jump clears it
const BLOWS := 3
const PAUSE := 2.2
const PAUSE_BLAST := 3.2  ## after Brando's charge
const GOLD := Vector2(6, -14)  ## the weld in the chest while it rests, facing right

var form := Form.UOMO
var state := State.WALK
var fallen := false  ## beaten on an earlier visit: set before he enters the room
var brando: Brando
var answer: Answer  ## while it goes on, he waits between two bodies
var _cool := 1.0
var _turn := 0
var _count := 0  ## blows struck since the last pause
var _again := false  ## angry MODELLO: one more dash before it is spent
var _across := 0.0
var _hit_done := false
var _next_shot := 0.0
var _weld: PointLight2D


func _init() -> void:
	intro_beat = "moretti_intro"
	end_beat = "moretti_end"
	spark = Palette.TEXT
	wake_sound = "monitor"
	down_sound = "arch_down"
	poise = POISE
	_measure()


## The current form's numbers, for the HUD and the body.
func _measure() -> void:
	var b: Dictionary = BODIES[form]
	HP = b["hp"]
	TITLE = b["title"]
	half_h = b["half_h"]
	contact_size = Vector2(b["w"], half_h * 2.0)
	aim_box = Rect2(-contact_size.x * 0.5 - 4.0, -half_h - 6.0, contact_size.x + 8.0, half_h * 2.0 + 6.0)


func _setup() -> void:
	super._setup()
	drop = 0
	add_child(Fx.make_light(Color(0.75, 0.87, 1.0), 0.45, 0.6))  # the screens' light: a dark suit on a dark window
	_weld = Fx.make_light(Palette.GOLD, 0.0, 0.5)
	add_child(_weld)
	if fallen:
		_wear(Form.VERSIONI)
		_dead = true
		_beaten_t = 9.0
		remove_from_group("enemy")
		remove_from_group("boss")
		collision_layer = 0
		contact.monitoring = false


## Puts on a body: its size, feet where they were, and full health.
func _wear(f: Form) -> void:
	var feet := position.y + half_h
	form = f
	_measure()
	hp = HP
	position.y = feet - half_h
	(contact.get_child(0).shape as RectangleShape2D).size = contact_size  # the body shares it
	_aim.position = aim_box.get_center()
	poise = POISE if form != Form.VERSIONI else 0
	_angry = false
	_blows = 0
	_count = 0


## A body is spent: the next one comes out of it. Only the last can be beaten.
func _die() -> void:
	if form == Form.VERSIONI:
		super._die()
		return
	hp = 1
	_glue_t = 0.0
	_hit_t = 0.0
	velocity = Vector2.ZERO
	_go(State.MORPH, MORPH)
	Sfx.play("valli_crack")
	GameState.shake(0.7)
	GameState.hitstop(0.08)
	Fx.burst(get_parent(), global_position, Palette.TEXT, 18, 110.0)
	if form == Form.UOMO:
		GameState.story_beat.call_deferred("moretti_form2")
		return
	_drop_shots(Cantore.Column)  # nothing of his may reach Elia while he kneels
	_drop_shots(Gorilla.Shockwave)
	_call_brando()
	if not GameState.memories_read.has("moretti_answer"):
		answer = Answer.new()
		answer.player = get_tree().get_first_node_in_group("player")
		answer.brando = brando
		get_parent().add_child(answer)


## Brando comes up by the lift and kneels over his charge, by the door.
func _call_brando() -> void:
	brando = Brando.new()
	brando.pose = Brando.Pose.CHARGE
	brando.position = Vector2(_right - 8.0, position.y + half_h)
	brando.dir = -1.0
	get_parent().add_child(brando)


func _physics_process(delta: float) -> void:
	super._physics_process(delta)
	var bare := form == Form.VERSIONI and (state == State.OPEN or _beaten_t >= 0.0)
	_weld.energy = move_toward(_weld.energy, 0.9 if bare else 0.0, delta * 4.0)
	_weld.position = Vector2(GOLD.x * dir, GOLD.y)


func _fight(dt: float, player: Player) -> void:
	var quick := 0.75 if _angry else 1.0
	match state:
		State.WALK:
			_face(player)
			var body: Dictionary = BODIES[form]
			var gap := absf(player.global_position.x - global_position.x)
			if gap > float(body["keep"]):
				velocity.x = dir * float(body["walk"])
			_cool -= dt
			if not is_on_floor() or player.dead:
				pass
			elif _pressed():
				_go(State.SLIP, SLIP)
				Sfx.play("dash")
			elif _cool <= 0.0:
				_choose(player, quick)
		State.SLIP:
			velocity.x = -dir * SLIP_SPEED
			if _state_t <= 0.0:
				_choose(player, quick)
		State.MORPH:
			if is_instance_valid(answer):
				_state_t = MORPH
			elif _state_t <= 0.0:
				_wear(Form.MODELLO if form == Form.UOMO else Form.VERSIONI)
				_flash = 0.2
				Sfx.play("model_on" if form == Form.MODELLO else "roar")
				GameState.shake(0.5 if form == Form.MODELLO else 1.0)
				if form == Form.VERSIONI:
					_weld.energy = 2.0  # the gold ECO has just told of, for a moment
				Fx.burst(get_parent(), global_position, Palette.TEXT, 20, 130.0)
				_rest(1.0)
		_:
			match form:
				Form.UOMO:
					_fight_uomo(player, quick)
				Form.MODELLO:
					_fight_modello(player, quick)
				Form.VERSIONI:
					_fight_versioni(player, quick)


## What answers where Elia stands now.
func _choose(player: Player, quick: float) -> void:
	_turn += 1
	match form:
		Form.UOMO:
			if _above(player) or _turn % 3 == 0:
				_next_shot = 0.5
				_tell(State.POINT, POINT, "monitor")
			else:
				_tell(State.BLADE, BLADE * quick, "uno_blade")
		Form.MODELLO:
			if _above(player) or _turn % 2 == 0:
				_tell(State.COIL, COIL * quick, "uno_coil")
			else:
				_again = _angry
				_tell(State.DASH_TELL, DASH_TELL * quick, "model_wind")
		Form.VERSIONI:
			_strike_next(player, quick)


func _fight_uomo(player: Player, quick: float) -> void:
	match state:
		State.BLADE:
			if _state_t > 0.15:
				_face(player)
			if _state_t <= 0.0:
				_tell(State.THRUST, THRUST, "uno_lunge")
		State.THRUST:
			velocity.x = dir * THRUST_SPEED
			_blow(player, THRUST_REACH, 30.0, "slash")
			if _state_t <= 0.0:
				_go(State.OPEN, 0.8)
		State.POINT:
			_face(player)
			_next_shot -= get_physics_process_delta_time() * GameState.world_time_scale()
			if _next_shot <= 0.0 and _state_t > 0.0:
				_next_shot = POINT_EVERY * quick
				_discharge(player)
			if _state_t <= 0.0:
				_rest(quick)
		State.OPEN:
			if _state_t <= 0.0:
				_rest(quick)


func _fight_modello(player: Player, quick: float) -> void:
	match state:
		State.DASH_TELL:
			if _state_t > 0.12:
				_face(player)
			if _state_t <= 0.0:
				_tell(State.DASH, DASH, "model_dash")
		State.DASH:
			velocity.x = dir * DASH_SPEED
			_blow(player, 24.0, 26.0, "slash")
			if _state_t <= 0.0 or position.x <= _left + 1.0 or position.x >= _right - 1.0:
				if _again:
					_again = false
					_face(player)
					_tell(State.DASH_TELL, DASH_TELL * 0.8, "model_wind")
				else:
					_go(State.OPEN, 0.9)
		State.COIL:
			_face(player)
			if _state_t <= 0.0:
				_leap(player)
		State.LEAP:
			velocity.x = _across
			_blow(player, 18.0, 30.0, "slash", 18.0)
			if velocity.y >= 0.0 and is_on_floor():
				_waves()
				_go(State.STUCK, STUCK)
		State.STUCK, State.OPEN:
			if _state_t <= 0.0:
				_rest(quick)


func _fight_versioni(player: Player, quick: float) -> void:
	match state:
		State.RAISE:
			_face(player)
			velocity.x = dir * 46.0 if absf(player.global_position.x - global_position.x) > 40.0 else 0.0
			if _state_t <= 0.0:
				_tell(State.SLAM, SLAM, "")
				_blow(player, SLAM_REACH, 60.0, "punch", 20.0)
				_waves()
				if _above(player):  # over its fists: the screens on its back reach him
					_discharge(player)
		State.SLAM:
			if _state_t <= 0.0:
				_strike_next(player, quick)
		State.REACH:
			if _state_t > 0.15:
				_face(player)
			if _state_t <= 0.0:
				_tell(State.SWEEP, SWEEP, "valli_sweep")
		State.SWEEP:
			velocity.x = dir * 90.0
			_blow(player, SWEEP_REACH, SWEEP_H, "punch", 10.0)
			if _state_t <= 0.0:
				_strike_next(player, quick)
		State.OPEN:
			if _state_t <= 0.0:
				_count = 0
				_rest(quick)


## Fists, fists, the long arm; then the pause.
func _strike_next(player: Player, quick: float) -> void:
	_face(player)
	if _count >= BLOWS:
		_pause(PAUSE)
		return
	_count += 1
	if _count < BLOWS:
		_tell(State.RAISE, RAISE * quick, "arch_raise")
	else:
		_tell(State.REACH, RAISE * quick, "arch_raise")


func _pause(time: float) -> void:
	_go(State.OPEN, time)
	Sfx.play("hiss")


func _go(s: State, time: float) -> void:
	state = s
	_enter_state(time)


func _tell(s: State, time: float, sound: String) -> void:
	_hit_done = false
	_go(s, time)
	if sound != "":
		Sfx.play(sound)


func _rest(quick: float) -> void:
	_go(State.WALK, 0.0)
	_cool = COOLDOWN * quick


## The blow of this move, once: `ahead` px in front, `back` behind, `tall` off the floor.
func _blow(player: Player, ahead: float, tall: float, kind: String, back := 4.0) -> void:
	if _hit_done or player.dashing:
		return
	var dx := (player.global_position.x - global_position.x) * dir
	var up := global_position.y + half_h - player.global_position.y
	if dx > -back and dx < ahead and up > -12.0 and up < tall:
		_hit_done = _strike(player, kind, Palette.ELECTRIC)


## A monitor in the wall behind him strikes where Elia stands.
func _discharge(player: Player) -> void:
	var col := Cantore.Column.new()
	var at := player.global_position
	if not player.is_on_floor() and not _above(player):
		at.y = global_position.y + half_h
	col.position = get_parent().to_local(at)
	col.from = at + Vector2(-60.0 if at.x > (_left + _right) * 0.5 else 60.0, -110.0)
	get_parent().add_child(col)


func _leap(player: Player) -> void:
	var up := clampf(global_position.y + half_h - player.global_position.y, 0.0, 110.0) + 56.0
	velocity.y = -sqrt(2.0 * GRAVITY * up)
	_across = clampf((player.global_position.x - global_position.x) / (-2.0 * velocity.y / GRAVITY), -LEAP_MAX, LEAP_MAX)
	_tell(State.LEAP, 0.0, "jump")


## Down on the floor: dust, a shake, and a wave running out both ways.
func _waves() -> void:
	var feet := global_position + Vector2(0, half_h)
	Sfx.play("pound", 0.06)
	GameState.shake(0.5)
	Fx.burst(get_parent(), feet + Vector2(dir * 16.0, -2), Palette.CONCRETE_TOP, 12, 90.0)
	for side in [-1.0, 1.0]:
		var w := Gorilla.Shockwave.new()
		w.position = get_parent().to_local(feet + Vector2(side * 20.0, 0))
		w.dir = side
		get_parent().add_child(w)


## Only his blows hurt, never his touch.
func _touch_player() -> void:
	pass


func _is_open() -> bool:
	return state in [State.OPEN, State.STUCK]


func _takes_blow(_from: Vector2) -> bool:
	if state == State.MORPH:
		return false
	return form != Form.VERSIONI or state == State.OPEN


## Half a bar: the last body is opened by Brando's charge, under the floor.
func _on_angry() -> void:
	super._on_angry()
	if form != Form.VERSIONI:
		return
	Sfx.play("wall_break")
	GameState.shake(1.0)
	GameState.toast("La carica di Brando: tre colpi")
	Fx.burst(get_parent(), global_position + Vector2(0, half_h - 2.0), Palette.CONCRETE_TOP, 24, 140.0)
	_count = BLOWS
	_pause(PAUSE_BLAST)


func _on_beaten() -> void:
	_drop_shots(Cantore.Column)
	_drop_shots(Gorilla.Shockwave)
	remove_from_group("boss")
	if brando:
		brando.pose = Brando.Pose.STAND


func _draw() -> void:
	var sheet := Art.tex(["moretti_uomo", "moretti_modello", "moretti_versioni"][form])
	if sheet == null:
		draw_rect(Rect2(-contact_size * 0.5, contact_size), _tint(Color("3b4247")))
		return
	_draw_pose(sheet, _pose(), Vector2(0, half_h + Art.FLOOR_SINK), Palette.HOSTILE, 7 if form == Form.MODELLO else 6)


## The painted frame. moretti_uomo: standing, walking, blade drawn back, thrust, pointing,
## torn. moretti_modello: stance, run, crouched, in the air, dash, staggered, second run.
## moretti_versioni: standing, fists raised, fists down, long arm, resting open, a heap.
func _pose() -> int:
	var walking := absf(velocity.x) > 2.0
	match form:
		Form.UOMO:
			match state:
				State.MORPH, State.SLIP: return 5
				State.BLADE: return 2
				State.THRUST: return 3
				State.POINT: return 4
			if _hit_t > 0.0:
				return 5
			return 1 if walking and int(_t * 3.0) % 2 == 0 else 0
		Form.MODELLO:
			match state:
				State.MORPH: return 5
				State.COIL, State.STUCK: return 2
				State.LEAP: return 3
				State.DASH: return 4
			if _hit_t > 0.0:
				return 5
			if walking:
				return 1 if int(_t * 8.0) % 2 == 0 else 6
			return 0
	if _beaten_t >= 0.0:
		return 4 if _beaten_t < 0.9 else 5
	match state:
		State.RAISE: return 1
		State.SLAM: return 2
		State.REACH: return 0
		State.SWEEP: return 3
		State.OPEN: return 4
	return 0


## The intercom on his desk, silent until he is beaten: Valli's last offer, and the choice.
class Interphone extends Terminal:
	func _setup() -> void:
		super._setup()
		terminal_id = "final_choice"
		prompt_text = "Rispondi all'interfono"

	func can_interact() -> bool:
		return GameState.memories_read.has("moretti_end")

	func interact(_player: Player) -> void:
		GameState.final_choice_reached.emit()
