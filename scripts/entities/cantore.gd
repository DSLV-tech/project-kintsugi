class_name Cantore
extends Enemy
## Boss of the Centralino ('Q', in the Quadro Generale), in two phases.
## Phase 1, il Centralino: a switchboard node hung high on four cables run down to
## floor sockets. Blows glance off; a cable gives only to the osteotomo's charged
## strike (each one joins the "cracked" group, as a CrackedWall does). While any
## holds, a column of current comes down where Elia stands, after a lit mark.
## Phase 2, il Cantore del Coro: the cables cut, it sinks within a jump's reach and
## sings. Patients' phrases fly along the floor: low ones (jump them) or at jump
## height (stay down). Its latency wave runs along the floor: touched, Elia's
## left/right come late for a while (Player.lag). Blows land; at half health it
## sings faster. Beaten, it goes dark and falls, cantore_end plays and the doors
## open. It stays gone (cantore_end read).
## Origin at the node's centre; placed FLOOR_UP above the floor under 'Q'.

enum State { WAIT, WIRED, WAKE, SING, BEATEN }

const HP := 12
const TITLES := ["Il Centralino", "Il Cantore del Coro"]
const FLOOR_UP := 100.0  ## how high it hangs on its cables, px above the floor
const SING_UP := 64.0  ## how high it floats once they are cut: one jump reaches it
const SOCKETS: Array[float] = [-136.0, -64.0, 64.0, 136.0]  ## floor sockets, dx
const NOTICE := 200.0  ## cantore_intro the first time Elia comes this close
const COLUMN_EVERY := 1.9
const WAKE := 1.6
const STEP := 0.95  ## s between two things it sings; less when angry
const SWAY := 44.0  ## px it drifts either side while singing
## Where the sheet sits on the node: the drum's centre is ART_FEET above the cell's
## bottom; frame 0's hanging cables leave the cell's top at these x, at ART_TOP.
const ART_FEET := 25.0
const ART_CABLES: Array[float] = [-7.25, -3.25, 3.25, 7.25]
const ART_TOP := -42.0
## cantore_socket.png: the cable's stub rises this far above the floor before the drawn cable takes over.
const SOCKET_STUB := 25.5
const PHRASES := ["Acconsento.", "Sì.", "Ho firmato.", "Non ricordo.", "Va bene così.", "Sì, dottoressa."]

var TITLE: String = TITLES[0]  ## its name on the HUD's boss bar
var state := State.WAIT
var floor_y := 0.0  ## world y of the floor under it
var _home := Vector2.ZERO
var _cables: Array[Cable] = []
var _t := 0.0
var _act_t := 0.0
var _beat := 0
var _angry := false
var _noticed := false
var _fall_v := 0.0
var _ripple_t := 0.0  ## the latency wave's pose, s left
var _tell_t := 0.0  ## the tell before a phrase flies, s left
var _hit_t := 0.0  ## the hit pose, s left
var _ceiling := 0.0  ## local y of the ceiling above it: where its hanging cables are fixed


func _init() -> void:
	contact_size = Vector2(30, 30)
	aim_box = Rect2(-16, -16, 32, 32)


func _setup() -> void:
	hp = HP
	drop = 20
	collision_mask = 0
	add_child(Fx.make_light(Palette.HOSTILE, 0.35, 0.6))
	add_to_group("boss")
	floor_y = global_position.y + FLOOR_UP
	_home = global_position
	var room := get_parent() as Room
	_ceiling = -FLOOR_UP
	while room and _ceiling > -400.0 and room.tile_at_world(room.to_local(global_position + Vector2(0, _ceiling))) != "#":
		_ceiling -= 4.0
	for dx in SOCKETS:
		var c := Cable.new()
		c.boss = self
		c.position = Vector2(dx, FLOOR_UP)
		add_child(c)
		_cables.append(c)


