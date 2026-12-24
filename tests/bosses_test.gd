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
##   boss_defeat, then she kneels; heard out (valli_truth) she opens the way up;
## - Moretti (direzione): three bodies, a bar each: the man's thrust and monitors; the
##   model's dash and leap; every version, armoured but for the pause after three blows;
##   moretti_end, the heap stays and the intercom rings (the endings: endings_test);
## - between his last two bodies the player answers Brando with three knocks (Answer): any
##   three presses, no held key, no clock; hints; never twice once done;
## - Eco-0 (scarti): the Officina's door stays shut until all the memories are found;
##   the echo melts, then walks Elia's own path a second late; his blow comes back and
##   hurts him where he stood; his dash comes back with resin drops on the floor.
## Each one is gone for good when its room reloads.
## _rules: what holds for their blows and effects: the Overdrive slows them without
## lengthening a lunge or a leap, the resin holds them harmless, and beaten they leave
## no shot, laser or lamp behind.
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
	for fight: Callable in [_modello_uno, _archivista, _ultimo_modello, _valli, _moretti, _answer, _eco_zero, _rules]:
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

	print("== Struck over and over")
	m._go(UltimoModello.State.RECOVER, 9.0)
	await _stand(m.global_position.x - m.dir * 18.0)
	var full := m.hp
	for i in 8:
		m.hit(1, p.global_position)
		await _steps(4)
	_check(full - m.hp == UltimoModello.POISE and m.state != UltimoModello.State.RECOVER,
		"open, it takes %d blows, then it is on guard again (%d)" % [UltimoModello.POISE, full - m.hp])
	_check(signf(p.global_position.x - m.global_position.x) == m.dir, "and faces him")

	print("== Beaten")
	m._go(UltimoModello.State.RECOVER, 9.0)  # open, or its guard would take the last blows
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

	await _until(func() -> bool: return _of(Valli.ResinGlob).is_empty(), 200)

	print("== Where he stands decides")
	const S := Valli.State
	var next := func(at: Vector2, turn: int) -> Valli.State:
		await _until(func() -> bool: return v.state == S.WALK, 400)
		p.global_position = at
		p.velocity = Vector2.ZERO
		v._cool = 99.0
		await _steps(5)
		_heal()
		v._turn = turn
		v._cool = 0.0
		await _until(func() -> bool: return v.state != S.WALK, 30)
		return v.state
	v.position.x = 15.0 * TILE
	var got: Valli.State = await next.call(Vector2(17.5 * TILE, FLOOR - 48.0), 2)
	_check(got == S.AIM, "on a catwalk, over her blades: the resin (%s)" % S.keys()[got])
	hp = GameState.integrity
	await _until(func() -> bool: return GameState.integrity < hp, 120)
	_check(GameState.integrity < hp, "and it reaches him up there")
	v.position.x = 8.0 * TILE
	got = await next.call(Vector2(8.0 * TILE + Valli.KEEP, FLOOR), 0)
	_check(got == S.UNFOLD, "close: the sweep (%s)" % S.keys()[got])
	hp = GameState.integrity
	await _until(func() -> bool: return v.state == S.WALK, 100)
	_check(GameState.integrity < hp, "and from where she stops, it reaches him")
	got = await next.call(Vector2(v.global_position.x + 150.0, FLOOR), 0)
	_check(got == S.COIL, "far: the lunge (%s)" % S.keys()[got])

	print("== Struck over and over")
	await _until(func() -> bool: return v.state == S.WALK, 400)
	v.position.x = 15.0 * TILE
	v._cool = 99.0
	p.invuln_t = 999.0
	await _stand(v.global_position.x + 24.0)
	v._go(S.UNFOLD, 9.0)  # busy with a move, she cannot break away yet
	for i in Valli.POISE:
		v.hit(1, p.global_position)
	var left := v.hp
	GameState.overclock = 50.0
	_check(not await _strike_at(v, v.global_position.x) and v.hp == left and v._clank_t > 0.0 and GameState.overclock == 50.0,
		"then her arms close: his blow glances off, and charges nothing")
	v._go(S.WALK, 0.0)
	await _steps(2)
	_check(v.state == S.SLIP, "after %d blows in a row she breaks away" % Valli.POISE)
	await _until(func() -> bool: return v.state != S.SLIP, 60)
	_check(absf(v.global_position.x - p.global_position.x) > 60.0 and v.state != S.WALK, "out of reach, and answers at once")

	print("== The lacquer cracks")
	p.invuln_t = 999.0
	v.hit(v.hp - v.HP / 2, p.global_position)
	await _until(func() -> bool: return get_tree().paused, 60)
	_check(GameState.memories_read.has("boss_phase2") and v._phase_two, "at half health boss_phase2 plays")
	await _close_dialogue()
	v._go(S.CRACK, 1.0)
	left = v.hp
	for i in 8:
		v.hit(1, p.global_position)
	_check(left - v.hp <= Valli.POISE, "staggered, she takes a few blows and no more (%d)" % (left - v.hp))
	await _until(func() -> bool: return v.state == S.WALK, 200)
	await _stand(v.global_position.x + 120.0)
	v._go(S.AIM, 0.0)
	var lies := func() -> bool: return _of(EcoZero.Drop).any(func(d: EcoZero.Drop) -> bool: return d.landed)
	await _until(lies, 120)
	_check(lies.call(), "cracked, her resin leaves puddles")
	v.hit(99, p.global_position)
	await _until(func() -> bool: return get_tree().paused, 120)
	_check(_of(EcoZero.Drop).is_empty(), "gone with her")
	_check(GameState.memories_read.has("boss_defeat"), "beaten, boss_defeat plays")
	await _close_dialogue()
	var kneels: bool = await _until(func() -> bool: return v._offer != null, 200)
	_check(kneels, "then she kneels and can be heard out")
	await _steps(30)
	var shut := func() -> Array: return _of(Shutter).filter(func(s: Shutter) -> bool: return s.shut)
	_check(shut.call().size() == 1 and shut.call()[0].position.x < 100.0, "the way back opens, the way on stays shut")
	main._load_room("sala_operatoria", "P", false)
	await _steps(10)
	_check(shut.call().size() == 1, "and shut it stays when the room reloads")
	_check(_of(Valli).size() == 1 and not _of(Valli)[0].boss_active() and _of(Valli)[0]._offer != null,
		"when the room reloads she still kneels, beaten")
	v = _of(Valli)[0]
	await _stand(v.global_position.x + 12.0)
	await _steps(5)
	await _tap("interact")
	_check(GameState.memories_read.has("valli_truth"), "heard out, she tells who signed")
	await _close_dialogue()
	await _steps(60)
	_check(shut.call().is_empty(), "and the way up opens")


