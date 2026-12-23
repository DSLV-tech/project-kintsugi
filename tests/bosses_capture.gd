extends Node
## Renders the bosses of Acts IV and V for real, pose by pose: the Archivista (cone,
## stamp, bars, a lit node, beaten), the ultimo modello (stance, punch wind-up, dash,
## turrets, beaten), Valli (unfolding, sweep, resin, coiled, lunge, cracked, kneeling) and
## Eco-0 (melting, walking Elia's path, the arm drawn back, the blow, the dash and its drops, a puddle).
## BOSSES_ONLY=_modello_uno: only the Androide Modello 1 (o0-o12), every pose;
## =_moretti: only Moretti (t0-t16), every pose of his three bodies.
## Output: user://bosses (path printed at the end). The window must be visible.

const DIR := "user://bosses"
const FLOOR := 21 * 16.0

var main: Node
var p: Player


func _wait(n: int) -> void:
	for i in n:
		await get_tree().physics_frame
		if get_tree().paused:
			get_tree().paused = false


func _shot(name: String) -> void:
	RenderingServer.force_draw(false)
	get_viewport().get_texture().get_image().save_png("%s/%s.png" % [DIR, name])


func _until(cond: Callable, limit: int) -> void:
	for i in limit:
		if cond.call():
			return
		await _wait(1)


func _boss(room_id: String, type: Variant) -> Boss:
	main._load_room(room_id, "P", false)
	await _wait(10)
	for n in main.room.get_children():
		if n is Enemy and not n is Boss and not n is Archivista.Relay:
			n.queue_free()
	var b: Boss = main.room.get_children().filter(func(n: Node) -> bool: return is_instance_of(n, type))[0]
	p.invuln_t = 999.0
	p.global_position = Vector2(b.global_position.x + 70.0, FLOOR)
	p.velocity = Vector2.ZERO
	await _wait(40)
	b.set("_cool", 99.0)
	await _wait(30)
	return b


