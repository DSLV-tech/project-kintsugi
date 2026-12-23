class_name LavandaioCapo
extends Enemy
## The Lavandaio Capo ('N'), optional boss of the Serbatoi in the Vasca di
## Bonifica: the master of the cleaners, a decontamination machine-man. Won by
## positioning more than by blows: its rubber and steel shrug them off, except
## while it kneels overheated after a jet (VENT).
## It keeps to its end of the room (ZONE around where it stands) and takes turns:
## - the jet: cannons up, aimed at Elia's height (tell), then a stream of acid
##   straight across the room for SPRAY; the pillars stop it: hide behind one;
## - the stomp: a boot up (tell), then acid waves run along the floor both ways;
##   jump them, or a pillar stops them too.
## At half health everything is quicker. Beaten, it collapses and stays down;
## lavandaio_end plays, leaving the Guanto d'acido (GameState.BEAT_GRAFTS), and it is gone for good.
## Origin at the centre of the body: feet at +HALF_H.

enum State { WALK, AIM, SPRAY, VENT, RAISE, STOMP, BEATEN }

const HALF_H := 32.0
const HP := 14
const GRAVITY := 900.0
const WALK := 22.0
const ZONE := 72.0  ## how far from where it stands it walks, px
const AIM := 0.9
const SPRAY := 1.3
const VENT := 2.2  ## kneeling, overheated: the only window for blows, s
const RAISE := 0.7
const STOMP := 0.5
const COOLDOWN := 1.2
const NOZZLE := 44.0  ## the cannons' mouths, ahead of the origin
const BEAM_LOW := 20.0  ## lowest jet: Elia's chest standing on the floor, px above its feet
const BEAM_HALF := 4.0
const MOUTH_UP := 36.0  ## the painted cannon mouths (spraying pose), px above its feet
const NOTICE := 220.0
const TITLE := "Lavandaio Capo"

var dir := -1.0
var state := State.WALK
var _t := 0.0
var _state_t := 0.0
var _cool := 1.0
var _turn := 0  ## odd: the jet next, even: the stomp
var _home := 0.0
var _beam_y := 0.0  ## the jet's height where Elia was, locked at the tell (local y)
var _beam_k := 0.0  ## its slope from the mouths down (or up) to there, local y per x
var _beam_end := 0.0  ## where the jet stops, local x (signed by dir)
var _clank_t := 0.0
var _angry := false
var _noticed := false


func _init() -> void:
	contact_size = Vector2(34, HALF_H * 2.0)
	aim_box = Rect2(-20, -38, 40, 70)


func _setup() -> void:
	hp = HP
	drop = 24
	collision_mask = Layers.WORLD
	floor_snap_length = 6.0
	_home = position.x
	add_child(Fx.make_light(Washer.ACID, 0.4, 0.5))
	add_to_group("boss")


