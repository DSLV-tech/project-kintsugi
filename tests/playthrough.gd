extends Node
## A test run played by an autopilot, to be recorded: title, intro, then the
## Vasca, the Condotti, the Contenimento and the Officina with real input only,
## no teleports. Dialogue lines stay up long enough to be read. Nothing is saved.
## Check the route: godot --headless --audio-driver Dummy --path . res://tests/playthrough.tscn
## Record:          godot --path . --max-fps 60 --write-movie <out.avi> res://tests/playthrough.tscn
## Both must run at the clock's pace (no --fixed-fps in headless, --max-fps when
## recording): GameState.lock_input counts real milliseconds, and frames that run
## faster than that keep Elia locked after every bump.

const TILE := 16.0

var main: Node
var p: Player
var fails := 0
var _reading := false


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_run.call_deferred()


## Physics steps; any dialogue that opens meanwhile is read first.
func _steps(n: int) -> void:
	for i in n:
		await get_tree().physics_frame
		if not _reading and main and main.hud._dialog_open:
			await _read_dialogue()


func _wait(seconds: float) -> void:
	await get_tree().create_timer(seconds, true, false, false).timeout


func _tap(action: String, hold := 3) -> void:
	await get_tree().process_frame
	Input.action_press(action)
	await _steps(hold)
	Input.action_release(action)
	await _steps(2)


func _check(cond: bool, msg: String) -> void:
	print(("  ok   " if cond else "  FAIL ") + msg)
	if not cond:
		fails += 1


func _x() -> float:
	return p.global_position.x / TILE


func _at() -> String:
	return "(%.1f, %.1f)" % [p.global_position.x / TILE, p.global_position.y / TILE]


## Reads every line: waits for it to type out, leaves it up to be read, goes on.
func _read_dialogue() -> void:
	if _reading or not main.hud._dialog_open:
		return
	_reading = true
	print("  ...  dialogue: %s" % str(main.hud._lines[0]).left(70))
	for i in 60:
		if not main.hud._dialog_open:
			break
		var label: Label = main.hud.text_label
		while label.visible_characters < label.get_total_character_count():
			await get_tree().process_frame
		await _wait(0.9 + label.get_total_character_count() * 0.035)
		await _tap("interact")
	await _wait(0.3)
	_reading = false


## Walks until the feet are at tile x `tx`, then lets go.
func _walk_to(tx: float, timeout := 8.0) -> void:
	var dir := "move_right" if tx * TILE > p.global_position.x else "move_left"
	var s := 1.0 if dir == "move_right" else -1.0
	Input.action_press(dir)
	for i in int(timeout * 60):
		await _steps(1)
		if (tx * TILE - p.global_position.x) * s <= 6.0:
			break
	Input.action_release(dir)
	await _steps(12)


## Walks off through a door and waits for the next room to settle.
func _through_door(dir: String, room_id: String) -> void:
	Input.action_press(dir)
	for i in 600:
		await _steps(1)
		if GameState.current_room == room_id:
			break
	Input.action_release(dir)
	for i in 120:
		await _steps(1)
		if not main._busy and p.is_on_floor():
			break
	await _wait(0.6)
	_check(GameState.current_room == room_id, "into %s %s" % [room_id, _at()])


## One full jump, steering towards tile x `tx`: lets go of the direction early
## enough that air friction stops him there. Ends when he has landed.
func _hop(tx: float) -> void:
	Input.action_press("jump")
	var held := ""
	var left_floor := false
	for i in 240:
		var dx := tx * TILE - p.global_position.x
		var stop := p.velocity.x * p.velocity.x / (2.0 * Player.AIR_ACCEL) + 3.0
		var want := ""
		if absf(dx) > stop:
			want = "move_right" if dx > 0 else "move_left"
		if want != held:
			if held != "":
				Input.action_release(held)
			if want != "":
				Input.action_press(want)
			held = want
		await _steps(1)
		if not p.is_on_floor():
			left_floor = true
		elif left_floor:
			break
		if i == 24:
			Input.action_release("jump")
	Input.action_release("jump")
	if held != "":
		Input.action_release(held)
	await _steps(10)


## A running jump across a pit: jumps when the feet pass `edge`, keeps running.
func _leap(edge: float, land: float) -> void:
	var dir := "move_right" if land > edge else "move_left"
	var s := 1.0 if dir == "move_right" else -1.0
	Input.action_press(dir)
	var jumped := false
	for i in 400:
		await _steps(1)
		if not jumped and (p.global_position.x - edge * TILE) * s >= 0.0 and p.is_on_floor():
			Input.action_press("jump")
			jumped = true
		if jumped and (p.global_position.x - land * TILE) * s >= 0.0 and p.is_on_floor():
			break
	Input.action_release("jump")
	Input.action_release(dir)
	await _steps(12)


