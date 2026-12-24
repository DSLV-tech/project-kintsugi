extends Node
## Plays the Centralino from the Recinto's gate to memory 11 with simulated input, hop
## by hop: the gate shut until the gorilla is beaten, the catwalks of the Dorsale,
## the Smistamento, the osteotomo on Valli's desk and the cracked wall right after
## it, the climb past a second cracked wall to a door still shut (it says why, and memory
## 10 is not there yet), back down to the switchboard, up again to memory 10, the two
## partitions of the Linee and memory 11. Foes are taken out of each room on arrival.
## Run: godot --headless --audio-driver Dummy --path . res://tests/centralino_test.tscn

const TILE := 16.0
const SAVE := "user://centralino_test_save.json"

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


## Holds attack until the osteotomo is charged, then lets go: the heavy strike.
func _strike(facing: int) -> void:
	p.facing = facing
	Input.action_press("attack")
	await _steps(int(Player.CHARGE_TIME * 60.0) + 4)
	Input.action_release("attack")
	await _steps(12)


## From the floor of the Centralino up its catwalks to the ledge of the way on.
func _climb() -> void:
	await _walk_to(30 * TILE)
	await _jump_to("up through the first catwalk", "", Vector2(27, 33) * TILE, 18 * TILE)
	await _walk_to(27.3 * TILE)
	await _jump_to("second catwalk", "move_left", Vector2(20, 26) * TILE, 15 * TILE)
	await _walk_to(20.3 * TILE)
	await _jump_to("third catwalk", "move_left", Vector2(13, 19) * TILE, 12 * TILE)
	await _walk_to(13.3 * TILE)
	await _jump_to("top ledge", "move_left", Vector2(8, 12) * TILE, 9 * TILE)