func _physics_process(delta: float) -> void:
	var dt := delta * GameState.world_time_scale()
	_t += dt
	_clank_t = maxf(_clank_t - dt, 0.0)
	if state == State.BEATEN:
		_state_t -= dt
		velocity = Vector2(0, minf(velocity.y + GRAVITY * dt, 400.0))
		move_and_slide()
		return
	var player := get_tree().get_first_node_in_group("player") as Player
	if player == null:
		return
	if not _noticed and global_position.distance_to(player.global_position) < NOTICE:
		_noticed = true
		GameState.story_beat.call_deferred("lavandaio_intro")
		_seal(true)
		Sfx.play("pressure", 0.0)
	if not _noticed or _glued(delta):
		return
	var quick := 0.7 if _angry else 1.0
	_state_t -= dt
	var speed := 0.0
	match state:
		State.WALK:
			var dx := player.global_position.x - global_position.x
			if absf(dx) > 6.0:
				dir = signf(dx)
			var at_edge := absf(global_position.x + dir - _home) > ZONE
			if not at_edge and absf(dx) > 60.0:
				speed = WALK
			_cool -= dt
			if _cool <= 0.0 and is_on_floor() and not player.dead:
				_turn += 1
				if _turn % 2 == 1:
					# Aims at Elia's chest, never lower than standing on the floor.
					var up := clampf(global_position.y + HALF_H - player.global_position.y + BEAM_LOW, BEAM_LOW, HALF_H * 2.0)
					_beam_y = HALF_H - up
					# From the painted mouths straight to that point.
					_beam_k = (_beam_y - _mouth_y()) / maxf(absf(dx) - NOZZLE, 30.0)
					_enter(State.AIM, AIM * quick)
					Sfx.play("pressure", 0.0)
				else:
					_enter(State.RAISE, RAISE * quick)
		State.AIM:
			_beam_end = _beam_reach()
			if _state_t <= 0.0:
				_enter(State.SPRAY, SPRAY)
				Sfx.play("spray")
				GameState.shake(0.25)
		State.SPRAY:
			_spray()
			if _state_t <= 0.0:
				_enter(State.VENT, VENT * (0.8 if _angry else 1.0))
				Sfx.play("sizzle")
		State.VENT:
			if fmod(_t, 0.3) < dt:
				Fx.burst(get_parent(), global_position + Vector2(-dir * 10.0, -HALF_H), Color(0.9, 0.92, 0.9, 0.6), 3, 30.0)
			if _state_t <= 0.0:
				_back_to_walk(quick)
		State.RAISE:
			if _state_t <= 0.0:
				_stomp()
				_enter(State.STOMP, STOMP)
		State.STOMP:
			if _state_t <= 0.0:
				_back_to_walk(quick)
	velocity.x = dir * speed * GameState.world_time_scale()
	velocity.y = minf(velocity.y + GRAVITY * dt, 400.0)
	move_and_slide()
	_touch_player()


func _enter(s: State, time: float) -> void:
	state = s
	_state_t = time


func _back_to_walk(quick: float) -> void:
	_enter(State.WALK, 0.0)
	_cool = COOLDOWN * quick


## The jet runs from the nozzles to the first wall or pillar; Elia in it is hurt.
func _spray() -> void:
	_beam_end = _beam_reach()
	var player := get_tree().get_first_node_in_group("player") as Player
	if player == null:
		return
	var px := (player.global_position.x - global_position.x) * dir
	var beam := global_position.y + _beam_at(px)
	# Elia's body: about 36 px above his feet.
	if px > NOZZLE - 6.0 and px < _beam_end + 4.0 \
			and beam > player.global_position.y - 36.0 - BEAM_HALF and beam < player.global_position.y + BEAM_HALF:
		player.corrode(1, global_position)


func _mouth_y() -> float:
	return HALF_H - MOUTH_UP


## The jet's local y at local distance x ahead.
func _beam_at(x: float) -> float:
	return _mouth_y() + _beam_k * (x - NOZZLE)


## From the nozzles to the first wall or pillar along the jet, local x.
func _beam_reach() -> float:
	var room := get_parent() as Room
	var x := NOZZLE
	while x < 640.0:
		var at := global_position + Vector2(dir * (x + 2.0), _beam_at(x + 2.0))
		if room and room.tile_at_world(room.to_local(at)) == "#":
			break
		x += 2.0
	return x


## The boot comes down: a shake, a splash, and acid waves both ways.
func _stomp() -> void:
	var feet := global_position + Vector2(0, HALF_H)
	Sfx.play("pound", 0.06)
	GameState.shake(0.5)
	Fx.burst(get_parent(), feet + Vector2(dir * 10.0, -2), Washer.ACID, 14, 90.0)
	for side in [-1.0, 1.0]:
		var w := AcidWave.new()
		w.position = get_parent().to_local(feet + Vector2(side * 22.0, 0))
		w.dir = side
		get_parent().add_child(w)


func _seal(sealed: bool) -> void:
	var room := get_parent() as Room
	if room:
		room.seal_doors(sealed)


func boss_active() -> bool:
	return _noticed and not _dead


func hit(dmg: int, from: Vector2) -> void:
	if _dead:
		return
	if state != State.VENT:
		# Rubber and steel: the blow glances off.
		Sfx.play("clank")
		_clank_t = 0.2
		Fx.burst(get_parent(), global_position + Vector2(signf(from.x - global_position.x) * 14.0, -10), Washer.ACID_HI, 4, 50.0)
		return
	hp -= dmg
	_flash = 0.12
	Sfx.play("hit")
	Fx.burst(get_parent(), global_position, Washer.ACID, 6, 70.0)
	if hp <= 0:
		_die()
	elif not _angry and hp <= HP / 2:
		_angry = true
		Sfx.play("pressure", 0.0)
		GameState.shake(0.6)