func _physics_process(delta: float) -> void:
	var dt := delta * GameState.world_time_scale()
	_t += dt
	var player := get_tree().get_first_node_in_group("player") as Player
	match state:
		State.WAIT:
			if player and player.global_position.distance_to(Vector2(_home.x, floor_y)) < NOTICE:
				_noticed = true
				state = State.WIRED
				_act_t = 1.2
				GameState.story_beat.call_deferred("cantore_intro")
				_seal(true)
		State.WIRED:
			_act_t -= dt
			if _act_t <= 0.0 and player and not player.dead:
				_act_t = COLUMN_EVERY
				var col := Column.new()
				col.top = global_position.y + 16.0
				col.global_position = Vector2(player.global_position.x, floor_y)
				get_parent().add_child(col)
		State.WAKE:
			_act_t -= dt
			var k := 1.0 - clampf(_act_t / WAKE, 0.0, 1.0)
			global_position.y = lerpf(floor_y - FLOOR_UP, floor_y - SING_UP, k * k * (3.0 - 2.0 * k))
			if _act_t <= 0.0:
				state = State.SING
				_act_t = 0.6
		State.SING:
			global_position = Vector2(_home.x + sin(_t * 0.7) * SWAY, floor_y - SING_UP + sin(_t * 2.3) * 5.0)
			_act_t -= dt
			if _act_t <= 0.0 and player and not player.dead:
				_sing(player)
			_touch_player()
		State.BEATEN:
			if global_position.y < floor_y - 12.0:
				_fall_v = minf(_fall_v + 900.0 * delta, 400.0)
				global_position.y = minf(global_position.y + _fall_v * delta, floor_y - 12.0)


## One thing sung: three phrases, then the latency wave, then a breath.
func _sing(player: Player) -> void:
	var quick := 0.65 if _angry else 1.0
	var side := signf(player.global_position.x - global_position.x)
	if side == 0.0:
		side = 1.0
	if _beat % 4 < 3:
		var p := Phrase.new()
		p.text = PHRASES[randi() % PHRASES.size()]
		p.high = randf() < 0.5
		p.dir = side
		p.speed = Phrase.SPEED / quick
		_tell_t = Phrase.SHOW  # it draws breath while the phrase forms
		p.global_position = Vector2(global_position.x, floor_y - (Phrase.HIGH_Y if p.high else Phrase.LOW_Y))
		get_parent().add_child(p)
		_act_t = STEP * quick
	else:
		for s in [-1.0, 1.0]:
			var w := LatencyWave.new()
			w.dir = s
			w.global_position = Vector2(global_position.x + s * 16.0, floor_y)
			get_parent().add_child(w)
		Fx.burst(get_parent(), global_position, Palette.ELECTRIC, 10, 90.0)
		_ripple_t = 0.45
		_act_t = STEP * 1.8 * quick
	_beat += 1


func _cable_cut() -> void:
	Sfx.play("wall_break", 0.05)
	GameState.shake(0.5)
	for c in _cables:
		if not c.cut:
			return
	state = State.WAKE
	_act_t = WAKE
	TITLE = TITLES[1]
	for col in get_tree().get_nodes_in_group("cantore_column"):
		col.queue_free()
	Sfx.play("roar", 0.0)
	GameState.story_beat.call_deferred("cantore_wake")


func _seal(sealed: bool) -> void:
	var room := get_parent() as Room
	if room:
		room.seal_doors(sealed)


## The HUD shows the boss bar from cantore_intro until it is beaten.
func boss_active() -> bool:
	return _noticed and not _dead


func can_yank() -> bool:
	return false


func glue() -> void:
	Fx.burst(get_parent(), global_position, Palette.AMBER, 4, 40.0)  # it hums; the resin slides off


func hit(dmg: int, from: Vector2) -> void:
	if _dead:
		return
	if state != State.SING:
		Sfx.play("clank")  # hung on its cables, it takes no blow
		Fx.burst(get_parent(), global_position, Palette.ELECTRIC, 4, 60.0)
		return
	hp -= dmg
	_flash = 0.12
	_hit_t = 0.3  # outlasts the white flash (0.12 s), so the pose reads
	Sfx.play("hit")
	Fx.burst(get_parent(), global_position, Palette.HOSTILE, 6, 70.0)
	if hp <= 0:
		_die()
	elif not _angry and hp <= HP / 2:
		_angry = true
		GameState.shake(0.6)


func _die() -> void:
	_dead = true
	state = State.BEATEN
	_seal(false)
	remove_from_group("enemy")
	collision_layer = 0
	contact.monitoring = false
	for n in get_tree().get_nodes_in_group("cantore_song"):
		n.queue_free()
	GameState.add_fragments(drop)
	Fx.burst(get_parent(), global_position, Palette.GOLD, 16, 110.0)
	Sfx.play("kill")
	GameState.story_beat.call_deferred("cantore_end")


