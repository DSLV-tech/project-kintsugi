extends Node
## Chiodo's own errands in the rooms of Acts III and IV: lying down by the first bed
## of the Corsia, barking at the armoured glass and keeping off the polished floor in
## the Settori, sniffing Brando's charge, standing between Elia and Brando in the lift.
## Run: godot --headless --audio-driver Dummy --path . res://tests/chiodo_atto4_test.tscn

const SAVE := "user://chiodo_atto4_test_save.json"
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


func _run() -> void:
	GameState.save_path = SAVE
	for a in ["dash", "grapple", "resin", "chisel", "chorus"]:
		GameState.unlock(a)
	for k in RoomsData.DIALOGUES.keys():
		if k not in ["brando_meet"]:
			GameState.memories_read[k] = true
	main = load("res://scenes/main.tscn").instantiate()
	main.show_title = false
	main.start_room = "atrio_bianco"
	add_child(main)
	await _steps(60)
	p = main.player
	GameState.integrity = 5

	GameState.max_integrity = 99
	GameState.integrity = 99

	print("== Corsia: beside the first bed")
	await _room("corsia")
	var lay := await _until(func() -> bool: return _dog()._doing == "lie", 200)
	_check(lay and absf(_dog().global_position.x - 530.0) < 8.0, "he lies down by the first bed")
	await _clear()
	await _put(300.0)
	_check(await _until(func() -> bool: return _dog()._doing == "" and _dog().global_position.x < 345.0, 200), "and gets up when Elia goes on")

	print("== Settori: the glass and the polished floor")
	await _room("settori")
	await _clear()
	_check(await _until(func() -> bool: return _dog()._doing == "bark", 200), "he barks at the armoured glass")
	_check(await _until(func() -> bool: return _dog()._barks >= Chiodo.BARKS and _dog()._doing == "", 300), "three times, then he follows")
	await _put(420.0)
	await _until(func() -> bool: return absf(_dog().global_position.x - 446.0) < 8.0, 200)
	Input.action_press("move_left")
	await _until(func() -> bool: return p.global_position.x < 370.0, 100)
	Input.action_release("move_left")
	var on := 0
	var wary := false
	for i in 150:
		await _steps(1)
		wary = wary or _dog()._doing == "wary"
		on += int(_on_polish())
	_check(wary and on == 0 and _dog().global_position.x > 400.0, "Elia on it: he waits at the edge (x %.0f)" % _dog().global_position.x)
	Input.action_press("move_left")
	await _until(func() -> bool: return p.global_position.x < 250.0, 150)
	Input.action_release("move_left")
	for i in 150:
		await _steps(1)
		on += int(_on_polish())
	_check(on == 0 and _dog().global_position.x < 336.0, "Elia past it: he jumps over (x %.0f)" % _dog().global_position.x)
	_dog().global_position = Vector2(370, FLOOR)
	await _steps(3)
	_check(_dog()._yelp > 0.0, "set down on it he yelps")
	_check(await _until(func() -> bool: return _dog().is_on_floor() and not _on_polish(), 90), "and is off it at once")

	print("== Avamposto: Brando's charges")
	await _room("avamposto", "2")
	await _clear()
	await _put(300.0)
	_check(await _until(func() -> bool: return _dog()._doing == "sniff", 300), "he sniffs the charge")

	print("== Ascensore: between Elia and Brando")
	GameState.memories_read.erase("brando_meet")
	await main._load_room("ascensore", "1", true)  # as through a door: the beat after the fade
	_check(get_tree().paused, "brando_meet plays")
	var stood := await _until(func() -> bool: return _dog()._doing == "sit", 200)
	_check(stood and get_tree().paused and _dog().global_position.x < p.global_position.x - 30.0 and _dog().dir < 0.0,
		"during it he steps before Elia (dog %.0f, Elia %.0f)" % [_dog().global_position.x, p.global_position.x])
	await _close_dialogue()
	await _steps(3)
	_check(_dog().process_mode == Node.PROCESS_MODE_INHERIT, "then he pauses with the game again")

	DirAccess.remove_absolute(ProjectSettings.globalize_path(SAVE))
	print("\nRESULT: %s (%d failures)" % ["PASS" if fails == 0 else "FAIL", fails])
	get_tree().quit(1 if fails else 0)


func _on_polish() -> bool:
	var d := _dog()
	return d.is_on_floor() and d.global_position.x > 336.0 and d.global_position.x < 400.0


func _clear() -> void:
	for n in main.room.get_children():
		if n is Enemy:
			n.queue_free()
	await _steps(2)
