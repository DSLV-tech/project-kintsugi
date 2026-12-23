class_name Valli
extends Boss
## Dott.ssa Irene Valli, Soggetto Zero ('I'), final boss in the Sala Operatoria
## Centrale (Act V, Reparto Bianco: no gold on the HUD, so every tell has its own
## sound). She walks calmly after Elia and takes turns between three attacks:
## - the sweep: the surgical arms unfold (tell), then the scalpels sweep the floor
##   ahead of her up to SWEEP_REACH: back off, or dash through to her back;
## - the resin: the nozzle arm aims (tell), then black resin globs arc at where
##   Elia stands;
## - the lunge: she crouches, arms coiled (tell), then slides at him with every arm
##   forward, past where he was; after it she stands open for RECOVER.
## At half health the white lacquer cracks (boss_phase2): she staggers, then
## everything is quicker, more resin, and a sweep follows every lunge.
## Beaten, she kneels and boss_defeat plays. She stays there, also when the room
## reloads (`kneeling`), and going to her gives her last offer: the Ending.

enum State { WALK, UNFOLD, SWEEP, AIM, SPRAY, COIL, LUNGE, RECOVER, CRACK }

const HALF_H := 21.0
const WALK := 30.0
const KEEP := 70.0
const COOLDOWN := 1.1
const UNFOLD := 0.7
const SWEEP := 0.3
const SWEEP_REACH := 62.0
const SWEEP_TALL := 50.0  ## how high above the floor the scalpels sweep, px
const AIM := 0.6
const SPRAY := 0.35
const NOZZLE := Vector2(26, -6)  ## the resin nozzle's mouth, facing right
const COIL := 0.6
const LUNGE := 260.0
const LUNGE_RUN := 170.0
const LUNGE_TALL := 42.0  ## the painted lunge's height: it passes under a catwalk
const RECOVER := 0.9
const CRACK := 1.0
const KNEEL := 1.4  ## after the last blow she is down, s
const RESIN := Color("15121a")
const RESIN_HI := Color("4a3f55")

var state := State.WALK
var _cool := 1.0
var _turn := 0
var _lunge_from := 0.0
var _hit_done := false
var _phase_two := false
var kneeling := false  ## beaten on an earlier visit: set before she enters the room
var _offer: Offer


func _init() -> void:
	HP = 26
	TITLE = "Soggetto Zero"
	half_h = HALF_H
	intro_beat = "boss_intro"
	end_beat = "boss_defeat"
	spark = RESIN_HI
	wake_sound = "valli_unfold"
	down_sound = "valli_down"
	contact_size = Vector2(16, HALF_H * 2.0)
	aim_box = Rect2(-14, -28, 28, 50)


func _setup() -> void:
	super._setup()
	drop = 40
	add_child(Fx.make_light(Color(0.95, 0.97, 1.0), 0.35, 0.45))
	if kneeling:
		_dead = true
		_beaten_t = KNEEL
		remove_from_group("enemy")
		collision_layer = 0
		contact.monitoring = false


func _physics_process(delta: float) -> void:
	super._physics_process(delta)
	if _beaten_t >= KNEEL and _offer == null:
		_offer = Offer.new()
		_offer.position.y = HALF_H
		add_child(_offer)


func _fight(dt: float, player: Player) -> void:
	var quick := 0.7 if _angry else 1.0
	match state:
		State.WALK:
			_face(player)
			var dx := player.global_position.x - global_position.x
			if absf(dx) > KEEP:
				velocity.x = dir * WALK
			_cool -= dt
			if _cool <= 0.0 and is_on_floor() and not player.dead:
				_turn += 1
				match _turn % 3:
					1:
						_go(State.UNFOLD, UNFOLD * quick)
						Sfx.play("valli_unfold")
					2:
						_go(State.AIM, AIM * quick)
						Sfx.play("valli_aim", 0.0)
					0:
						_go(State.COIL, COIL * quick)
						Sfx.play("valli_coil")
		State.UNFOLD:  # her facing is set: behind her, the sweep misses
			if _state_t <= 0.0:
				_hit_done = false
				_go(State.SWEEP, SWEEP)
				Sfx.play("valli_sweep")
		State.SWEEP:
			_sweep(player)
			if _state_t <= 0.0:
				_back(quick)
		State.AIM:
			_face(player)
			if _state_t <= 0.0:
				_spray(player)
				_go(State.SPRAY, SPRAY)
		State.SPRAY:
			if _state_t <= 0.0:
				_back(quick)
		State.COIL:
			_face(player)
			if _state_t <= 0.0:
				_hit_done = false
				_lunge_from = position.x
				_go(State.LUNGE, 1.0)
				Sfx.play("valli_lunge")
		State.LUNGE:
			velocity.x = dir * LUNGE * (1.15 if _angry else 1.0)
			var dx := player.global_position.x - global_position.x
			if not _hit_done and not player.dashing and absf(dx) < 16.0 \
					and player.global_position.y > global_position.y + HALF_H - LUNGE_TALL:
				_hit_done = true
				_strike(player, "ram", RESIN_HI)
			var wall := position.x <= _left + 1.0 or position.x >= _right - 1.0
			if absf(position.x - _lunge_from) > LUNGE_RUN or wall or _state_t <= 0.0:
				if _phase_two:  # cracked, she follows the lunge with a sweep
					_face(player)
					_go(State.UNFOLD, UNFOLD * 0.6)
					Sfx.play("valli_unfold")
				else:
					_go(State.RECOVER, RECOVER)
		State.RECOVER:
			if _state_t <= 0.0:
				_back(quick)
		State.CRACK:
			if _state_t <= 0.0:
				_back(quick)


