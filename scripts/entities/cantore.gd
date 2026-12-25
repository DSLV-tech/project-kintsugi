class_name Cantore
extends Enemy
## Boss of the Centralino ('Q', in the Quadro Generale), in two phases.
## Phase 1, il Centralino: a switchboard node hung high on four cables run down to
## floor sockets. Blows glance off; a cable gives only to the osteotomo's charged
## strike (each one joins the "cracked" group, as a CrackedWall does). While any
## holds, an arc of current jumps from the drum to where Elia stands, after a lit mark.
## Phase 2, il Cantore del Coro: the cables cut, it sinks within a jump's reach and
## sings. The mouths of its choir, wailing with no words, fly along the floor: low
## ones (jump them) or at jump height (stay down). Its latency wave runs along the floor: touched, Elia's
## left/right come late for a while (Player.lag). Blows land; at half health it
## sings faster. Beaten, it goes dark and falls, cantore_end plays and the doors
## open. It stays gone (cantore_end read).
## Origin at the node's centre; placed FLOOR_UP above the floor under 'Q'.

enum State { WAIT, WIRED, WAKE, SING, BEATEN }

const HP := 12
const TITLES := ["Il Centralino", "Il Cantore del Coro"]
const FLOOR_UP := 90.0  ## how high it hangs on its cables, px above the floor (its top stays under the HUD)
const SING_UP := 72.0  ## how high it floats once they are cut: one jump reaches it, Elia walks under its drum
const SOCKETS: Array[float] = [-136.0, -64.0, 64.0, 136.0]  ## floor sockets, dx
const NOTICE := 200.0  ## cantore_intro the first time Elia comes this close
const COLUMN_EVERY := 1.9
const WAKE := 1.6
const STEP := 0.95  ## s between two things it sings; less when angry
const SWAY := 44.0  ## px it drifts either side while singing
## Where the sheet sits on the node: the drum's centre is ART_FEET above the cell's
## bottom; frame 0's hanging cables leave the cell's top at these x, at ART_TOP.
const ART_FEET := 50.0
const ART_CABLES: Array[float] = [-14.5, -6.5, 6.5, 14.5]
const ART_TOP := -85.0
const REST_UP := 24.0  ## beaten, lying on its side: its centre this far above the floor
## cantore_socket.png: the cable's stub rises this far above the floor before the drawn cable takes over.
const SOCKET_STUB := 25.5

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
var _tell_t := 0.0  ## the tell before a mouth flies, s left
var _hit_t := 0.0  ## the hit pose, s left
var _ceiling := 0.0  ## local y of the ceiling above it: where its hanging cables are fixed


func _init() -> void:
	contact_size = Vector2(48, 48)  # the drum only: the faces and dangling cables around it do not hurt
	aim_box = Rect2(-32, -32, 64, 64)


func _setup() -> void:
	hp = HP
	drop = 20
	collision_mask = 0
	add_child(Fx.make_light(Palette.HOSTILE, 0.35, 1.2))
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
	_ripple_t = maxf(_ripple_t - dt, 0.0)
	_tell_t = maxf(_tell_t - dt, 0.0)
	_hit_t = maxf(_hit_t - dt, 0.0)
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
				# It strikes from the drum's edge, on the side facing the mark.
				col.from = global_position + (col.global_position - global_position).normalized() * 30.0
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
			if global_position.y < floor_y - REST_UP:
				_fall_v = minf(_fall_v + 900.0 * dt, 400.0)
				global_position.y = minf(global_position.y + _fall_v * dt, floor_y - REST_UP)