func _foes(type: Variant) -> Array:
	return main.room.get_children().filter(func(n: Node) -> bool: return is_instance_of(n, type))


## Closes in on the enemy and swings at it until it breaks.
func _fight(foe: Node2D, timeout := 12.0) -> void:
	var start := Time.get_ticks_msec()
	for i in int(timeout * 60):
		if not is_instance_valid(foe) or foe.is_queued_for_deletion():
			break
		var dx := foe.global_position.x - p.global_position.x
		var dir := "move_right" if dx > 0 else "move_left"
		var other := "move_left" if dx > 0 else "move_right"
		Input.action_release(other)
		if absf(dx) > 22.0:
			Input.action_press(dir)
			await _steps(1)
		else:
			Input.action_release(dir)
			if p.facing != (1 if dx > 0 else -1):
				Input.action_press(dir)
				await _steps(1)
				Input.action_release(dir)
			await _tap("attack")
			await _steps(14)
		if get_tree().paused:  # the first kill opens its lines
			break
	Input.action_release("move_left")
	Input.action_release("move_right")
	_check(not is_instance_valid(foe) or foe.is_queued_for_deletion(), "enemy broken (%.1fs)" % ((Time.get_ticks_msec() - start) / 1000.0))


func _run() -> void:
	GameState.save_path = "user://playthrough_save.json"
	main = load("res://scenes/main.tscn").instantiate()
	add_child(main)
	p = main.player
	await _wait(2.5)

	print("== Title")
	var title: Title = main.get_children().filter(func(n: Node) -> bool: return n is Title)[0]
	for i in 40:
		if title._word.whole():
			break
		await _wait(0.25)
	await _wait(1.5)
	await _tap("ui_accept")  # Riattiva
	print("== Intro")
	for i in 120:  # the intro card plays to the end by itself
		if GameState.current_room == "lab":
			break
		await _wait(0.25)
	for i in 80:
		if main.hud._dialog_open:
			break
		await _wait(0.1)
	await _read_dialogue()
	_check(GameState.current_room == "lab" and not get_tree().paused, "awake in the lab %s" % _at())

	print("== Vasca: the terminal")
	await _wait(0.5)
	await _walk_to(11.5)
	_check(p.interactable is Terminal, "terminal in reach")
	await _tap("interact")
	await _read_dialogue()
	await _wait(0.4)
	await _through_door("move_right", "ducts")

	print("== Condotti")
	await _leap(11.4, 16.5)
	_check(p.global_position.x > 16 * TILE, "over the first pit %s" % _at())
	var crawlers := _foes(Crawler)
	if crawlers.size() > 0:
		await _fight(crawlers[0])
	await _read_dialogue()
	await _walk_to(23.0)
	await _leap(25.4, 30.5)
	_check(p.global_position.x > 30 * TILE, "over the second pit %s" % _at())
	await _through_door("move_right", "contain")

	print("== Contenimento: over the central wall")
	await _walk_to(13.0)
	await _hop(16.5)   # catwalk row 16
	await _hop(12.0)   # catwalk row 13
	await _hop(16.5)   # catwalk row 10
	await _hop(21.5)   # top of the wall
	_check(p.global_position.y <= 8 * TILE + 1.0, "on top of the wall %s" % _at())
	await _hop(25.5)   # catwalk row 10, right
	await _hop(29.0)   # catwalk row 13, right
	await _hop(30.5)   # down to the floor
	for c in _foes(Crawler):
		if c.global_position.x < 36 * TILE:
			await _fight(c)
	await _read_dialogue()
	await _walk_to(34.5)
	await _leap(35.4, 41.0)
	_check(p.global_position.x > 40 * TILE, "over the pit %s" % _at())
	for c in _foes(Crawler):
		await _fight(c)
	await _read_dialogue()
	await _through_door("move_right", "workshop")

	print("== Officina: the graft")
	await _walk_to(21.0)
	await _hop(25.5)
	await _walk_to(26.3)
	_check(p.interactable is Altar, "altar in reach %s" % _at())
	await _tap("interact")
	await _read_dialogue()
	_check(GameState.has_ability("dash"), "dash unlocked")
	await _wait(0.6)
	await _walk_to(30.0)
	Input.action_press("move_right")
	await _steps(4)
	await _tap("dash")
	await _steps(30)
	Input.action_release("move_right")
	_check(p.global_position.x > 33 * TILE, "dashed through the arc barrier %s" % _at())
	await _walk_to(36.0)
	await _read_dialogue()
	await _wait(2.0)

	print("\nRESULT: %s (%d failures), integrity %d" % ["PASS" if fails == 0 else "FAIL", fails, GameState.integrity])
	DirAccess.remove_absolute(ProjectSettings.globalize_path(GameState.save_path))
	get_tree().quit(1 if fails else 0)