func _draw() -> void:
	var dark := state == State.BEATEN
	var dt := get_process_delta_time()
	_ripple_t = maxf(_ripple_t - dt, 0.0)
	_tell_t = maxf(_tell_t - dt, 0.0)
	_hit_t = maxf(_hit_t - dt, 0.0)
	var art := Art.tex("cantore")
	# Cables: from the node down to the floor sockets, sagging; cut ones hang loose.
	for c in _cables:
		var a := Vector2.ZERO
		var b := c.position
		var sock := Art.tex("cantore_socket")
		if c.cut:
			if not art:  # the sheet paints its own torn ends
				_cable(PackedVector2Array([a, a + (b - a).normalized() * 18.0 + Vector2(0, 8)]))
			if sock:  # just cut: sparks for a moment, then the dead stub
				Art.draw_frame(self, sock, 4, 2 if _t - c.cut_t < 0.6 else 3, b)
			else:
				_cable(PackedVector2Array([b, b + Vector2(0, -10)]))
			continue
		var foot := b + Vector2(0, -SOCKET_STUB) if sock else b  # the cable plugs into the stub's top
		var mid := (a + foot) * 0.5 + Vector2(0, 10)
		var pts := PackedVector2Array()
		for i in 13:
			var u := i / 12.0
			pts.append(a.lerp(mid, u).lerp(mid.lerp(foot, u), u))
		_cable(pts)
		var pulse := fmod(_t * 0.8 + c.position.x * 0.01, 1.0)
		var at := (pts[int(pulse * 12.0)] * Art.SCALE).round() / Art.SCALE
		draw_rect(Rect2(at - Vector2.ONE / Art.SCALE, Vector2(3, 3) / Art.SCALE), Palette.ELECTRIC)
		if sock:  # the painted floor socket, its lamp blinking
			Art.draw_frame(self, sock, 4, int(_t * 2.5 + c.position.x) % 2, b)
		else:
			draw_rect(Rect2(b + Vector2(-5, -6), Vector2(10, 6)), Palette.CONCRETE_EDGE)
			draw_rect(Rect2(b + Vector2(-5, -6), Vector2(10, 6)), Color(Palette.ELECTRIC, 0.4 + 0.3 * sin(_t * 5.0)), false, 1.0)
	if art:
		_draw_art(art)
		return
	# The node: a dark drum of jacks, its grille glowing hostile red while it sings.
	var body := _tint(Color("23292b") if not dark else Color("161a1b"))
	draw_circle(Vector2.ZERO, 15.0, body)
	draw_arc(Vector2.ZERO, 15.0, 0.0, TAU, 28, Palette.CONCRETE_EDGE, 1.5)
	for i in 8:
		var ang := i * TAU / 8.0 + _t * (0.0 if dark else 0.4)
		draw_circle(Vector2.from_angle(ang) * 10.0, 1.6, Palette.CONCRETE_EDGE if dark else Color(Palette.ELECTRIC, 0.7))
	if not dark:
		var glow := Palette.HOSTILE if state == State.SING else Color(Palette.HOSTILE, 0.5)
		draw_circle(Vector2.ZERO, 5.0 + (sin(_t * 6.0) if state == State.SING else 0.0), glow)
		if state == State.SING:
			for r in 3:
				var k := fmod(_t * 0.9 + r / 3.0, 1.0)
				draw_arc(Vector2.ZERO, 18.0 + k * 22.0, 0.0, TAU, 32, Color(Palette.HOSTILE, 0.35 * (1.0 - k)), 1.0)



## A cable on the texel grid: a dark outline, a lit top texel and a shaded core,
## like the sheet's own cables, instead of smooth vector strokes.
func _cable(pts: PackedVector2Array) -> void:
	for o in [Vector2i(0, -1), Vector2i(0, 4), Vector2i(-1, 0), Vector2i(1, 3)]:
		Art.texel_path(self, pts, Color("0d1011"), o)
	# Black rubber like the painted sockets' stubs: a cool highlight on top, dark core.
	Art.texel_path(self, pts, Color("5d6669"), Vector2i.ZERO)
	for o in [Vector2i(0, 1), Vector2i(0, 2)]:
		Art.texel_path(self, pts, Color("2b3133"), o)
	Art.texel_path(self, pts, Color("1b1f20"), Vector2i(0, 3))


