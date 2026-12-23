extends Node
## The Soglia's filter, played headless: Elia waits for
## him and gets through the three shafts with simulated input; burned he loses one
## Integrity and is set back on safe floor, dashing or not; the Overdrive keeps the
## shafts lit and then runs out; there is always a way on and a way back; once past
## they are out for good.
## Run: godot --headless --audio-driver Dummy --path . res://tests/soglia_test.tscn

const SAVE := "user://soglia_test_save.json"
const FLOOR := 336.0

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


func _until(cond: Callable, limit: int) -> bool:
	for i in limit:
		if cond.call():
			return true
		await _steps(1)
	return cond.call()


func _close_dialogue() -> void:
	for i in 60:
		if not get_tree().paused:
			return
		Input.action_press("interact")
		await _steps(2)
		Input.action_release("interact")
		await _steps(3)


func _room(id: String, door := "1") -> void:
	main._load_room(id, door, false)
	await _steps(4)


func _put(x: float) -> void:
	p.global_position = Vector2(x, FLOOR)
	p.velocity = Vector2.ZERO
	await _steps(2)


func _dog() -> Chiodo:
	return main.room.get_children().filter(func(n: Node) -> bool: return n is Chiodo)[0]


func _filter() -> PurityFilter:
	var f: Array = main.room.get_children().filter(func(n: Node) -> bool: return n is PurityFilter)
	return f[0] if f else null


## Elia as the player would play it with eyes on Chiodo only: he walks up to the dog,
## stops while he growls and goes when he barks. Never looks at the filter.
func _follow_dog(limit: int) -> void:
	for i in limit:
		if get_tree().paused or not _filter() or not _filter().active():
			break
		var dog := _dog()
		var lead := dog.global_position.x < p.global_position.x - 50.0  # he is across, calling
		var go := (dog._rested and lead) or p.global_position.x - dog.global_position.x > 90.0 \
			or (p.global_position.x > dog.global_position.x and not lead and p.global_position.x - dog.global_position.x > 14.0)
		if go:
			Input.action_press("move_left")
		else:
			Input.action_release("move_left")
		await _steps(1)
	Input.action_release("move_left")


func _run() -> void:
	GameState.save_path = SAVE
	for a in ["dash", "grapple", "resin", "chisel", "chorus"]:
		GameState.unlock(a)
	for k in RoomsData.DIALOGUES.keys():
		if k not in ["soglia_enter", "soglia_end", "brando_meet"]:
			GameState.memories_read[k] = true
	main = load("res://scenes/main.tscn").instantiate()
	main.show_title = false
	main.start_room = "atrio_bianco"
	add_child(main)
	await _steps(60)
	p = main.player
	GameState.integrity = 5

	print("== Soglia: burned")
	await _room("soglia")
	_check(GameState.memories_read.has("soglia_enter") and get_tree().paused, "entering plays soglia_enter")
	await _close_dialogue()
	var f := _filter()
	_check(f != null and not main.room.get_children().any(func(n: Node) -> bool: return n is Enemy), "three shafts and no enemies")
	for s: float in f.shafts:
		for side: float in [1.0, -1.0]:
			if side < 0.0 and s != f.shafts[1]:
				continue  # from the left the middle one stands for all; past the last it ends
			var hp := GameState.integrity
			await _until(func() -> bool: return f.resting(), 400)
			await _put(s + side * 60.0)
			await _until(func() -> bool: return f._t > 0.3 and f._t < 0.5, 400)
			var act := "move_left" if side > 0.0 else "move_right"
			Input.action_press(act)
			await _until(func() -> bool: return absf(p.global_position.x - s) < 32.0, 60)
			Input.action_press("dash")  # the dash does not get him through
			await _until(func() -> bool: return GameState.integrity < hp, 60)
			Input.action_release("dash")
			Input.action_release(act)
			var gone := (p.global_position.x - s) * side
			_check(GameState.integrity == hp - 1 and gone > PurityFilter.HALF, "shaft %d from the %s: -1, set back outside (%.0f px)"
				% [s, "right" if side > 0.0 else "left", gone])
			await _steps(50)
			_check(GameState.integrity == hp - 1 and not p.dead, "and standing there burns no more")
			GameState.integrity = 5

	print("== The Overdrive keeps them lit, then runs out")
	await _room("soglia")
	f = _filter()
	GameState.overclock = 100.0
	await _until(func() -> bool: return f.resting(), 400)
	GameState.set_overdrive(true)
	var rested := false
	for i in 160:
		await _steps(1)
		rested = rested or f.resting()
	_check(not rested, "through a whole beat and pause of Overdrive: never at rest")
	GameState.set_overdrive(false)
	_check(await _until(func() -> bool: return f.resting(), 200), "off again, the pause comes back")

	print("== Behind Chiodo")
	await _room("soglia")
	GameState.integrity = 5
	await _follow_dog(3600)
	_check(GameState.integrity == 5, "watching only Chiodo, Elia is never burned (%d/5)" % GameState.integrity)
	_check(GameState.memories_read.has("soglia_end"), "past the third shaft: soglia_end (x %.0f)" % p.global_position.x)
	await _close_dialogue()
	await _steps(90)
	_check(_filter() == null, "the shafts go out")
	Input.action_press("move_left")
	_check(await _until(func() -> bool: return main.room.id == "sala_operatoria", 300), "and the door leads on")
	Input.action_release("move_left")
	await _steps(60)
	await _room("soglia", "2")
	_check(_filter() == null, "back in the Soglia they stay out")

	print("== With no Chiodo (an old save) it can be passed")
	GameState.memories_read.erase("soglia_end")
	GameState.memories_read.erase("dog_meet")
	await _room("soglia")
	f = _filter()
	for s: float in f.shafts:
		await _put(s + 44.0)
		await _until(func() -> bool: return f.burning(), 400)
		await _until(func() -> bool: return f.resting(), 400)
		Input.action_press("move_left")
		await _until(func() -> bool: return p.global_position.x < s - 44.0, 90)
		Input.action_release("move_left")
	await _steps(20)
	_check(GameState.integrity == 5 and GameState.memories_read.has("soglia_end"), "on the rhythm alone (%d/5)" % GameState.integrity)
	await _close_dialogue()

	DirAccess.remove_absolute(ProjectSettings.globalize_path(SAVE))
	print("\nRESULT: %s (%d failures)" % ["PASS" if fails == 0 else "FAIL", fails])
	get_tree().quit(1 if fails else 0)
