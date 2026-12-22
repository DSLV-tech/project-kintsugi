extends Node
## Headless playtest of the robot animals: the calm ward cat in the Condotti, the
## feral one in the Sala di Contenimento, the Aurea's hounds in the Sfioratore.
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

	DirAccess.remove_absolute(ProjectSettings.globalize_path(SAVE))
	print("\nRESULT: %s (%d failures)" % ["PASS" if fails == 0 else "FAIL", fails])
	get_tree().quit(1 if fails else 0)