## Two sheets. cantore.png (A): hung on its cables, cables snapped and waking, two
## singing poses, the latency ripple, dark and falling. cantore_b.png (B): three idle
## poses on the cables, the tell before a phrase, hit, lying beaten. Facing the viewer.
func _draw_art(art: Texture2D) -> void:
	var b := Art.tex("cantore_b")
	var sheet := art
	var f := 0
	var feet := ART_FEET
	match state:
		State.WAIT, State.WIRED:
			if b:  # breathing on its cables: B0 B1 B2 B1
				sheet = b
				f = [0, 1, 2, 1][int(_t * 3.0) % 4]
		State.WAKE:
			f = 1
		State.SING:
			if b and _hit_t > 0.0:
				sheet = b
				f = 4
			elif b and _tell_t > 0.0:
				sheet = b
				f = 3
			else:
				f = 4 if _ripple_t > 0.0 else (2 if int(_t * 3.0) % 2 == 0 else 3)
		State.BEATEN:
			f = 5
			if b and global_position.y >= floor_y - 12.5:  # down: lying on its side
				sheet = b
				feet = 12.0
	if state == State.WAIT or state == State.WIRED:  # its hanging cables run on up to the ceiling
		for x in ART_CABLES:
			var cx := roundf(x * Art.SCALE) / Art.SCALE
			draw_rect(Rect2(Vector2(cx - 1.0 / Art.SCALE, _ceiling), Vector2(1.5, ART_TOP - _ceiling)), Color("0d1011"))
			draw_rect(Rect2(Vector2(cx, _ceiling), Vector2(0.5, ART_TOP - _ceiling)), Color("56656a"))
	Art.draw_frame(self, sheet, 6, f, Vector2(0, feet), _tint(Color.WHITE))


## A cable's foot at a floor socket: only the osteotomo's charged strike cuts it.
class Cable extends Node2D:
	var boss: Cantore
	var cut := false
	var cut_t := 0.0  ## the boss's clock when it was cut

	func _ready() -> void:
		add_to_group("cracked")

	func rect() -> Rect2:
		return Rect2(global_position + Vector2(-7, -40), Vector2(14, 40))

	func open() -> void:
		if cut:
			return
		cut = true
		cut_t = boss._t
		remove_from_group("cracked")
		Fx.burst(boss.get_parent(), global_position + Vector2(0, -12), Palette.ELECTRIC, 12, 100.0)
		SheetFx.play(boss.get_parent(), global_position, "fx_cantore_cut", 1, 0, 0, 4.0, position.x < 0.0, true)
		boss._cable_cut()


## Phase 1: a lit mark on the floor, then current comes down the column above it.
class Column extends Node2D:
	const WARN := 0.75
	const LIVE := 0.3
	const HALF_W := 8.0

	var top := 0.0  ## world y where it starts, under the node
	var _t := 0.0
	var _bolt: ShockFx

	func _ready() -> void:
		add_to_group("cantore_column")
		var m := CanvasItemMaterial.new()  # the painted current glows over the room
		m.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
		material = m

	func _physics_process(delta: float) -> void:
		_t += delta * GameState.world_time_scale()
		if _t > WARN + LIVE:
			queue_free()
			return
		if _t > WARN:
			var player := get_tree().get_first_node_in_group("player") as Player
			if player and absf(player.global_position.x - global_position.x) < HALF_W + 5.0 \
					and player.global_position.y > top:
				player.hurt(1, global_position + Vector2(0, -20))
		queue_redraw()

	func _draw() -> void:
		var h := top - global_position.y
		if _t < WARN:
			var a := 0.3 + 0.5 * _t / WARN
			draw_rect(Rect2(-HALF_W, -2, HALF_W * 2.0, 2), Color(Palette.HOSTILE, a))
			draw_rect(Rect2(-HALF_W, -2, HALF_W * 2.0, 0.5), Color(Palette.HOSTILE.lerp(Color.WHITE, 0.4), a))
			# A dotted plumb line up to the node, two texels on, two off, sliding down.
			var off := fmod(_t * 24.0, 2.0)
			var y := -2.0 - off
			while y > h:
				draw_rect(Rect2(-0.25, y - 1.0, 0.5, 1.0), Color(Palette.HOSTILE, a * 0.45))
				y -= 2.0
		else:
			var art := Art.tex("fx_cantore_column")
			if art:  # the painted column of current, cut to the node's height, flickering
				Art.draw_frame_bottom(self, art, 2, int(_t * 16.0) % 2, Vector2(0, 1), -h)
				return
			# Fallback: the generic bolt (fx_shock); a faint glow marks its width.
			if _bolt == null:
				_bolt = ShockFx.new(-h, true)
				_bolt.position = Vector2(0, h)
				add_child(_bolt)
			draw_rect(Rect2(-HALF_W * 0.5, h, HALF_W, -h), Color(Palette.ELECTRIC, 0.18))
			draw_rect(Rect2(-HALF_W, -2, HALF_W * 2.0, 2), Palette.ELECTRIC)


