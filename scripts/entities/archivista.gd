class_name Archivista
extends Boss
## The Archivista del Consenso ('S'), boss of the Sala dei Moduli in Act IV: the
## Aurea's notary automaton, polite and merciless. It glides after Elia and takes
## turns between three attacks:
## - the cone: the lens warms and follows Elia (tell), then locks and throws a cone
##   of red light for CONE; caught in it, Elia is hurt and "stamped": the Overdrive
##   stays locked until he breaks both transmission nodes (Relay) by the walls. With
##   the Sintonizzatore di soglia he can parry it: it goes back into the lens, hurts the
##   Archivista (GLARE_DAMAGE) and leaves it DAZZLED, open to blows;
## - the stamp: stamp arm up while it glides at him (tell), then down in front of
##   it; it stays bent over the stamp for STUCK, the best time to hit it;
## - the bars: a dotted scan line ahead of it (tell), then a laser bar from the
##   scalpel to the wall: the low one is jumped, the high one passes over Elia on
##   the floor. Angry, a low and a high one follow each other.
## Beaten, it staggers and collapses; archivista_end plays and it is gone for good.

enum State { GLIDE, WARM, CONE, RAISE, STAMP, STUCK, SCAN, BAR, DAZZLED }

const HALF_H := 28.0
const GLIDE := 46.0
const KEEP := 80.0  ## the distance it keeps from Elia while gliding, px
const COOLDOWN := 1.2
const WARM := 0.85
const CONE := 0.8
const CONE_REACH := 175.0
const CONE_HALF := 0.2  ## half the cone's opening, rad
const GLARE_DAMAGE := 2
const DAZZLED := 1.8
const GLARE := 0.3  ## the light seen going back into the lens, s
const LENS := Vector2(9, -24)  ## from the origin, facing right
const RAISE := 0.7
const STAMP := 0.2
const STUCK := 1.1
const STAMP_REACH := 38.0
const SCAN := 0.6
const BAR := 0.3
const BAR_FROM := 26.0  ## the scalpel's tip, ahead of the origin
const BAR_LOW := 6.0  ## px above the floor: jump it
const BAR_HIGH := 46.0  ## px above the floor: over Elia standing
const ELIA_TALL := 30.0  ## the body a bar or the cone hurts, above his feet
const CONE_GAIN := 1.2  ## the painted cone is dark red at its edges: brighter, added on the room

var state := State.GLIDE
var _cool := 1.0
var _turn := 0  ## 1: cone, 2: stamp, 0: bars (mod 3)
var _cone_aim := 0.4  ## the cone's angle below the horizontal, rad
var _light: Node2D
var _spot := Vector2.INF  ## where the burning cone lands, local (painted hot spot)
var _cone_done := false  ## the cone has stamped Elia already
var _bars: Array[float] = []  ## heights above the floor still to fire, the first now
var _bar_end := 0.0  ## where the bar stops, ahead of the origin
var _relays: Array = []


func _init() -> void:
	HP = 20
	TITLE = "Archivista del Consenso"
	half_h = HALF_H
	intro_beat = "archivista_intro"
	end_beat = "archivista_end"
	spark = Palette.ELECTRIC
	wake_sound = "arch_lens"
	down_sound = "arch_down"
	contact_size = Vector2(20, HALF_H * 2.0)
	aim_box = Rect2(-16, -34, 32, 62)


func _setup() -> void:
	super._setup()
	drop = 30
	var lamp := Fx.make_light(Palette.HOSTILE, 0.4, 0.45)
	lamp.position = Vector2(0, LENS.y)  # on the projector head, not the hips
	add_child(lamp)
	_light = Light.new()  # the painted cone, laser and spot, blended additively
	add_child(_light)
	# The two transmission nodes, near the ends of the arena on its floor: clear of the
	# shutters and of where Elia walks in.
	var room := get_parent() as Room
	if room:
		for x in [_left + Room.TILE * 2.0, _right - Room.TILE * 2.0]:
			var r := Relay.new()
			r.position = Vector2(x, position.y + HALF_H - Relay.HALF_H)
			_relays.append(r)
			room.add_child.call_deferred(r)