func _ready() -> void:
	DirAccess.make_dir_recursive_absolute(DIR)
	GameState.save_path = "user://bosses_capture_save.json"
	for a in ["dash", "grapple", "resin", "chisel", "chorus"]:
		GameState.unlock(a)
	for id in RoomsData.DIALOGUES:
		GameState.memories_read[id] = true  # no dialogue over the fights
	for id in ["first_android_end", "archivista_end", "last_model_end", "boss_defeat", "eco_zero_end", "eco_zero_intro", "moretti_end"]:
		GameState.memories_read.erase(id)
	main = load("res://scenes/main.tscn").instantiate()
	main.show_title = false
	main.start_room = "avamposto"
	add_child(main)
	p = main.player
	await _wait(60)
	main.hud.visible = false

	if OS.get_environment("BOSSES_ONLY") in ["", "_modello_uno"]:
		await _modello_uno()
	if OS.get_environment("BOSSES_ONLY") in ["", "_moretti"]:
		await _moretti()
	if OS.get_environment("BOSSES_ONLY") != "":
		print("CAPTURES ", ProjectSettings.globalize_path(DIR))
		get_tree().quit()
		return
	var a := await _boss("sala_moduli", Archivista) as Archivista
	_shot("a0_stand")
	a._turn = 0
	a._cool = 0.0
	await _until(func() -> bool: return a.state == Archivista.State.WARM, 200)
	await _wait(20)  # before the last 0.35 s, when the laser starts blinking
	_shot("a1_warm")
	await _until(func() -> bool: return a.state == Archivista.State.CONE, 100)
	await _wait(6)
	_shot("a2_cone")
	await _until(func() -> bool: return a.state == Archivista.State.GLIDE, 200)
	a._turn = 1
	a._cool = 0.0
	await _until(func() -> bool: return a.state == Archivista.State.RAISE, 100)
	await _wait(20)
	_shot("a3_raise")
	await _until(func() -> bool: return a.state == Archivista.State.STUCK, 100)
	await _wait(4)
	_shot("a4_stamp")
	await _until(func() -> bool: return a.state == Archivista.State.GLIDE, 200)
	a._turn = 5
	a._cool = 0.0
	await _until(func() -> bool: return a.state == Archivista.State.SCAN, 100)
	await _wait(8)
	_shot("a5_scan")
	await _until(func() -> bool: return a.state == Archivista.State.BAR, 100)
	await _wait(3)
	_shot("a6_bar")
	var relays: Array = main.room.get_children().filter(func(n: Node) -> bool: return n is Archivista.Relay)
	p.global_position = Vector2(relays[1].global_position.x - 30.0, FLOOR)
	a._cool = 99.0
	await _wait(40)
	_shot("a7_node_lit")
	p.global_position = Vector2(a.global_position.x + 70.0, FLOOR)
	await _wait(30)
	a.hit(99, p.global_position)
	await _wait(20)
	_shot("a8_staggering")
	await _wait(80)
	_shot("a9_collapsed")

	var m := await _boss("collaudo", UltimoModello) as UltimoModello
	_shot("m0_stance")
	m._cool = 0.0
	p.global_position = Vector2(m.global_position.x + 50.0, FLOOR)
	await _until(func() -> bool: return m.state == UltimoModello.State.WIND, 100)
	await _wait(10)
	_shot("m1_wind")
	await _until(func() -> bool: return m.state == UltimoModello.State.PUNCH, 100)
	await _wait(3)
	_shot("m2_punch")
	await _until(func() -> bool: return m.state == UltimoModello.State.STALK, 200)
	m._turn = 1
	m._cool = 0.0
	p.global_position = Vector2(m.global_position.x + 150.0, FLOOR)
	await _until(func() -> bool: return m.state == UltimoModello.State.AIM, 100)
	await _wait(25)
	_shot("m3_turrets")
	await _until(func() -> bool: return m.state == UltimoModello.State.STALK, 100)
	await _wait(5)
	_shot("m4_bolts")
	m.turrets = false
	m._cool = 0.0
	p.global_position = Vector2(m.global_position.x + 150.0, FLOOR)
	await _until(func() -> bool: return m.state == UltimoModello.State.DASH, 100)
	await _wait(6)
	_shot("m5_dash")
	await _wait(60)
	m.hit(99, p.global_position)
	await _wait(20)
	_shot("m6_kneeling")
	await _wait(80)
	_shot("m7_shattered")

	var v := await _boss("sala_operatoria", Valli) as Valli
	_shot("v0_stand")
	v._turn = 0
	v._cool = 0.0
	await _until(func() -> bool: return v.state == Valli.State.UNFOLD, 100)
	await _wait(25)
	_shot("v1_unfold")
	await _until(func() -> bool: return v.state == Valli.State.SWEEP, 100)
	await _wait(3)
	_shot("v2_sweep")
	await _until(func() -> bool: return v.state == Valli.State.WALK, 100)
	v._turn = 1
	v._cool = 0.0
	p.global_position = Vector2(v.global_position.x + 120.0, FLOOR)
	await _until(func() -> bool: return v.state == Valli.State.AIM, 100)
	await _wait(25)
	_shot("v3_aim")
	await _until(func() -> bool: return v.state == Valli.State.SPRAY, 100)
	await _wait(12)
	_shot("v4_resin")
	await _until(func() -> bool: return v.state == Valli.State.WALK, 100)
	v._turn = 2
	v._cool = 0.0
	p.global_position = Vector2(v.global_position.x + 140.0, FLOOR)
	await _until(func() -> bool: return v.state == Valli.State.COIL, 100)
	await _wait(20)
	_shot("v5_coil")
	await _until(func() -> bool: return v.state == Valli.State.LUNGE, 100)
	await _wait(8)
	_shot("v6_lunge")
	await _wait(60)
	v.hit(v.hp - v.HP / 2, p.global_position)
	await _wait(15)
	_shot("v7_cracked")
	await _wait(60)
	v.hit(99, p.global_position)
	await _wait(120)
	_shot("v8_kneeling")
	main._load_room("scarti", "P", false)
	await _wait(10)
	var e: EcoZero = main.room.get_children().filter(func(n: Node) -> bool: return n is EcoZero)[0]
	p.invuln_t = 999.0
	p.global_position = Vector2(e.global_position.x - 150.0, FLOOR)
	await _wait(40)
	_shot("e0_idle")
	p.global_position = Vector2(e.global_position.x - 120.0, FLOOR)
	await _until(func() -> bool: return e._noticed, 60)
	await _wait(20)
	_shot("e1_melting")
	Input.action_press("move_left")
	await _wait(40)
	Input.action_release("move_left")
	await _until(func() -> bool: return e._played >= 0, 200)
	await _wait(25)
	_shot("e2_walking_his_path")
	Input.action_press("attack")
	await _wait(2)
	Input.action_release("attack")
	await _until(func() -> bool: return e._tell(), 120)
	await _wait(2)
	_shot("e3_arm_drawn_back")
	await _until(func() -> bool: return e._punch_t > 0.0, 60)
	_shot("e4_blow")
	await _wait(40)
	Input.action_press("move_right")
	await _wait(2)
	Input.action_press("dash")
	await _wait(2)
	Input.action_release("dash")
	await _wait(20)
	Input.action_release("move_right")
	await _until(func() -> bool: return e._drop_n > 0, 150)
	await _wait(4)
	_shot("e5_dash")
	await _wait(25)
	_shot("e6_drops")
	e.hit(99, p.global_position)
	await _wait(100)
	_shot("e7_puddle")
	print("CAPTURES ", ProjectSettings.globalize_path(DIR))
	get_tree().quit()


