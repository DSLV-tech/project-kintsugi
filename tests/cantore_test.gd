extends Node
## Plays the Quadro Generale, the Centralino's boss, with simulated input and a few
## direct calls: coming close plays cantore_intro and shuts the door; hung on its
## cables it takes no blow; a column of current hurts where Elia stands; a tap
## leaves a cable whole, the charged strike cuts it; four cut wake the Cantore
## (cantore_wake), which sinks within a jump's reach. Then: a high mouth passes
## over Elia standing, a low one hits; the latency wave does no harm but makes
## left/right late; a jump attack lands; beaten, cantore_end plays, the door opens,
## and it is not there when the room is built again.
## Run: godot --headless --audio-driver Dummy --path . res://tests/cantore_test.tscn

const SAVE := "user://cantore_test_save.json"

var main: Node
var p: Player
var fails := 0


func _ready() -> void:
	_run.call_deferred()


func _check(cond: bool, msg: String) -> void:
	print(("  ok   " if cond else "  FAIL ") + msg)
	if not cond:
		fails += 1


func _steps(n: int) -> void:
	for i in n:
		await get_tree().physics_frame


func _tap(action: String, hold := 2) -> void:
	Input.action_press(action)
	await _steps(hold)
	Input.action_release(action)
	await _steps(1)


func _place(at: Vector2, facing := 1) -> void:
	p.global_position = at
	p.velocity = Vector2.ZERO
	p.facing = facing
	await _steps(6)


func _close_dialogue() -> void:
	for i in 40:
		if not get_tree().paused:
			break
		await _tap("interact")
		await _steps(3)
	await _until(func() -> bool: return not GameState.input_locked(), 120)


func _until(cond: Callable, limit: int) -> bool:
	for i in limit:
		if cond.call():
			return true
		await _steps(1)
	return cond.call()


func _of(type: Variant) -> Array:
	return main.room.get_children().filter(func(n: Node) -> bool: return is_instance_of(n, type))


func _boss() -> Cantore:
	var b := _of(Cantore)
	return b[0] if b else null


func _clear_song() -> void:
	for n in get_tree().get_nodes_in_group("cantore_song") + get_tree().get_nodes_in_group("cantore_column"):
		n.free()


