extends Node
## Plays Acts IV and V from the Ala di Rianimazione to the Sala Operatoria with simulated
## input, hop by hop: the Ala's door shut until the Coro neurale is taken, Moretti live in
## the Settori, Brando's note, the two arenas with their bosses (fought in bosses_test), Brando in the lift and
## memory 14, the Reparto Bianco (gold off the HUD, FIRMWARE in WHITE_WARD) with memories
## 15 and 16, and Valli waiting in the Sala Operatoria. Foes are taken out of each room on arrival.
## Run: godot --headless --audio-driver Dummy --path . res://tests/atti_test.tscn

const TILE := 16.0
const SAVE := "user://atti_test_save.json"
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


## A climb laid on the room's backdrop: [walk to x, drift dir, goal span x0..x1, row] per
## jump (tiles), then the walk to the pickup.
func _climb(route: Array, pickup: float) -> void:
	for j in route:
		await _walk_to(float(j[0]) * TILE)
		await _jump_to("catwalk at row %d" % j[4], String(j[1]), Vector2(j[2], j[3]) * TILE, float(j[4]) * TILE)
	await _walk_to(pickup * TILE)
	await _steps(10)


## Pattern B: up, right, then up-left, the pickup in the middle.
func _climb_b() -> void:
	await _walk_to(16.5 * TILE)
	await _jump_to("first catwalk", "", Vector2(14, 20) * TILE, 18 * TILE)
	await _walk_to(19.6 * TILE)
	await _jump_to("second catwalk", "move_right", Vector2(22, 28) * TILE, 15 * TILE)
	await _walk_to(22.4 * TILE)
	await _jump_to("top catwalk", "move_left", Vector2(18, 24) * TILE, 12 * TILE)
	await _walk_to(21.5 * TILE)
	await _steps(10)


func _fragment(climb: Callable, where: String) -> void:
	var before := GameState.fragments
	await climb.call()
	_check(GameState.fragments > before, "the fragment in %s (%d -> %d)" % [where, before, GameState.fragments])


func _memory(climb: Callable, n: int) -> void:
	await climb.call()
	_check(GameState.memories.has(n) and GameState.memories_read.has("memory_%d" % n), "memory %d on the top catwalk" % n)
	await _close_dialogue()


func _beat(id: String) -> void:
	_check(get_tree().paused and GameState.memories_read.has(id), "entering plays %s" % id)
	await _close_dialogue()