func _die() -> void:
	_dead = true
	_seal(false)
	_glue_t = 0.0
	state = State.BEATEN
	_state_t = 0.8
	remove_from_group("enemy")
	collision_layer = 0
	contact.monitoring = false
	GameState.add_fragments(drop)
	Sfx.play("kill")
	GameState.shake(0.8)
	Fx.burst(get_parent(), global_position, Washer.ACID, 16, 110.0)
	GameState.story_beat.call_deferred("lavandaio_end")
	_flash = 0.0
	queue_redraw()


func _draw() -> void:
	if state == State.SPRAY:
		_draw_beam()
	elif state == State.AIM:
		_draw_tell()
	var a := Art.tex("lavandaio_capo")
	var b := Art.tex("lavandaio_capo_b")
	if a == null or b == null:
		draw_rect(Rect2(-17, -HALF_H, 34, HALF_H * 2.0), _tint(Color("8a8f3a")))
		return
	# Sheet A (lavandaio_capo.png): walk, walk, cannons up, spraying, stomp, hit.
	# Sheet B (lavandaio_capo_b.png): idle, passing step, boot up, kneeling venting, collapsing, lying.
	# Same scale and feet; both painted facing left.
	var sheet := a
	var f := 0
	match state:
		State.BEATEN:
			sheet = b
			f = 4 if _state_t > 0.0 else 5
		State.AIM:
			f = 2
		State.SPRAY:
			f = 3
		State.VENT:
			sheet = b
			f = 3
		State.RAISE:
			sheet = b
			f = 2
		State.STOMP:
			f = 4
		_:
			if _clank_t > 0.0:
				f = 5
			elif absf(velocity.x) > 2.0:  # A0, B1, A1, B1
				var beat := int(_t * 4.0) % 4
				sheet = b if beat % 2 == 1 else a
				f = 1 if beat % 2 == 1 else beat / 2
			else:
				sheet = b
	var glow := Color.WHITE
	if _angry and state != State.BEATEN:
		glow = Color.WHITE.lerp(Washer.ACID_HI, 0.15 + 0.1 * sin(_t * 8.0))
	draw_set_transform(Vector2.ZERO, 0.0, Vector2(-dir, 1.0))
	Art.draw_frame(self, sheet, 6, f, Vector2(0, HALF_H + Art.FLOOR_SINK), _tint(glow), Art.CHARACTER)
	draw_set_transform(Vector2.ZERO)


## The jet, all painted (fx_acid_jet): the stream segment repeated from the cannons
## to the wall, scrolling outwards and alternating its two churns, the muzzle blast
## at the mouths and the splash where it breaks. Old fallback: acid_beam.
func _draw_beam() -> void:
	var jet := Art.tex("acid_jet_a" if fmod(_t, 0.16) < 0.08 else "acid_jet_b")
	var splash := Art.tex("acid_jet_splash")
	var muzzle := Art.tex("acid_jet_muzzle")
	if jet == null:
		jet = Art.tex("acid_beam")
	if jet == null:
		return
	var seg := Vector2(jet.get_size()) / Art.SCALE
	var slope := atan(_beam_k)
	var length := (_beam_end - NOZZLE) / cos(slope)
	# Along the jet: x from the mouths outwards, y across it.
	draw_set_transform(Vector2(dir * NOZZLE, _mouth_y()), dir * slope, Vector2(dir, 1.0))
	var stop := length
	if splash:  # the splash's stub carries the stream into the wall
		stop -= splash.get_width() / Art.SCALE * 0.6
	var scroll := fmod(_t * 160.0, seg.x)
	var at := -scroll
	while at < stop:
		var a := maxf(at, 0.0)
		var b := minf(at + seg.x, stop)
		if b > a:
			var src := Rect2((a - at) * Art.SCALE, 0, (b - a) * Art.SCALE, jet.get_height())
			draw_texture_rect_region(jet, Rect2(Vector2(a, -seg.y * 0.5), Vector2(b - a, seg.y)), src)
		at += seg.x
	if splash:  # painted breaking on a wall to its right
		var ss := Vector2(splash.get_size()) / Art.SCALE
		var bob := 1.0 / Art.SCALE if fmod(_t, 0.1) < 0.05 else 0.0
		draw_texture_rect(splash, Rect2(Vector2(length - ss.x, -ss.y * 0.5 - bob), ss), false)
	if muzzle:  # painted opening to the right, its point on the mouths
		var ms := Vector2(muzzle.get_size()) / Art.SCALE
		draw_texture_rect(muzzle, Rect2(Vector2(-2.0, -ms.y * 0.5), ms), false)
	draw_set_transform(Vector2.ZERO)


