extends Node
## Plays "prova_osteotomo", the osteotomo prototype, with simulated input: before
## the altar a held attack does nothing more and the cracked wall stands; the
## altar grants the osteotomo; a tap still bounces off the wall; a charged strike
## opens it, for good; the charged strike lands HEAVY_DAMAGE on a Rigetto.
## Run: godot --headless --audio-driver Dummy --path . res://tests/chisel_test.tscn

const TILE := 16.0
const SAVE := "user://chisel_test_save.json"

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


## Holds attack for `frames` physics frames, then lets go.
func _hold_attack(frames: int) -> void:
	await _tap("attack", frames)
	await _steps(12)


func _run() -> void:
	GameState.save_path = SAVE
	main = load("res://scenes/main.tscn").instantiate()
	main.show_title = false
	main.start_room = "prova_osteotomo"
	add_child(main)
	await get_tree().create_timer(1.0).timeout
	p = main.player
	await _close_dialogue()
	p.invuln_t = 999.0
	var by_wall := Vector2(23.3 * TILE, 12 * TILE)

	print("== Without the osteotomo")
	await _place(by_wall)
	await _hold_attack(40)
	_check(_of(CrackedWall).size() == 1 and not p.heavy, "a held attack is only a punch, and the cracked wall stands")
	await _place(by_wall - Vector2(TILE * 3, 0))
	Input.action_press("move_right")
	await _steps(60)
	Input.action_release("move_right")
	_check(p.global_position.x < 24 * TILE, "the wall is solid (Elia walks up to col %.1f)" % (p.global_position.x / TILE))

	print("== The altar")
	var altar: Altar = _of(Altar)[0]
	await _place(altar.global_position)
	await _tap("interact")
	_check(GameState.has_ability("chisel") and GameState.memories_read.has("chisel_unlock"),
		"the altar grants the osteotomo and plays chisel_unlock")
	await _close_dialogue()

	print("== The cracked wall")
	await _place(by_wall)
	var behind: Crawler = _of(Crawler)[0]
	var stood := behind.global_position
	var walked := behind.is_physics_processing()
	behind.set_physics_process(false)
	behind.global_position.x = 26 * TILE + 40.0
	var drop := ResinShot.new()
	drop.position = Vector2(22.5 * TILE, behind.global_position.y)
	main.room.add_child(drop)
	await _steps(40)
	_check(not is_instance_valid(drop) and behind._glue_t <= 0.0, "a drop of resin does not fly through it")
	behind.global_position = stood
	behind.set_physics_process(walked)
	await _hold_attack(4)
	_check(_of(CrackedWall).size() == 1, "a tap bounces off the cracked wall")
	await _hold_attack(int(Player.CHARGE_TIME * 60.0) + 4)
	await _steps(2)
	_check(_of(CrackedWall).is_empty(), "a charged strike opens it")
	var key := "cracked:prova_osteotomo:24,8"
	_check(GameState.memories_read.has(key), "and it is remembered (%s)" % key)

	print("== A charged strike on a Rigetto")
	var r: Crawler = _of(Crawler)[0]
	r.set_physics_process(false)  # held still, so the hit is the only thing that counts
	await _place(r.global_position + Vector2(-30, 0), 1)
	Input.action_press("attack")
	await _steps(3)
	r.hp = 3  # the tap that started the charge has landed: start the count from full
	await _steps(int(Player.CHARGE_TIME * 60.0) + 2)
	Input.action_release("attack")
	await _steps(4)
	_check(not is_instance_valid(r) or r.hp <= 0, "one charged strike takes its 3 hp (%s)" % (str(r.hp) if is_instance_valid(r) else "gone"))

	print("== Beaten in the middle of it")
	await _close_dialogue()  # the Rigetto's own lines
	await _place(by_wall - Vector2(TILE * 3, 0))
	var hp := GameState.integrity
	Input.action_press("attack")
	await _steps(int(Player.CHARGE_TIME * 60.0) + 4)
	p.invuln_t = 0.0
	GameState.integrity = 1
	p.attack_t = Player.ATTACK_TIME
	p.hurt(1, p.global_position + Vector2(20, 0))
	Input.action_release("attack")
	_check(p.dead and p.charge_t == 0.0 and p.attack_t == 0.0, "the last blow puts out the blade and the punch")
	var blinks := 0
	for i in 20:
		await _steps(1)
		blinks += int(p.visual.modulate.a < 1.0)
	_check(blinks == 0, "the fallen body does not blink")
	GameState.integrity = hp
	p.revive()
	await _steps(3)
	_check(not p.heavy or p.attack_t <= 0.0, "no charged strike by itself after the revive")
	p.invuln_t = 0.0
	p.hurt(1, p.global_position + Vector2(20, 0))
	await _until(func() -> bool: return not GameState.input_locked(), 60)
	await _tap("attack")
	_check(p._hurt_t < 0.0 and p.attack_t > 0.0, "a punch cuts the hit reaction short")
	p.invuln_t = 999.0
	await _until(func() -> bool: return not p.dead and not main._busy, 400)
	await _steps(200)  # the death's own respawn
	await _close_dialogue()

	print("== Coming back")
	main._load_room("prova_osteotomo", "P", false)
	await _steps(5)
	_check(_of(CrackedWall).is_empty(), "the opened wall stays open")

	DirAccess.remove_absolute(ProjectSettings.globalize_path(SAVE))
	print("\nRESULT: %s (%d failures)" % ["PASS" if fails == 0 else "FAIL", fails])
	get_tree().quit(1 if fails else 0)