func _run() -> void:
	GameState.save_path = SAVE
	for a in ["dash", "grapple", "resin", "chisel"]:
		GameState.unlock(a)
	for beat in ["intro", "first_reject", "first_cat", "cantore_end", "reanimation_wing"]:
		GameState.memories_read[beat] = true
	main = load("res://scenes/main.tscn").instantiate()
	main.show_title = false
	main.start_room = "rianimazione"
	add_child(main)
	await get_tree().create_timer(1.0).timeout
	p = main.player
	await _close_dialogue()

	print("== Ala di Rianimazione: the way on")
	_check(_nodes(Shutter).size() == 1, "the door to the Settori is shut until the Coro neurale")
	var altar: Altar = _nodes(Altar)[0]
	await _walk_to(altar.global_position.x)
	await _tap("interact", 4)
	await _close_dialogue()
	main._load_room("rianimazione", "P", false)
	await _steps(10)
	_check(GameState.has_ability("chorus") and _nodes(Shutter).is_empty(), "with the Coro taken the door opens")

	var foes := await _enter("move_left", "settori")
	print("== Settori di Servizio")
	await _beat("moretti_live")
	_check(RoomsData.area_of(RoomsData.ROOMS["settori"]) == "Settori di Servizio", "the HUD names Act IV's wing")
	_check(foes.get("Crawler", 0) == 2 and foes.get("Drone", 0) == 2, "an armoured Rigetto, a Rigetto, two Custodi (%s)" % foes)
	await _fragment(_climb_b, "the Settori")

	foes = await _enter("move_left", "avamposto")
	print("== Avamposto di Brando")
	_check(foes.get("Crawler", 0) == 1 and foes.size() == 1 and _nodes(Cradle).size() == 1, "a Rigetto, a cradle (%s)" % foes)
	await _fragment(_climb.bind([[17, "", 14, 20, 18], [14.3, "move_left", 6, 13, 15], [8, "", 5, 11, 12]], 7.5), "the outpost")  # up to the painted shelf
	await _walk_to(2 * TILE)  # off the catwalk, down to the floor
	await _until(func() -> bool: return p.is_on_floor() and p.global_position.y > 20 * TILE, 120)
	var term: Terminal = _nodes(Terminal)[0]
	await _walk_to(term.global_position.x)
	await _tap("interact", 4)
	_check(GameState.memories_read.has("brando_note"), "Brando's note on the gutted terminal")
	await _close_dialogue()

	foes = await _enter("move_left", "sala_moduli")
	print("== Sala dei Moduli")
	_check(foes.get("Crawler", 0) == 2 and foes.get("Drone", 0) == 1, "two Rigetti and a Custode (%s)" % foes)
	_check(foes.get("Archivista", 0) == 1, "the Archivista del Consenso in its arena (%s)" % foes)
	await _fragment(_climb.bind([[20, "", 17, 23, 18], [22.6, "move_right", 25, 31, 15], [25.4, "", 20, 26, 12]], 22.5), "the Sala dei Moduli")  # right of the arm

	foes = await _enter("move_left", "ascensore")
	print("== Ascensore di Servizio")
	await _beat("brando_meet")
	_check(foes.get("Hound", 0) == 2 and foes.get("Crawler", 0) == 1, "the Aurea's androids outside the cabin: two hounds, an armoured Rigetto (%s)" % foes)
	await _memory(_climb.bind([[23, "", 20, 26, 18], [20.3, "move_left", 14, 20, 15], [14.3, "move_left", 6, 12, 12]], 8.5), 14)

	foes = await _enter("move_left", "collaudo")
	print("== Sala di Collaudo")
	_check(foes.get("Hound", 0) == 2 and foes.get("Crawler", 0) == 1, "two hounds and an armoured Rigetto (%s)" % foes)
	_check(foes.get("UltimoModello", 0) == 1, "the ultimo modello dell'Aurea in its arena (%s)" % foes)
	await _fragment(_climb.bind([[17.5, "", 16, 19, 18], [18.7, "move_right", 19, 21, 15]], 19.5), "the Collaudo")  # between two pods
	await _walk_to(3 * TILE)

	foes = await _enter("move_left", "atrio_bianco")
	print("== Atrio del Reparto Bianco")
	await _beat("white_ward")
	_check(foes.get("Hound", 0) == 1 and foes.get("Drone", 0) == 1, "a hound and a Custode (%s)" % foes)
	_check(GameState.gold_suppressed and GameState.firmware_mode == GameState.FirmwareMode.WHITE_WARD,
		"the gold leaves the HUD, FIRMWARE in WHITE_WARD")
	_check(_nodes(Cradle).size() == 1, "a cradle before the Soglia")
	await _memory(_climb.bind([[21, "", 18, 24, 18], [23.6, "move_right", 25, 31, 15], [30.6, "move_right", 31, 37, 12]], 33.5), 15)  # clear of the painted door

	foes = await _enter("move_left", "soglia")
	print("== La Soglia")
	await _beat("soglia_enter")
	_check(foes.is_empty() and _nodes(PurityFilter).size() == 1, "no foes: the filter (played in soglia_test)")
	GameState.memories_read["soglia_end"] = true  # past it: the shafts are out
	main._load_room("soglia", "1", false)
	await _steps(10)
	_check(_nodes(PurityFilter).is_empty(), "once past, the shafts stay out")
	await _fragment(_climb.bind([[14.5, "", 13, 16, 18], [15.6, "move_right", 17, 23, 15]], 20.5), "the Soglia")  # under the middle window
	await _walk_to(3 * TILE)

	foes = await _enter("move_left", "sala_operatoria")
	print("== Sala Operatoria Centrale")
	_check(foes.get("Valli", 0) == 1, "Valli waits in the Sala Operatoria (%s)" % foes)
	_check(GameState.gold_suppressed, "still no gold on the HUD")
	await _memory(_climb_b, 16)
	_check(GameState.memories.size() == 3, "memories 14-16 found on the way (%d)" % GameState.memories.size())

	print("== The way up to the Direzione")
	_check(_nodes(Shutter).size() == 1, "shut until Valli has been heard out")
	GameState.memories_read["boss_defeat"] = true
	GameState.memories_read["valli_truth"] = true
	main._load_room("sala_operatoria", "P", false)
	await _steps(10)
	_check(_nodes(Shutter).is_empty(), "then it is open")
	foes = await _enter("move_left", "montacarichi")
	await _beat("brando_radio")
	_check(foes.is_empty() and _nodes(Cradle).size() == 1 and not GameState.gold_suppressed, "a cradle, no foes, the gold back on the HUD")
	foes = await _enter("move_left", "direzione")
	_check(foes.get("Moretti", 0) == 1, "Moretti waits in his office (%s)" % foes)

	DirAccess.remove_absolute(ProjectSettings.globalize_path(SAVE))
	print("\nRESULT: %s (%d failures)" % ["PASS" if fails == 0 else "FAIL", fails])
	get_tree().quit(1 if fails else 0)
