extends Node
## Plays the Serra dei Tessuti from the Cisterna's bulkhead to the gorilla's
## enclosure with simulated input, hop by hop: the catwalks of the Vivaio up to
## memory 8, the pistola a resina from its altar, the smooth walls of the Colture and
## the Pozzo climbed on drops, memory 9, the gorilla's enclosure. The foes are taken out
## of each room on arrival: this test is about the way through, beasts_test and
## resin_test about the fights.
## Run: godot --headless --path . res://tests/serra_test.tscn

const TILE := 16.0
const SAVE := "user://serra_test_save.json"

var main: Node
var p: Player
var fails := 0


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_run.call_deferred()


func _check(cond: bool, msg: String) -> void:
	print(("  ok   " if cond else "  FAIL ") + msg)
	if not cond:
		fails += 1


func _steps(n: int) -> void:
	for i in n:
		await get_tree().physics_frame


func _release_all() -> void:
	for a in ["move_left", "move_right", "move_up", "move_down", "jump", "grapple", "dash", "attack", "interact"]:
		Input.action_release(a)


func _tap(action: String, wait := 20) -> void:
	Input.action_press(action)
	await _steps(2)
	Input.action_release(action)
	await _steps(wait)


func _at() -> String:
	return "(%.1f, %.1f)" % [p.global_position.x / TILE, p.global_position.y / TILE]


func _close_dialogue() -> void:
	for i in 40:
		if not get_tree().paused:
			return
		await _tap("interact", 3)


func _nodes(type: Variant) -> Array:
	return main.room.get_children().filter(func(n: Node) -> bool: return is_instance_of(n, type))


## Steps until `cond` holds, at most `limit` steps; true if it did.
func _until(cond: Callable, limit: int) -> bool:
	for i in limit:
		if cond.call():
			return true
		await _steps(1)
	return cond.call()


func _standing(goal_x: Vector2, goal_y: float) -> bool:
	return p.is_on_floor() and absf(p.global_position.y - goal_y) < 1.0 \
		and p.global_position.x >= goal_x.x and p.global_position.x <= goal_x.y


## Walks to `x` on the ground it stands on.
func _walk_to(x: float) -> void:
	var dir := "move_left" if x < p.global_position.x else "move_right"
	Input.action_press(dir)
	await _until(func() -> bool: return absf(p.global_position.x - x) < 3.0 or p.is_on_wall(), 240)
	Input.action_release(dir)
	await _steps(8)


## Walks through a door; passes once the next room is loaded and the fade is over.
func _door(dir: String, room_id: String) -> void:
	Input.action_press(dir)
	var through: bool = await _until(func() -> bool: return main.room.id == room_id, 400)
	Input.action_release(dir)
	await get_tree().create_timer(0.7).timeout
	_check(through, "door to %s (now in %s at %s)" % [room_id, main.room.id, _at()])


## One jump from where Elia stands, drifting towards `dir` until over the goal;
## passes when standing on the ground or catwalk with top `goal_y`, x in `goal_x`.
func _jump_to(name: String, dir: String, goal_x: Vector2, goal_y: float) -> void:
	var hp := GameState.integrity
	var wet := false
	Input.action_press("jump")
	if dir != "":
		Input.action_press(dir)
	for i in 120:
		await _steps(1)
		wet = wet or p.in_water
		var x := p.global_position.x
		if dir != "" and x > goal_x.x + 6.0 and x < goal_x.y - 6.0:
			Input.action_release(dir)
		if i > 30:
			Input.action_release("jump")
		if i > 6 and p.is_on_floor():
			break
	_release_all()
	await _steps(6)
	_check(_standing(goal_x, goal_y) and not wet and GameState.integrity == hp,
		"%s: lands at %s (wet %s, integrity %d/%d)" % [name, _at(), wet, GameState.integrity, hp])


## Into a room through a door, then out with its foes (counted first).
func _enter(dir: String, room_id: String) -> Dictionary:
	await _door(dir, room_id)
	var count := {}
	for n in main.room.get_children():
		if n is Enemy:
			var k: String = n.get_script().get_global_name()
			count[k] = int(count.get(k, 0)) + 1
			n.queue_free()
	await _steps(2)
	return count


## Up a smooth wall on drops of resin: at the wall, `drops` times fire, then jump
## pressing towards it; passes standing on top (`goal_y`).
func _resin_climb(name: String, dir: String, drops: int, goal_y: float) -> void:
	await _until(func() -> bool: return GameState.overclock >= drops * Player.RESIN_COST, 900)
	var spent := 0
	for i in drops + 1:
		if absf(p.global_position.y - goal_y) < 1.0 and p.is_on_floor():
			break
		if i < drops:
			Input.action_press("resin")
			await _steps(2)
			Input.action_release("resin")
			spent += 1
			await _steps(4)
		Input.action_press(dir)
		Input.action_press("jump")
		await _steps(4)
		await _until(func() -> bool: return p.is_on_floor() and p.velocity.y >= 0.0, 90)
		_release_all()
		await _steps(2)
	await _steps(6)
	_check(absf(p.global_position.y - goal_y) < 1.0 and p.is_on_floor(),
		"%s: %d drops, stands at %s" % [name, spent, _at()])