func _run() -> void:
	GameState.save_path = SAVE
	GameState.unlock("dash")
	GameState.unlock("grapple")
	GameState.unlock("resin")
	for beat in ["intro", "gorilla_intro", "first_reject", "first_cat"]:
		GameState.memories_read[beat] = true
	main = load("res://scenes/main.tscn").instantiate()
	main.show_title = false
	main.start_room = "recinto"
	add_child(main)
	await get_tree().create_timer(1.0).timeout
	p = main.player
	await _close_dialogue()

	print("== Recinto: the gate")
	var gates := _nodes(Shutter)
	_check(gates.size() == 1 and gates[0].position.x == TILE, "the gate to the Centralino is shut while the gorilla is there")
	GameState.memories_read["gorilla_end"] = true
	main._load_room("recinto", "P", false)
	await _steps(10)
	_check(_nodes(Shutter).is_empty() and _nodes(Gorilla).is_empty(), "beaten, the gorilla is gone and the gate open")
	await _walk_to(4 * TILE)

	var foes := await _enter("move_left", "dorsale")
	print("== Dorsale dei Cavi")
	_check(get_tree().paused and GameState.memories_read.has("centralino_enter"), "entering plays centralino_enter")
	await _close_dialogue()
	var area := RoomsData.area_of(RoomsData.ROOMS["dorsale"])
	_check(area == "Centralino", "the HUD names the new wing (%s)" % area)
	_check(_nodes(Cradle).size() == 1, "a cradle by the way in")
	_check(_nodes(CrackedWall).size() == 1, "a cracked alcove to come back to")
	_check(foes.get("WardCat", 0) == 1, "a calm cat runs ahead (%s)" % foes)
	await _walk_to(18 * TILE)
	await _jump_to("up through the first catwalk", "", Vector2(15, 21) * TILE, 18 * TILE)
	await _walk_to(15.3 * TILE)
	await _jump_to("second catwalk", "move_left", Vector2(9, 15) * TILE, 15 * TILE)
	await _walk_to(9.3 * TILE)
	await _jump_to("ledge by the door", "move_left", Vector2(1, 8) * TILE, 12 * TILE)

	foes = await _enter("move_left", "smistamento")
	print("== Sala di Smistamento")
	_check(foes.get("Crawler", 0) == 2 and foes.get("Hound", 0) == 2, "two Rigetti and a pair of hounds (%s)" % foes)
	await _walk_to(30 * TILE)
	_check(p.is_on_floor() and absf(p.global_position.y - 21 * TILE) < 1.0, "down from the ledge to the floor (%s)" % _at())
	await _walk_to(3 * TILE)

	foes = await _enter("move_left", "studio_valli")
	print("== Studio di Valli")
	var altar: Altar = _nodes(Altar)[0]
	await _walk_to(altar.global_position.x)
	await _tap("interact", 4)
	_check(GameState.has_ability("chisel") and GameState.memories_read.has("chisel_unlock"), "the osteotomo on Valli's desk")
	await _close_dialogue()
	await _walk_to(5.3 * TILE)
	_check(p.global_position.x > 5 * TILE, "the cracked wall shuts the way on (%s)" % _at())
	await _strike(-1)
	_check(_nodes(CrackedWall).is_empty(), "a charged strike opens it")

	foes = await _enter("move_left", "centralino")
	print("== Il Centralino")
	_check(foes.get("Crawler", 0) == 1 and foes.get("Drone", 0) == 1, "a Rigetto and a Custode (%s)" % foes)
	var exit := _nodes(Shutter)
	_check(exit.size() == 1 and exit[0].position.x == TILE, "the way on is shut until the switchboard is heard")
	await _climb()
	await _walk_to(8.4 * TILE)
	_check(not GameState.memories_read.has("switchboard_wait"), "on this side of the wall nothing is said yet")
	await _strike(-1)
	_check(_nodes(CrackedWall).is_empty(), "the cracked wall on the ledge opens")
	await _walk_to(3 * TILE)
	_check(get_tree().paused and main.hud._lines == RoomsData.DIALOGUES["switchboard_wait"], "at the shut door: why, and the telephone")
	await _close_dialogue()
	await _walk_to(3 * TILE)
	await _steps(30)
	_check(not get_tree().paused, "said only once")
	_check(_nodes(Memory).is_empty() and not GameState.memories.has(10), "memory 10 is not there before the messages")
	main._load_room("centralino", "1", false)
	await _steps(10)
	for e in _nodes(Enemy):
		e.queue_free()
	_check(_nodes(Memory).is_empty(), "nor on coming back in")
	var term: Terminal = _nodes(Terminal)[0]
	await _walk_to(term.global_position.x)
	await _tap("interact", 4)
	_check(GameState.memories_read.has("switchboard"), "the switchboard: Nora's messages, Valli on line 0")
	await _close_dialogue()
	await _steps(60)
	_check(_nodes(Shutter).is_empty(), "heard, the way on opens at once")
	_check(_nodes(Memory).size() == 1, "and memory 10 is there now")
	await _climb()
	await _walk_to(3 * TILE)
	await _steps(10)
	_check(GameState.memories.has(10) and GameState.memories_read.has("memory_10"), "memory 10, by the door")
	await _close_dialogue()

	foes = await _enter("move_left", "linee")
	print("== Sala delle Linee")
	_check(foes.get("Crawler", 0) == 1 and foes.get("WardCat", 0) == 1, "a Rigetto and a feral cat (%s)" % foes)
	await _walk_to(26.4 * TILE)
	await _until(func() -> bool: return p.is_on_floor(), 60)
	_check(p.is_on_floor() and p.global_position.x > 26 * TILE, "down to the first partition (%s)" % _at())
	await _strike(-1)
	await _walk_to(14.4 * TILE)
	_check(p.global_position.x > 14 * TILE and _nodes(CrackedWall).size() == 1, "through the first, at the second (%s)" % _at())
	await _strike(-1)
	_check(_nodes(CrackedWall).is_empty(), "both partitions open")
	await _walk_to(4 * TILE)
	await _steps(10)
	_check(GameState.memories.has(11) and GameState.memories_read.has("memory_11"), "memory 11 at the end of the Linee")
	await _close_dialogue()

	print("== A save from before the gate")
	GameState.memories_read.erase("switchboard")
	main._load_room("centralino", "2", false)
	await _steps(10)
	_check(_nodes(Shutter).is_empty(), "already past it, he comes back to an open door")

	DirAccess.remove_absolute(ProjectSettings.globalize_path(SAVE))
	print("\nRESULT: %s (%d failures)" % ["PASS" if fails == 0 else "FAIL", fails])
	get_tree().quit(1 if fails else 0)