func _moretti() -> void:
	print("== Ettore Moretti")
	var m := await _arena("direzione", Moretti) as Moretti
	if m == null:
		return
	const S := Moretti.State
	const F := Moretti.Form
	var phone: Moretti.Interphone = _of(Moretti.Interphone)[0]
	_check(not phone.can_interact(), "the intercom is silent while he stands")
	await _meet(m, "moretti_intro")
	var ready := func() -> void:
		await _until(func() -> bool: return m.state == S.WALK, 500)
		m._cool = 99.0
		m.position.x = 12.0 * TILE
	# The next move from WALK with Elia at `at`: what he chooses.
	var next := func(at: Vector2, turn: int) -> Moretti.State:
		await ready.call()
		p.global_position = at
		p.velocity = Vector2.ZERO
		await _steps(4)
		_heal()
		m._turn = turn
		m._cool = 0.0
		await _until(func() -> bool: return m.state != S.WALK, 30)
		return m.state

	print("== The man")
	var got: Moretti.State = await next.call(Vector2(16.0 * TILE, FLOOR), 0)
	_check(got == S.BLADE, "the blade is drawn back first (%s)" % S.keys()[got])
	var hp := GameState.integrity
	await _until(func() -> bool: return m.state == S.OPEN, 120)
	_check(GameState.integrity < hp, "who stays takes the thrust")
	got = await next.call(Vector2(16.0 * TILE, FLOOR), 0)
	await _until(func() -> bool: return m.state == S.THRUST, 60)
	await _stand(m.global_position.x - 40.0)
	_heal()
	hp = GameState.integrity
	await _until(func() -> bool: return m.state == S.OPEN, 60)
	_check(GameState.integrity == hp, "behind him it misses")
	got = await next.call(Vector2(20.0 * TILE, FLOOR - 96.0), 0)
	_check(got == S.POINT, "on a catwalk: the monitors (%s)" % S.keys()[got])
	hp = GameState.integrity
	await _until(func() -> bool: return GameState.integrity < hp, 150)
	_check(GameState.integrity < hp, "and they reach him up there")
	await ready.call()
	p.invuln_t = 999.0
	await _stand(m.global_position.x + 24.0)
	for i in Moretti.POISE:
		m.hit(1, p.global_position)
	await _steps(2)
	_check(m.state == S.SLIP, "after %d blows in a row he breaks away" % Moretti.POISE)
	m.hit(99, p.global_position)
	await _until(func() -> bool: return get_tree().paused, 60)
	_check(GameState.memories_read.has("moretti_form2") and not m._dead, "beaten, he casts the body off")
	await _close_dialogue()
	m.hit(5, p.global_position)
	_check(m.hp == 1, "between two bodies no blow lands")
	await _until(func() -> bool: return m.form == F.MODELLO, 150)
	await _steps(20)
	_check(m.hp == m.HP and m.is_on_floor(), "the next one is whole, on its feet (%d)" % m.hp)
	_check(m.boss_active() and m.TITLE != Moretti.BODIES[0]["title"], "with its own bar")

	print("== The model")
	got = await next.call(Vector2(20.0 * TILE, FLOOR), 0)
	_check(got == S.DASH_TELL, "it crouches for the dash (%s)" % S.keys()[got])
	hp = GameState.integrity
	await _until(func() -> bool: return m.state == S.OPEN, 120)
	_check(GameState.integrity < hp, "who stays in its way is cut")
	got = await next.call(Vector2(18.0 * TILE, FLOOR), 1)
	_check(got == S.COIL, "then the leap (%s)" % S.keys()[got])
	var waved: bool = await _until(func() -> bool: return m.state == S.STUCK, 200)
	_check(waved and _of(Gorilla.Shockwave).size() >= 1, "it lands with a wave and its blades stay stuck")
	p.invuln_t = 999.0
	m.hit(99, p.global_position)
	await _until(func() -> bool: return get_tree().paused, 60)
	_check(GameState.memories_read.has("moretti_form3") and _of(Brando).size() == 1, "beaten, Brando is at the door")
	await _knock_three()
	await _until(func() -> bool: return m.form == F.VERSIONI, 150)
	await _steps(20)

	print("== Every version")
	_check(m.is_on_floor() and m.hp == m.HP, "it stands on the floor, whole (%d)" % m.hp)
	hp = m.hp
	m.hit(1, p.global_position)
	_check(m.hp == hp, "outside the pause a blow glances off")
	got = await next.call(Vector2(15.0 * TILE, FLOOR), 0)
	hp = GameState.integrity
	await _until(func() -> bool: return m.state == S.SLAM, 120)
	await _steps(4)
	_check(GameState.integrity < hp, "its fists hurt who stays under them")
	for up: float in [30.0, 0.0]:
		await ready.call()
		m._count = Moretti.BLOWS  # nothing follows the arm but the pause
		m._tell(S.REACH, 0.05, "")
		p.global_position = Vector2(m.global_position.x + 50.0, FLOOR - up)
		p.velocity = Vector2.ZERO
		await _until(func() -> bool: return m.state == S.SWEEP, 30)
		_heal()
		hp = GameState.integrity
		for i in 24:
			p.global_position.y = minf(p.global_position.y, FLOOR - up) if up > 0.0 else p.global_position.y
			p.velocity = Vector2.ZERO
			await _steps(1)
		_check((GameState.integrity == hp) == (up > 0.0), "the long arm %s" % ("passes under a jump" if up > 0.0 else "sweeps him off the floor"))
		p.invuln_t = 999.0
		m._count = 0
		m._go(S.WALK, 0.0)
	m._cool = 0.0
	p.invuln_t = 999.0
	await _until(func() -> bool: return m.state == S.OPEN, 500)
	_check(m._count == Moretti.BLOWS, "three blows, then the pause")
	hp = m.hp
	m.hit(1, p.global_position)
	_check(m.hp == hp - 1, "there the gold is bare and a blow lands")
	m._state_t = 9.0
	m.hit(m.hp - m.HP / 2, p.global_position)
	_check(m.state == S.OPEN and absf(m._state_t - Moretti.PAUSE_BLAST) < 0.1, "at half health Brando's charge holds it open longer")
	m.hit(99, p.global_position)
	await _until(func() -> bool: return get_tree().paused, 120)
	_check(GameState.memories_read.has("moretti_end") and m._dead, "beaten, moretti_end plays")
	await _close_dialogue()
	await _steps(60)
	_check(_of(Shutter).all(func(s: Shutter) -> bool: return not s.shut), "the doors open again")
	_check(phone.can_interact(), "and the intercom rings")
	main._load_room("direzione", "P", false)
	await _steps(10)
	_check(_of(Moretti).size() == 1 and not _of(Moretti)[0].boss_active() and _of(Moretti)[0].is_on_floor(),
		"when the room reloads the heap is still there")


