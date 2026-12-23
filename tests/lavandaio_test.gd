extends Node
## Plays the fight with the Lavandaio Capo in the Vasca di Bonifica with simulated
## input: the way in from the Galleria's ledge; its lines and the shutter; blows
## glance off; the jet hurts Elia in the open and a pillar stops it; blows land
## while it kneels venting; the stomp's wave hurts on the floor and a pillar
## stops it; quicker at half health; beaten, lavandaio_end plays, the door opens,
## it is gone when the room reloads.
## Run: godot --headless --audio-driver Dummy --path . res://tests/lavandaio_test.tscn

const TILE := 16.0
const SAVE := "user://lavandaio_test_save.json"

var main: Node
var p: Player
var c: LavandaioCapo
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


func _stand(x: float) -> void:
	p.global_position = Vector2(x * TILE, 21 * TILE)
	p.velocity = Vector2.ZERO
	await _steps(3)


func _run() -> void:
	GameState.save_path = SAVE
	main = load("res://scenes/main.tscn").instantiate()
	main.show_title = false
	main.start_room = "galleria"
	add_child(main)
	p = main.player
	await get_tree().create_timer(1.0).timeout
	for ab in ["dash", "grapple"]:
		GameState.unlock(ab)
	GameState.memories_read["intro"] = true
	await _close_dialogue()

	print("== The way in")
	p.global_position = Vector2(61 * TILE, 6 * TILE)
	p.velocity = Vector2.ZERO
	await _steps(4)
	_check(p.is_on_floor(), "the ledge under the Galleria's door 3 holds Elia")
	Input.action_press("move_right")
	await _until(func() -> bool: return main.room.id == "bonifica", 120)
	_release_all()
	_check(main.room.id == "bonifica", "door 3 leads to the Vasca di Bonifica")
	await _steps(10)
	var found := _of(LavandaioCapo)
	_check(found.size() == 1, "the Lavandaio Capo stands at the far end")
	if found.is_empty():
		_finish()
		return
	c = found[0]

	print("== Meeting it")
	await _stand(26)
	var spoke: bool = await _until(func() -> bool: return get_tree().paused, 200)
	_check(spoke and GameState.memories_read.has("lavandaio_intro"), "coming near plays lavandaio_intro")
	await _close_dialogue()
	_check(_of(Shutter).size() == 1, "a shutter drops in front of the door")

	print("== Blows glance off")
	c._cool = 99.0
	p.invuln_t = 999.0
	await _stand(c.global_position.x / TILE - 2.0)
	Input.action_press("move_right")
	await _steps(1)
	Input.action_release("move_right")
	await _tap("attack", 16)
	_check(c.hp == LavandaioCapo.HP, "walking, a blow glances off (hp %d)" % c.hp)

	print("== The jet")
	await _stand(26)
	_heal()
	var hp := GameState.integrity
	c._turn = 0
	c._cool = 0.0
	await _until(func() -> bool: return c.state == LavandaioCapo.State.SPRAY, 200)
	await _until(func() -> bool: return GameState.integrity < hp or c.state != LavandaioCapo.State.SPRAY, 200)
	_check(GameState.integrity < hp, "in the open, the jet hurts (%d -> %d)" % [hp, GameState.integrity])
	_check(c._jetting(), "and it is drawn while it does")
	c.glue()
	await _stand(26)
	_heal()
	hp = GameState.integrity
	await _steps(10)
	_check(c.state == LavandaioCapo.State.SPRAY and not c._jetting() and GameState.integrity == hp,
		"held by the resin mid-jet, the stream stops: neither drawn nor hurting")
	c._glue_t = 0.0
	var sheet := Art.tex("lavandaio_capo").get_image()
	var cell := sheet.get_width() / 6
	for m in LavandaioCapo.RAISED_MOUTHS:  # painted facing left
		var at := Vector2i(cell * 2 + cell / 2 - int((m.x - 1.0) * Art.SCALE),
			sheet.get_height() - int((m.y + Art.FLOOR_SINK) * Art.SCALE))
		_check(sheet.get_pixelv(at).a > 0.5, "the dribble hangs from a painted mouth, cannons up")
	await _until(func() -> bool: return c.state == LavandaioCapo.State.WALK, 300)
	await _stand(19)  # just left of the second pillar, behind it
	_heal()
	hp = GameState.integrity
	c._turn = 0
	c._cool = 0.0
	await _until(func() -> bool: return c.state == LavandaioCapo.State.VENT, 300)
	_check(GameState.integrity == hp, "behind a pillar, the jet does not reach (%d -> %d)" % [hp, GameState.integrity])

	print("== Blows while it vents")
	p.invuln_t = 999.0
	var before := c.hp
	await _stand(c.global_position.x / TILE - 2.0)
	Input.action_press("move_right")
	await _steps(1)
	Input.action_release("move_right")
	await _tap("attack", 16)
	_check(c.hp < before, "kneeling and venting, a blow lands (%d -> %d)" % [before, c.hp])
	await _until(func() -> bool: return c.state == LavandaioCapo.State.WALK, 300)

	print("== The stomp")
	await _stand(26)
	_heal()
	hp = GameState.integrity
	c._turn = 1
	c._cool = 0.0
	await _until(func() -> bool: return GameState.integrity < hp or (c.state == LavandaioCapo.State.WALK and _of(LavandaioCapo.AcidWave).is_empty() and c._turn == 2 and c._cool < 1.0), 300)
	_check(GameState.integrity < hp, "on the floor, the acid wave hurts (%d -> %d)" % [hp, GameState.integrity])
	await _until(func() -> bool: return c.state == LavandaioCapo.State.WALK and _of(LavandaioCapo.AcidWave).is_empty(), 300)
	await _stand(19)
	_heal()
	hp = GameState.integrity
	c._turn = 1
	c._cool = 0.0
	await _until(func() -> bool: return c.state == LavandaioCapo.State.STOMP, 200)
	await _until(func() -> bool: return _of(LavandaioCapo.AcidWave).is_empty(), 200)
	_check(GameState.integrity == hp, "behind a pillar, the wave breaks on it (%d -> %d)" % [hp, GameState.integrity])

	print("== Half health, then beaten")
	c.state = LavandaioCapo.State.VENT
	c._state_t = 99.0
	c.hit(c.hp - LavandaioCapo.HP / 2, p.global_position)
	_check(c._angry, "at half health it turns quicker")
	c.hit(99, p.global_position)
	await _until(func() -> bool: return get_tree().paused, 120)
	_check(GameState.memories_read.has("lavandaio_end"), "beaten, lavandaio_end plays")
	await _close_dialogue()
	await _steps(30)
	_check(_of(Shutter).all(func(s: Shutter) -> bool: return not s.shut) or _of(Shutter).is_empty(), "the door opens again")
	main._load_room("bonifica", "1", false)
	await _steps(10)
	_check(_of(LavandaioCapo).is_empty(), "it is gone for good when the room reloads")
	_finish()


func _finish() -> void:
	_release_all()
	print("RESULT: %s (%d failures)" % ["PASS" if fails == 0 else "FAIL", fails])
	DirAccess.remove_absolute(ProjectSettings.globalize_path(SAVE))
	get_tree().quit(1 if fails else 0)