## While the cannons aim: painted acid dribbling from the mouths.
func _draw_tell() -> void:
	var drip := Art.tex("acid_jet_dribble")
	if drip == null:
		return
	var size := Vector2(drip.get_size()) / Art.SCALE
	var sag := 1.0 / Art.SCALE if fmod(_t, 0.3) < 0.15 else 0.0
	draw_set_transform(Vector2.ZERO, 0.0, Vector2(dir, 1.0))
	draw_texture_rect(drip, Rect2(Vector2(NOZZLE - 2.0, _mouth_y() - 1.0 + sag), size), false)
	draw_set_transform(Vector2.ZERO)


## A wave of acid running along the floor from a stomp, until a wall, a pillar
## or SPAN. It hurts Elia if he is on the floor where it passes: jump it.
class AcidWave extends Node2D:
	const SPEED := 150.0
	const SPAN := 260.0
	const HEIGHT := 10.0

	var dir := 1.0
	var _run := 0.0
	var _t := 0.0

	func _physics_process(delta: float) -> void:
		var room := get_parent() as Room
		var step := SPEED * delta * GameState.world_time_scale()
		_t += delta
		position.x += dir * step
		_run += step
		var ahead := global_position + Vector2(dir * 4.0, -2.0)
		if _run > SPAN or (room and room.tile_at_world(room.to_local(ahead)) == "#"):
			queue_free()
			return
		var player := get_tree().get_first_node_in_group("player") as Player
		if player and absf(player.global_position.x - global_position.x) < 8.0 \
				and player.global_position.y > global_position.y - HEIGHT:
			player.corrode(1, global_position - Vector2(dir * 10.0, 0))
		queue_redraw()

	## A low crest of acid with drops hopping over its front, on the texel grid.
	func _draw() -> void:
		var tx := 1.0 / Art.SCALE
		var fade := clampf((SPAN - _run) / 40.0, 0.0, 1.0)
		var art := Art.tex("acid_wave")
		if art:
			# Painted running right, its front on the origin; the crest bobs a texel.
			var size := Vector2(art.get_size()) / Art.SCALE
			var bob := tx if int(_t * 12.0) % 2 == 0 else 0.0
			draw_set_transform(Vector2(0, bob), 0.0, Vector2(dir, 1.0))
			draw_texture_rect(art, Rect2(Vector2(2.0 - size.x, -size.y), size), false, Color(1, 1, 1, fade))
			draw_set_transform(Vector2.ZERO)
			return
		for i in 14:
			var x := -dir * i * tx * 2.0
			var h := maxf(6.0 - i * 0.5, 1.0) + (tx if int(_t * 12.0 + i) % 2 == 0 else 0.0)
			draw_rect(Rect2(Vector2(x - tx, -h), Vector2(tx * 2.0, h)), Color(Washer.ACID_DARK, fade))
			draw_rect(Rect2(Vector2(x - tx, -h), Vector2(tx * 2.0, tx)), Color(Washer.ACID, fade))
		for j in 3:
			var hop := absf(sin(_run * 0.12 + j * 2.1)) * (HEIGHT - 2.0)
			var at := (Vector2(dir * (1.0 - j * 3.0), -hop - 3.0) * Art.SCALE).round() * tx
			draw_rect(Rect2(at, Vector2(1.5, 1.5)), Color(Washer.ACID_HI, fade))
