extends Node
## Plays "prova_resina", the pistola a resina prototype, with simulated input:
## no drops before the altar; the altar grants it; drops on the smooth wall make
## steps up to its top; the steps set and then fall away; a drop holds the Rigetto
## and the Custode (mid-air) in place, then lets go; an empty overclock refuses.
## Run: godot --headless --path . res://tests/resin_test.tscn

const TILE := 16.0
const SAVE := "user://resin_test_save.json"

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


func _release_all() -> void:
	for a in ["move_left", "move_right", "jump", "resin", "interact"]:
		Input.action_release(a)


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


## Jumps from where Elia stands, pressing towards the wall, until he lands again.
func _jump_to_wall() -> void:
	Input.action_press("move_right")
	Input.action_press("jump")
	await _steps(4)
	await _until(func() -> bool: return p.is_on_floor() and p.velocity.y >= 0.0, 90)
	_release_all()
	await _steps(2)


func _run() -> void:
	GameState.save_path = SAVE
	main = load("res://scenes/main.tscn").instantiate()
	main.show_title = false
	main.start_room = "prova_resina"
	add_child(main)
	await get_tree().create_timer(1.0).timeout
	p = main.player
	await _close_dialogue()
	var wall_top := 5 * TILE

	print("== Without the pistola")
	await _place(Vector2(20.4 * TILE, 12 * TILE))
	await _tap("resin")
	_check(_of(ResinShot).is_empty(), "no drop before the altar")
	await _jump_to_wall()
	_check(p.global_position.y > 11 * TILE, "the smooth wall cannot be jumped (feet at row %.1f)" % (p.global_position.y / TILE))

	print("== The altar")
	var altar: Altar = _of(Altar)[0]
	await _place(altar.global_position)
	await _tap("interact")
	_check(GameState.has_ability("resin") and GameState.memories_read.has("resin_unlock"), "the altar grants the pistola and plays resin_unlock")
	await _close_dialogue()

	print("== Up the wall on drops")
	GameState.overclock = 30.0
	await _place(Vector2(20.4 * TILE, 12 * TILE))
	var rungs := 0
	for i in 4:
		if p.global_position.y <= wall_top + 0.5:
			break
		await _tap("resin")
		await _steps(4)
		rungs = maxi(rungs, _of(ResinShot.Foothold).size())
		await _jump_to_wall()
	_check(rungs >= 1 and absf(p.global_position.y - wall_top) < 1.0 and p.is_on_floor(),
		"three drops make steps to the top (feet at row %.2f, %d steps standing at once)" % [p.global_position.y / TILE, rungs])
	_check(GameState.overclock < 30.0, "each drop costs overclock (%.1f left)" % GameState.overclock)
	var gone: bool = await _until(func() -> bool: return _of(ResinShot.Foothold).is_empty(), int(ResinShot.Foothold.LIFE * 60.0) + 30)
	_check(gone, "the steps fall away after %.0f s" % ResinShot.Foothold.LIFE)

	print("== A drop holds a Rigetto")
	var r: Crawler = _of(Crawler)[0]
	GameState.overclock = 30.0
	p.invuln_t = 0.0
	var side := -1 if r.global_position.x - 64.0 > 31 * TILE else 1
	await _place(Vector2(r.global_position.x + side * 64.0, 12 * TILE), -side)
	var hp := GameState.integrity
	await _tap("resin")
	var held: bool = await _until(func() -> bool: return r._glue_t > 0.0, 30)
	var at := r.global_position
	await _steps(90)
	_check(held and r.global_position.distance_to(at) < 0.5, "the Rigetto is held in place")
	_check(GameState.integrity == hp, "and does not hurt while held (%d -> %d)" % [hp, GameState.integrity])
	await _place(Vector2(25 * TILE, 5 * TILE))  # up on the wall, out of its way
	await _until(func() -> bool: return r._glue_t <= 0.0, 200)
	await _steps(40)
	_check(r.global_position.distance_to(at) > 4.0, "then it walks again")

	print("== A drop holds a Custode in the air")
	var d: Drone = _of(Drone)[0]
	d.glue()
	var air := d.global_position
	await _steps(60)
	_check(d.global_position.distance_to(air) < 0.5, "the Custode hangs where the resin caught it")

	print("== Out of overclock")
	GameState.overclock = 0.0
	GameState.overclock_changed.emit()
	await _place(Vector2(20.4 * TILE, 12 * TILE))
	resin_ready()
	await _tap("resin")
	_check(_of(ResinShot).is_empty() and _of(ResinShot.Foothold).is_empty(), "an empty overclock fires nothing")

	DirAccess.remove_absolute(ProjectSettings.globalize_path(SAVE))
	print("\nRESULT: %s (%d failures)" % ["PASS" if fails == 0 else "FAIL", fails])
	get_tree().quit(1 if fails else 0)


func resin_ready() -> void:
	p.resin_cd = 0.0
