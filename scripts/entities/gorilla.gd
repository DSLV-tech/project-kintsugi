class_name Gorilla
extends Enemy
## The Kintsugi gorilla ('G'), boss of the Recinto: a primate prototype repaired
## with gold like Elia, who never leaves its enclosure. Blows glance off its
## seams; it opens only when a drop of the pistola a resina glues its fists to the
## floor. Every attack ends with them there (RECOVER). Then blows land, for GLUE.
## Attacks, each with its warning:
## - Elia close, a ground pound (RAISE): the fists hurt where they fall, and a
##   shockwave runs along the floor both ways: jump it;
## - Elia far, in turn, a leap at where he stands (it rocks back first, CROUCH), landing
##   with the same pound, and a charge past him (it roars first, ROUSE): dash through it
##   or get on a catwalk. Run into a wall, it is stunned: a longer RECOVER;
## - Elia on a catwalk, always the leap.
## Its body hurts only in the leap and the charge; on its feet it stops short of him.
## The resin gone, it pounds at whoever stayed there.
## At half health it beats its chest (the gold seams flare), then everything is
## quicker, each attack comes twice before it opens (it always goes back, like Elia)
## and the resin holds half as long. Beaten, it does not die: it goes
## down a pose at a time (_next_fall), gorilla_end plays, it gets up and walks out of the
## open gate. It stays gone.
## Origin at the centre of the body: feet at +HALF_H.

enum State { WALK, RAISE, RECOVER, LEAP, ROAR, BEATEN, CROUCH, ROUSE, CHARGE }

const HALF_H := 28.0
const HP := 16
const GRAVITY := 900.0
const WALK := 34.0
const POUND_AT := 72.0  ## pounds when Elia is this close (dx), else leaps
const KEEP := 44.0  ## it comes no closer on foot, px
const CROUCH := 0.45  ## rocking back before a leap, s
const ROUSE := 0.6  ## roaring before a charge, s
const LOCK := 0.15  ## it no longer turns in the last of the roar, s
const CHARGE_SPEED := 230.0
const CHARGE_PAST := 70.0  ## how far past where Elia was it charges, px
const CHARGE_TALL := 40.0  ## its low run passes under a catwalk, px
const STUN := 1.9  ## RECOVER after charging into a wall, s
const FISTS := 26.0  ## how far from where the fists fall they hurt, px
const RAISE := 0.65  ## fists up: the tell before a pound, s
const RECOVER := 1.3  ## fists on the floor after an attack: the drop's window, s
const GLUE := 3.0  ## how long the resin holds it, s; half in the second phase
const COOLDOWN := 1.4
const LEAP_UP := -330.0
const LEAP_MAX := 240.0
const ROAR := 1.4
const NOTICE := 210.0  ## gorilla_intro the first time Elia comes this close
const TITLE := "Prototipo P-3"  ## its name on the HUD's boss bar

var dir := -1.0
var state := State.WALK
var _t := 0.0
var _seam_t := 0.0  ## the pose of the gold seams taking a blow, s left
var _state_t := 0.0
var _cool := 1.0
var _turn := 0  ## attacks on a far Elia: odd ones leap, even ones charge
var _again := false  ## angry: this attack comes once more before it opens
var _charge_to := 0.0  ## where the charge ends, world x
var _charge_hit := false
var _angry := false
var _noticed := false
var _leaving := 0.0
## Beaten, a pose at a time: staggering, on its knees, down on its knuckles, sitting; the lines
## of gorilla_end; then it looks at Elia, gets up and goes. Frames of gorilla_c, s each.
const FALL := [0.55, 0.45, 0.6, 0.9]
const RISE := [1.2, 0.5]
var _down := 0  ## how many of those it has gone through


func _init() -> void:
	contact_size = Vector2(40, HALF_H * 2.0)
	aim_box = Rect2(-24, -34, 48, 62)
	impact = "ram"
	impact_color = Palette.GOLD_HOT


func _setup() -> void:
	hp = HP
	drop = 20
	collision_mask = Layers.WORLD
	floor_snap_length = 6.0
	add_child(Fx.make_light(Palette.GOLD, 0.35, 0.5))
	add_to_group("boss")