func _exit_tree() -> void:
	GameState.overdrive_stamped = false


func _fight(dt: float, player: Player) -> void:
	var quick := 0.7 if _angry else 1.0
	match state:
		State.GLIDE:
			_face(player)
			var dx := player.global_position.x - global_position.x
			if absf(dx) > KEEP + 10.0:
				velocity.x = dir * GLIDE
			elif absf(dx) < KEEP - 30.0:
				velocity.x = -dir * GLIDE * 0.6
			_cool -= dt
			if _cool <= 0.0 and is_on_floor() and not player.dead:
				_turn += 1
				match _turn % 3:
					1:
						_go(State.WARM, WARM * quick)
						Sfx.play("arch_lens", 0.0)
					2:
						_go(State.RAISE, RAISE * quick)
						Sfx.play("arch_raise", 0.0)
					0:
						_bars.assign([BAR_LOW, BAR_HIGH] if _angry else ([BAR_LOW] if _turn % 2 == 0 else [BAR_HIGH]))
						_go(State.SCAN, SCAN * quick)
						Sfx.play("arch_scan")
		State.WARM:
			_face(player)
			_cone_aim = _aim_at(player)
			if _state_t <= 0.0:
				_cone_done = false
				_go(State.CONE, CONE)
				Sfx.play("arch_cone", 0.0)
		State.CONE:
			_cone(player)
			if _state_t <= 0.0:
				_back(quick)
		State.DAZZLED:
			if _state_t <= 0.0:
				_back(quick)
		State.RAISE:
			_face(player)
			if absf(player.global_position.x - global_position.x) > STAMP_REACH * 0.7:
				velocity.x = dir * GLIDE * 1.6
			if _state_t <= 0.0:
				_stamp(player)
				_go(State.STAMP, STAMP)
		State.STAMP:
			if _state_t <= 0.0:
				_go(State.STUCK, STUCK * (0.8 if _angry else 1.0))
		State.STUCK:
			if _state_t <= 0.0:
				_back(quick)
		State.SCAN:
			_bar_end = _bar_reach()
			if _state_t <= 0.0:
				_go(State.BAR, BAR)
				Sfx.play("arch_bar")
		State.BAR:
			_bar(player)
			if _state_t <= 0.0:
				_bars.pop_front()
				if _bars.is_empty():
					_back(quick)
				else:
					_go(State.SCAN, SCAN * 0.6)
					Sfx.play("arch_scan")


func _go(s: State, time: float) -> void:
	state = s
	_enter_state(time)


func _back(quick: float) -> void:
	_go(State.GLIDE, 0.0)
	_cool = COOLDOWN * quick


func _lens() -> Vector2:
	return Vector2(LENS.x * dir, LENS.y)


## Angle below the horizontal from the lens to Elia's chest, ahead of it.
func _aim_at(player: Player) -> float:
	var d := to_local(player.global_position + Vector2(0, -14)) - _lens()
	return clampf(atan2(d.y, maxf(d.x * dir, 8.0)), -0.5, 1.1)


## Elia's chest in the cone: hurt, and the Overdrive stamped until the nodes break.
func _cone(player: Player) -> void:
	if _cone_done or player.dashing or player.dead:
		return
	var d := to_local(player.global_position + Vector2(0, -14)) - _lens()
	var u := d.x * dir
	if u <= 0.0 or u > CONE_REACH * (1.15 if _angry else 1.0):
		return
	if absf(d.y - u * tan(_cone_aim)) > u * tan(CONE_HALF) + 8.0:
		return
	_cone_done = true
	if player.parries(global_position):
		_go(State.DAZZLED, DAZZLED)
		hit(GLARE_DAMAGE, player.global_position)
		return
	player.hurt(1, global_position)
	_stamp_overdrive()


