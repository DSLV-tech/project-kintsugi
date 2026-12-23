extends Node
## Plays the standing bosses (Boss) with simulated input:
## - the Androide Modello 1 (calata): on guard blows glance off; the wire pulls it off
##   its feet and opens it, not twice in a row; the lunge, the leap and the slash hurt
##   whoever stays, miss whoever moves, and leave it open; angry, it lunges twice;
## - the Archivista del Consenso (sala_moduli): intro and shutters; the cone hurts and
##   stamps the Overdrive, which then refuses to start, until both transmission nodes
##   are broken; the stamp hurts in front and leaves it bent over, open to a blow; a
##   high bar passes over Elia standing, a low one hurts him; beaten, the doors open;
## - the ultimo modello dell'Aurea (collaudo): it jumps when Elia jumps; a blow from
##   the front glances off and its counter-punch hurts; from behind a blow lands; at
##   half health the turrets go dark;
## - Valli (sala_operatoria): boss_intro; the sweep hurts in front, not behind her; the
##   resin globs fly; at half health the lacquer cracks (boss_phase2); beaten,
##   boss_defeat, then she kneels and can be heard out (the endings: endings_test);
## - Eco-0 (scarti): the Officina's door stays shut until all the memories are found;
##   the echo melts, then walks Elia's own path a second late; his blow comes back and
##   hurts him where he stood; his dash comes back with resin drops on the floor.
## Each one is gone for good when its room reloads.
## Run: godot --headless --audio-driver Dummy --path . res://tests/bosses_test.tscn
## BOSSES_ONLY=_valli,_eco_zero plays only those fights (several can run at once).

const TILE := 16.0
const FLOOR := 21 * TILE
static var SAVE := "user://bosses_test_save%s.json" % OS.get_environment("BOSSES_ONLY").validate_filename()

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


## Puts Elia on the floor at room x `x` px, still.
func _stand(x: float) -> void:
	p.global_position = Vector2(x, FLOOR)
	p.velocity = Vector2.ZERO
	await _steps(3)


## Turns Elia towards `x` and strikes once; true if `boss` lost health.
func _strike_at(boss: Boss, x: float) -> bool:
	var before := boss.hp
	var toward := "move_left" if x < p.global_position.x else "move_right"
	Input.action_press(toward)
	await _steps(1)
	Input.action_release(toward)
	await _tap("attack", 12)
	return boss.hp < before


## Into `room_id` with Elia at its spawn; the minor foes are taken out; the boss.
func _arena(room_id: String, type: Variant) -> Boss:
	main._load_room(room_id, "P", false)
	await _steps(10)
	await _close_dialogue()
	for n in main.room.get_children():
		if n is Enemy and not n is Boss and not n is Archivista.Relay:
			n.queue_free()
	await _steps(2)
	var found := _of(type)
	_check(found.size() == 1, "%s waits in %s" % [type.get_global_name(), room_id])
	return found[0] if found.size() == 1 else null


## Walks Elia towards the boss until its intro plays.
func _meet(boss: Boss, beat: String) -> void:
	var side := 220.0 if boss.global_position.x + 220.0 < main.room.pixel_size().x - 48.0 else -220.0
	await _stand(boss.global_position.x + side)
	Input.action_press("move_left" if side > 0.0 else "move_right")
	var spoke: bool = await _until(func() -> bool: return get_tree().paused, 400)
	_release_all()
	_check(spoke and GameState.memories_read.has(beat), "coming near plays %s" % beat)
	await _close_dialogue()
	_check(_of(Shutter).size() >= 1, "the shutters drop (%d)" % _of(Shutter).size())


## Half health, then beaten: angry, the end lines, doors open, gone on reload.
func _beat_it(boss: Boss, room_id: String) -> void:
	if boss.hp > boss.HP / 2:
		boss.hit(boss.hp - boss.HP / 2, p.global_position)
	await _steps(2)
	_check(boss._angry, "at half health it turns quicker")
	await _close_dialogue()
	boss.hit(99, p.global_position)
	await _until(func() -> bool: return get_tree().paused, 120)
	_check(GameState.memories_read.has(boss.end_beat), "beaten, %s plays" % boss.end_beat)
	await _close_dialogue()
	await _steps(60)
	_check(_of(Shutter).all(func(s: Shutter) -> bool: return not s.shut), "the doors open again")
	var kind: Script = boss.get_script()
	main._load_room(room_id, "P", false)
	await _steps(10)
	_check(_of(kind).is_empty(), "it is gone for good when the room reloads")