func _run() -> void:
	GameState.save_path = SAVE
	GameState.memories_read["intro"] = true
	GameState.unlock("chisel")
	main = load("res://scenes/main.tscn").instantiate()
	main.show_title = false
	main.start_room = "quadro"
	add_child(main)
	await get_tree().create_timer(1.0).timeout
	await _close_dialogue()
	p = main.player
	GameState.max_integrity = 99
	GameState.integrity = 99
	var c := _boss()
	_check(c != null and c.state == Cantore.State.WAIT, "the Quadro Generale holds the Centralino, waiting")
	var fl := c.floor_y

	print("== Phase 1: il Centralino")
	await _place(Vector2(c.global_position.x + 150.0, fl - 1.0), -1)
	await _until(func() -> bool: return get_tree().paused, 60)
	_check(GameState.memories_read.has("cantore_intro"), "coming close plays cantore_intro")
	await _close_dialogue()
	_check(c.state == Cantore.State.WIRED and not main.room._shutters.is_empty() and c.boss_active(),
		"it is wired, the door is shut and the boss bar shows")
	var lamps := {}
	for i in 60:
		for cable in c._cables:
			lamps[c._lamp(cable)] = true
		await _steps(1)
	_check(lamps.size() == 2 and lamps.has(0) and lamps.has(1), "every socket blinks between its two painted frames (%s)" % [lamps.keys()])
	c.hit(3, p.global_position)
	_check(c.hp == Cantore.HP, "hung on its cables it takes no blow")
	var hp0 := GameState.integrity
	p.invuln_t = 0.0
	await _until(func() -> bool: return GameState.integrity < hp0, 240)
	_check(GameState.integrity < hp0, "a column of current comes down where Elia stands")
	_clear_song()
	c._act_t = 99.0
	for up in [0.0, 30.0]:
		var col := Cantore.Column.new()
		col.top = c.global_position.y + 16.0
		col.global_position = Vector2(c._home.x + 100.0, fl)
		main.room.add_child(col)
		p.invuln_t = 0.0
		hp0 = GameState.integrity
		while is_instance_valid(col):
			p.global_position = Vector2(c._home.x + 100.0, fl - up)
			p.velocity = Vector2.ZERO
			await _steps(1)
		_check((GameState.integrity < hp0) == (up == 0.0), "the arc hurts at its foot only (%.0f px up)" % up)

	var sock: Vector2 = c._cables[0].global_position
	await _place(Vector2(sock.x - 20.0, fl - 1.0), 1)
	await _tap("attack", 4)
	await _steps(12)
	_check(not c._cables[0].cut, "a tap leaves a cable whole")
	for i in 4:
		_clear_song()
		c._act_t = 99.0  # no column while charging: a blow would cancel it
		sock = c._cables[i].global_position
		await _place(Vector2(sock.x - 20.0, fl - 1.0), 1)
		await _tap("attack", int(Player.CHARGE_TIME * 60.0) + 4)
		await _steps(10)
		_check(c._cables[i].cut, "the charged strike cuts cable %d" % (i + 1))
	await _until(func() -> bool: return get_tree().paused, 30)
	_check(GameState.memories_read.has("cantore_wake") and c.TITLE == Cantore.TITLES[1], "four cut: cantore_wake, and the bar says il Cantore del Coro")
	await _close_dialogue()
	await _until(func() -> bool: return c.state == Cantore.State.SING, 200)
	_check(c.state == Cantore.State.SING and absf(fl - c.global_position.y - Cantore.SING_UP) < 8.0,
		"it sinks to %.0f px above the floor, within a jump" % (fl - c.global_position.y))

	print("== Phase 2: il Cantore del Coro")
	c._act_t = 999.0  # it sings nothing during the checks below
	_clear_song()
	await _place(Vector2(c._home.x + 120.0, fl - 1.0), -1)
	for high in [true, false]:
		p.invuln_t = 0.0
		hp0 = GameState.integrity
		var ph := Cantore.Mouth.new()
		ph.high = high
		ph.dir = 1.0
		ph.global_position = Vector2(p.global_position.x - 70.0, fl - (Cantore.Mouth.HIGH_Y if high else Cantore.Mouth.LOW_Y))
		main.room.add_child(ph)
		await _steps(90)
		if high:
			_check(GameState.integrity == hp0, "a high mouth passes over Elia standing")
		else:
			_check(GameState.integrity < hp0, "a low mouth hits him")
	_clear_song()
	await _place(Vector2(c._home.x + 120.0, fl - 1.0), -1)
	p.invuln_t = 0.0
	hp0 = GameState.integrity
	var w := Cantore.LatencyWave.new()
	w.dir = 1.0
	w.global_position = Vector2(p.global_position.x - 40.0, fl)
	main.room.add_child(w)
	await _steps(30)
	_check(GameState.integrity == hp0 and p.lag_t > 0.0, "the latency wave does no harm, but the controls lag")
	Input.action_press("move_right")
	await _steps(10)
	var late := absf(p.velocity.x) < 1.0
	await _steps(14)
	var moving := p.velocity.x > 1.0
	Input.action_release("move_right")
	_check(late and moving, "right comes late, then arrives")
	p.lag_t = 0.0
	_clear_song()

	p.dead = true
	w = Cantore.LatencyWave.new()
	w.global_position = Vector2(p.global_position.x - 20.0, fl)
	main.room.add_child(w)
	await _steps(20)
	p.dead = false
	_check(p.lag_t <= 0.0, "a wave over Elia dead leaves no lag for when he wakes")
	p.lag()
	p.revive()
	_check(p.lag_t <= 0.0, "nor does one that caught him before he fell")
	_clear_song()

	GameState.overdrive = true
	c._tell_t = 0.4
	await _steps(30)
	GameState.overdrive = false
	_check(c._tell_t > 0.1, "in the Overdrive it draws breath as slowly as the mouth opens (%.2f s left)" % c._tell_t)

	var hp1 := c.hp
	await _place(Vector2(c.global_position.x - 36.0, fl - 1.0), 1)
	p.global_position.x = c.global_position.x - 36.0  # it sways: line up again, from the side (under it, its body hurts)
	await _tap("jump", 8)
	await _steps(6)
	await _tap("attack", 2)
	await _steps(10)
	_check(c.hp < hp1, "a jump attack from the side lands (%d -> %d)" % [hp1, c.hp])
	c.hp = 1
	c.hit(1, p.global_position)
	_check(c._flash == 0.0, "beaten, no white flash is left for the dialogue to freeze")
	await _until(func() -> bool: return get_tree().paused, 30)
	_check(GameState.memories_read.has("cantore_end") and c.state == Cantore.State.BEATEN and not c.boss_active(),
		"beaten: cantore_end plays, the bar goes")
	await _close_dialogue()
	await _steps(30)
	_check(main.room._shutters.is_empty(), "the door opens again")
	_check(absf(c.global_position.y - (fl - Cantore.REST_UP)) < 2.0, "it lies dark on the floor")

	main._load_room("quadro", "1", false)
	await _steps(4)
	_check(_boss() == null, "built again, the room has no Cantore")

	DirAccess.remove_absolute(ProjectSettings.globalize_path(SAVE))
	print("\nRESULT: %s (%d failures)" % ["PASS" if fails == 0 else "FAIL", fails])
	get_tree().quit(1 if fails else 0)
