extends Node
## Plays the Ala di Rianimazione from the Quadro's door with simulated input, hop by hop:
## the door shut until the Cantore is beaten, the incident report and the fragment in the
## Varco, the beds and memory 12 in the Corsia, then the «No.» (FIRMWARE suspended), the
## Coro neurale on the altar (the Overdrive drains at half the rate) and memory 13.
## Foes are taken out of each room on arrival.
## Run: godot --headless --audio-driver Dummy --path . res://tests/ala_test.tscn

const TILE := 16.0
const SAVE := "user://ala_test_save.json"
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


func _run() -> void:
	GameState.save_path = SAVE
	for a in ["dash", "grapple", "resin", "chisel"]:
		GameState.unlock(a)
	for beat in ["intro", "first_reject", "first_cat", "cantore_intro"]:
		GameState.memories_read[beat] = true
	main = load("res://scenes/main.tscn").instantiate()
	main.show_title = false
	main.start_room = "quadro"
	add_child(main)
	await get_tree().create_timer(1.0).timeout
	p = main.player
	await _close_dialogue()

	print("== Quadro Generale: the way on")
	var gates := _nodes(Shutter)
	_check(gates.size() == 1 and gates[0].position.x == TILE, "the door to the Ala is shut while the Cantore is there")
	GameState.memories_read["cantore_end"] = true
	main._load_room("quadro", "P", false)
	await _steps(10)
	_check(_nodes(Shutter).is_empty() and _nodes(Cantore).is_empty(), "beaten, the Cantore is gone and the door open")

	var foes := await _enter("move_left", "varco")
	print("== Varco di Sicurezza")
	var area := RoomsData.area_of(RoomsData.ROOMS["varco"])
	_check(area == "Ala di Rianimazione", "the HUD names the new wing (%s)" % area)
	_check(_nodes(Cradle).size() == 1, "a cradle by the way in")
	_check(foes.get("Crawler", 0) == 1 and foes.get("Drone", 0) == 1, "a Rigetto and a Custode (%s)" % foes)
	var frags := GameState.fragments
	await _walk_to(16.5 * TILE)
	await _jump_to("up through the first catwalk", "", Vector2(14, 20) * TILE, 18 * TILE)
	await _walk_to(19.6 * TILE)
	await _jump_to("second catwalk", "move_right", Vector2(22, 28) * TILE, 15 * TILE)
	await _walk_to(22.4 * TILE)
	await _jump_to("top catwalk", "move_left", Vector2(18, 24) * TILE, 12 * TILE)
	await _walk_to(21.5 * TILE)
	await _steps(10)
	_check(GameState.fragments > frags, "the fragment on the top catwalk (%d -> %d)" % [frags, GameState.fragments])
	await _walk_to(8 * TILE)
	await _until(func() -> bool: return p.is_on_floor() and p.global_position.y > 20 * TILE, 120)
	var term: Terminal = _nodes(Terminal)[0]
	await _walk_to(term.global_position.x)
	await _tap("interact", 4)
	_check(GameState.memories_read.has("incident_report"), "the incident report: Soggetto 13, C4")
	await _close_dialogue()

	foes = await _enter("move_left", "corsia")
	print("== Corsia dei Letti")
	_check(foes.get("Hound", 0) == 2 and foes.get("WardCat", 0) == 1, "a pair of hounds and a feral cat (%s)" % foes)
	await _walk_to(27.5 * TILE)  # the bed under the fourth headboard
	await _jump_to("onto a bed", "", Vector2(26, 30) * TILE, 18 * TILE)
	await _jump_to("up to the high catwalk", "", Vector2(26, 31) * TILE, 15 * TILE)
	await _walk_to(28.5 * TILE)
	await _steps(10)
	_check(GameState.memories.has(12) and GameState.memories_read.has("memory_12"), "memory 12 over the beds")
	await _close_dialogue()
	await _walk_to(3 * TILE)

	await _door("move_left", "rianimazione")
	print("== Ala di Rianimazione")
	_check(get_tree().paused and GameState.memories_read.has("reanimation_wing"), "entering plays reanimation_wing, the «No.»")
	await _close_dialogue()
	_check(GameState.firmware_mode == GameState.FirmwareMode.SUSPENDED, "after the «No.» FIRMWARE is suspended")
	var altar: Altar = _nodes(Altar)[0]
	await _walk_to(altar.global_position.x)
	await _tap("interact", 4)
	_check(GameState.has_ability("chorus") and GameState.memories_read.has("overdrive_upgrade"), "the Coro neurale on the altar")
	await _close_dialogue()
	GameState.add_overclock(100.0)
	GameState.set_overdrive(true)
	await get_tree().create_timer(1.0).timeout
	var spent := GameState.MAX_OVERCLOCK - GameState.overclock
	GameState.set_overdrive(false)
	_check(spent > 8.0 and spent < 12.0, "with the Coro the Overdrive drains at half the rate (%.1f in 1 s)" % spent)
	await _walk_to(20 * TILE)
	await _jump_to("up through the first catwalk", "", Vector2(17, 23) * TILE, 18 * TILE)
	await _walk_to(17.3 * TILE)
	await _jump_to("second catwalk", "move_left", Vector2(9, 15) * TILE, 15 * TILE)  # over the curtain
	await _walk_to(9.5 * TILE)
	await _jump_to("top catwalk", "move_left", Vector2(4, 10) * TILE, 12 * TILE)
	await _walk_to(6.5 * TILE)
	await _steps(10)
	_check(GameState.memories.has(13) and GameState.memories_read.has("memory_13"), "memory 13 on the top catwalk")
	await _close_dialogue()

	DirAccess.remove_absolute(ProjectSettings.globalize_path(SAVE))
	print("\nRESULT: %s (%d failures)" % ["PASS" if fails == 0 else "FAIL", fails])
	get_tree().quit(1 if fails else 0)