func _run() -> void:
	GameState.save_path = SAVE
	for a in ["dash", "grapple", "resin", "chisel", "chorus"]:
		GameState.unlock(a)
	for beat in ["intro", "first_reject", "first_cat", "first_hounds", "cantore_end", "reanimation_wing",
			"moretti_live", "brando_meet", "white_ward"]:
		GameState.memories_read[beat] = true
	main = load("res://scenes/main.tscn").instantiate()
	main.show_title = false
	main.start_room = "avamposto"
	add_child(main)
	p = main.player
	await get_tree().create_timer(1.0).timeout
	var only := OS.get_environment("BOSSES_ONLY")
	for fight: Callable in [_modello_uno, _archivista, _ultimo_modello, _valli, _eco_zero]:
		if only == "" or fight.get_method() in only.split(","):
			await fight.call()
	_finish()


## Sets the android's next attack going from guard, with Elia `gap` px in front of it.
func _provoke(m: ModelloUno, turn: int, gap: float, tell: ModelloUno.State) -> void:
	await _until(func() -> bool: return m.state == ModelloUno.State.GUARD, 300)
	# Always toward the middle: there is room ahead of it, and for Elia to step aside.
	var side := 1.0 if m.position.x < main.room.pixel_size().x * 0.5 else -1.0
	await _stand(m.global_position.x + side * gap)
	_heal()
	m._turn = turn
	m._cool = 0.0
	var told: bool = await _until(func() -> bool: return m.state == tell, 30)
	_check(told, "the warning comes first (%s)" % ModelloUno.State.keys()[tell])


func _modello_uno() -> void:
	print("== The Androide Modello 1")
	var m := await _arena("calata", ModelloUno) as ModelloUno
	if m == null:
		return
	await _meet(m, "first_android")
	const S := ModelloUno.State

	print("== On guard, and the wire")
	m._cool = 99.0
	p.invuln_t = 999.0
	await _stand(m.global_position.x + 24.0)
	var landed: bool = await _strike_at(m, m.global_position.x)
	_check(not landed, "on guard a blow glances off")
	await _stand(m.global_position.x + 80.0)
	Input.action_press("move_left")
	await _steps(1)
	Input.action_release("move_left")
	await _tap("grapple", 4)
	_check(m.state == S.REEL, "the wire pulls it off its feet")
	await _steps(24)
	await _stand(m.global_position.x + 20.0)
	landed = await _strike_at(m, m.global_position.x)
	_check(landed, "and a blow lands")
	await _until(func() -> bool: return m.state == S.GUARD, 200)
	_check(not m.can_yank(), "back on guard, the wire cannot catch it at once")
	m._wire_t = 0.0
	_check(m.can_yank(), "later it can")

	for a: Array in [["lunge", 0, 90.0, S.WIND, S.OPEN], ["leap", 1, 90.0, S.CROUCH, S.STUCK], ["slash", 0, 30.0, S.RAISE, S.OPEN]]:
		print("== The %s" % a[0])
		await _provoke(m, a[1], a[2], a[3])
		var hp := GameState.integrity
		await _until(func() -> bool: return m.state == a[4], 200)
		_check(GameState.integrity == hp - 1, "who stays is hurt, once (%d -> %d)" % [hp, GameState.integrity])
		await _provoke(m, a[1], a[2], a[3])
		hp = GameState.integrity
		if a[0] == "leap":  # he runs from under it once it is in the air
			await _until(func() -> bool: return m.state == S.LEAP, 100)
			var away := "move_right" if p.global_position.x > m.global_position.x else "move_left"
			Input.action_press(away)
			await _until(func() -> bool: return m.state == a[4], 200)
			Input.action_release(away)
		else:  # he dashes through the lunge as it comes, or steps back from the slash
			if a[0] == "lunge":
				await _until(func() -> bool: return m.state == S.LUNGE and absf(p.global_position.x - m.global_position.x) < 60.0, 100)
				await _tap_dash_through(m)
			else:
				await _until(func() -> bool: return m._state_t < 0.12, 100)
				await _stand(p.global_position.x + signf(p.global_position.x - m.global_position.x) * 30.0)
			await _until(func() -> bool: return m.state == a[4], 200)
		_check(GameState.integrity == hp, "who moves in time is not (%d -> %d)" % [hp, GameState.integrity])
		p.invuln_t = 999.0
		await _stand(m.global_position.x + (20.0 if m.global_position.x < 320.0 else -20.0))
		landed = await _strike_at(m, m.global_position.x)
		_check(landed, "and its blade spent, a blow lands")

	print("== Angry")
	await _until(func() -> bool: return m.state == S.GUARD, 200)
	m.state = S.OPEN
	m._state_t = 0.1
	m.hit(m.hp - m.HP / 2, p.global_position)
	await _provoke(m, 0, 90.0, S.WIND)
	p.invuln_t = 999.0
	await _until(func() -> bool: return m.state == S.LUNGE, 100)
	await _until(func() -> bool: return m.state != S.LUNGE, 100)
	_check(m.state == S.WIND, "at half health it turns and lunges once more")
	await _until(func() -> bool: return m.state == S.OPEN, 200)
	_check(m.state == S.OPEN, "and only then is it spent")

	print("== Beaten")
	m._state_t = 5.0
	await _beat_it(m, "calata")