## One thing sung: three mouths, then the latency wave, then a breath.
func _sing(player: Player) -> void:
	var quick := 0.65 if _angry else 1.0
	var side := signf(player.global_position.x - global_position.x)
	if side == 0.0:
		side = 1.0
	if _beat % 4 < 3:
		var p := Mouth.new()
		p.high = randf() < 0.5
		p.dir = side
		p.speed = Mouth.SPEED / quick
		_tell_t = Mouth.SHOW  # it draws breath while the mouth opens
		p.global_position = Vector2(global_position.x, floor_y - (Mouth.HIGH_Y if p.high else Mouth.LOW_Y))
		get_parent().add_child(p)
		Sfx.play("lament", 0.15)
		_act_t = STEP * quick
	else:
		for s in [-1.0, 1.0]:
			var w := LatencyWave.new()
			w.dir = s
			w.global_position = Vector2(global_position.x + s * 16.0, floor_y)
			if s > 0.0:  # one discharge from the drum, two waves out of it
				w.from = global_position + Vector2(0, 28)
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
	queue_redraw()  # the dialogue pauses the tree: draw the last cable cut before that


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
	Fx.drops(get_parent(), global_position, Palette.AMBER, 4, 40.0)  # it hums; the resin slides off


func hit(dmg: int, from: Vector2) -> bool:
	if _dead:
		return false
	if state != State.SING:
		Sfx.play("clank")  # hung on its cables, it takes no blow
		Fx.burst(get_parent(), global_position, Palette.ELECTRIC, 4, 60.0)
		return false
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
	return true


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
	_flash = 0.0
	queue_redraw()  # the dialogue pauses the tree: draw it dark, unflashed, before that


func _draw() -> void:
	var dark := state == State.BEATEN
	var art := Art.tex("cantore")
	# Cables: from the node down to the floor sockets, sagging; cut ones hang loose.
	for c in _cables:
		var a := Vector2.ZERO
		# The socket stays bolted to the floor while the drum rises and sways above it,
		# sunk into it like everything standing there.
		var b := to_local(Vector2(_home.x + c.position.x, floor_y + Art.FLOOR_SINK))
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
		_current(pts, fposmod(_t * 0.8 + c.position.x * 0.01, 1.0))
		if sock:  # the painted floor socket, its lamp blinking
			Art.draw_frame(self, sock, 4, _lamp(c), b)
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



## Current running down a cable: a white head, `k` (0..1) of the way, and the glow it
## drags behind it, on the rubber's own texels.
func _current(pts: PackedVector2Array, k: float) -> void:
	const TAIL := 22  ## texels
	var line: Array[Vector2i] = []
	for i in pts.size() - 1:
		line.append_array(Art.texel_line(Vector2i((pts[i] * Art.SCALE).round()), Vector2i((pts[i + 1] * Art.SCALE).round())))
	var head := int(k * (line.size() + TAIL))
	for i in range(maxi(head - TAIL, 0), mini(head + 1, line.size())):
		var hot := 1.0 - float(head - i) / TAIL
		var c := Palette.ELECTRIC.lerp(Color.WHITE, clampf(hot * 3.0 - 2.0, 0.0, 1.0))
		Art.texel(self, line[i] + Vector2i(0, 1), Color(c, hot))
		Art.texel(self, line[i] + Vector2i(0, 2), Color(c, hot))
		if hot > 0.4:
			Art.texel(self, line[i], Color(Palette.ELECTRIC, hot * 0.7))
			Art.texel(self, line[i] + Vector2i(0, 3), Color(Palette.ELECTRIC, hot * 0.5))
		if hot > 0.8:
			for y in [-1, 4]:
				Art.texel(self, line[i] + Vector2i(0, y), Color(Palette.ELECTRIC, 0.45))


## A live socket's frame: its lamp off or on. posmod, as the left ones' x is negative.
func _lamp(c: Cable) -> int:
	return posmod(int(floorf(_t * 2.5 + c.position.x)), 2)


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
## poses on the cables, the tell before a mouth, hit, lying beaten. Facing the viewer.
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
			if b and global_position.y >= floor_y - REST_UP - 0.5:  # down: lying on its side
				sheet = b
				feet = REST_UP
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