## Through the scene between Moretti's last two bodies as a player in a hurry would go.
func _knock_three() -> void:
	await _close_dialogue_only()
	for i in 200:
		if get_tree().paused:
			break
		await _tap("attack", 3)
	await _close_dialogue()


## The dialogue closed, without waiting for the keys to be his again: in Answer they are not.
func _close_dialogue_only() -> void:
	for i in 60:
		if not get_tree().paused:
			break
		await _tap("interact", 3)


## The answer Elia owes Brando (Answer): the player knocks, and nothing else may happen.
func _answer() -> void:
	print("== Three knocks")
	const S := Answer.Step
	for id in ["moretti_intro", "moretti_form2"]:
		GameState.memories_read[id] = true
	for id in ["moretti_form3", "moretti_answer", "moretti_end"]:
		GameState.memories_read.erase(id)
	var m := await _arena("direzione", Moretti) as Moretti
	if m == null:
		return
	await _stand(m.global_position.x + 120.0)
	await _until(func() -> bool: return m._noticed, 60)
	m._wear(Moretti.Form.MODELLO)
	await _stand(m.global_position.x + 10.0)  # against him: he must not hurt who kneels there
	_heal()
	GameState.overclock = GameState.MAX_OVERCLOCK
	GameState.set_overdrive(true)
	await _steps(2)
	var hp := GameState.integrity
	var lines: Array[String] = []
	var on_line := func(id: String, i: int) -> void: lines.append("%s %d" % [id, i])
	GameState.line_shown.connect(on_line)
	var nudges: Array[String] = []
	var on_toast := func(text: String) -> void: nudges.append(text)
	GameState.toast_requested.connect(on_toast)
	m.hit(99, p.global_position)
	await _until(func() -> bool: return get_tree().paused, 60)
	var a: Answer = m.answer
	_check(a != null and a.step == S.LINES and not GameState.overdrive, "beaten a second time, Brando's lines start and the Overdrive is off")
	var hush := false
	var back := -1
	for i in 200:  # one line at a time, to its last
		if not get_tree().paused:
			break
		if not lines.is_empty() and lines[-1] == "moretti_form3 %d" % Answer.AWAY:
			hush = Sfx._music_key == ""
			back = a.brando.pose
		await _tap("interact", 1)
	_check(hush and back == Brando.Pose.LOOK_BACK, "at the confession the music goes and Brando looks away")
	var x := p.global_position.x
	Input.action_press("attack")  # held since the last line
	Input.action_press("move_left")
	await _until(func() -> bool: return a.step == S.KNOCK, 150)
	await _steps(30)
	_check(a.step == S.KNOCK and a.given == 0, "a key held since the dialogue is no knock")
	_check(GameState.hushed and p.kneeling and is_equal_approx(p.global_position.x, x), "no gauges, Elia on his knees, and he cannot walk away")
	_release_all()
	var prompted_early: bool = a._prompt.visible
	await _steps(int(Answer.PROMPT * 60.0))
	_check(nudges.size() == 1 and not prompted_early and a._prompt.visible, "nobody knocks: ECO speaks up once, then the key shows")
	_check(a.step == S.KNOCK and a.given == 0, "and nothing goes on without him")
	await _tap("dash", 20)
	_check(a.given == 0, "a dash is no knock")
	await _tap("jump", 4)
	_check(a.given == 1 and p.is_on_floor(), "a jump is one, and he stays down")
	main.pause_menu.open()
	await _steps(4)
	_check(get_tree().paused, "the game can be paused in the middle")
	main.pause_menu.close()
	await _steps(2)
	await _tap("attack", 20)
	_check(a.given == 1, "the press that closes the menu is no knock")
	await _tap("attack", 60)
	await _steps(120)
	_check(a.given == 2 and a.step == S.KNOCK, "two knocks wait for the third, however long")
	await _tap("interact", 1)
	_check(a.given == 3 and a.step == S.PAUSE and not a._prompt.visible, "the third is the last")
	var t0 := Time.get_ticks_msec()
	var waited := 0
	while a.step == S.PAUSE and waited < 300:
		await _steps(1)
		waited += 1
	_check(absf(waited / 60.0 - PurityFilter.PAUSE) < 0.1, "then the Soglia's pause (%.2f s, %d ms real)" % [waited / 60.0, Time.get_ticks_msec() - t0])
	_check(a.step == S.REPLY and m.form == Moretti.Form.MODELLO and m.state == Moretti.State.MORPH, "Moretti waits")
	await _tap("attack", 1)
	await _until(func() -> bool: return get_tree().paused, 200)
	_check(a.replied == 3 and a.given == 3, "Brando knocks three times back")
	_check(lines[-1] == "moretti_answer 0" and Sfx._music_key == "music_settori", "he says so, and the music is back")
	var seen := a._own_camera.get_screen_center_position().x
	_check(absf(a.brando.global_position.x - seen) < 160.0, "with him in the picture")
	await _close_dialogue()
	var ended: bool = await _until(func() -> bool: return _of(Answer).is_empty(), 200)
	_check(ended and not GameState.hushed and not p.kneeling and get_viewport().get_camera_2d() == main.camera, "it ends: gauges, legs and camera are back")
	_check(GameState.integrity == hp, "nothing hurt him (%d of %d)" % [GameState.integrity, hp])
	var last: bool = await _until(func() -> bool: return m.form == Moretti.Form.VERSIONI, 150)
	_check(last, "then the last body")
	GameState.line_shown.disconnect(on_line)
	GameState.toast_requested.disconnect(on_toast)

	print("== Again")
	for done: bool in [false, true]:
		if not done:
			GameState.memories_read.erase("moretti_answer")
		m = await _arena("direzione", Moretti) as Moretti
		await _stand(m.global_position.x + 120.0)
		await _until(func() -> bool: return m._noticed, 60)
		m._wear(Moretti.Form.MODELLO)
		await _steps(4)
		p.invuln_t = 999.0
		m.hit(99, p.global_position)
		if done:
			_check(m.answer == null and _of(Brando).size() == 1, "answered once, it never comes back: Brando is there")
			_check(await _until(func() -> bool: return m.form == Moretti.Form.VERSIONI, 200), "and the last body follows by itself")
		else:
			await _until(func() -> bool: return get_tree().paused, 60)
			await _close_dialogue_only()
			_check(is_instance_valid(m.answer), "left half way, it plays again")
			main._load_room("montacarichi", "P", false)
			await _steps(20)
			_check(not GameState.hushed and not p.kneeling and get_viewport().get_camera_2d() == main.camera, "and leaves nothing behind")
			GameState.memories_read["moretti_answer"] = true
			await _close_dialogue()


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