## Elia dashes towards `m` and through it, unhurt.
func _tap_dash_through(m: Boss) -> void:
	var toward := "move_left" if m.global_position.x < p.global_position.x else "move_right"
	Input.action_press(toward)
	await _steps(1)
	await _tap("dash", 2)
	Input.action_release(toward)


func _archivista() -> void:
	print("== The Archivista del Consenso")
	var a := await _arena("sala_moduli", Archivista) as Archivista
	if a == null:
		return
	var relays := _of(Archivista.Relay)
	_check(relays.size() == 2 and relays.all(func(r: Archivista.Relay) -> bool: return not r.live),
		"two transmission nodes by the walls, dark (%d)" % relays.size())
	await _meet(a, "archivista_intro")

	print("== The cone")
	await _until(func() -> bool: return a.state == Archivista.State.GLIDE, 300)
	a._turn = 0  # next: the cone
	a._cool = 0.0
	await _stand(a.global_position.x + a.dir * 110.0)
	_heal()
	var hp := GameState.integrity
	await _until(func() -> bool: return a.state == Archivista.State.CONE, 200)
	await _stand(a.global_position.x + a.dir * 110.0)  # still in front, where it aimed
	await _until(func() -> bool: return a.state != Archivista.State.CONE, 200)
	_check(GameState.integrity < hp, "in the cone, Elia is hurt (%d -> %d)" % [hp, GameState.integrity])
	_check(GameState.overdrive_stamped, "and his Overdrive is stamped")
	_check(relays.all(func(r: Archivista.Relay) -> bool: return r.live), "the transmission nodes light up")
	GameState.overclock = GameState.MAX_OVERCLOCK
	GameState.toggle_overdrive()
	_check(not GameState.overdrive, "stamped, the Overdrive will not start")
	p.invuln_t = 999.0
	var r0: Archivista.Relay = relays[0]
	await _stand(r0.global_position.x + 16.0)
	await _strike_at(a, r0.global_position.x)
	_check(not r0.live, "a blow breaks the first node")
	_check(GameState.overdrive_stamped, "one node left: still stamped")
	relays[1].hit(1, p.global_position)
	_check(not GameState.overdrive_stamped, "both broken, the stamp lifts")
	GameState.toggle_overdrive()
	_check(GameState.overdrive, "and the Overdrive starts again")
	GameState.set_overdrive(false)

	print("== The stamp")
	await _until(func() -> bool: return a.state == Archivista.State.GLIDE, 300)
	a._turn = 1  # next: the stamp
	a._cool = 0.0
	await _stand(a.global_position.x + a.dir * 30.0)
	_heal()
	hp = GameState.integrity
	await _until(func() -> bool: return a.state == Archivista.State.STUCK, 200)
	_check(GameState.integrity < hp, "in front of it, the stamp hurts (%d -> %d)" % [hp, GameState.integrity])
	p.invuln_t = 999.0
	await _stand(a.global_position.x + a.dir * 22.0)
	var landed: bool = await _strike_at(a, a.global_position.x)
	_check(landed, "bent over the stamp, a blow lands")

	print("== The bars")
	await _until(func() -> bool: return a.state == Archivista.State.GLIDE, 300)
	a._turn = 2  # next: the bars; turn 3 fires a high one
	a._cool = 0.0
	await _until(func() -> bool: return a.state == Archivista.State.SCAN, 200)
	await _stand(a.global_position.x + a.dir * 90.0)
	_heal()
	hp = GameState.integrity
	await _until(func() -> bool: return a.state == Archivista.State.GLIDE, 200)
	_check(GameState.integrity == hp, "standing, the high bar passes over Elia (%d -> %d)" % [hp, GameState.integrity])
	a._turn = 5  # turn 6 fires a low one
	a._cool = 0.0
	await _until(func() -> bool: return a.state == Archivista.State.SCAN, 200)
	await _stand(a.global_position.x + a.dir * 90.0)
	_heal()
	hp = GameState.integrity
	await _until(func() -> bool: return a.state == Archivista.State.GLIDE, 200)
	_check(GameState.integrity < hp, "standing, the low bar hurts (%d -> %d)" % [hp, GameState.integrity])

	print("== Beaten")
	GameState.overdrive_stamped = true
	await _beat_it(a, "sala_moduli")
	_check(not GameState.overdrive_stamped, "beaten, it leaves no stamp behind")