func _stamp_overdrive() -> void:
	if not GameState.overdrive_stamped:
		GameState.toast("Overdrive timbrato: spezza i nodi di trasmissione")
	GameState.overdrive_stamped = true
	GameState.set_overdrive(false)
	Sfx.play("deny")
	for r in _relays:
		if is_instance_valid(r):
			r.light_up()


## A node broke: once both are dark, the stamp lifts.
func relay_broken() -> void:
	for r in _relays:
		if is_instance_valid(r) and r.live:
			return
	if GameState.overdrive_stamped:
		GameState.overdrive_stamped = false
		GameState.toast("Timbro annullato: Overdrive disponibile")
		Sfx.play("unlock")


## The stamp comes down in front of it: Elia there, on the floor, is hurt.
func _stamp(player: Player) -> void:
	var feet := global_position + Vector2(dir * STAMP_REACH * 0.6, HALF_H)
	Sfx.play("arch_stamp", 0.06)
	GameState.shake(0.6)
	GameState.hitstop(0.05)
	Fx.burst(get_parent(), feet + Vector2(0, -2), Palette.TEXT, 12, 90.0)
	Fx.burst(get_parent(), feet + Vector2(0, -2), Palette.HOSTILE, 6, 60.0)
	var dx := (player.global_position.x - global_position.x) * dir
	if dx > -6.0 and dx < STAMP_REACH + 6.0 and player.global_position.y > global_position.y + HALF_H - 20.0:
		player.hurt(1, global_position)


## From the scalpel to the first wall ahead, at the bar's height.
func _bar_reach() -> float:
	var room := get_parent() as Room
	var x := BAR_FROM
	if _bars.is_empty():
		return x
	while x < 640.0:
		var at := global_position + Vector2(dir * (x + 2.0), HALF_H - _bars[0])
		if room and room.tile_at_world(room.to_local(at)) == "#":
			break
		x += 2.0
	return x


func _bar(player: Player) -> void:
	if _bars.is_empty() or player.dashing:
		return
	var y := global_position.y + HALF_H - _bars[0]
	var px := (player.global_position.x - global_position.x) * dir
	var feet := player.global_position.y
	if px > BAR_FROM - 6.0 and px < _bar_end + 4.0 and y > feet - ELIA_TALL - 2.0 and y < feet + 2.0:
		player.hurt(1, global_position)


func _on_beaten() -> void:
	GameState.overdrive_stamped = false
	for r in _relays:
		if is_instance_valid(r):
			r.go_dark()