## Phase 1: a mark on the floor under Elia and a leader of current feeling its way down to
## it, then the bolt jumps from the drum down that line and strikes the mark. It forks,
## changes shape as it flickers, lights the room, and leaves a trail that breaks up and a
## floor that cools. Only its foot hurts, HALF_W either side of the mark, while it is LIVE.
## Drawn texel by texel: a painted bolt turned along the line would leave the grid.
class Column extends Node2D:
	const WARN := 0.75
	const LIVE := 0.3
	const AFTER := 0.45  ## what it leaves, harmless
	const HALF_W := 8.0
	const FOOT_H := 10.0  ## and this high above the floor: a jump clears it
	const FLICKER := 15.0  ## shapes a second
	## The bolt from its glow to its heart: [half width in texels, colour]
	const LAYERS := [[5, Color(0.05, 0.12, 0.24)], [3, Color(0.13, 0.33, 0.52)], [1, Color(0.5, 0.85, 1.0)]]

	var top := 0.0  ## world y where it starts, under the node
	var from := Vector2.ZERO  ## world point it jumps from, on the drum's edge
	var _t := 0.0
	var _struck := false
	var _shape := -1  ## the flicker the paths below belong to
	var _paths: Array[PackedVector2Array] = []  ## texels: the trunk, then its forks
	var _bolt: ImageTexture
	var _bolt_at := Vector2.ZERO
	var _lights: Array[PointLight2D] = []

	func _ready() -> void:
		add_to_group("cantore_column")
		var m := CanvasItemMaterial.new()  # the current glows over the room
		m.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
		material = m
		global_position = (global_position * Art.SCALE).round() / Art.SCALE
		if from == Vector2.ZERO:
			from = Vector2(global_position.x, top)
		for at: Vector2 in [Vector2(0, -8), from - global_position]:
			var l := Fx.make_light(Palette.ELECTRIC, 0.0, 1.5)
			l.position = at
			add_child(l)
			_lights.append(l)

	func _physics_process(delta: float) -> void:
		_t += delta * GameState.world_time_scale()
		if _t > WARN + LIVE + AFTER:
			queue_free()
			return
		if _t > WARN and not _struck:
			_struck = true
			Fx.burst(get_parent(), global_position + Vector2(0, -2), Palette.ELECTRIC, 16, 120.0, Vector2.UP)
			Fx.dust(get_parent(), global_position + Vector2(0, -2), 5, 40.0)
			Sfx.play("zap", 0.1)
			GameState.shake(0.2)
		if _t > WARN and _t <= WARN + LIVE:
			var player := get_tree().get_first_node_in_group("player") as Player
			if player and absf(player.global_position.x - global_position.x) < HALF_W + 5.0 \
					and player.global_position.y > global_position.y - FOOT_H:
				player.hurt(1, global_position + Vector2(0, -20))
		var shape := int(_t * FLICKER)
		if shape != _shape and _t <= WARN + LIVE:
			_shape = shape
			_grow(_t > WARN)
		var glow := 0.0
		if _t < WARN:
			glow = 0.35 * _t / WARN
		elif _t < WARN + LIVE:
			glow = 1.8 if _t < WARN + 0.07 else 0.8 + 0.5 * (_shape % 2)
		else:
			glow = 0.6 * (1.0 - _after())
		_lights[0].energy = glow if _struck else 0.0
		_lights[1].energy = glow * 0.7
		queue_redraw()

	func _after() -> float:
		return clampf((_t - WARN - LIVE) / AFTER, 0.0, 1.0)

	## A broken line between two points, texels: each half is bent again, half as much, and
	## never goes under the floor (its row of texels).
	static func jagged(a: Vector2, b: Vector2, rough: float, floor_row := -2.0) -> PackedVector2Array:
		var pts := PackedVector2Array([a, b])
		var bend := a.distance_to(b) * rough
		var side := (b - a).normalized().orthogonal()
		while bend > 1.0 or pts[0].distance_to(pts[1]) > 14.0:
			var next := PackedVector2Array()
			for i in pts.size() - 1:
				var mid := (pts[i] + pts[i + 1]) * 0.5 + side * randf_range(-bend, bend)
				next.append(pts[i])
				next.append(Vector2(mid.x, minf(mid.y, floor_row)).round())
			next.append(b)
			pts = next
			bend *= 0.55
		return pts

	## A new shape: the trunk and its forks. Struck, it is thick, with fingers along the floor.
	func _grow(struck: bool) -> void:
		var a := ((from - global_position) * Art.SCALE).round()
		var b := Vector2(0, -2)
		var trunk := jagged(a, b, 0.13 if struck else 0.07)
		_paths = [trunk]
		var way := (b - a).normalized()
		for i in (4 if struck else 2):
			var root := trunk[int(trunk.size() * randf_range(0.12, 0.8))]
			var long := a.distance_to(b) * (randf_range(0.12, 0.26) if struck else 0.06)
			var tip := root + way.rotated(randf_range(0.4, 0.9) * (1.0 if i % 2 == 0 else -1.0)) * long
			_paths.append(jagged(root, Vector2(tip.x, minf(tip.y, -2.0)).round(), 0.16))
		if not struck:
			return
		for side: float in [-1.0, 1.0]:
			var end := Vector2(side * (HALF_W + randf_range(0, 5)) * Art.SCALE, -2)
			_paths.append(PackedVector2Array([b, Vector2(end.x * 0.4, -randi_range(4, 8)), Vector2(end.x * 0.7, -2), end.round()]))
		var made := picture(_paths)
		_bolt = made[0]
		_bolt_at = made[1]

	## Paths as one picture and where its corner goes, px: each layer over the wider one, so
	## nothing adds up twice. The first path is the trunk, `wide` at its glow; forks are thinner.
	static func picture(paths: Array[PackedVector2Array], wide := 5) -> Array:
		var box := Rect2(paths[0][0], Vector2.ZERO)
		for path in paths:
			for p in path:
				box = box.expand(p)
		var corner := Vector2i(box.position) - Vector2i(6, 6)
		var img := Image.create_empty(int(box.size.x) + 13, int(box.size.y) + 13, false, Image.FORMAT_RGBA8)
		var cells: Array[Array] = []
		for path in paths:
			var line: Array[Vector2i] = []
			for i in path.size() - 1:
				line.append_array(Art.texel_line(Vector2i(path[i]) - corner, Vector2i(path[i + 1]) - corner))
			cells.append(line)
		for layer: Array in LAYERS:
			for n in cells.size():
				var r: int = mini(layer[0], wide) if n == 0 else layer[0] / 2
				var cut := (r + 1) / 2  # its corners off
				# Wide dabs and tall ones in turn: round enough, at half the cost. A wide brush
				# needs fewer.
				var dabs := [Vector2i(r, r - cut), Vector2i(r - cut, r)]
				var step := 1 + r / 2
				for i in range(0, cells[n].size(), step):
					var dab: Vector2i = dabs[i / step % 2]
					img.fill_rect(Rect2i(cells[n][i] - dab, dab * 2 + Vector2i.ONE), layer[1])
		for at: Vector2i in cells[0]:
			img.fill_rect(Rect2i(at, Vector2i(2, 1)), Color.WHITE)
		return [ImageTexture.create_from_image(img), Vector2(corner) / Art.SCALE]

	## A burst of current: a dithered round with a white heart, r texels; on the floor only
	## its upper half.
	func _flare(at: Vector2, r: int, a: float, half := false) -> void:
		var c := Vector2i((at * Art.SCALE).round())
		for y in range(-r, 1 if half else r + 1):
			for x in range(-r, r + 1):
				var d := sqrt(x * x + y * y) / r
				if d < 0.35:
					Art.texel(self, c + Vector2i(x, y), Color(1, 1, 1, a))
				elif d < 1.0 and (1.0 - d) * 1.4 > Fx.bayer(c.x + x, c.y + y):
					Art.texel(self, c + Vector2i(x, y), Color(Palette.ELECTRIC, a * (0.7 if d < 0.65 else 0.35)))

	func _draw() -> void:
		var src := from - global_position  # the drum's edge, local
		if _t < WARN:
			_draw_warning(src, _t / WARN)
		elif _t < WARN + LIVE:
			var first := _t < WARN + 0.07  # the blow itself, then it flickers and thins
			if _bolt:
				draw_texture_rect(_bolt, Rect2(_bolt_at, _bolt.get_size() / Art.SCALE), false,
					Color(1, 1, 1, 1.0 if first else (0.6 if _shape % 2 else 0.85)))
			draw_rect(Rect2(-HALF_W, -2, HALF_W * 2.0, 2), Palette.ELECTRIC)
			draw_rect(Rect2(-HALF_W * 0.5, -1.5, HALF_W, 1), Color.WHITE)
			_flare(Vector2(0, -1), 20 if first else 11 + _shape % 3 * 2, 1.0, true)
			_flare(src, 11 if first else 7 + _shape % 2 * 2, 1.0)
		else:
			_draw_after(_after())

	## The mark that will be struck, dark from the start and lit from its middle outwards as
	## the time runs out; the leader growing down the line, with a spark at its tip; and at
	## the drum the charge gathering, specks drawn in to it.
	func _draw_warning(src: Vector2, k: float) -> void:
		var half := int(HALF_W * Art.SCALE)
		var lit := int(half * k)
		for x in range(-half, half):
			var on := absi(x) <= lit
			for y in range(-4, 0):
				var top := y == -4 and on
				Art.texel(self, Vector2i(x, y), Color(Palette.HOSTILE.lerp(Color.WHITE, 0.4 if top else 0.0), 1.0 if on else 0.4))
		for end in [-half, half - 1]:  # its ends turn up: a mark, not a stain
			for y in range(-8, -4):
				Art.texel(self, Vector2i(end, y), Color(Palette.HOSTILE, 0.8))
		if _paths.is_empty():
			return
		var trunk := _paths[0]
		var tip := Vector2i(trunk[0])
		var reach := int(ceilf((trunk.size() - 1) * minf(k * 1.25, 1.0)))
		for n in _paths.size():
			var path := _paths[n]
			for i in (reach if n == 0 else path.size() - 1):
				if n > 0 and trunk.find(path[0]) > reach:
					break
				for at in Art.texel_line(Vector2i(path[i]), Vector2i(path[i + 1])):
					Art.texel(self, at, Color(Palette.ELECTRIC, 0.35 + 0.5 * k))
					if n == 0:  # a dim edge, so it reads over the cables
						Art.texel(self, at + Vector2i.RIGHT, Color(Palette.ELECTRIC, 0.12 + 0.25 * k))
		tip = Vector2i(trunk[reach])
		Fx.star(self, tip, 3 + _shape % 2, 0, Color.WHITE, Palette.ELECTRIC)
		var heart := Vector2i((src * Art.SCALE).round())
		_flare(src, 3 + int(k * 6.0) + _shape % 2, 0.9)
		for i in 8:
			var near := fposmod(_t * 2.2 + i * 0.37, 1.0)
			var at := heart + Vector2i((Vector2.from_angle(i * 2.4) * lerpf(26.0, 5.0, near)).round())
			draw_rect(Rect2(Vector2(at) / Art.SCALE, Vector2.ONE), Color(Palette.ELECTRIC, near * k))

	## Its trail breaks up and rises a little; the floor it struck cools from white to red.
	func _draw_after(k: float) -> void:
		var cool := Color(0.42, 0.72, 0.9).lerp(Color(0.1, 0.2, 0.5), k)
		for n in _paths.size():
			for i in _paths[n].size() - 1:
				for at in Art.texel_line(Vector2i(_paths[n][i]), Vector2i(_paths[n][i + 1])):
					# In uneven bits, not by a dither: along a line that would make dashes.
					var bit := hash(at / 5) % 100 * 0.01
					if bit > k * 1.1 + (0.3 if n > 0 else 0.0):
						Art.texel(self, at - Vector2i(0, int(k * (4.0 + bit * 8.0))), cool)
		var half := int(HALF_W * Art.SCALE)
		for x in range(-half, half):
			var heat := (1.0 - absf(x) / half) * 1.2 - k
			for y in range(-3, 0):
				if heat > Fx.bayer(x, y) * 0.5:
					Art.texel(self, Vector2i(x, y), Color.WHITE if heat > 0.95 else Color("ffb070") if heat > 0.6 else Palette.HOSTILE)