func _modello_uno() -> void:
	var m := await _boss("calata", ModelloUno) as ModelloUno
	const S := ModelloUno.State
	_shot("o00_guard")
	await _wait(30)
	_shot("o01_guard_breath")
	p.global_position = Vector2(m.global_position.x + 130.0, FLOOR)
	for i in 4:  # the four running steps, 1/9 s each
		await _wait(7)
		_shot("o02_run_%d" % i)
	# [turn, gap, [name, state, frames into it]...]
	for a: Array in [[0, 90.0, ["o03_wind", S.WIND, 20], ["o04_lunge", S.LUNGE, 8], ["o05_overreached", S.OPEN, 15]],
			[1, 90.0, ["o06_crouch", S.CROUCH, 20], ["o07_leap", S.LEAP, 22], ["o08_stuck", S.STUCK, 6]],
			[0, 30.0, ["o09_raise", S.RAISE, 15], ["o10_slash", S.SLASH, 4]]]:
		await _until(func() -> bool: return m.state == S.GUARD, 200)
		p.global_position = Vector2(m.global_position.x + (a[1] if m.global_position.x < 400.0 else -a[1]), FLOOR)
		await _wait(10)
		m._turn = a[0]
		m._cool = 0.0
		for i in range(2, a.size()):
			await _until(func() -> bool: return m.state == a[i][1], 100)
			await _wait(a[i][2])
			_shot(a[i][0])
	await _until(func() -> bool: return m.state == S.GUARD, 200)
	m._cool = 99.0
	p.global_position = Vector2(m.global_position.x + (90.0 if m.global_position.x < 400.0 else -90.0), FLOOR)
	await _wait(10)
	p._lash(m)
	await _wait(6)
	_shot("o11_wire")
	await _wait(10)
	m.hit(1, p.global_position)
	await _wait(9)
	_shot("o12_hit")
	m.state = S.OPEN
	m.hit(99, p.global_position)
	await _wait(25)
	_shot("o13_kneeling")
	await _wait(80)
	_shot("o14_collapsed")


func _moretti() -> void:
	const S := Moretti.State
	var m := await _boss("direzione", Moretti) as Moretti
	var n := [0]
	# Sets a move going with Elia `gap` px ahead, and shoots each state it passes through.
	var move := func(first: Moretti.State, time: float, gap: float, states: Array) -> void:
		m.position.x = 14.0 * 16.0
		p.global_position = Vector2(m.global_position.x + gap, FLOOR)
		p.velocity = Vector2.ZERO
		m._next_shot = 0.5
		m._hit_done = false
		await _wait(20)
		m._go(first, time)
		for s: Moretti.State in states:
			await _until(func() -> bool: return m.state == s, 200)
			await _wait(8 if s != S.POINT else 62)
			_shot("t%d_%s_%s" % [n[0], Moretti.Form.keys()[m.form].to_lower(), S.keys()[s].to_lower()])
			n[0] += 1
		await _until(func() -> bool: return m.state == S.WALK, 300)
		m._cool = 99.0
	_shot("t_stand")
	await move.call(S.BLADE, 0.55, 60.0, [S.BLADE, S.THRUST])
	await move.call(S.POINT, 1.5, 110.0, [S.POINT])
	m.hit(99, p.global_position)
	await _wait(12)
	_shot("t3_morph")
	await _until(func() -> bool: return m.form == Moretti.Form.MODELLO, 200)
	m._cool = 99.0
	await _wait(30)
	_shot("t4_model")
	n[0] = 5
	await move.call(S.DASH_TELL, 0.45, 120.0, [S.DASH_TELL, S.DASH])
	await move.call(S.COIL, 0.5, 120.0, [S.COIL, S.LEAP, S.STUCK])
	m.hit(99, p.global_position)
	await _until(func() -> bool: return m.form == Moretti.Form.VERSIONI, 200)
	m._cool = 99.0
	await _wait(30)
	_shot("t10_versions")
	n[0] = 11
	await move.call(S.RAISE, 0.6, 50.0, [S.RAISE, S.SLAM, S.SWEEP, S.OPEN])
	m._go(S.OPEN, 9.0)
	m.hit(99, p.global_position)
	await _wait(100)
	_shot("t15_heap")