func _draw() -> void:
	if _light:
		_light.queue_redraw()
	match state:
		State.CONE:
			if _beaten_t < 0.0 and _spot != Vector2.INF:  # the hot spot, on the surface
				var t := Art.tex("arch_spot_a" if fmod(_t, 0.08) < 0.04 else "arch_spot_b")
				if t:
					var size := Vector2(t.get_size()) / Art.SCALE
					draw_texture_rect(t, Rect2(_spot - size * 0.5, size), false)
		State.WARM:
			pass  # painted, on _light
		State.SCAN:
			_draw_bar(true)
		State.BAR:
			_draw_bar(false)
	var a := Art.tex("archivista")
	var b := Art.tex("archivista_b")
	var c := Art.tex("archivista_c")  # third sheet; without it the poses below fall back on A and B
	if a == null or b == null:
		draw_rect(Rect2(-10, -HALF_H, 20, HALF_H * 2.0), _tint(Color("d8d2c4")))
		draw_circle(_lens(), 4.0, Palette.HOSTILE)
		return
	# Sheet A (archivista.png): standing, gliding step, light cone, stamp down, scalpel slash, hit.
	# Sheet B (archivista_b.png): standing (head tilted), second step, lens warming, stamp raised,
	# staggering, collapsed. Same scale and feet; both painted facing left.
	var sheet := a
	var f := 0
	if _beaten_t >= 0.0:
		sheet = b
		f = 4 if _beaten_t < 0.9 else 5
	else:
		match state:
			State.WARM:
				sheet = b
				f = 2
			State.CONE:
				# The warm lens (B2), and C2 leaning into it: the painted light comes from
				# the lens at any angle, and the cone pose (A2) has a wedge of its own.
				sheet = c if c and fmod(_t, 0.24) < 0.12 else b
				f = 2
			State.DAZZLED:  # B4: staggering
				sheet = b
				f = 4
			State.RAISE:
				sheet = b
				f = 3
			State.STAMP:
				f = 3
			State.STUCK:  # C3: pulling at the stamp caught in the floor
				sheet = c if c else a
				f = 3
			State.SCAN:
				sheet = b
			State.BAR:  # A4 and C4, the scalpel reaching further
				sheet = c if c and fmod(_t, 0.2) < 0.1 else a
				f = 4
			_:
				if _hit_t > 0.0:
					f = 5
				elif absf(velocity.x) > 2.0:  # A1, C0, B1, C1
					var step := int(_t * 6.0) % 4
					if c and step % 2 == 1:
						sheet = c
						f = step / 2
					else:
						sheet = b if step >= 2 else a
						f = 1
				else:  # A0, now and then B0 (head tilted) or C5 (looking round)
					var p := int(_t * 0.8) % 4
					sheet = b if p == 2 else (c if c and p == 3 else a)
					f = 5 if sheet == c else 0
	_draw_pose(sheet, f, Vector2(0, HALF_H + Art.FLOOR_SINK), Palette.HOSTILE)


## The painted light (fx_archivista), drawn on `on` (additive). Burning: the cone
## from the lens, its two paintings alternating, and the hot spot where its middle lands. Warming:
## the dotted laser along where it looks, and in the last 0.35 s the cone, faint,
## blinking.
func _draw_light(on: CanvasItem) -> void:
	if _beaten_t >= 0.0:
		return
	if state == State.CONE:
		_draw_cone(on, Art.tex("arch_cone_a" if fmod(_t, 0.1) < 0.05 else "arch_cone_b"), 1.0, true)
	elif state == State.DAZZLED and _state_t > DAZZLED - GLARE:
		_draw_glare(on)
	elif state == State.WARM:
		_draw_laser(on)
		if _state_t < 0.35 and fmod(_t, 0.12) < 0.06:
			_draw_cone(on, Art.tex("arch_cone_a"), 0.45, false)


func _draw_cone(on: CanvasItem, cone: Texture2D, alpha: float, spot: bool) -> void:
	if cone == null:
		return
	var lens := _lens()
	var reach := CONE_REACH * (1.15 if _angry else 1.0)
	var tall := 2.0 * reach * tan(CONE_HALF)  # the painting's height at its open end
	# Painted pointing right, apex on the lens; the floor and walls cover what passes them.
	on.draw_set_transform(lens, dir * _cone_aim, Vector2(dir, 1.0))
	on.draw_texture_rect(cone, Rect2(Vector2(0, -tall * 0.5), Vector2(reach, tall)), false, Color(CONE_GAIN, CONE_GAIN, CONE_GAIN, alpha))
	on.draw_set_transform(Vector2.ZERO)
	if spot:
		_spot = _first_solid(lens, reach)


## The parried cone: the same painting turned round, from Elia's fist into the lens.
func _draw_glare(on: CanvasItem) -> void:
	var cone := Art.tex("arch_cone_a" if fmod(_t, 0.1) < 0.05 else "arch_cone_b")
	var player := get_tree().get_first_node_in_group("player") as Player
	if cone == null or player == null:
		return
	var fist := to_local(player.global_position + Vector2(Player.FIST.x * player.facing, Player.FIST.y))
	var way := _lens() - fist
	var tall := maxf(2.0 * way.length() * tan(CONE_HALF), 12.0)
	on.draw_set_transform(fist, way.angle())
	on.draw_texture_rect(cone, Rect2(Vector2(0, -tall * 0.5), Vector2(way.length(), tall)), false, Color(CONE_GAIN, CONE_GAIN, CONE_GAIN))
	on.draw_set_transform(Vector2.ZERO)


