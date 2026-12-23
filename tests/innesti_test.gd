extends Node
## The four later grafts, with simulated input:
## - the Guanto d'acido, left by the Lavandaio Capo: it takes one burn, then recharges;
## - the Sintonizzatore di soglia (altar in the Settori): the parry sends the Archivista's
##   cone back; late, or with his back to it, Elia is hurt as before;
## - the Innesco di trincea (altar in the Avamposto): attack in the dash or right after it
##   hits for TRENCH_DAMAGE, and once the window is over like any blow;
## - the Saldatura completa, left by the ultimo modello: one more Integrity, filled.
## Then the save: all four come back, and an older save with the bosses beaten gets theirs.
## `-- --capture` (with a window) saves the HUD, the help, the altars and the parried cone in user://innesti.
## Run: godot --headless --audio-driver Dummy --path . res://tests/innesti_test.tscn

const FLOOR := 21 * 16.0
const SAVE := "user://innesti_test_save.json"
const DIR := "user://innesti"

var main: Node
var p: Player
var fails := 0
var capture := false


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


func _shot(name: String) -> void:
	if not capture:
		return
	await get_tree().process_frame
	RenderingServer.force_draw(false)
	get_viewport().get_texture().get_image().save_png("%s/%s.png" % [DIR, name])


func _tap(action: String, wait := 2) -> void:
	Input.action_press(action)
	await _steps(2)
	Input.action_release(action)
	await _steps(wait)


func _until(cond: Callable, limit: int) -> bool:
	for i in limit:
		if cond.call():
			return true
		await _steps(1)
	return cond.call()


func _close_dialogue() -> void:
	for i in 60:
		if not get_tree().paused:
			break
		await _tap("interact", 3)
	await _until(func() -> bool: return not GameState.input_locked(), 120)


func _of(type: Variant) -> Array:
	return main.room.get_children().filter(func(n: Node) -> bool: return is_instance_of(n, type))


func _heal() -> void:
	GameState.restore_full()
	p.invuln_t = 0.0


func _stand(x: float, face: int) -> void:
	p.global_position = Vector2(x, FLOOR)
	p.velocity = Vector2.ZERO
	p.facing = face
	await _steps(3)


## Into `room_id`, its minor foes taken out.
func _enter(room_id: String) -> void:
	main._load_room(room_id, "P", false)
	await _steps(10)
	await _close_dialogue()
	for n in main.room.get_children():
		if n is Enemy and not n is Boss and not n is LavandaioCapo and not n is Archivista.Relay:
			n.queue_free()
	await _steps(2)


func _altar(room_id: String, ability: String, beat: String) -> void:
	await _enter(room_id)
	var a: Altar = _of(Altar)[0]
	_check(a.ability == ability, "%s has the altar of %s" % [room_id, ability])
	await _stand(a.global_position.x + 8.0, -1)
	await _steps(40)
	await _shot("altar_" + ability)
	await _tap("interact", 3)
	_check(GameState.has_ability(ability) and get_tree().paused and GameState.memories_read.has(beat),
		"[E] grants it and plays %s" % beat)
	await _close_dialogue()


func _run() -> void:
	capture = "--capture" in OS.get_cmdline_user_args()
	DirAccess.make_dir_recursive_absolute(DIR)
	GameState.save_path = SAVE
	for a in ["dash", "grapple", "resin", "chisel", "chorus"]:
		GameState.unlock(a)
	for beat in ["intro", "first_reject", "first_cat", "first_hounds", "moretti_live", "lavandaio_intro",
			"archivista_intro", "last_model_intro"]:
		GameState.memories_read[beat] = true
	main = load("res://scenes/main.tscn").instantiate()
	main.show_title = false
	main.start_room = "bonifica"
	add_child(main)
	p = main.player
	await get_tree().create_timer(1.0).timeout
	await _glove()
	await _tuner()
	await _trench()
	await _full_weld()
	_saves()
	Input.action_release("attack")
	print("RESULT: %s (%d failures)" % ["PASS" if fails == 0 else "FAIL", fails])
	DirAccess.remove_absolute(ProjectSettings.globalize_path(SAVE))
	get_tree().quit(1 if fails else 0)


func _glove() -> void:
	print("== Guanto d'acido")
	_heal()
	p.corrode(1, p.global_position + Vector2(20, 0))
	_check(GameState.integrity == GameState.max_integrity - 1, "without it, acid burns")
	var c: LavandaioCapo = _of(LavandaioCapo)[0]
	c.state = LavandaioCapo.State.VENT
	c.hit(99, p.global_position)
	await _until(func() -> bool: return get_tree().paused, 120)
	_check(GameState.has_ability("glove"), "beating the Lavandaio Capo leaves the glove")
	await _close_dialogue()
	await _enter("settori")
	await _stand(200, 1)
	_heal()
	var full := GameState.integrity
	var pool := Washer.Puddle.new()
	pool.position = p.position
	main.room.add_child(pool)
	await _until(func() -> bool: return p.glove_cd > 0.0, 30)
	_check(p.glove_cd > 0.0 and GameState.integrity == full, "standing in acid, it takes the first burn")
	await _until(func() -> bool: return GameState.integrity < full, 120)
	_check(GameState.integrity == full - 1, "while it recharges, the next one hurts")
	pool.queue_free()
	p.invuln_t = 0.0
	p.hurt(1, p.global_position)
	_check(GameState.integrity == full - 2, "ordinary blows hurt as before")
	p.glove_cd = 0.05
	await _steps(8)
	p.invuln_t = 0.0
	p.corrode(1, p.global_position)
	_check(GameState.integrity == full - 2, "recharged, it takes another")