func _go(s: State, time: float) -> void:
	state = s
	_enter_state(time)


func _back(quick: float) -> void:
	_go(State.WALK, 0.0)
	_cool = COOLDOWN * quick


## Contact hurts only in her lunge (her coat and arms otherwise just stand there).
func _touch_player() -> void:
	pass


func _sweep(player: Player) -> void:
	if _hit_done or player.dashing:
		return
	var ahead := (player.global_position.x - global_position.x) * dir
	var up := global_position.y + HALF_H - player.global_position.y
	if ahead > -6.0 and ahead < SWEEP_REACH and up < SWEEP_TALL:
		_hit_done = true
		_strike(player, "slash", RESIN_HI)  # her resin arms, dark against the white ward


## Resin globs lobbed at where Elia stands, a little short and long of him too.
func _spray(player: Player) -> void:
	Sfx.play("valli_spray")
	var from := global_position + Vector2(NOZZLE.x * dir, NOZZLE.y)
	var reach := clampf((player.global_position.x - from.x) * dir, 24.0, 220.0)
	var spread := [0.0, -0.3, 0.3] if not _phase_two else [0.0, -0.3, 0.3, -0.55, 0.55]
	for s in spread:
		var g := ResinGlob.new()
		g.position = get_parent().to_local(from)
		var flight := 0.75
		var drop := global_position.y + HALF_H - from.y
		g.vel = Vector2(dir * reach * (1.0 + s) / flight, drop / flight - 0.5 * ResinGlob.GRAVITY * flight)
		get_parent().add_child(g)


## The lacquer cracks: she staggers, boss_phase2 plays, and from now on she is quicker.
func _on_angry() -> void:
	_phase_two = true
	_go(State.CRACK, CRACK)
	Sfx.play("valli_crack")
	GameState.shake(0.7)
	Fx.burst(get_parent(), global_position + Vector2(0, -12), Palette.TEXT, 14, 90.0)
	Fx.burst(get_parent(), global_position + Vector2(0, -12), RESIN, 10, 70.0)
	GameState.story_beat.call_deferred("boss_phase2")


func _on_beaten() -> void:
	_drop_shots(ResinGlob)


func _draw() -> void:
	var a := Art.tex("valli_boss")
	var b := Art.tex("valli_boss_b")
	if a == null or b == null:
		draw_rect(Rect2(-8, -HALF_H, 16, HALF_H * 2.0), _tint(Color("e8eaee")))
		return
	# Sheet A (valli_boss.png): standing, arms unfolding, scalpel sweep, resin spray, lunge, hit.
	# Sheet B (valli_boss_b.png): standing, walking, crouched coiled, nozzle aimed, staggered,
	# kneeling. Same scale and feet; both painted facing left.
	var sheet := a
	var f := 0
	if _beaten_t >= 0.0:
		sheet = b
		f = 4 if _beaten_t < 0.9 else 5
	else:
		match state:
			State.UNFOLD:
				f = 1
			State.SWEEP:
				f = 2
			State.AIM:
				sheet = b
				f = 3
			State.SPRAY:
				f = 3
			State.COIL:
				sheet = b
				f = 2
			State.LUNGE:
				f = 4
			State.CRACK:
				sheet = b
				f = 4
			_:
				if _hit_t > 0.0:
					f = 5
				elif absf(velocity.x) > 2.0:  # B1, A0: a calm step
					sheet = b if int(_t * 3.0) % 2 == 0 else a
					f = 1 if sheet == b else 0
				else:  # A0, B0: the arms sway behind her
					sheet = b if int(_t * 1.5) % 2 == 1 else a
	# Cracked, the black resin under the lacquer shows through in a slow pulse.
	_draw_pose(sheet, f, Vector2(0, HALF_H + Art.FLOOR_SINK), Color(0.55, 0.5, 0.62))


## Kneeling, she can be heard out: her last offer.
class Offer extends Interactable:
	func _setup() -> void:
		prompt_text = "Ascolta Valli"

	func interact(_player: Player) -> void:
		GameState.final_choice_reached.emit()


## A glob of black resin in flight: it hurts Elia on contact and sets where it lands.
class ResinGlob extends Area2D:
	const GRAVITY := 600.0
	var vel := Vector2.ZERO
	var life := 2.0

	func _ready() -> void:
		collision_layer = 0
		collision_mask = Layers.PLAYER
		monitorable = false
		var cs := CollisionShape2D.new()
		var s := CircleShape2D.new()
		s.radius = 3.0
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
		if vel.y > 0.0 and room.is_ground_at(position):
			Sfx.play("stick", 0.1)
			Fx.burst(room, position + Vector2(0, -2), Valli.RESIN, 6, 40.0)
			queue_free()
		queue_redraw()

	func _on_body(body: Node2D) -> void:
		if body is Player:
			body.corrode(1, global_position)
			Fx.burst(get_parent(), global_position, Valli.RESIN, 6, 40.0)
			queue_free()

	## A dark drop on the texel grid, a lighter glint on top, stretched along its flight.
	func _draw() -> void:
		var tail := -vel.normalized() * 2.0
		for i in 3:
			var at := (tail * i * Art.SCALE).round() / Art.SCALE
			var r := 3.0 - i
			draw_rect(Rect2(at - Vector2(r, r) * 0.5, Vector2(r, r)), Valli.RESIN)
		draw_rect(Rect2(Vector2(-1.0, -1.5), Vector2(1.0, 0.5)), Valli.RESIN_HI)