## Phase 2: a mouth of the choir, one of the patients who said yes, wailing with no
## words (Sfx "lament"). It opens at the node while the Cantore draws breath (SHOW),
## then flies along the floor (jump it) or at jump height (stay down), two fading
## echoes behind it. Painted by Gemini (cantore_mouth.png); without the sheet, the
## frames are built once, texel by texel (frames()).
class Mouth extends Node2D:
	const SPEED := 120.0
	const LOW_Y := 9.0  ## its centre, px above the floor
	const HIGH_Y := 54.0
	const SHOW := 0.45
	const W := 16.0  ## hitbox, px
	const H := 10.0
	const OPEN_STEPS := 5
	const SIZE := Vector2i(40, 30)  ## a frame, texels
	const ECHOES := [[7.0, 0.35], [14.0, 0.14]]  ## px behind, alpha

	static var _frames: Array[ImageTexture] = []

	var high := false
	var dir := 1.0
	var speed := SPEED
	var _t := 0.0
	var _phase := 0.0

	func _ready() -> void:
		add_to_group("cantore_song")
		texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		_phase = randf() * TAU

	## The mouth from shut (0) to wide open (OPEN_STEPS - 1): pale lips as a lens
	## with a cupid's bow, a dark outline and a red halo, the throat dark red,
	## upper teeth once it is open enough.
	static func frames() -> Array[ImageTexture]:
		if not _frames.is_empty():
			return _frames
		var lip_top := Color("a57f74")
		var lip_low := Color("cdaea2")
		var lip_hi := Color("eddcd0")
		var outline := Color("1a0d0b")
		var throat := Color("140405")
		var tongue := Color("6e1d16")
		var teeth := Color("eee4d6")
		var halo := Color(Palette.HOSTILE, 0.5)
		var c := Vector2(SIZE) * 0.5 - Vector2(0.5, 0.5)
		for k in OPEN_STEPS:
			var open := float(k) / (OPEN_STEPS - 1)
			var img := Image.create(SIZE.x, SIZE.y, false, Image.FORMAT_RGBA8)
			var lip := func(x: float, y: float) -> bool:  # inside the lips
				var u := x / 17.0
				if absf(u) > 1.0:
					return false
				var bow := 1.0 if y < 0.0 and absf(x) < 2.0 else 0.0
				var top := (4.0 + 5.0 * open) * (1.0 - u * u) - bow
				var low := (5.0 + 6.0 * open) * (1.0 - u * u)
				return y >= -top and y <= low
			var mouth := func(x: float, y: float) -> bool:  # the open gap
				var u := x / 12.0
				if absf(u) > 1.0:
					return false
				var r := (0.6 + 5.0 * open) * (1.0 - u * u)
				return absf(y - 0.5) <= r
			for y in SIZE.y:
				for x in SIZE.x:
					var dx := x - c.x
					var dy := y - c.y
					var col := Color(0, 0, 0, 0)
					if lip.call(dx, dy):
						if mouth.call(dx, dy):
							col = throat
							if dy > 0.5 + 3.0 * open:
								col = tongue
							elif open > 0.45 and not mouth.call(dx, dy - 2.0) and int(dx + 40.0) % 4 != 0:
								col = teeth
						elif dy < 0.5:
							col = lip_hi if not lip.call(dx, dy - 1.0) else lip_top
						else:
							col = lip_hi if lip.call(dx, dy + 2.0) and not lip.call(dx, dy + 3.0) else lip_low
					else:
						var near := 0
						for o: Vector2 in [Vector2(1, 0), Vector2(-1, 0), Vector2(0, 1), Vector2(0, -1)]:
							if lip.call(dx + o.x, dy + o.y):
								near = 1
							elif lip.call(dx + o.x * 2.0, dy + o.y * 2.0) and near == 0:
								near = 2
						if near == 1:
							col = outline
						elif near == 2:
							col = halo
					img.set_pixel(x, y, col)
			_frames.append(ImageTexture.create_from_image(img))
		return _frames

	func _physics_process(delta: float) -> void:
		var dt := delta * GameState.world_time_scale()
		_t += dt
		if _t > SHOW:
			position.x += dir * speed * dt
		var room := get_parent() as Room
		if room and (global_position.x < -W - 20.0 or global_position.x > room.pixel_size().x + W + 20.0):
			queue_free()
			return
		var player := get_tree().get_first_node_in_group("player") as Player
		if _t > SHOW and player:
			var me := Rect2(global_position - Vector2(W, H) * 0.5, Vector2(W, H))
			var him := Rect2(player.global_position + Vector2(-6, -40), Vector2(12, 40))
			if me.intersects(him):
				player.hurt(1, global_position)
		queue_redraw()

	## How open it is at time t: shut while it forms, then wailing.
	func _open(t: float) -> int:
		if t < SHOW:
			return int(t / SHOW * (OPEN_STEPS - 1))
		return int((0.5 + 0.5 * sin(_phase + t * 9.0)) * (OPEN_STEPS - 0.01))

	func _draw() -> void:
		var a := clampf(_t / SHOW, 0.0, 1.0)
		draw_set_transform(Vector2.ZERO, 0.0, Vector2(dir, 1.0))  # the sheet is turned to the right
		if _t > SHOW:
			for e in ECHOES:
				_mouth(_open(_t - float(e[0]) / speed), Vector2(-float(e[0]), 0), Color(1, 1, 1, float(e[1])))
		_mouth(_open(_t), Vector2(0, roundf(sin(_t * 5.0) * 1.0)), Color(1, 1, 1, a))
		draw_set_transform(Vector2.ZERO)

	## The painted mouth (cantore_mouth.png, Gemini, three-quarter view turned right,
	## centred in its cells) or, without
	## it, the texel-built one.
	func _mouth(open: int, at: Vector2, modulate: Color) -> void:
		var art := Art.tex("cantore_mouth")
		if art:
			Art.draw_frame(self, art, OPEN_STEPS, open, at + Vector2(0, art.get_height() * 0.5 / Art.SCALE), modulate)
			return
		var size := Vector2(SIZE) / Art.SCALE
		draw_texture_rect(frames()[open], Rect2(at - size * 0.5, size), false, modulate)


