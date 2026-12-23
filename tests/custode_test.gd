extends Node
## Plays the fight with the Custode Primario in the Archivio Clinico with simulated
## input: its lines and the shutters as Elia comes near; the swoop hurts Elia
## standing, and the dash goes through it unharmed; the slam's sparks hurt on the
## floor nearby; blows land while it lies dazed; quicker at half health; beaten, it
## falls, custode_end plays, the doors open, and it is gone when the room reloads.
## Run: godot --headless --audio-driver Dummy --path . res://tests/custode_test.tscn

const TILE := 16.0
const SAVE := "user://custode_test_save.json"

var main: Node
var p: Player
var c: Custode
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
	for a in ["move_left", "move_right", "jump", "attack", "dash", "interact"]:
		Input.action_release(a)


func _tap(action: String, wait := 2) -> void:
	Input.action_press(action)
	await _steps(2)
	Input.action_release(action)
	await _steps(wait)


func _close_dialogue() -> void:
	for i in 40:
		if not get_tree().paused:
			break
		await _tap("interact", 3)
	await _until(func() -> bool: return not GameState.input_locked(), 120)


func _until(cond: Callable, limit: int) -> bool:
	for i in limit:
		if cond.call():
			return true
		await _steps(1)
	return cond.call()


func _of(type: Variant) -> Array:
	return main.room.get_children().filter(func(n: Node) -> bool: return is_instance_of(n, type))


func _heal() -> void:
	GameState.integrity = GameState.max_integrity
	GameState.integrity_changed.emit()
	p.invuln_t = 0.0


## Puts Elia on the floor at tile column `x`, still.
func _stand(x: float) -> void:
	p.global_position = Vector2(x * TILE, 21 * TILE)
	p.velocity = Vector2.ZERO
	await _steps(3)


