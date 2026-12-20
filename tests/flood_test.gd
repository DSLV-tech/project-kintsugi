extends Node
## Plays "prova_piena", the Piena's water prototype, with simulated input: the
## short circuit and the swim stroke, the valves both ways, the pontoon riding the
## water up to the high ledge, and a Reject walking into the water.
## Run: godot --headless --path . res://tests/flood_test.tscn

const TILE := 16.0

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
	for a in ["move_left", "move_right", "jump", "interact"]:
		Input.action_release(a)


func _place(at: Vector2) -> void:
	_release_all()
	p.global_position = at
	p.velocity = Vector2.ZERO
	await _steps(6)


## Steps until `cond` holds, at most `limit` steps; true if it did.
func _until(cond: Callable, limit: int) -> bool:
	for i in limit:
		if cond.call():
			return true
		await _steps(1)
	return cond.call()


func _turn_valve(v: Valve) -> void:
	await _place(v.global_position + Vector2(-6, 0))
	_check(p.interactable == v, "standing at the valve, E turns it")
	Input.action_press("interact")
	await _steps(2)
	Input.action_release("interact")


func _run() -> void:
	main = load("res://scenes/main.tscn").instantiate()
	main.show_title = false
	main.start_room = "prova_piena"
	add_child(main)
	await get_tree().create_timer(1.0).timeout
	p = main.player
	var room: Room = main.room
	var flood := room.flood
	var valves: Array[Valve] = []
	var pontoon: Pontoon = null
	for n in room.get_children():
		if n is Valve:
			valves.append(n)
		elif n is Pontoon:
			pontoon = n
	valves.sort_custom(func(a: Node2D, b: Node2D) -> bool: return a.position.y < b.position.y or (a.position.y == b.position.y and a.position.x < b.position.x))

	print("== The water")
	_check(flood != null and flood.level == 12 * TILE, "prova_piena has water at row 12")
	_check(valves.size() == 3 and pontoon != null, "three valves and a pontoon")
	if flood == null or valves.size() != 3 or pontoon == null:
		_finish()
		return
	_check(absf(pontoon.position.y - (flood.level - Pontoon.DRAFT)) < 0.6, "the pontoon floats (deck y %.1f)" % pontoon.position.y)

	print("== Short circuit")
	var hp := GameState.integrity
	await _place(Vector2(20 * TILE, 15 * TILE))
	_check(p.in_water, "under the surface Elia is in the water")
	await _steps(10)
	_check(GameState.integrity == hp - 1, "a jolt as soon as he goes in (integrity %d/%d)" % [GameState.integrity, hp])
	_check(p.velocity.y > 0.0 and p.velocity.y <= Player.SWIM_MAX_FALL + 1.0, "he sinks slowly (vy %.0f)" % p.velocity.y)
	await _steps(60)
	_check(GameState.integrity == hp - 2, "and another every second (integrity %d/%d)" % [GameState.integrity, hp])
	var y0 := p.global_position.y
	Input.action_press("jump")
	await _steps(12)
	Input.action_release("jump")
	_check(p.global_position.y < y0 - 10.0, "jump is a stroke upwards (%.0f px)" % (y0 - p.global_position.y))
	GameState.integrity = GameState.max_integrity

	print("== Valves")
	await _turn_valve(valves[1])
	_check(flood.target == 17 * TILE, "the left ledge's valve drains the basin")
	_check(flood.level == 12 * TILE, "after a moment's delay")
	await _until(func() -> bool: return flood.level == flood.target, 400)
	_check(flood.level == 17 * TILE and absf(pontoon.position.y - pontoon.rest) < 0.6,
		"drained: the pontoon rests on the floor (deck y %.1f)" % pontoon.position.y)

	var frags := GameState.fragments
	await _place(Vector2(35.5 * TILE, 17 * TILE))
	Input.action_press("move_right")
	await _until(func() -> bool: return GameState.fragments > frags, 120)
	_release_all()
	_check(GameState.fragments > frags, "the alcove under the high ledge is open when drained")

	hp = GameState.integrity
	await _turn_valve(valves[2])
	_check(flood.target == 7 * TILE, "the bottom valve fills the basin")
	Input.action_press("move_right")
	await _steps(20)
	Input.action_release("move_right")
	_check(p.is_on_floor() and absf(p.global_position.y - pontoon.position.y) < 1.0
		and p.global_position.x > pontoon.position.x, "one step and Elia is on the pontoon")
	await _until(func() -> bool: return flood.level == flood.target, 600)
	_check(absf(p.global_position.y - (7 * TILE - Pontoon.DRAFT)) < 1.0 and GameState.integrity == hp and not p.in_water,
		"the water carries him up, dry (y %.1f, integrity %d/%d)" % [p.global_position.y, GameState.integrity, hp])
	Input.action_press("move_right")
	Input.action_press("jump")
	await _steps(10)
	Input.action_release("jump")
	await _until(func() -> bool: return p.is_on_floor(), 90)
	_release_all()
	_check(absf(p.global_position.y - 6 * TILE) < 1.0, "from the pontoon a jump reaches the high ledge (y %.1f)" % p.global_position.y)

	print("== Enemies")
	GameState.memories_read["first_reject"] = true  # its death would open a dialogue
	var c := Crawler.new()
	room.add_child(c)
	c.global_position = Vector2(20 * TILE, 17 * TILE - Crawler.HALF_H)
	await _steps(4)
	_check(is_instance_valid(c) and c.broken and not c.is_in_group("enemy"), "a Reject in the water shorts out and lies broken")

	await _turn_valve(valves[0])
	await _until(func() -> bool: return flood.level == flood.target, 600)
	_check(flood.level == 17 * TILE, "the high ledge's valve drains it again")
	_finish()


func _finish() -> void:
	print("\nRESULT: %s (%d failures)" % ["PASS" if fails == 0 else "FAIL", fails])
	get_tree().quit(1 if fails else 0)