func _physics_process(delta: float) -> void:
	var ts := GameState.world_time_scale()
	var dt := delta * ts
	_t += dt
	_seam_t = maxf(_seam_t - dt, 0.0)
	var player := get_tree().get_first_node_in_group("player") as Player
	if state == State.BEATEN:
		_beaten(dt)
		return
	if not _noticed and player and global_position.distance_to(player.global_position) < NOTICE:
		_noticed = true
		GameState.story_beat.call_deferred("gorilla_intro")
		_seal(true)
		Sfx.play("roar", 0.0)
	if _glue_t > 0.0:
		_glue_t -= dt
		velocity = Vector2.ZERO
		if _glue_t <= 0.0:  # it tears its fists free
			_again = false
			_enter(State.WALK, 0.0)
			_cool = 0.0
		return
	var quick := 0.65 if _angry else 1.0
	_state_t -= dt
	_cool -= dt
	var speed := 0.0
	match state:
		State.WALK:
			if player and not player.dead:
				var dx := player.global_position.x - global_position.x
				dir = signf(dx) if absf(dx) > 4.0 else dir
				if _cool <= 0.0 and is_on_floor():
					_again = _angry
					_attack(player, quick)
				elif absf(dx) > KEEP:
					speed = WALK * (1.4 if _angry else 1.0)
		State.RAISE:
			if _state_t <= 0.0:
				_pound()
				_open(player, quick)
		State.CROUCH:
			speed = -WALK * 0.7
			if _state_t <= 0.0 and player:
				_leap(player)
		State.LEAP:
			if is_on_floor() and velocity.y >= 0.0 and _state_t <= 0.0:
				_pound()
				_open(player, quick)
		State.ROUSE:
			if player and _state_t > LOCK:
				_face(player)
			if _state_t <= 0.0 and player:
				_charge_hit = false
				_charge_to = player.global_position.x + dir * CHARGE_PAST
				_enter(State.CHARGE, 1.6)
				Sfx.play("dash")
		State.CHARGE:
			speed = CHARGE_SPEED
			_charge(player, quick)
		State.RECOVER, State.ROAR:
			if _state_t <= 0.0:
				_enter(State.WALK, 0.0)
				_cool = COOLDOWN * quick
	if state != State.LEAP:
		velocity.x = dir * speed
	velocity.y = minf(velocity.y + GRAVITY * dt, 400.0)
	_slide_world(ts)
	if state == State.LEAP:
		_touch_player()


func _enter(s: State, time: float) -> void:
	state = s
	_state_t = time


func _face(player: Player) -> void:
	var dx := player.global_position.x - global_position.x
	dir = signf(dx) if absf(dx) > 4.0 else dir


## The warning of what answers where Elia stands now.
func _attack(player: Player, quick: float) -> void:
	_face(player)
	var gap := absf(player.global_position.x - global_position.x)
	var above := player.is_on_floor() and player.global_position.y < global_position.y + HALF_H - CHARGE_TALL
	if gap < POUND_AT and not above:
		_enter(State.RAISE, RAISE * quick)
		return
	_turn += 1
	if above or _turn % 2 == 1:
		_enter(State.CROUCH, CROUCH * quick)
		Sfx.play("creak")
	else:
		_enter(State.ROUSE, ROUSE * quick)
		Sfx.play("roar")


## After an attack: once more if it is angry, then its fists stay on the floor.
func _open(player: Player, quick: float, time := RECOVER) -> void:
	if _again and player and not player.dead:
		_again = false
		_attack(player, quick * 0.8)
	else:
		_enter(State.RECOVER, time * quick)


## One step of the charge: it hurts once, and ends past Elia or against a wall.
func _charge(player: Player, quick: float) -> void:
	if fmod(_t, 0.12) < 0.02:
		Fx.dust(get_parent(), global_position + Vector2(-dir * 16.0, HALF_H - 2.0), 4, 50.0)
	if player and not _charge_hit and player.global_position.y > global_position.y + HALF_H - CHARGE_TALL \
			and absf(player.global_position.x - global_position.x) < contact_size.x * 0.5 + 6.0:
		_charge_hit = _strike(player, impact, impact_color)
	if is_on_wall() and get_wall_normal().x * dir < 0.0:
		Sfx.play("pound", 0.06)
		GameState.shake(0.8)
		Fx.dust(get_parent(), global_position + Vector2(dir * 20.0, -6), 16, 110.0)
		_again = false
		_enter(State.RECOVER, STUN)
	elif (global_position.x - _charge_to) * dir >= 0.0 or _state_t <= 0.0:
		_open(player, quick)


