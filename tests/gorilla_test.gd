extends Node
## Plays the fight with the Kintsugi gorilla in the Recinto with simulated input:
## its lines as Elia comes near; blows glance off; the resin holds only fists
## already on the floor; far off, the leap and the charge, both ending there too; a pound's shockwave hurts on the floor and is jumped;
## then a driven fight (Elia kept from contact damage, which is not what is checked
## here): wait for a pound, jump the wave, glue the fists, strike until it lets
## go, again; the chest beat at half health, the shorter hold after it; beaten, it
## sits, gorilla_end plays, it leaves and stays gone.
## Run: godot --headless --audio-driver Dummy --path . res://tests/gorilla_test.tscn

const TILE := 16.0
const SAVE := "user://gorilla_test_save.json"

var main: Node
var p: Player
var g: Gorilla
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
	for a in ["move_left", "move_right", "jump", "attack", "resin", "interact"]:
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


func _face_gorilla() -> void:
	var dir := "move_left" if g.global_position.x < p.global_position.x else "move_right"
	if (g.global_position.x - p.global_position.x) * p.facing < 0.0:
		Input.action_press(dir)
		await _steps(1)
		Input.action_release(dir)


func _of(type: Variant) -> Array:
	return main.room.get_children().filter(func(n: Node) -> bool: return is_instance_of(n, type))