## Where the middle of the light first meets the floor or a wall, local; INF if nowhere.
func _first_solid(lens: Vector2, reach: float) -> Vector2:
	var room := get_parent() as Room
	var u := 0.0
	while u < reach:
		var p := lens + Vector2(dir, tan(_cone_aim)) * u
		if p.y >= HALF_H or (room and room.tile_at_world(room.to_local(to_global(p))) == "#"):
			return Vector2(p.x, minf(p.y, HALF_H))
		u += 2.0
	return Vector2.INF


## The painted dotted laser, repeated from the lens along where it looks.
func _draw_laser(on: CanvasItem) -> void:
	var laser := Art.tex("arch_laser")
	if laser == null or (_state_t < 0.35 and fmod(_t, 0.12) >= 0.06):
		return
	var seg := Vector2(laser.get_size()) / Art.SCALE
	var lens := _lens()
	var reach := CONE_REACH * (1.15 if _angry else 1.0)
	var room := get_parent() as Room
	var length := 0.0
	while length < reach:  # up to the floor or the first wall
		var p := lens + Vector2(dir, tan(_cone_aim)) * length
		if p.y > HALF_H or (room and room.tile_at_world(room.to_local(to_global(p))) == "#"):
			break
		length += 2.0
	length /= cos(_cone_aim)
	on.draw_set_transform(lens, dir * _cone_aim, Vector2(dir, 1.0))
	var scroll := fmod(_t * 60.0, seg.x)
	var at := -scroll
	while at < length:
		var a := maxf(at, 0.0)
		var b := minf(at + seg.x, length)
		if b > a:
			on.draw_texture_rect_region(laser, Rect2(Vector2(a, -seg.y * 0.5), Vector2(b - a, seg.y)),
				Rect2((a - at) * Art.SCALE, 0, (b - a) * Art.SCALE, laser.get_height()))
		at += seg.x
	on.draw_set_transform(Vector2.ZERO)


## Draws the Archivista's painted light additively, so its black ground vanishes.
class Light extends Node2D:
	func _ready() -> void:
		var m := CanvasItemMaterial.new()
		m.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
		material = m
		z_index = -1  # under the room's tiles: the floor and walls stop the light

	func _draw() -> void:
		(get_parent() as Archivista)._draw_light(self)


## The bar from the scalpel to the wall: dotted and blinking while it scans, then a
## solid line with a white core.
func _draw_bar(scan: bool) -> void:
	if _bars.is_empty():
		return
	var tx := 1.0 / Art.SCALE
	var y := snappedf(HALF_H - _bars[0], tx)
	var x := BAR_FROM
	if scan:
		if fmod(_t, 0.16) > 0.1:
			return
		while x < _bar_end:
			draw_rect(Rect2(dir * x, y, tx * 2.0, tx), Color(Palette.ELECTRIC, 0.8))
			x += 4.0
		return
	var l := minf(dir * BAR_FROM, dir * _bar_end)
	var w := absf(_bar_end - BAR_FROM)
	draw_rect(Rect2(l, y - tx * 2.0, w, tx * 5.0), Color(Palette.ELECTRIC, 0.35))
	draw_rect(Rect2(l, y - tx, w, tx * 3.0), Palette.ELECTRIC)
	draw_rect(Rect2(l, y, w, tx), Color.WHITE)


