extends Node
## Headless playtest of the robot animals: the calm ward cat in the Condotti, the
## feral one in the Sala di Contenimento, the Aurea's hounds in the Sfioratore; then
## the common foes' blows one by one on the plain floor of prova_resina.
## Run: godot --headless --path . res://tests/beasts_test.tscn

const TILE := 16.0
const SAVE := "user://beasts_test_save.json"

var main: Node
var p: Player
var fails := 0


func _ready() -> void:
	_run.call_deferred()


func _frames(n: int) -> void:
	for i in n:
		await get_tree().physics_frame


func _check(cond: bool, msg: String) -> void:
	print(("  ok   " if cond else "  FAIL ") + msg)
	if not cond:
		fails += 1


func _tap(action: String) -> void:
	Input.action_press(action)
	await _frames(2)
	Input.action_release(action)
	await _frames(1)


func _close_dialogue() -> void:
	for i in 40:
		if not get_tree().paused:
			return
		await _tap("interact")
		await _frames(3)
	await _frames(30)


func _room(id: String) -> void:
	main._load_room(id, "P", false)
	await _frames(5)


func _put(at: Vector2) -> void:
	p.global_position = at
	p.velocity = Vector2.ZERO
	await _frames(4)


## Only the beasts stay: the other foes, and Chiodo waiting to meet Elia, would
## muddle what is checked.
func _alone() -> void:
	for n in main.room.get_children():
		if (n is Enemy and not (n is WardCat or n is Hound)) or n is Chiodo:
			n.queue_free()
	await _frames(2)


func _of(type: Variant) -> Array:
	return main.room.get_children().filter(func(n: Node) -> bool: return is_instance_of(n, type))


func _run() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	GameState.save_path = SAVE
	GameState.memories_read["c4_mark"] = true  # its lines would stop him in the Condotti
	GameState.memories_read["voce_1"] = true  # and these in the Sala di Contenimento
	main = load("res://scenes/main.tscn").instantiate()
	main.show_title = false
	add_child(main)
	await _frames(200)
	p = main.player
	await _close_dialogue()
	GameState.unlock("dash")

	print("== Condotti: the calm cat")
	await _room("ducts")
	await _alone()
	var cats := _of(WardCat)
	_check(cats.size() == 1 and not cats[0].feral, "one calm cat in the Condotti")
	var cat: WardCat = cats[0]
	_check(not cat.is_in_group("enemy") and cat.collision_layer == 0, "it is no foe: no blows, no wire")
	var sat_at := cat.global_position
	await _put(Vector2(30 * TILE, 19 * TILE))
	await _frames(30)
	_check(cat.global_position.distance_to(sat_at) < 2.0, "it sits while Elia is far (%s)" % cat.global_position)
	var hp := GameState.integrity
	Input.action_press("move_right")
	var spoke := false
	for i in 120:
		await _frames(1)
		if get_tree().paused:
			spoke = true
			break
	Input.action_release("move_right")
	_check(spoke and GameState.memories_read.has("first_cat"), "coming close plays first_cat")
	await _close_dialogue()
	var cat_id := cat.get_instance_id()
	var ran := false
	Input.action_press("move_right")  # on towards it
	for i in 240:
		await _frames(1)
		if not is_instance_id_valid(cat_id):
			break
		ran = ran or absf(cat.velocity.x) > 40.0
	_check(ran, "it runs from him")
	Input.action_release("move_right")
	_check(not is_instance_id_valid(cat_id), "and leaves by the door to the right")
	_check(GameState.integrity == hp, "without hurting him")

	print("== Sala di Contenimento: the feral cat")
	await _room("contain")
	await _alone()
	cats = _of(WardCat)
	_check(cats.size() == 1 and cats[0].feral and cats[0].is_in_group("enemy"), "one feral cat, a foe")
	cat = cats[0]
	hp = GameState.integrity
	p.invuln_t = 0.0
	await _put(cat.global_position + Vector2(-28, cat.HALF_H))  # same catwalk, five tiles wide
	var hissed := false
	var leapt := false
	for i in 120:
		await _frames(1)
		hissed = hissed or cat._hiss > 0.0
		leapt = leapt or cat._leaping
		if GameState.integrity < hp:
			break
	_check(hissed and leapt, "it hisses, then leaps (hiss %s, leap %s)" % [hissed, leapt])
	_check(GameState.integrity < hp, "its claws hurt Elia (%d -> %d)" % [hp, GameState.integrity])
	cat_id = cat.get_instance_id()
	for k in 12:
		if not is_instance_id_valid(cat_id):
			break
		p.invuln_t = 5.0
		p.facing = 1 if cat.global_position.x > p.global_position.x else -1
		await _tap("attack")
		await _frames(16)
		if is_instance_id_valid(cat_id) and cat.global_position.distance_to(p.global_position) > 30.0:
			await _put(cat.global_position + Vector2(-14 * p.facing, cat.HALF_H))
	_check(not is_instance_id_valid(cat_id), "the sword puts it down")

	print("== Sfioratore: the hounds")
	GameState.memories_read["flood_enter"] = true
	GameState.memories_read["dog_meet"] = true  # Elia starts by the cradle, where Chiodo waits
	await _room("sfioratore")
	await _alone()
	var pack := _of(Hound)
	_check(pack.size() == 3, "a pack of three in the basin (%d)" % pack.size())
	var noticed := false
	await _put(Vector2(36 * TILE, 14 * TILE))
	for i in 60:
		await _frames(1)
		if get_tree().paused:
			noticed = true
			break
	_check(noticed and GameState.memories_read.has("first_hounds"), "seeing the pack plays first_hounds")
	await _close_dialogue()
	await _frames(20)
	_check(pack.all(func(n: Hound) -> bool: return n.global_position.y > 18 * TILE and n.is_on_floor()),
		"Elia up on the shore: the pack stays in the basin (%s)" % [pack.map(func(n: Hound) -> Vector2: return n.global_position / TILE)])
	hp = GameState.integrity
	p.invuln_t = 0.0
	# Between the hounds, a few tiles from each: room to gallop, then lunge.
	await _put(Vector2(22 * TILE, 20 * TILE))
	var chased := false
	var lunged := false
	for i in 180:
		await _frames(1)
		for n in pack:
			chased = chased or absf(n.velocity.x) > 80.0
			lunged = lunged or n._lunging
		if GameState.integrity < hp:
			break
	_check(chased and lunged, "down on the floor they gallop and lunge (gallop %s, lunge %s)" % [chased, lunged])
	_check(GameState.integrity < hp, "and the bite hurts (%d -> %d)" % [hp, GameState.integrity])

	await _blows()

	DirAccess.remove_absolute(ProjectSettings.globalize_path(SAVE))
	print("\nRESULT: %s (%d failures)" % ["PASS" if fails == 0 else "FAIL", fails])
	get_tree().quit(1 if fails else 0)