func _run() -> void:
	GameState.save_path = SAVE
	main = load("res://scenes/main.tscn").instantiate()
	main.show_title = false
	main.start_room = "cisterna"
	add_child(main)
	await get_tree().create_timer(1.0).timeout
	p = main.player
	GameState.unlock("dash")
	GameState.unlock("grapple")
	for beat in ["intro", "flood_enter", "grapple_unlock", "first_reject", "first_cat"]:
		GameState.memories_read[beat] = true
	await _close_dialogue()

	print("== Cisterna -> Camera Stagna")
	p.global_position = Vector2(5 * TILE, 9 * TILE)
	await _steps(10)
	var foes := await _enter("move_left", "camera_stagna")
	_check(get_tree().paused and GameState.memories_read.has("serra_enter"), "entering plays serra_enter")
	await _close_dialogue()
	var area := RoomsData.area_of(RoomsData.ROOMS["camera_stagna"])
	_check(area == "Serra dei Tessuti", "the HUD names the new wing (%s)" % area)
	_check(_standing(Vector2(34, 39) * TILE, 21 * TILE), "arrives on the right (%s)" % _at())
	_check(foes.get("WardCat", 0) == 1, "a calm cat waits to run ahead (%s)" % foes)

	foes = await _enter("move_left", "vivaio")
	print("== Vivaio")
	_check(foes.get("Crawler", 0) == 3 and foes.get("WardCat", 0) == 1, "three Rigetti and a feral cat (%s)" % foes)
	await _walk_to(44.5 * TILE)
	await _jump_to("up through the first catwalk", "", Vector2(42, 47) * TILE, 18 * TILE)
	await _walk_to(42.3 * TILE)
	await _jump_to("second catwalk", "move_left", Vector2(34, 40) * TILE, 15 * TILE)
	await _walk_to(34.3 * TILE)
	await _jump_to("third catwalk", "move_left", Vector2(26, 32) * TILE, 12 * TILE)
	await _walk_to(26.3 * TILE)
	await _jump_to("fourth catwalk", "move_left", Vector2(18, 24) * TILE, 9 * TILE)
	await _walk_to(20.5 * TILE)
	await _steps(10)
	_check(GameState.memories.has(8) and GameState.memories_read.has("memory_8"), "memory 8 on the top catwalk")
	await _close_dialogue()

	foes = await _enter("move_left", "colture")
	print("== Laboratorio delle Colture")
	_check(foes.get("Crawler", 0) == 1, "a Rigetto to strike for overclock (%s)" % foes)
	_check(get_tree().paused and GameState.memories_read.has("voce_3"), "entering, the voice, and someone who waters the plants")
	await _close_dialogue()
	var altar: Altar = _nodes(Altar)[0]
	await _walk_to(altar.global_position.x)
	await _tap("interact", 4)
	_check(GameState.has_ability("resin") and GameState.memories_read.has("resin_unlock"), "the altar grants the pistola a resina")
	await _close_dialogue()
	await _walk_to(13.4 * TILE)
	p.facing = -1
	await _resin_climb("up the smooth shelf", "move_left", 3, 14 * TILE)

	foes = await _enter("move_left", "pozzo")
	print("== Pozzo delle Radici")
	_check(_standing(Vector2(34, 39) * TILE, 34 * TILE), "arrives at the bottom right (%s)" % _at())
	_check(foes.get("WardCat", 0) == 1 and foes.get("Drone", 0) == 1, "a feral cat and a Custode (%s)" % foes)
	await _walk_to(16.4 * TILE)
	p.facing = -1
	await _resin_climb("up the left block", "move_left", 3, 27 * TILE)
	await _walk_to(15.4 * TILE)
	await _jump_to("first catwalk", "move_right", Vector2(18, 24) * TILE, 24 * TILE)
	await _walk_to(23.7 * TILE)
	await _jump_to("second catwalk", "move_right", Vector2(26, 34) * TILE, 21 * TILE)
	await _walk_to(33.7 * TILE)
	p.facing = 1
	await _resin_climb("up the right block", "move_right", 3, 15 * TILE)
	await _walk_to(34.3 * TILE)
	await _jump_to("third catwalk", "move_left", Vector2(27, 32) * TILE, 12 * TILE)
	await _walk_to(27.3 * TILE)
	await _jump_to("fourth catwalk", "move_left", Vector2(20, 25) * TILE, 9 * TILE)
	await _walk_to(20.3 * TILE)
	await _jump_to("top ledge", "move_left", Vector2(1, 18) * TILE, 6 * TILE)
	await _walk_to(3.5 * TILE)
	await _steps(10)
	_check(GameState.memories.has(9) and GameState.memories_read.has("memory_9"), "memory 9 by the top door")
	await _close_dialogue()
	_check(_nodes(Cradle).size() == 1, "a cradle by the door to the enclosure")

	foes = await _enter("move_left", "recinto")
	print("== Recinto")
	_check(_nodes(Cradle).is_empty(), "no cradle inside the arena")
	_check(foes.get("Gorilla", 0) == 1, "the Kintsugi gorilla waits there; gorilla_test plays the fight (%s)" % foes)

	DirAccess.remove_absolute(ProjectSettings.globalize_path(SAVE))
	print("\nRESULT: %s (%d failures)" % ["PASS" if fails == 0 else "FAIL", fails])
	get_tree().quit(1 if fails else 0)