func _run() -> void:
	GameState.save_path = SAVE
	main = load("res://scenes/main.tscn").instantiate()
	main.show_title = false
	main.start_room = "archive"
	add_child(main)
	p = main.player
	p.global_position = Vector2(37 * TILE, 21 * TILE)  # by the door, as when coming in from the lab
	await get_tree().create_timer(1.0).timeout
	GameState.unlock("dash")
	for beat in ["intro", "archive_file"]:
		GameState.memories_read[beat] = true
	await _close_dialogue()
	var found := _of(Custode)
	_check(found.size() == 1, "the Custode hovers in the Archive")
	if found.is_empty():
		_finish()
		return
	c = found[0]

	print("== Meeting it")
	await _stand(36)
	Input.action_press("move_left")
	var spoke: bool = await _until(func() -> bool: return get_tree().paused, 400)
	_release_all()
	_check(spoke and GameState.memories_read.has("custode_intro"), "coming near plays custode_intro")
	await _close_dialogue()
	_check(_of(Shutter).size() == 2, "shutters drop in front of both doors (%d)" % _of(Shutter).size())

	print("== The swoop")
	c._turn = 0  # next attack: the swoop
	c._cool = 0.0
	await _stand(c.global_position.x / TILE + 8.0)
	_heal()
	var hp := GameState.integrity
	await _until(func() -> bool: return GameState.integrity < hp or c.state == Custode.State.PULLUP, 300)
	_check(GameState.integrity < hp, "standing in its way, the swoop hurts (%d -> %d)" % [hp, GameState.integrity])
	await _until(func() -> bool: return c.state == Custode.State.HOVER, 200)
	await _steps(30)
	c._turn = 0
	c._cool = 0.0
	var side := 1.0 if p.global_position.x > c.global_position.x else -1.0
	await _stand(clampf(c.global_position.x / TILE + side * 9.0, 4.0, 35.0))
	_heal()
	hp = GameState.integrity
	await _until(func() -> bool: return c.state == Custode.State.SWOOP, 200)
	# Faces it, then dashes into it once it is close.
	var toward := "move_left" if c.global_position.x < p.global_position.x else "move_right"
	Input.action_press(toward)
	await _steps(1)
	Input.action_release(toward)
	await _until(func() -> bool: return absf(c.global_position.x - p.global_position.x) < 60.0, 120)
	await _tap("dash", 1)
	var passed: bool = await _until(func() -> bool: return c.state == Custode.State.PULLUP, 120)
	_check(passed and GameState.integrity == hp, "dashing through the swoop, Elia takes nothing (%d -> %d)" % [hp, GameState.integrity])

	print("== The slam")
	await _until(func() -> bool: return c.state == Custode.State.HOVER, 200)
	c._turn = 1  # next attack: the slam
	c._cool = 0.0
	_heal()
	hp = GameState.integrity
	await _until(func() -> bool: return c.state == Custode.State.RAISE, 120)
	await _stand(c.global_position.x / TILE)
	await _until(func() -> bool: return c.state == Custode.State.DAZED, 200)
	await _steps(2)
	_check(GameState.integrity < hp, "under it on the floor, the slam hurts (%d -> %d)" % [hp, GameState.integrity])
	_check(absf(c.global_position.y + Custode.ART_FEET - 21 * TILE) < 1.0, "it lies on the floor, dazed")

	print("== Blows while it is dazed")
	await _until(func() -> bool: return not GameState.input_locked(), 60)
	_heal()
	hp = GameState.integrity
	var before := c.hp
	await _stand(c.global_position.x / TILE + 1.6)
	Input.action_press("move_left")
	await _steps(1)
	Input.action_release("move_left")
	await _tap("attack", 16)
	_check(c.hp < before, "a blow lands on it dazed (%d -> %d)" % [before, c.hp])
	_check(GameState.integrity == hp, "and its body does not hurt, up against it")

	print("== What it picks, and where it drops")
	const S := Custode.State
	p.invuln_t = 999.0
	var next := func(x: float, y: float, turn: int) -> void:
		await _until(func() -> bool: return c.state == S.HOVER, 400)
		c._cool = 99.0
		p.global_position = Vector2(x, y) * TILE
		p.velocity = Vector2.ZERO
		await _steps(6)
		c._turn = turn
		c._cool = 0.0
		await _until(func() -> bool: return c.state != S.HOVER, 10)
	await next.call(6.0, 17.0, 0)
	_check(c.state == S.RAISE, "Elia on a catwalk: the slam, whatever the turn (%s)" % S.keys()[c.state])
	await next.call(28.0, 21.0, 1)
	await _until(func() -> bool: return c._state_t < Custode.LOCK - 0.02, 100)
	var over := c.global_position.x
	await _stand(33)
	await _until(func() -> bool: return c.state == S.DAZED, 100)
	_check(absf(c.global_position.x - over) < 1.0, "at the end of the tell it no longer follows him")
	await next.call(17.0, 15.0, 1)
	for i in 200:
		p.global_position = Vector2(17.5, 15.0) * TILE  # held over the pit
		p.velocity = Vector2.ZERO
		await _steps(1)
		if c.state == S.DAZED:
			break
	var under: Array = [-20.0, 0.0, 20.0].map(func(d: float) -> String:
		return main.room.tile_at_world(Vector2(c.global_position.x + d, 21.5 * TILE)))
	_check(c.state == S.DAZED and under == ["#", "#", "#"], "over the pit, it drops beside the spikes (%s)" % [under])
	await _stand(30)
	await _until(func() -> bool: return c.state == S.HOVER, 300)
	c._cool = 99.0
	c.hit(1, p.global_position)
	await _steps(2)
	_check(c.state != S.HOVER, "struck while it hovers, it answers at once")

	print("== Half health, then beaten")
	c.hit(c.hp - Custode.HP / 2, p.global_position)
	_check(c._angry, "at half health it turns quicker")
	await next.call(30.0, 21.0, 0)
	var swoops := 0
	var was := c.state
	for i in 500:
		await _steps(1)
		if c.state == S.SWOOP and was != S.SWOOP:
			swoops += 1
		was = c.state
		if was == S.PULLUP:
			break
	_check(swoops == 2, "and its swoop comes back once (%d)" % swoops)
	c.hit(99, p.global_position)
	await _until(func() -> bool: return get_tree().paused, 120)
	_check(GameState.memories_read.has("custode_end"), "beaten, custode_end plays")
	await _close_dialogue()
	var down: bool = await _until(func() -> bool: return c.global_position.y >= 21 * TILE - Custode.ART_FEET - 0.5, 200)
	_check(down, "it falls to the floor and stays there")
	GameState.overclock = 0.0
	await _stand(c.global_position.x / TILE + 1.6)
	Input.action_press("move_left")
	await _steps(1)
	Input.action_release("move_left")
	await _tap("attack", 16)
	_check(GameState.overclock < 5.0, "a blow on the wreck lands on nothing: no Overclock from it (%.1f)" % GameState.overclock)
	await _steps(30)
	_check(_of(Shutter).all(func(s: Shutter) -> bool: return not s.shut) or _of(Shutter).is_empty(), "the doors open again")
	main._load_room("archive", "5", false)
	await _steps(10)
	_check(_of(Custode).is_empty(), "it is gone for good when the room reloads")
	_finish()


func _finish() -> void:
	_release_all()
	print("RESULT: %s (%d failures)" % ["PASS" if fails == 0 else "FAIL", fails])
	DirAccess.remove_absolute(ProjectSettings.globalize_path(SAVE))
	get_tree().quit(1 if fails else 0)