## The Archivista's next attack is the cone, with Elia in front of it; true once it warms.
func _cone(a: Archivista, face_it: bool) -> void:
	await _until(func() -> bool: return a.state == Archivista.State.GLIDE, 400)
	a._turn = 0
	a._cool = 0.0
	await _until(func() -> bool: return a.state == Archivista.State.WARM, 60)
	await _stand(a.global_position.x + a.dir * 90.0, int(-a.dir if face_it else a.dir))
	_heal()


func _tuner() -> void:
	print("== Sintonizzatore di soglia")
	p.parry_t = 0.0
	await _tap("parry")
	_check(p.parry_t <= 0.0, "without the graft, O does nothing")
	await _altar("settori", "tuner", "tuner_unlock")
	await _enter("sala_moduli")
	var a: Archivista = _of(Archivista)[0]
	await _stand(a.global_position.x + 120.0, -1)
	await _until(func() -> bool: return a.boss_active(), 60)
	await _close_dialogue()

	await _cone(a, true)
	await _until(func() -> bool: return a.state == Archivista.State.WARM and a._state_t < 0.12, 120)
	var hp := a.hp
	var full := GameState.integrity
	await _tap("parry", 0)
	await _until(func() -> bool: return a.state != Archivista.State.WARM and a.state != Archivista.State.CONE, 60)
	await _steps(2)
	await _shot("parry")
	_check(a.state == Archivista.State.DAZZLED and a.hp == hp - Archivista.GLARE_DAMAGE, "parried, the cone goes back: hurt and dazzled (%d -> %d)" % [hp, a.hp])
	_check(GameState.integrity == full and not GameState.overdrive_stamped, "Elia is unhurt and unstamped")

	await _cone(a, false)
	await _until(func() -> bool: return a.state == Archivista.State.WARM and a._state_t < 0.12, 120)
	await _tap("parry", 0)
	await _until(func() -> bool: return a.state != Archivista.State.WARM and a.state != Archivista.State.CONE, 120)
	_check(GameState.integrity < full and GameState.overdrive_stamped, "with his back to it, the parry fails")
	GameState.overdrive_stamped = false

	await _cone(a, true)
	await _tap("parry", 0)  # at once: over before the light burns
	await _until(func() -> bool: return a.state != Archivista.State.WARM and a.state != Archivista.State.CONE, 160)
	_check(GameState.integrity < full, "too early, it fails")
	p.invuln_t = 999.0
	a.hit(99, p.global_position)
	await _until(func() -> bool: return get_tree().paused, 120)
	await _close_dialogue()


func _trench() -> void:
	print("== Innesco di trincea")
	var dash_hit := func(gap: int) -> int:
		var foe := Crawler.new()
		foe.position = Vector2(400, FLOOR - Crawler.HALF_H)
		main.room.add_child(foe)
		foe.hp = 50
		foe.set_physics_process(false)
		p.dash_cd = 0.0
		await _stand(300, 1)
		await _tap("dash", 0)
		if gap < 0:
			await _tap("attack", 0)
		await _until(func() -> bool: return not p.dashing, 40)
		if gap >= 0:
			await _steps(gap)
			await _stand(foe.position.x - 24.0, 1)
			await _tap("attack", 0)
		await _steps(14)
		var lost := 50 - foe.hp
		foe.queue_free()
		await _steps(20)
		return lost
	p.invuln_t = 999.0
	await _enter("avamposto")
	var plain: int = await dash_hit.call(0)
	_check(plain == 1, "without the graft, a blow after the dash is a plain one (%d)" % plain)
	await _altar("avamposto", "trench", "trench_unlock")
	var after: int = await dash_hit.call(0)
	_check(after == Player.TRENCH_DAMAGE, "right after the dash it hits for more (%d)" % after)
	var during: int = await dash_hit.call(-1)
	_check(during == Player.TRENCH_DAMAGE, "pressed during the dash, it lands as it ends (%d)" % during)
	var late: int = await dash_hit.call(30)
	_check(late == 1, "half a second later it is a plain blow (%d)" % late)


func _full_weld() -> void:
	print("== Saldatura completa")
	await _enter("collaudo")
	var m: UltimoModello = _of(UltimoModello)[0]
	GameState.integrity = 2
	m.hit(99, p.global_position)
	await _until(func() -> bool: return get_tree().paused, 120)
	_check(GameState.has_ability("full_weld"), "beating the ultimo modello leaves it")
	_check(GameState.max_integrity == GameState.FULL_INTEGRITY and GameState.integrity == GameState.FULL_INTEGRITY,
		"Integrity goes from %d to %d, full" % [GameState.BASE_INTEGRITY, GameState.max_integrity])
	await _close_dialogue()
	await _steps(30)
	await _shot("hud")
	if capture:
		await _tap("help", 4)
		await _shot("help")
		await _tap("help", 4)


func _saves() -> void:
	print("== Save and load")
	GameState.checkpoint_room = "avamposto"
	GameState.autosave = true
	GameState.save_game()
	GameState.reset_run()
	_check(GameState.max_integrity == GameState.BASE_INTEGRITY and not GameState.has_ability("glove"), "a new run starts without them")
	_check(GameState.load_game(), "the save loads")
	for id in ["glove", "tuner", "trench", "full_weld"]:
		_check(GameState.has_ability(id), "%s is back" % id)
	_check(GameState.integrity == GameState.FULL_INTEGRITY, "with the full Integrity")
	GameState.reset_run()
	var f := FileAccess.open(SAVE, FileAccess.WRITE)
	f.store_string(JSON.stringify({"checkpoint": "avamposto", "abilities": ["dash"], "story": ["lavandaio_end", "last_model_end"]}))
	f.close()
	_check(GameState.load_game() and GameState.has_ability("glove") and GameState.max_integrity == GameState.FULL_INTEGRITY,
		"an older save with the bosses beaten gets their grafts")