func _ultimo_modello() -> void:
	print("== The ultimo modello dell'Aurea")
	var m := await _arena("collaudo", UltimoModello) as UltimoModello
	if m == null:
		return
	await _meet(m, "last_model_intro")
	_check(m.turrets, "its turrets work")

	print("== It copies his jump")
	m._cool = 99.0  # no attacks of its own for now
	await _stand(m.global_position.x + m.dir * 60.0)
	await _until(func() -> bool: return m.is_on_floor(), 60)
	Input.action_press("jump")
	var copied: bool = await _until(func() -> bool: return m.velocity.y < -100.0, 20)
	Input.action_release("jump")
	_check(copied, "Elia jumps, and it jumps with him")
	await _until(func() -> bool: return m.is_on_floor() and p.is_on_floor(), 120)

	print("== From the front, from behind")
	await _stand(m.global_position.x + m.dir * 20.0)
	_heal()
	var hp := GameState.integrity
	var landed: bool = await _strike_at(m, m.global_position.x)
	await _steps(10)
	_check(not landed, "a blow from the front glances off its guard")
	_check(GameState.integrity < hp, "and its counter-punch hurts at once (%d -> %d)" % [hp, GameState.integrity])
	await _until(func() -> bool: return m.state == UltimoModello.State.STALK, 120)
	p.invuln_t = 999.0
	m._cool = 99.0
	await _stand(m.global_position.x - m.dir * 18.0)
	landed = await _strike_at(m, m.global_position.x)
	_check(landed, "from behind, a blow lands")

	print("== Beaten")
	m.hit(m.hp - m.HP / 2, p.global_position)
	_check(not m.turrets, "at half health Brando's blast shuts its turrets off")
	await _beat_it(m, "collaudo")