func _leap(player: Player) -> void:
	_face(player)
	var flight := 2.0 * -LEAP_UP / GRAVITY
	velocity = Vector2(clampf((player.global_position.x - global_position.x) / flight, -LEAP_MAX, LEAP_MAX), LEAP_UP)
	_enter(State.LEAP, 0.1)


## Fists on the floor: dust, a shake and a shockwave running out both ways.
func _pound() -> void:
	var feet := global_position + Vector2(0, HALF_H)
	Sfx.play("pound", 0.06)
	GameState.shake(0.6)
	Fx.burst(get_parent(), feet + Vector2(dir * 18.0, -2), Palette.ELECTRIC, 8, 80.0)
	Fx.dust(get_parent(), feet + Vector2(dir * 18.0, -2), 12, 90.0)
	if Art.tex("fx_gorilla"):  # painted impact, growing (fx_gorilla 0-2)
		# +4: the sheet's lowest rows are only stray grit, the dust mass starts above them.
		SheetFx.play(get_parent(), feet + Vector2(dir * 18.0, 4), "fx_gorilla", 6, 0, 2, 14.0, dir < 0.0)
	else:
		Ring.spawn(get_parent(), feet + Vector2(dir * 18.0, 0), Palette.CONCRETE_TOP, 44.0, 0.28, false)
	GameState.hitstop(0.05)
	var player := get_tree().get_first_node_in_group("player") as Player
	if player and absf(player.global_position.x - feet.x - dir * 18.0) < FISTS and player.global_position.y > feet.y - 20.0:
		player.hurt(1, global_position)
	for side in [-1.0, 1.0]:
		var w := Shockwave.new()
		w.position = get_parent().to_local(feet + Vector2(side * 20.0, 0))
		w.dir = side
		get_parent().add_child(w)


## No way out of the enclosure while it fights.
func _seal(sealed: bool) -> void:
	var room := get_parent() as Room
	if room:
		room.seal_doors(sealed)


## The HUD shows the boss bar from gorilla_intro until it is beaten.
func boss_active() -> bool:
	return _noticed and not _dead


## The resin holds only fists already on the floor; anywhere else it drips off.
func glue() -> void:
	if state != State.RECOVER or _dead:
		Fx.drops(get_parent(), global_position, Palette.AMBER, 4, 40.0)
		return
	_glue_t = GLUE * (0.5 if _angry else 1.0)
	velocity = Vector2.ZERO
	Sfx.play("stick")


func hit(dmg: int, from: Vector2) -> bool:
	if _dead or state == State.ROAR:
		return false
	if _glue_t <= 0.0:
		# The gold seams take the blow.
		Sfx.play("clank")
		_seam_t = 0.3
		Fx.burst(get_parent(), global_position + Vector2(0, -10), Palette.GOLD_HOT, 4, 60.0)
		var at := global_position + Vector2(signf(from.x - global_position.x) * 16.0, -14)
		if Art.tex("fx_gorilla"):  # the seams' gold flash (fx_gorilla 5), held 0.2 s
			SheetFx.play(get_parent(), at + Vector2(0, 18), "fx_gorilla", 6, 5, 5, 5.0, false, true)
		else:
			Ring.spawn(get_parent(), at, Palette.GOLD_HOT, 18.0, 1.0, true)
		return false
	hp -= dmg
	_flash = 0.12
	Sfx.play("hit")
	Fx.burst(get_parent(), global_position, Palette.GOLD, 6, 70.0)
	if hp <= 0:
		_die()
	elif not _angry and hp <= HP / 2:
		_angry = true
		_glue_t = 0.0
		_enter(State.ROAR, ROAR)
		Sfx.play("roar", 0.0)
		GameState.shake(0.8)
	return true


func _die() -> void:
	_dead = true
	_glue_t = 0.0
	state = State.BEATEN
	_state_t = FALL[0]
	_down = 0
	velocity = Vector2.ZERO
	remove_from_group("enemy")
	collision_layer = 0
	contact.monitoring = false
	GameState.add_fragments(drop)
	Fx.burst(get_parent(), global_position, Palette.GOLD, 16, 110.0)
	GameState.hitstop(0.12)
	Sfx.play("roar", 0.1)


