extends Node
## Plays the Filo d'oro prototype rooms with simulated input: each crossing over the
## electrified fluid, a ring caught in mid-air, the climb to the high ledge, and
## that the first pit cannot be crossed without the wire; then, in "prova_lotta",
## the wire against enemies: a plate torn off, a drone pulled down, one shorted;
## and the doors between the three prototype rooms.
## Run: godot --headless --path . res://tests/grapple_test.tscn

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
	for a in ["move_left", "move_right", "move_up", "move_down", "jump", "grapple", "dash", "attack"]:
		Input.action_release(a)


func _place(at: Vector2) -> void:
	_release_all()
	p.global_position = at
	p.velocity = Vector2.ZERO
	p._release(false)
	p._flung = false
	await _steps(10)


## Runs towards `dir`, catching every ring ahead and letting go once `release_past`
## px past it on the way up (about 40° with the rope at rest), with the key or with
## a jump; passes when standing on ground with top `goal_y` and x in `goal_x`,
## never having touched the fluid.
func _cross(name: String, start: Vector2, dir: String, goal_x: Vector2, goal_y: float,
		release_past := 40.0, by_jump := false) -> void:
	await _place(start)
	var s := 1.0 if dir == "move_right" else -1.0
	var hp := GameState.integrity
	var catches := 0
	var since_press := 99
	var landed := false
	Input.action_press(dir)
	for i in 400:
		await _steps(1)
		since_press += 1
		if p.anchor:
			var past := (p.global_position.x - p.anchor.global_position.x) * s
			if past > release_past and p.velocity.y < 0.0:
				if by_jump:
					Input.action_press("jump")  # jumping lets go of the wire by itself
				else:
					Input.action_release("grapple")
		elif Input.is_action_pressed("jump"):
			Input.action_release("jump")
		elif Input.is_action_pressed("grapple"):
			# A press made here reaches the player one physics step later: hold it
			# that long, then let go so the next ring gets a fresh press.
			if since_press > 2:
				Input.action_release("grapple")
		elif p._target and (p._target.global_position.x - p.global_position.x) * s > 8.0 \
				and (p._target.global_position.x - (goal_x.x if s > 0.0 else goal_x.y)) * s < 0.0:
			Input.action_press("grapple")
			since_press = 0
			catches += 1
		if p.is_on_floor() and absf(p.global_position.y - goal_y) < 1.0 \
				and p.global_position.x >= goal_x.x and p.global_position.x <= goal_x.y:
			landed = true
			break
	_release_all()
	_check(landed and GameState.integrity == hp,
		"%s: crossed with %d catches (at %s, integrity %d/%d)" % [name, catches, (p.global_position / TILE).snapped(Vector2(0.1, 0.1)), GameState.integrity, hp])


func _run() -> void:
	main = load("res://scenes/main.tscn").instantiate()
	main.show_title = false
	main.start_room = "prova_filo"
	add_child(main)
	await get_tree().create_timer(1.0).timeout
	p = main.player
	GameState.unlock("dash")

	print("== Without the graft")
	await _place(Vector2(11.4 * TILE, 12 * TILE))
	Input.action_press("grapple")
	await _steps(4)
	_check(p.anchor == null and p._target == null, "no wire before the graft")
	_release_all()
	# Best effort without the wire: run, jump at the edge, dash at the top.
	var hp := GameState.integrity
	await _place(Vector2(5 * TILE, 12 * TILE))
	Input.action_press("move_right")
	for i in 200:
		await _steps(1)
		if p.global_position.x > 11.5 * TILE and p.is_on_floor() and not Input.is_action_pressed("jump"):
			Input.action_press("jump")
		if Input.is_action_pressed("jump") and p.velocity.y > -20.0 and p.can_air_dash and not p.is_on_floor():
			Input.action_press("dash")
		if GameState.integrity < hp or (p.is_on_floor() and p.global_position.x > 22 * TILE):
			break
	_release_all()
	_check(GameState.integrity < hp, "the first pit needs the wire: jump and dash fall short (x=%.1f)" % (p.global_position.x / TILE))
	GameState.integrity = GameState.max_integrity
	await _steps(70)  # invulnerability and the respawn lock wear off

	GameState.unlock("grapple")
	print("== Filo d'oro")
	await _place(Vector2(11.4 * TILE, 12 * TILE))
	_check(p._target is Anchor and p._target.get("targeted"), "a ring in reach is marked")
	await _cross("first pit", Vector2(11.4 * TILE, 12 * TILE), "move_right", Vector2(22, 29.9) * TILE, 12 * TILE)
	await _cross("two rings in a row", Vector2(29.4 * TILE, 12 * TILE), "move_right", Vector2(46, 51.9) * TILE, 12 * TILE)
	await _cross("back across the first pit", Vector2(22.6 * TILE, 12 * TILE), "move_left", Vector2(1, 11.9) * TILE, 12 * TILE)
	# Letting go with a jump adds lift: it works from the bottom of the swing too.
	await _cross("first pit, jump off at the bottom", Vector2(11.4 * TILE, 12 * TILE), "move_right", Vector2(22, 29.9) * TILE, 12 * TILE, 0.0, true)

	print("== Climbing the wire")
	await _place(Vector2(49 * TILE, 12 * TILE))
	Input.action_press("grapple")
	await _steps(3)
	_check(p.anchor != null, "catches the ring under the ceiling")
	Input.action_press("move_up")
	await _steps(90)
	_check(p.rope_len <= Player.ROPE_MIN + 0.5, "up climbs the wire (rope %.0f px)" % p.rope_len)
	Input.action_release("move_up")
	Input.action_press("move_right")
	Input.action_press("jump")
	await _steps(2)
	_check(p.anchor == null, "jump lets go of the wire")
	await _steps(60)
	_release_all()
	await _steps(20)
	_check(p.is_on_floor() and absf(p.global_position.y - 6 * TILE) < 1.0,
		"jump off the top of the wire reaches the high ledge (y=%.0f)" % p.global_position.y)

	Input.action_press("move_right")
	for i in 240:
		await _steps(1)
		if main.room.id == "prova_lotta":
			break
	_release_all()
	await get_tree().create_timer(0.6).timeout  # the fade
	_check(main.room.id == "prova_lotta" and p.global_position.x < 3 * TILE,
		"the high ledge's door leads to prova_lotta (x=%.1f)" % (p.global_position.x / TILE))

	await _fight()

	print("\nRESULT: %s (%d failures)" % ["PASS" if fails == 0 else "FAIL", fails])
	get_tree().quit(1 if fails else 0)