func _valli() -> void:
	print("== Valli, Soggetto Zero")
	var v := await _arena("sala_operatoria", Valli) as Valli
	if v == null:
		return
	await _meet(v, "boss_intro")

	print("== The sweep")
	await _until(func() -> bool: return v.state == Valli.State.WALK, 300)
	v._turn = 0  # next: the sweep
	v._cool = 0.0
	await _stand(v.global_position.x + v.dir * 40.0)
	_heal()
	var hp := GameState.integrity
	await _until(func() -> bool: return v.state == Valli.State.WALK and v._turn == 1, 200)
	_check(GameState.integrity < hp, "in front of her, the sweep hurts (%d -> %d)" % [hp, GameState.integrity])
	v._turn = 0
	v._cool = 0.0
	await _until(func() -> bool: return v.state == Valli.State.UNFOLD, 200)
	await _stand(v.global_position.x - v.dir * 30.0)
	_heal()
	hp = GameState.integrity
	await _until(func() -> bool: return v.state == Valli.State.WALK, 200)
	_check(GameState.integrity == hp, "behind her, it misses (%d -> %d)" % [hp, GameState.integrity])

	print("== The resin")
	v._turn = 1  # next: the resin
	v._cool = 0.0
	await _stand(v.global_position.x + v.dir * 120.0)
	var flew: bool = await _until(func() -> bool: return not _of(Valli.ResinGlob).is_empty(), 200)
	_check(flew and _of(Valli.ResinGlob).size() == 3, "three resin globs fly at Elia (%d)" % _of(Valli.ResinGlob).size())

	print("== The lacquer cracks")
	p.invuln_t = 999.0
	v.hit(v.hp - v.HP / 2, p.global_position)
	await _until(func() -> bool: return get_tree().paused, 60)
	_check(GameState.memories_read.has("boss_phase2") and v._phase_two, "at half health boss_phase2 plays")
	await _close_dialogue()
	v.hit(99, p.global_position)
	await _until(func() -> bool: return get_tree().paused, 120)
	_check(GameState.memories_read.has("boss_defeat"), "beaten, boss_defeat plays")
	await _close_dialogue()
	var kneels: bool = await _until(func() -> bool: return v._offer != null, 200)
	_check(kneels, "then she kneels and can be heard out")
	await _steps(30)
	_check(_of(Shutter).all(func(s: Shutter) -> bool: return not s.shut), "the door opens again")
	main._load_room("sala_operatoria", "P", false)
	await _steps(10)
	_check(_of(Valli).size() == 1 and not _of(Valli)[0].boss_active() and _of(Valli)[0]._offer != null,
		"when the room reloads she still kneels, beaten")


func _eco_zero() -> void:
	print("== Eco-0")
	main._load_room("workshop", "K", false)
	await _steps(10)
	await _close_dialogue()
	var shut := _of(Shutter).filter(func(s: Shutter) -> bool: return s.shut)
	_check(shut.size() == 1, "with %d memories the Officina's door 3 is shut" % GameState.memories.size())
	for n in GameState.MEMORY_TOTAL:
		GameState.memories[n + 1] = true
	main._load_room("workshop", "K", false)
	await _steps(10)
	_check(_of(Shutter).is_empty(), "with all %d memories it opens" % GameState.MEMORY_TOTAL)
	var e := await _arena("scarti", EcoZero) as EcoZero
	if e == null:
		return
	await _meet(e, "eco_zero_intro")
	p.invuln_t = 0.0
	_heal()
	# Elia walks to the right for a while: a second later the echo walks the same floor.
	var start := p.global_position.x
	Input.action_press("move_right")
	await _steps(50)
	Input.action_release("move_right")
	var risen: bool = await _until(func() -> bool: return e._played >= 0, 200)
	_check(risen, "after melting, the echo rises in his footsteps")
	await _steps(40)
	_check(absf(e.global_position.x - p.global_position.x) > 8.0 and absf(e.global_position.y + EcoZero.HALF_H - p.global_position.y) < 2.0,
		"it walks his path behind him (echo %.0f, Elia %.0f, from %.0f)" % [e.global_position.x, p.global_position.x, start])

	print("== His blow comes back")
	_heal()
	var hp := GameState.integrity
	var x := p.global_position.x
	await _tap("attack", 4)
	await _stand(x)  # stays where he struck
	var hurt: bool = await _until(func() -> bool: return GameState.integrity < hp, 160)
	_check(hurt, "standing where he struck, the replayed blow (or the echo catching him) hurts (%d -> %d)" % [hp, GameState.integrity])

	print("== His dash comes back")
	p.invuln_t = 999.0
	await _steps(60)
	Input.action_press("move_left")
	await _steps(2)
	await _tap("dash", 2)
	Input.action_release("move_left")
	var dropped: bool = await _until(func() -> bool: return not _of(EcoZero.Drop).is_empty(), 200)
	_check(dropped, "the echo dashes where he dashed, shedding resin drops")
	var landed: bool = await _until(func() -> bool: return _of(EcoZero.Drop).any(func(d: EcoZero.Drop) -> bool: return d.landed), 120)
	_check(landed, "the drops lie on the floor")

	print("== Beaten")
	await _beat_it(e, "scarti")


func _finish() -> void:
	_release_all()
	print("RESULT: %s (%d failures)" % ["PASS" if fails == 0 else "FAIL", fails])
	DirAccess.remove_absolute(ProjectSettings.globalize_path(SAVE))
	get_tree().quit(1 if fails else 0)