## A transmission node by the wall: dark until the Archivista stamps Elia, then it
## lights up and one blow breaks it. With both broken the stamp lifts.
class Relay extends Enemy:
	const HALF_H := 12.0
	## 12x48 texels on the texel grid: k outline, m steel, s shade, w highlight, L lamp.
	const ART := [
		"..kkkkkkkk..",
		".kwwmmmmmsk.",
		".kwLLLLLLsk.",
		".kmLLLLLLsk.",
		".kmLLLLLLsk.",
		".kmLLLLLLsk.",
		".kmmmmmmmsk.",
		".kssssssssk.",
		"..kkkmmkkk..",
		"....kwsk....",
		"....kwsk....",
		"...kkwskk...",
		"...kmmmsk...",
		"...kkkkkk...",
		"....kwsk....",
		"....kwsk....",
		"....kwsk....",
		"....kwsk....",
		"....kwsk....",
		"....kwsk....",
		"...kkwskk...",
		"...kmmmsk...",
		"...kkkkkk...",
		"....kwsk....",
		"....kwsk....",
		"....kwsk....",
		"....kwsk....",
		"....kwsk....",
		"....kwsk....",
		"....kwsk....",
		"...kkwskk...",
		"...kmmmsk...",
		"...kkkkkk...",
		"....kwsk....",
		"....kwsk....",
		"....kwsk....",
		"....kwsk....",
		"....kwsk....",
		"....kwsk....",
		"....kwsk....",
		"..kkkwskkk..",
		".kwwmmmmmsk.",
		".kmmmmmmmsk.",
		"kwmmmmmmmmsk",
		"kmmmmmmmmmsk",
		"kssssssssssk",
		"kkkkkkkkkkkk",
		"kkkkkkkkkkkk",
	]
	const COLORS := {
		"k": Color("15181b"), "w": Color("dcd8cc"), "m": Color("a6a294"), "s": Color("6c6a62"),
	}
	const LAMP_OFF := Color("3a2a28")

	var live := false
	var _broken_t := 0.0

	func _init() -> void:
		contact_size = Vector2(12, HALF_H * 2.0)

	func _setup() -> void:
		hp = 1
		drop = 0
		collision_mask = 0

	func light_up() -> void:
		if _dead:
			return
		live = true
		hp = 1
		Sfx.play("power_on", 0.1)

	func go_dark() -> void:
		live = false

	func hit(_dmg: int, from: Vector2) -> void:
		if _dead:
			return
		if not live:
			Sfx.play("clank")
			return
		live = false
		_flash = 0.12
		_broken_t = 0.6
		Sfx.play("wall_break")
		GameState.shake(0.3)
		Fx.burst(get_parent(), global_position + Vector2(0, -HALF_H + 4.0), Palette.HOSTILE, 10, 90.0)
		Fx.burst(get_parent(), global_position + Vector2(0, -HALF_H + 4.0), Palette.ELECTRIC, 6, 70.0)
		for b in get_tree().get_nodes_in_group("boss"):
			if b is Archivista:
				b.relay_broken()

	func _physics_process(delta: float) -> void:
		_broken_t = maxf(_broken_t - delta, 0.0)
		if _broken_t > 0.0 and fmod(_broken_t, 0.2) < delta:
			Fx.burst(get_parent(), global_position + Vector2(randf_range(-4, 4), -HALF_H + 4.0), Palette.ELECTRIC, 2, 40.0)

	func _draw() -> void:
		var tx := 1.0 / Art.SCALE
		var top_left := Vector2(-ART[0].length() * 0.5, -ART.size() + HALF_H * Art.SCALE + Art.FLOOR_SINK * Art.SCALE) * tx
		var lamp := Palette.HOSTILE if live and fmod(Time.get_ticks_msec() / 1000.0, 0.5) < 0.38 else LAMP_OFF
		if live:
			lamp = lamp if _flash <= 0.0 else Color.WHITE
		for y in ART.size():
			var row: String = ART[y]
			for x in row.length():
				var ch := row[x]
				var c: Color
				if ch == "L":
					c = lamp
				elif COLORS.has(ch):
					c = COLORS[ch]
				else:
					continue
				draw_rect(Rect2(top_left + Vector2(x, y) * tx, Vector2(tx, tx)), c)