## Goes down, sits, then knuckle-walks out to the left, through the gate.
func _beaten(dt: float) -> void:
	_state_t -= dt
	if _down < FALL.size() + RISE.size():
		velocity.x = move_toward(velocity.x, 0.0, 200.0 * dt)
		if _state_t <= 0.0:
			_down += 1
			_next_fall()
	else:
		dir = -1.0
		velocity.x = -WALK
		_leaving += dt
		modulate.a = clampf(1.0 - (_leaving - 3.0), 0.0, 1.0)
		if modulate.a <= 0.0:
			queue_free()
			return
	velocity.y = minf(velocity.y + GRAVITY * dt, 400.0)
	_slide_world(GameState.world_time_scale())
	if _leaving > 0.0 and is_on_wall():
		_leaving = maxf(_leaving, 3.0)  # at the gate: it fades out through it


## Into the next pose of its fall: its weight on the floor, or its lines once it sits.
func _next_fall() -> void:
	if _down < FALL.size():
		_state_t = FALL[_down]
		if _down < 3:  # knees, then knuckles
			Sfx.play("pound", 0.1)
			GameState.shake(0.35 if _down == 1 else 0.5)
			Fx.dust(get_parent(), global_position + Vector2(dir * (4.0 if _down == 1 else 20.0), HALF_H - 2.0), 10, 70.0)
	elif _down == FALL.size():
		_state_t = RISE[0]
		_seal(false)
		GameState.story_beat.call_deferred("gorilla_end")
		queue_redraw()  # the dialogue pauses the tree: it is drawn sitting
	elif _down < FALL.size() + RISE.size():
		_state_t = RISE[_down - FALL.size()]


func _draw() -> void:
	var art := Art.tex("gorilla")
	if art == null:
		draw_rect(Rect2(-20, -HALF_H, 40, HALF_H * 2.0), _tint(Color("4a4f4c")))
		return
	# Sheet A (gorilla.png): idle, walk, chest beat, fists raised, pound, glued.
	# Sheet B (gorilla_b.png): breathing in, walk, roar, leap, seams taking a blow, lying beaten.
	# Same scale and feet; both painted facing left.
	var b := Art.tex("gorilla_b")
	var sheet := art
	var f := 0
	var beat := int(_t * (12.0 if state == State.CHARGE else 4.0)) % 4
	if state == State.BEATEN:
		if _leaving > 0.0:  # walking off, slower than it came
			f = [1, 0, 1, 0][beat]
			sheet = b if beat == 2 and b else art
		else:  # gorilla_c, 0-5
			sheet = Art.tex("gorilla_c")
			f = mini(_down, 5)
	elif _glue_t > 0.0:
		f = 5
	elif state == State.ROUSE:
		sheet = b if b else art
		f = 2
	elif state == State.CHARGE:  # the walk, twice as fast
		f = 1 if beat % 2 == 0 else 0
		if b and beat == 2:
			sheet = b
	elif state == State.ROAR:
		f = 2  # chest beat and roar in turn
		if b and int(_t * 3.0) % 2 == 1:
			sheet = b
	elif state == State.LEAP and b and not is_on_floor():
		sheet = b
		f = 3
	elif state == State.RAISE or state == State.LEAP:
		f = 3
	elif state == State.RECOVER:
		f = 4
	elif b and _seam_t > 0.0:
		sheet = b
		f = 4
	elif absf(velocity.x) > 5.0:  # walk A1, A0, B1, A0
		f = [1, 0, 1, 0][beat]
		if b and beat == 2:
			sheet = b
	elif b and int(_t * 1.5) % 2 == 1:  # breathing: A0 out, B0 in
		sheet = b
	var glow := Color.WHITE
	if _angry and state != State.BEATEN:
		glow = Color.WHITE.lerp(Palette.GOLD_HOT, 0.25 + 0.15 * sin(_t * 8.0))
	draw_set_transform(Vector2.ZERO, 0.0, Vector2(-dir, 1.0))
	Art.draw_frame(self, sheet, 6, f, Vector2(0, HALF_H + Art.FLOOR_SINK), _tint(glow), Art.CHARACTER)
	draw_set_transform(Vector2.ZERO)