## Phase 2: current running along the floor. It drops from the drum (`from`), then goes in
## leaps: arcs with both feet on the floor, a crackle ahead of them, and on the floor behind
## what it burnt, going out. It does no harm: touched, Elia's left/right come late
## (Player.lag). Jump it. Drawn on the texel grid like Column's bolt.
class LatencyWave extends Node2D:
	const SPEED := 150.0
	const HEIGHT := 14.0
	const FLICKER := 15.0  ## shapes a second
	const DROP := 0.16  ## s the discharge from the drum lasts
	const TRAIL := 0.4  ## s the floor stays lit behind it

	var dir := 1.0
	var from := Vector2.ZERO  ## world point on the drum it drops from; none if zero
	var _done := false
	var _t := 0.0
	var _shape := -1
	var _bolt: ImageTexture
	var _bolt_at := Vector2.ZERO
	var _drop: ImageTexture
	var _drop_at := Vector2.ZERO  ## world
	var _trail: Array = []  ## [texels in the world (path), when it was left]
	var _light: PointLight2D

	func _ready() -> void:
		add_to_group("cantore_song")
		var m := CanvasItemMaterial.new()
		m.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
		material = m
		_light = Fx.make_light(Palette.ELECTRIC, 0.9, 1.0)
		_light.position = Vector2(0, -6)
		add_child(_light)
		_leap()
		if from != Vector2.ZERO:
			var a := ((from - global_position) * Art.SCALE).round()
			var b := Vector2(-dir * 32.0, -2)  # under the drum: the other wave leaves from there too
			var paths: Array[PackedVector2Array] = [Column.jagged(a, b, 0.13)]
			for side: float in [-1.0, 1.0]:
				var root := paths[0][paths[0].size() / 2]
				paths.append(Column.jagged(root, root + Vector2(side * randf_range(12, 22), randf_range(12, 24)), 0.16))
			var made := Column.picture(paths)
			_drop = made[0]
			_drop_at = made[1] + global_position

	func _physics_process(delta: float) -> void:
		var dt := delta * GameState.world_time_scale()
		var step := SPEED * dt
		_t += dt
		position.x += dir * step
		var room := get_parent() as Room
		if room and room.tile_at_world(room.to_local(global_position + Vector2(dir * 4.0, -2.0))) == "#":
			Fx.burst(room, global_position + Vector2(0, -4), Palette.ELECTRIC, 10, 90.0, Vector2(-dir, -1))
			queue_free()
			return
		var player := get_tree().get_first_node_in_group("player") as Player
		if not _done and player and not player.dead and absf(player.global_position.x - global_position.x) < 8.0 \
				and player.global_position.y > global_position.y - HEIGHT:
			_done = true
			player.lag()
			Fx.burst(get_parent(), player.global_position + Vector2(0, -10), Palette.ELECTRIC, 12, 80.0, Vector2.UP)
		if int(_t * FLICKER) != _shape:
			_shape = int(_t * FLICKER)
			_leap()
		_light.energy = 0.7 + 0.4 * (_shape % 2)
		queue_redraw()

	## A leap of current from one point of the floor to another, texels: round, then broken.
	static func _arc(a: float, b: float, high: float) -> PackedVector2Array:
		var out := PackedVector2Array([Vector2(a, -2)])
		for i in range(1, 5):
			var u := i / 4.0
			var at := Vector2(lerpf(a, b, u), -2.0 - high * 4.0 * u * (1.0 - u))
			if i < 4:
				at += Vector2(randf_range(-2, 2), randf_range(-3, 3))
			var bit := Column.jagged(out[-1], at.round(), 0.12)
			bit.remove_at(0)
			out.append_array(bit)
		return out

	## A new shape: a tall arc between two low ones, a fork off its top, a crackle that feels
	## along the floor in front. And the stretch of floor it is on now, for the trail.
	func _leap() -> void:
		var back := Vector2(-dir * randi_range(12, 20), -2)
		var foot := Vector2(dir * randi_range(6, 16), -2)
		var tip := Vector2(foot.x + dir * randi_range(12, 22), -2)
		var crest := _arc(back.x, foot.x, randf_range(15, 24))
		var top := crest[crest.size() / 2]
		var paths: Array[PackedVector2Array] = [crest,
			_arc(foot.x, tip.x, randf_range(6, 13)),
			_arc(back.x - dir * randi_range(12, 22), back.x, randf_range(3, 9)),
			Column.jagged(top, top + Vector2(-dir * randi_range(8, 16), -randi_range(0, 4)), 0.2),
			Column.jagged(tip, tip + Vector2(dir * randi_range(6, 14), 0), 0.2)]
		var made := Column.picture(paths, 3)
		_bolt = made[0]
		_bolt_at = made[1]
		var here := (global_position * Art.SCALE).round()
		_trail.append([Column.jagged(here + back * Vector2(1.4, 1), here + foot, 0.12, here.y - 2.0), _t])
		_trail = _trail.filter(func(bit: Array) -> bool: return _t - bit[1] < TRAIL)

	func _draw() -> void:
		# On the grid of the world, wherever its speed has taken it.
		var here := (global_position * Art.SCALE).round() / Art.SCALE
		draw_set_transform(-global_position)
		for bit in _trail:
			var k: float = (_t - bit[1]) / TRAIL
			var path: PackedVector2Array = bit[0]
			var cool := Color(0.4, 0.75, 0.95).lerp(Color(0.08, 0.16, 0.4), k)
			for i in path.size() - 1:
				for at in Art.texel_line(Vector2i(path[i]), Vector2i(path[i + 1])):
					if hash(at / 4) % 100 * 0.01 > k:  # going out in uneven bits
						Art.texel(self, at, cool)
		if _drop and _t < DROP:
			draw_texture_rect(_drop, Rect2(_drop_at, _drop.get_size() / Art.SCALE), false,
				Color(1, 1, 1, 1.0 if _t < DROP * 0.5 else 0.6))
		draw_texture_rect(_bolt, Rect2(here + _bolt_at, _bolt.get_size() / Art.SCALE), false)
		draw_set_transform(Vector2.ZERO)