## One tap of `action`, then long enough for the attack cooldown to pass.
func _tap(action: String, wait := 20) -> void:
	Input.action_press(action)
	await _steps(2)
	Input.action_release(action)
	await _steps(wait)


func _fight() -> void:
	print("== Filo d'oro in combattimento")
	await main._load_room("prova_lotta", "P", false)
	await _steps(5)
	var drones: Array[Drone] = []
	var rejects: Array[Crawler] = []
	for n in main.room.get_children():
		if n is Drone:
			drones.append(n)
		elif n is Crawler:
			rejects.append(n)
	drones.sort_custom(func(a: Node2D, b: Node2D) -> bool: return a.position.x < b.position.x)
	_check(drones.size() == 2 and rejects.size() == 2 and rejects.all(func(r: Crawler) -> bool: return r.armored),
		"prova_lotta: two drones, two armoured rejects")
	if drones.size() != 2 or rejects.size() != 2:
		return
	# Deterministic: the rejects stand still, the drones never fire.
	for r in rejects:
		r.set_physics_process(false)
	for d in drones:
		d._cool = 999.0

	var r := rejects[0] if rejects[0].position.x < rejects[1].position.x else rejects[1]
	await _place(r.global_position + Vector2(-22, Crawler.HALF_H))
	p.facing = 1
	await _steps(2)
	GameState.overclock = 50.0  # over PASSIVE_CAP: only blows can raise it
	await _tap("attack")
	_check(r.hp == 3, "a blow glances off the plate (hp %d)" % r.hp)
	_check(GameState.overclock == 50.0, "and gives no Overclock (%.0f)" % GameState.overclock)
	_check(p._target == r, "the wire aims at the armoured reject")
	await _tap("grapple")
	_check(not r.armored, "the wire tears the plate off")
	await _tap("attack")
	_check(r.hp == 2, "without the plate a blow lands (hp %d)" % r.hp)
	_check(GameState.overclock > 50.0, "and charges the Overclock (%.0f)" % GameState.overclock)
	_check(p._target != r, "a reject without its plate is no target")

	var d := drones[0]
	await _place(Vector2(d.global_position.x - 70, 12 * TILE))
	await _steps(10)
	_check(p._target == d, "the wire aims at the drone")
	await _tap("grapple", 2)
	_check(d.stunned, "the wire pulls the drone down")
	for i in 120:
		if d._crashed:
			break
		await _steps(1)
	_check(d._crashed and d.is_on_floor() and d.hp == 1,
		"it crashes on the floor and takes one damage (hp %d, y %.1f)" % [d.hp, d.global_position.y / TILE])
	_check(p._target != d, "a downed drone is no target")
	var frags := GameState.fragments
	await _place(d.global_position + Vector2(-16, 6))
	p.facing = 1
	await _tap("attack")
	_check(not is_instance_valid(d) and GameState.fragments == frags + 4, "one blow on the ground finishes it")

	d = drones[1]
	d.global_position = Vector2(37 * TILE, 8 * TILE)
	await _place(Vector2(33 * TILE, 12 * TILE))
	p.facing = 1
	await _steps(2)
	_check(p._target == d, "the wire aims at the second drone")
	await _tap("grapple", 2)
	for i in 120:
		if d._crashed:
			break
		await _steps(1)
	var floor_y := d.global_position.y
	await _steps(int(Drone.STUN_TIME * 60.0) + 40)
	_check(not d.stunned and d.global_position.y < floor_y - 8.0,
		"left alone it lifts off again (%.0f px up)" % (floor_y - d.global_position.y))

	d._cool = 999.0
	d.global_position = Vector2(26 * TILE, 8 * TILE)
	await _place(Vector2(31 * TILE, 12 * TILE))
	p.facing = -1
	await _steps(2)
	frags = GameState.fragments
	await _tap("grapple", 2)
	for i in 120:
		if d.broken:
			break
		await _steps(1)
	_check(d.broken and GameState.fragments == frags + 4, "pulled into the electrified fluid it shorts out and lies broken")

	await _place(Vector2(44 * TILE, 12 * TILE))
	Input.action_press("move_right")
	for i in 120:
		await _steps(1)
		if main.room.id == "prova_piena":
			break
	_release_all()
	await get_tree().create_timer(0.6).timeout
	_check(main.room.id == "prova_piena" and main.room.flood != null, "prova_lotta's right door leads to prova_piena")