func _spawn(e: Enemy, at: Vector2) -> Enemy:
	e.position = at
	main.room.add_child(e)
	return e


## How high and how far a hound or a feral cat leaps at Elia, 40 px to its right.
func _leap(e: Enemy, half_h: float, overdrive: bool) -> Vector2:
	_spawn(e, Vector2(8 * TILE, 12 * TILE - half_h))
	await _put(Vector2(8 * TILE + 40, 12 * TILE))
	var flag := "_lunging" if e is Hound else "_leaping"
	var from := Vector2.INF
	var size := Vector2.ZERO
	for i in 400:
		p.invuln_t = 5.0
		GameState.overclock = 100.0
		GameState.overdrive = overdrive
		await _frames(1)
		if e.get(flag):
			from = e.position if from == Vector2.INF else from
			size = Vector2(absf(e.position.x - from.x), maxf(size.y, from.y - e.position.y))
		elif from != Vector2.INF:
			break
	GameState.set_overdrive(false)
	e.queue_free()
	await _frames(2)
	return size


func _blows() -> void:
	print("== prova_resina: the blows")
	for id in RoomsData.DIALOGUES:
		GameState.memories_read[id] = true
	await _room("prova_resina")
	for n in _of(Enemy) + _of(Chiodo):  # he would bite them mid-leap
		n.queue_free()
	await _frames(2)
	var floor_y := 12 * TILE
	var wall := 21 * TILE  # its left face

	for hound in [true, false]:
		var sizes: Array[Vector2] = []
		for overdrive in [false, true]:
			if hound:
				sizes.append(await _leap(Hound.new(), Hound.HALF_H, overdrive))
			else:
				var z := WardCat.new()
				z.feral = true
				sizes.append(await _leap(z, WardCat.HALF_H, overdrive))
		_check(sizes[0].y > 5.0 and sizes[0].distance_to(sizes[1]) < 6.0,
			"with the Overdrive on the %s leaps as far and as high (%s, %s)" % ["hound" if hound else "cat", sizes[0], sizes[1]])

	var c := WardCat.new()
	c.feral = true
	_spawn(c, Vector2(8 * TILE, floor_y - WardCat.HALF_H))
	c._cool = 0.0
	p.invuln_t = 5.0
	p.global_position = Vector2(c.global_position.x, floor_y)
	for i in 10:
		await _frames(1)
		if c._hiss > 0.0:
			break
	_check(c._hiss > 0.0 and c.dir != 0.0, "Elia right above it: the cat still faces a side (%s)" % c.dir)
	c.queue_free()

	await _put(Vector2(2 * TILE, floor_y))
	for e: Enemy in [Crawler.new(), Washer.new()]:
		var half: float = Crawler.HALF_H if e is Crawler else Washer.HALF_H
		_spawn(e, Vector2(wall - 10, floor_y - half))  # the wall behind it
		await _frames(6)
		e.set("dir", -1.0)
		e.hit(1, e.global_position - Vector2(20, 0))
		var turns := 0
		for i in 24:
			var was: float = e.get("dir")
			await _frames(1)
			turns += int(e.get("dir") != was)
		_check(turns == 0, "knocked against the wall behind it, the %s does not flicker (%d turns)" % ["Rigetto" if e is Crawler else "Lavandaio", turns])
		e.queue_free()

	var wreck := _spawn(Crawler.new(), Vector2(8 * TILE, floor_y - Crawler.HALF_H))
	wreck.glue()
	wreck.broken = true
	wreck._wreck_body()
	_check(wreck._glue_t <= 0.0, "shorted while glued, no resin stays on the wreck")
	wreck.queue_free()

	var stuck := WardCat.new()
	stuck.feral = true
	_spawn(stuck, Vector2(8 * TILE, floor_y - WardCat.HALF_H))
	stuck.hp = 9
	await _frames(6)
	stuck.glue()
	await _frames(2)
	var held := stuck.global_position
	stuck.hit(1, held - Vector2(20, 0))
	await _frames(10)
	_check(stuck._reel <= 0.0 and stuck.global_position.distance_to(held) < 0.5, "hit while glued, the cat neither reels nor moves")
	stuck._glue_t = 0.01
	await _frames(4)
	_check(stuck.global_position.y > held.y - 0.5, "and does not hop when the resin lets go")
	stuck.queue_free()

	p.attack_t = 0.0
	p._resin_pose = Player.RESIN_POSE
	var aims := p._fist_out()
	p.attack_t = 0.1
	_check(aims and not p._fist_out(), "a punch right after the shot shows no gun in the fist")
	p.attack_t = 0.0
	p._resin_pose = 0.0

	var w := Washer.new()
	_spawn(w, Vector2(8 * TILE, floor_y - Washer.HALF_H))
	w.set_physics_process(false)
	w.dir = 1.0
	await _put(Vector2(8 * TILE + 80, floor_y))
	var aimed := p.global_position.x
	w._throw(p)
	await _put(Vector2(2 * TILE, floor_y))
	await _frames(45)
	var pools := _of(Washer.Puddle)
	_check(pools.size() == 1 and absf(pools[0].position.x - aimed) < 5.0,
		"the acid lands where Elia stood (%s, he was at %.1f)" % [pools.map(func(n: Node2D) -> float: return n.position.x), aimed])
	w.queue_free()

	for at: float in [wall - 16.0, wall - 4.0]:  # in the open, and born against the wall
		var b := Bolt.new()
		b.position = Vector2(at, 8 * TILE)
		b.vel = Vector2(120, 0)
		main.room.add_child(b)
		var b_id := b.get_instance_id()
		var last := at
		for i in 60:
			if not is_instance_id_valid(b_id):
				break
			last = b.position.x
			await _frames(1)
		_check(not is_instance_id_valid(b_id) and last < wall + 3.0, "a bolt stops at the wall (%.1f, wall at %.0f)" % [last, wall])

	var d := Drone.new()
	_spawn(d, Vector2(8 * TILE, 8 * TILE))
	p.invuln_t = 5.0
	for side in [1.0, -1.0]:
		await _put(d.global_position + Vector2(side * 60.0, 4 * TILE))
		_check(d._face == side, "the drone faces Elia (%s)" % side)
	d.queue_free()