func _run() -> void:
	GameState.save_path = SAVE
	main = load("res://scenes/main.tscn").instantiate()
	main.show_title = false
	main.start_room = "recinto"
	add_child(main)
	await get_tree().create_timer(1.0).timeout
	p = main.player
	for ab in ["dash", "grapple", "resin"]:
		GameState.unlock(ab)
	GameState.memories_read["intro"] = true
	await _close_dialogue()
	g = _of(Gorilla)[0]

	print("== Meeting it")
	Input.action_press("move_left")
	var spoke: bool = await _until(func() -> bool: return get_tree().paused, 400)
	_release_all()
	_check(spoke and GameState.memories_read.has("gorilla_intro"), "coming near plays gorilla_intro")
	await _close_dialogue()
	var shut := _of(Shutter)
	shut.sort_custom(func(a: Node2D, b: Node2D) -> bool: return a.position.x > b.position.x)
	_check(shut.size() == 2, "a shutter drops in front of the door, the gate on the left stays shut (%d)" % shut.size())
	var walked := p.global_position.x
	p.global_position.x = shut[0].global_position.x - 24.0
	Input.action_press("move_right")
	await _steps(40)
	_release_all()
	_check(main.room.id == "recinto" and p.global_position.x < shut[0].global_position.x,
		"and Elia cannot walk out through it")
	p.global_position.x = walked

	print("== Blows and resin before a pound")
	p.invuln_t = 999.0
	await _until(func() -> bool: return g.state == Gorilla.State.WALK and g.is_on_floor(), 300)
	g._cool = 99.0  # hold its attacks while the sword and a drop are tried
	p.global_position = g.global_position + Vector2(26, Gorilla.HALF_H)
	await _steps(4)
	await _face_gorilla()
	GameState.overclock = 100.0
	GameState.set_overdrive(true)
	for i in 3:
		await _tap("attack", 16)
	_check(g.hp == Gorilla.HP, "blows glance off the gold seams (hp %d)" % g.hp)
	_check(GameState.overclock < 90.0, "and do not feed the Overdrive (%.0f)" % GameState.overclock)
	GameState.set_overdrive(false)
	GameState.overclock = 30.0
	p.resin_cd = 0.0
	await _tap("resin", 12)
	_check(g._glue_t <= 0.0, "a drop on it while it walks drips off")

	print("== The shockwave")
	p.invuln_t = 0.0
	p.global_position = g.global_position + Vector2(56, Gorilla.HALF_H)
	await _steps(4)
	g._cool = 0.0
	var hp := GameState.integrity
	await _until(func() -> bool: return GameState.integrity < hp, 240)
	_check(GameState.integrity < hp, "standing on the floor, the wave hurts (%d -> %d)" % [hp, GameState.integrity])
	p.invuln_t = 999.0  # out of its reach while it finishes the pound
	await _until(func() -> bool: return _of(Gorilla.Shockwave).is_empty() and g.state == Gorilla.State.WALK and g.is_on_floor(), 300)
	GameState.integrity = GameState.max_integrity
	GameState.integrity_changed.emit()
	p.invuln_t = 0.0
	p.global_position = g.global_position + Vector2(56, Gorilla.HALF_H)
	p.velocity = Vector2.ZERO
	await _steps(2)
	g._cool = 0.0
	hp = GameState.integrity
	await _until(func() -> bool: return g.state == Gorilla.State.RAISE, 120)
	await _until(func() -> bool: return g.state != Gorilla.State.RAISE, 120)
	Input.action_press("jump")
	await _steps(14)
	Input.action_release("jump")
	await _until(func() -> bool: return _of(Gorilla.Shockwave).is_empty(), 200)
	_check(GameState.integrity == hp,
		"jumped at the pound, the wave passes under (%d -> %d)" % [hp, GameState.integrity])

	print("== The leap in the Overdrive")
	p.invuln_t = 999.0
	await _until(func() -> bool: return g.state == Gorilla.State.WALK and g.is_on_floor(), 300)
	var ground := g.global_position.y
	var rise := 0.0
	GameState.overdrive = true
	g._leap(p)
	for i in 300:
		await _steps(1)
		rise = maxf(rise, ground - g.global_position.y)
		if g.state != Gorilla.State.LEAP:
			break
	GameState.overdrive = false
	_check(rise > 50.0 and rise < 70.0, "slowed down, it leaps no higher than usual (%.0f px)" % rise)
	await _until(func() -> bool: return _of(Gorilla.Shockwave).is_empty(), 300)

	print("== Far from it")
	const S := Gorilla.State
	var ready := func(x: float, gap: float, up: float, turn: int) -> void:
		await _until(func() -> bool: return g.state == S.WALK and g.is_on_floor(), 400)
		g.global_position.x = x
		g._cool = 99.0
		p.global_position = Vector2(x + gap, g.global_position.y + Gorilla.HALF_H - up)
		p.velocity = Vector2.ZERO
		await _steps(5)
		GameState.integrity = GameState.max_integrity
		p.invuln_t = 0.0
		g._turn = turn
		g._cool = 0.0
		await _until(func() -> bool: return g.state != S.WALK, 10)
	await ready.call(18.0 * TILE, 30.0, 0.0, 0)
	g._enter(S.WALK, 0.0)
	g._cool = 99.0
	hp = GameState.integrity
	await _steps(60)
	_check(GameState.integrity == hp, "on its feet, close by, its body does not hurt")
	await ready.call(18.0 * TILE, 110.0, 0.0, 0)
	_check(g.state == S.CROUCH, "far, it rocks back before the leap (%s)" % S.keys()[g.state])
	p.invuln_t = 999.0
	await _until(func() -> bool: return g.state in [S.RECOVER, S.WALK], 200)
	_check(g.state == S.RECOVER, "and its fists stay on the floor where it lands")
	g.glue()
	_check(g._glue_t > 0.0, "so the resin holds it there too")
	g._glue_t = 0.01
	await _steps(4)
	_check(g.state != S.RECOVER, "free again, it does not wait")
	await ready.call(18.0 * TILE, 110.0, 0.0, 1)
	_check(g.state == S.ROUSE, "then the roar before a charge (%s)" % S.keys()[g.state])
	hp = GameState.integrity
	await _until(func() -> bool: return g.state == S.RECOVER, 200)
	_check(GameState.integrity == hp - 1, "it runs him over once (%d -> %d)" % [hp, GameState.integrity])
	await ready.call(25.0 * TILE, 136.0, 48.0, 1)
	_check(g.state == S.CROUCH, "on a catwalk, it leaps up at him")
	g._enter(S.ROUSE, 0.0)
	hp = GameState.integrity
	await _until(func() -> bool: return g.state == S.RECOVER, 200)
	_check(GameState.integrity == hp, "a charge passes under it")
	await ready.call(8.0 * TILE, -76.0, 0.0, 1)
	p.invuln_t = 999.0
	g._enter(S.ROUSE, 0.0)
	await _until(func() -> bool: return g.state == S.RECOVER, 200)
	_check(g._state_t > Gorilla.RECOVER, "into a wall, it is stunned longer (%.1f s)" % g._state_t)
	g._angry = true
	await ready.call(18.0 * TILE, 56.0, 0.0, 0)
	p.invuln_t = 999.0
	var pounds := 1
	var left := g._state_t
	for i in 300:
		await _steps(1)
		if g.state != S.RAISE:
			break
		if g._state_t > left:  # the fists go up again
			pounds += 1
		left = g._state_t
	_check(pounds == 2 and g.state == S.RECOVER, "angry, it pounds twice before it opens (%d)" % pounds)
	g._angry = false
	await _until(func() -> bool: return _of(Gorilla.Shockwave).is_empty(), 300)

	print("== The fight")
	GameState.integrity = GameState.max_integrity
	GameState.integrity_changed.emit()
	GameState.overclock = 30.0
	var glued := 0
	var holds: Array[float] = []
	var roared := false
	var was_glued := false
	var prev := g.state
	for i in 6000:
		if not is_instance_valid(g) or g.state == Gorilla.State.BEATEN:
			break
		p.invuln_t = 1.0  # contact is not what this loop checks
		# Read the state change here, before any await: one can happen during it.
		var was := prev
		prev = g.state
		var dx := g.global_position.x - p.global_position.x
		roared = roared or g.state == Gorilla.State.ROAR
		if g._glue_t > 0.0:
			if not was_glued:
				glued += 1
				holds.append(g._glue_t)
			was_glued = true
			if absf(dx) > 30.0:
				Input.action_press("move_left" if dx < 0.0 else "move_right")
				await _steps(1)
				_release_all()
			else:
				await _face_gorilla()
				await _tap("attack", 6)
			continue
		was_glued = false
		if was == Gorilla.State.RAISE and prev == Gorilla.State.RECOVER:
			Input.action_press("jump")  # over the wave
			await _steps(12)
			Input.action_release("jump")
			await _until(func() -> bool: return p.is_on_floor(), 60)
			await _face_gorilla()
			p.resin_cd = 0.0
			await _tap("resin", 2)
		elif g.state == Gorilla.State.WALK:
			# Keep about a pound's reach away.
			var away := "move_right" if dx < 0.0 else "move_left"
			var room_left := p.global_position.x > 4 * TILE if away == "move_left" else p.global_position.x < 43 * TILE
			if absf(dx) < 40.0 and room_left:  # never back out through the door
				Input.action_press(away)
			elif absf(dx) > 64.0:
				Input.action_press("move_left" if dx < 0.0 else "move_right")
			await _steps(1)
			_release_all()
		else:
			await _steps(1)
	_release_all()
	_check(is_instance_valid(g) and g.state == Gorilla.State.BEATEN,
		"the gorilla is beaten (%d holds, hp %d)" % [glued, g.hp if is_instance_valid(g) else 0])
	_check(roared, "at half health it beats its chest")
	_check(holds.size() >= 2 and holds[-1] <= Gorilla.GLUE * 0.5 + 0.05 and holds[0] > Gorilla.GLUE * 0.9,
		"after that the resin holds half as long (%s)" % [holds])
	var poses := {}
	var said := false
	for i in 300:  # down a pose at a time, then its lines
		poses[g._down] = true
		if get_tree().paused:
			said = true
			break
		await _steps(1)
	_check(poses.size() == Gorilla.FALL.size() + 1, "it goes down a pose at a time (%s)" % [poses.keys()])
	_check(said and GameState.memories_read.has("gorilla_end"), "beaten, gorilla_end plays")
	await _close_dialogue()
	await _steps(60)
	_check(_of(Shutter).is_empty(), "beaten, the shutter goes up again")
	var gone: bool = await _until(func() -> bool: return not is_instance_valid(g), 900)
	_check(gone, "it walks out through the gate")
	main._load_room("recinto", "1", false)
	await _steps(5)
	_check(_of(Gorilla).is_empty(), "and stays gone")

	DirAccess.remove_absolute(ProjectSettings.globalize_path(SAVE))
	print("\nRESULT: %s (%d failures)" % ["PASS" if fails == 0 else "FAIL", fails])
	get_tree().quit(1 if fails else 0)