## Phase 2: a patient's phrase sung along the floor. It shows at the node for a
## moment, then flies. Low: jump it. High (at a jump's height): stay down.
class Phrase extends Node2D:
	const SPEED := 120.0
	const LOW_Y := 9.0  ## its centre, px above the floor
	const HIGH_Y := 54.0
	const SHOW := 0.45

	var text := ""
	var high := false
	var dir := 1.0
	var speed := SPEED
	var _t := 0.0
	var _w := 0.0

	func _ready() -> void:
		add_to_group("cantore_song")
		_w = Fonts.body().get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, Fonts.BODY).x

	func _physics_process(delta: float) -> void:
		var dt := delta * GameState.world_time_scale()
		_t += dt
		if _t > SHOW:
			position.x += dir * speed * dt
		var room := get_parent() as Room
		if room and (global_position.x < -_w or global_position.x > room.pixel_size().x + _w):
			queue_free()
			return
		var player := get_tree().get_first_node_in_group("player") as Player
		if _t > SHOW and player:
			var me := Rect2(global_position + Vector2(-_w * 0.5, -6), Vector2(_w, 12))
			var him := Rect2(player.global_position + Vector2(-6, -40), Vector2(12, 40))
			if me.intersects(him):
				player.hurt(1, global_position)
		queue_redraw()

	func _draw() -> void:
		var a := clampf(_t / SHOW, 0.3, 1.0)
		var at := Vector2(-_w * 0.5, 4)
		draw_string(Fonts.body(), at + Vector2(1, 1), text, HORIZONTAL_ALIGNMENT_LEFT, -1, Fonts.BODY, Color(0, 0, 0, 0.6 * a))
		draw_string(Fonts.body(), at, text, HORIZONTAL_ALIGNMENT_LEFT, -1, Fonts.BODY, Color(Palette.HOSTILE.lerp(Color.WHITE, 0.35), a))


## Phase 2: a ripple running along the floor. It does no harm: touched, Elia's
## left/right come late (Player.lag). Jump it.
class LatencyWave extends Node2D:
	const SPEED := 150.0
	const HEIGHT := 14.0

	var dir := 1.0
	var _done := false
	var _t := 0.0

	func _ready() -> void:
		add_to_group("cantore_song")
		var m := CanvasItemMaterial.new()
		m.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
		material = m

	func _physics_process(delta: float) -> void:
		var step := SPEED * delta * GameState.world_time_scale()
		_t += delta
		position.x += dir * step
		var room := get_parent() as Room
		if room and room.tile_at_world(room.to_local(global_position + Vector2(dir * 4.0, -2.0))) == "#":
			queue_free()
			return
		var player := get_tree().get_first_node_in_group("player") as Player
		if not _done and player and absf(player.global_position.x - global_position.x) < 8.0 \
				and player.global_position.y > global_position.y - HEIGHT:
			_done = true
			player.lag()
		queue_redraw()

	func _draw() -> void:
		var pts := PackedVector2Array()
		for i in 9:
			var x := (i - 4) * 2.0
			pts.append(Vector2(x, -HEIGHT * 0.5 - sin(_t * 20.0 + i) * HEIGHT * 0.4 * (1.0 - absf(i - 4) / 4.0)))
		var art := Art.tex("fx_cantore_wave")
		if art:  # the painted ripple, two frames
			draw_set_transform(Vector2.ZERO, 0.0, Vector2(dir, 1.0))
			Art.draw_frame(self, art, 2, int(_t * 10.0) % 2, Vector2(0, 1))
			draw_set_transform(Vector2.ZERO)
			return
		Art.texel_path(self, pts, Color(Palette.ELECTRIC, 0.35), Vector2i(0, 1))
		Art.texel_path(self, pts, Palette.ELECTRIC)
		for i in 8:  # a dotted trace on the floor
			draw_rect(Rect2(Vector2(-8.0 + i * 2.0, -0.5), Vector2(1.0, 0.5)), Color(Palette.ELECTRIC, 0.4))