## A boss back in its room, its lines all heard, with no attacks of its own.
func _again(room_id: String, type: Variant) -> Boss:
	GameState.set_overdrive(false)
	for id in RoomsData.DIALOGUES:
		GameState.memories_read[id] = true
	for id in ["first_android_end", "archivista_end", "last_model_end", "boss_defeat", "eco_zero_end"]:
		GameState.memories_read.erase(id)
	var b := await _arena(room_id, type)
	p.invuln_t = 999.0
	await _stand(b.global_position.x + 100.0)
	await _until(func() -> bool: return b._noticed, 30)
	b.set("_cool", 999.0)
	await _steps(20)
	return b


func _rules() -> void:
	print("== In the Overdrive")
	var m := await _again("calata", ModelloUno) as ModelloUno
	var ran := []
	var rose := []
	for slow: bool in [false, true]:
		GameState.overclock = GameState.MAX_OVERCLOCK
		GameState.set_overdrive(slow)
		await _stand(m.global_position.x - 80.0)
		var top := m.position.y
		m._go(ModelloUno.State.CROUCH, 0.0)
		await _until(func() -> bool: return m.state == ModelloUno.State.LEAP, 60)
		for i in 300:
			if m.state != ModelloUno.State.LEAP:
				break
			top = minf(top, m.position.y)
			await _steps(1)
		rose.append(m.position.y - top)
		await _stand(m.global_position.x + 200.0)
		m._go(ModelloUno.State.GUARD, 0.0)
		m._cool = 999.0
		await _steps(2)
		var from := m.position.x
		m._go(ModelloUno.State.LUNGE, ModelloUno.LUNGE)
		await _until(func() -> bool: return m.state != ModelloUno.State.LUNGE, 200)
		ran.append(m.position.x - from)
	GameState.set_overdrive(false)
	_check(absf(rose[0] - rose[1]) < 8.0, "slowed, a leap goes no higher (%.0f, %.0f px)" % rose)
	_check(absf(ran[0] - ran[1]) < 12.0, "slowed, a lunge goes no farther (%.0f, %.0f px)" % ran)
	m._go(ModelloUno.State.GUARD, 0.0)
	await _stand(m.global_position.x + 60.0)
	m._go(ModelloUno.State.CROUCH, 0.2)
	await _stand(m.global_position.x - 80.0)
	await _until(func() -> bool: return m.state == ModelloUno.State.LEAP, 60)
	_check(m.dir < 0.0, "it leaps facing Elia, gone past it while it coiled")

	print("== The Archivista's light")
	var a := await _again("sala_moduli", Archivista) as Archivista
	a.glue()
	await _stand(a.global_position.x + 6.0)
	_heal()
	var hp := GameState.integrity
	await _steps(10)
	_check(GameState.integrity == hp, "held by the resin, its touch does not hurt")
	p.invuln_t = 999.0
	var relay: Archivista.Relay = _of(Archivista.Relay)[0]
	relay.glue()
	await _steps(200)
	_check(relay._glue_t <= 0.0, "the resin wears off a node")
	await _until(func() -> bool: return a._glue_t <= 0.0, 200)
	var stale := [0]
	var lit := {}  # which light was seen in which state
	a.draw.connect(func() -> void:
		a._draw_lights()  # the signal comes before the boss draws itself
		if a._ray.visible:
			lit[a.state] = true
		if a.state == Archivista.State.SCAN and absf(a._bar_end - a._bar_reach()) > 2.5:
			stale[0] += 1)
	for side: float in [-60.0, 90.0]:
		await _stand(a.global_position.x + side)
		a._turn = 5
		a._cool = 0.0
		await _until(func() -> bool: return a.state == Archivista.State.SCAN, 60)
		await _until(func() -> bool: return a.state == Archivista.State.GLIDE, 200)
		a._cool = 999.0
	_check(lit.size() == 2 and lit.has(Archivista.State.SCAN) and lit.has(Archivista.State.BAR),
		"the bar's light shows for its scan and its shot, and only then")
	_check(stale[0] == 0, "the scan line stops at the wall from its first frame")
	_check(a._spot.material.blend_mode == CanvasItemMaterial.BLEND_MODE_ADD, "the hot spot is added, its black ground unseen")
	a.hp = 1  # its own light can finish it: no engine error in the log either
	await _stand(a.global_position.x + 90.0)
	a._go(Archivista.State.WARM, 0.1)
	for i in 60:
		if a._dead:
			break
		p.facing = -1
		p.parry_t = 0.3
		await _steps(1)
	_check(a._dead and not a._lamp.enabled, "beaten by the parried cone, its lens goes out")
	a._draw_lights()
	_check(not a._burn.visible and not a._ray.visible, "and no cone or bar is left over the wreck")

	print("== The ultimo modello's turrets")
	var u := await _again("collaudo", UltimoModello) as UltimoModello
	u._go(UltimoModello.State.STALK, 0.0)
	await _until(func() -> bool: return u.is_on_floor(), 60)
	u.glue()
	u.hit(1, u.global_position + Vector2(u.dir * 20.0, 0.0))
	_check(u.state == UltimoModello.State.STALK, "held by the resin, it does not counter")
	await _until(func() -> bool: return u._glue_t <= 0.0, 200)
	await _stand(u.global_position.x + 120.0)
	u._go(UltimoModello.State.AIM, 0.0)
	await _until(func() -> bool: return not _of(Bolt).is_empty(), 10)
	var bolts := _of(Bolt)
	_check(bolts.size() == 2 and bolts.all(func(b: Bolt) -> bool: return b.position.y > u.global_position.y - 24.0),
		"two bolts leave its shoulders, not the air above its head")
	for b: Bolt in bolts:
		b.queue_free()
	u._go(UltimoModello.State.AIM, 0.2)
	u.hit(u.hp - u.HP / 2, p.global_position)
	await _steps(20)
	_check(_of(Bolt).is_empty(), "Brando's blast while it takes aim: no bolts")
	u.turrets = true
	u._go(UltimoModello.State.AIM, 0.0)
	await _until(func() -> bool: return not _of(Bolt).is_empty(), 10)
	u._go(UltimoModello.State.RECOVER, 1.0)
	u.hit(99, p.global_position)
	await _steps(2)
	_check(_of(Bolt).is_empty() and not u._visor.enabled, "beaten, its bolts and its visor go out")

	await _again("collaudo", UltimoModello)
	u = _of(UltimoModello)[0]
	u.turrets = false
	u.position.x = 17.5 * TILE
	p.invuln_t = 0.0
	p.global_position = Vector2(17.5 * TILE, FLOOR - 48.0)
	await _steps(5)
	_heal()
	hp = GameState.integrity
	u._cool = 0.0
	await _until(func() -> bool: return u.state == UltimoModello.State.RECOVER, 200)
	_check(GameState.integrity < hp, "it leaps up at him on a catwalk")

	print("== The android's slash, the Archivista crowded")
	m = await _again("calata", ModelloUno) as ModelloUno
	await _stand(m.global_position.x + ModelloUno.KEEP + 1.0)
	_heal()
	hp = GameState.integrity
	m._cool = 0.0
	await _until(func() -> bool: return m.state == ModelloUno.State.OPEN, 100)
	_check(GameState.integrity < hp, "from where it stops on guard, its slash reaches him")
	a = await _again("sala_moduli", Archivista) as Archivista
	p.invuln_t = 999.0
	await _stand(a.global_position.x + 20.0)
	a._turn = 0
	a._cool = 0.0
	await _until(func() -> bool: return a.state == Archivista.State.WARM, 60)
	_check(absf(a.global_position.x - p.global_position.x) > Archivista.TOO_CLOSE, "crowded, it makes room before the cone")

	print("== Valli's lunge and resin")
	var v := await _again("sala_operatoria", Valli) as Valli
	for up: float in [48.0, 0.0]:  # on the low catwalk, then on the floor
		v.position.x = 15.0 * TILE
		v._go(Valli.State.WALK, 0.0)
		p.global_position = Vector2(17.0 * TILE, FLOOR - up)
		p.velocity = Vector2.ZERO
		await _steps(5)
		_heal()
		hp = GameState.integrity
		v._go(Valli.State.COIL, 0.0)
		await _until(func() -> bool: return v.state == Valli.State.RECOVER, 100)
		if up > 0.0:
			_check(GameState.integrity == hp, "her lunge passes under the catwalk he stands on")
		else:
			_check(GameState.integrity == hp - 1, "and on the floor it hurts him")
	p.invuln_t = 999.0
	await _stand(v.global_position.x + 100.0)
	v._go(Valli.State.AIM, 0.0)
	await _until(func() -> bool: return not _of(Valli.ResinGlob).is_empty(), 10)
	v.hit(99, p.global_position)
	await _steps(2)
	_check(_of(Valli.ResinGlob).is_empty(), "beaten, her globs fall apart")

	print("== Eco-0 on his path")
	var e := await _again("scarti", EcoZero) as EcoZero
	await _until(func() -> bool: return e._played >= 60, 300)
	e.hit(e.hp - e.HP / 2, p.global_position)
	await _steps(120)
	var lag := e._steps.size() - 1 - int(e._cursor)
	_check(absi(lag - EcoZero.DELAY_ANGRY) <= 1, "angry, it closes in to %d frames (%d)" % [EcoZero.DELAY_ANGRY, lag])
	await _stand(200.0)
	await _steps(80)
	e.glue()
	Input.action_press("move_right")
	var last := e.global_position
	var leap := 0.0
	for i in 420:
		if i == 120:
			Input.action_release("move_right")
		await _steps(1)
		leap = maxf(leap, e.global_position.distance_to(last))
		last = e.global_position
	_check(leap < 12.0, "let go by the resin, it takes up his path where it was (longest step %.0f px)" % leap)
	e = await _again("scarti", EcoZero) as EcoZero
	await _until(func() -> bool: return e._steps.size() > EcoZero.DELAY - 6, 200)
	await _stand(e.global_position.x)
	_heal()
	hp = GameState.integrity
	await _steps(10)
	_check(e._played > 0 and GameState.integrity == hp, "as it rises elsewhere, its puddle does not hurt")
	p.invuln_t = 999.0
	Input.action_press("move_left")
	await _steps(2)
	await _tap("dash", 2)
	Input.action_release("move_left")
	var shed: bool = await _until(func() -> bool: return not _of(EcoZero.Drop).is_empty(), 200)
	e.hit(99, p.global_position)
	await _steps(2)
	_check(shed and _of(EcoZero.Drop).is_empty(), "beaten, its drops go with it")


func _finish() -> void:
	_release_all()
	print("RESULT: %s (%d failures)" % ["PASS" if fails == 0 else "FAIL", fails])
	DirAccess.remove_absolute(ProjectSettings.globalize_path(SAVE))
	get_tree().quit(1 if fails else 0)