## A ridge of broken floor running along the ground from a pound, until a wall
## or SPAN. It hurts Elia if he is on the floor where it passes: jump it.
class Shockwave extends Node2D:
	const SPEED := 170.0
	const SPAN := 300.0
	const HEIGHT := 10.0

	var dir := 1.0
	var _run := 0.0

	func _physics_process(delta: float) -> void:
		var room := get_parent() as Room
		var step := SPEED * delta * GameState.world_time_scale()
		position.x += dir * step
		_run += step
		var ahead := global_position + Vector2(dir * 4.0, -2.0)
		if _run > SPAN or (room and room.tile_at_world(room.to_local(ahead)) == "#"):
			queue_free()
			return
		var player := get_tree().get_first_node_in_group("player") as Player
		if player and absf(player.global_position.x - global_position.x) < 8.0 \
				and player.global_position.y > global_position.y - HEIGHT:
			player.hurt(1, global_position - Vector2(dir * 10.0, 0))
		queue_redraw()

	## A crest of floor chunks rolling out, a crack left in the floor behind it and
	## dust in its wake; all on the texel grid. The crack's zigzag follows world x,
	## so it stays put on the floor while the crest moves on.
	func _draw() -> void:
		var tx := 1.0 / Art.SCALE
		var back := minf(_run, 64.0)
		var x := 0.0
		while x < back:
			var wx := global_position.x - dir * x
			var dy := tx if int(floorf(wx / 3.0)) % 2 == 0 else 0.0
			draw_rect(Rect2(Vector2(-dir * x - 1.5, -tx + dy), Vector2(1.5, tx)), Color("0d1011", 1.0 - x / 64.0))
			x += 1.5
		var art := Art.tex("fx_gorilla")
		if art:  # the painted crest (fx_gorilla 3-4), painted rolling right
			draw_set_transform(Vector2.ZERO, 0.0, Vector2(dir, 1.0))
			# +4.5: the crest's dense bottom is 7 texels above its cell's; sit it on the floor.
			Art.draw_frame(self, art, 6, 3 + int(_run / 14.0) % 2, Vector2(-6.0, 4.5))
			draw_set_transform(Vector2.ZERO)
			return
		for j in 4:  # dust rising behind the crest
			var up := fmod(_run * 0.15 + j * 0.8, 3.0)
			var at := (Vector2(-dir * (5.0 + j * 4.0), -2.0 - up) * Art.SCALE).round() * tx
			draw_rect(Rect2(at, Vector2(2.5, 2.0)), Color(Palette.CONCRETE_TOP, 0.55 - j * 0.12))
		for j in 3:  # chunks of floor hopping over the front
			var hop := absf(sin(_run * 0.11 + j * 2.1)) * (HEIGHT - 3.0) * (1.0 - j * 0.3)
			var size := Vector2(5.0 - j, 3.5 - j * 0.5)
			var at := (Vector2(dir * (2.0 - j * 3.5), -hop - size.y) * Art.SCALE).round() * tx
			draw_rect(Rect2(at - Vector2(size.x * 0.5, 0), size), Palette.CONCRETE_TOP)
			draw_rect(Rect2(at + Vector2(-size.x * 0.5, size.y - tx), Vector2(size.x, tx)), Palette.CONCRETE_EDGE)
		# The front edge glints hostile on the floor: this is what hurts.
		draw_rect(Rect2(Vector2(dir * 5.0 - 0.75, -3.0), Vector2(1.5, 3.0)), Palette.HOSTILE)


## A ring of dust kicked up by the pound (upper half, flattened), or the gold
## seams' flash taking a blow (whole); broken into puffs on the texel grid.
class Ring extends Node2D:
	const LIFE := 0.35

	var color := Palette.CONCRETE_TOP
	var reach := 40.0
	var flat := 0.3  ## height / width
	var full := false
	var _t := 0.0

	static func spawn(parent: Node, at: Vector2, c: Color, r: float, f: float, whole: bool) -> void:
		var ring := Ring.new()
		ring.color = c
		ring.reach = r
		ring.flat = f
		ring.full = whole
		parent.add_child(ring)
		ring.global_position = at

	func _process(delta: float) -> void:
		_t += delta
		if _t >= LIFE:
			queue_free()
			return
		queue_redraw()

	func _draw() -> void:
		var k := _t / LIFE
		var r := 4.0 + reach * (1.0 - pow(1.0 - k, 3.0))
		var c := Color(color, 1.0 - k * k)
		var n := maxi(int(r * 2.0), 8)
		var start := 0.0 if full else PI
		var span := TAU if full else PI
		for i in n + 1:
			if i % 3 == 1:
				continue  # puffs, not a stroke
			var ang := start + span * i / n
			var p := Vector2i((Vector2(cos(ang) * r, sin(ang) * r * flat) * Art.SCALE).round())
			for d in [Vector2i.ZERO, Vector2i(1, 0), Vector2i(0, 1), Vector2i(1, 1)]:  # 2x2 puffs
				Art.texel(self, p + d, c)
			if not full:
				Art.texel(self, p + Vector2i(0, 2), Color(c, c.a * 0.5))
