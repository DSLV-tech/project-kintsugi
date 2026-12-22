extends Node
## Renders the Lavandaio Capo for real: walking, cannons up, the jet stopped by a
## pillar, kneeling and venting, the boot up, the stomp's waves, beaten. Output:
## user://lavandaio (path printed at the end). The window must be visible.

const DIR := "user://lavandaio"
const TILE := 16.0


func _wait(n: int) -> void:
	for i in n:
		await get_tree().physics_frame


func _shot(name: String) -> void:
	RenderingServer.force_draw(false)
	get_viewport().get_texture().get_image().save_png("%s/%s.png" % [DIR, name])


func _until(c: LavandaioCapo, s: LavandaioCapo.State, limit: int) -> void:
	for i in limit:
		if c.state == s:
			return
		await _wait(1)


func _ready() -> void:
	DirAccess.make_dir_recursive_absolute(DIR)
	GameState.save_path = "user://lavandaio_capture_save.json"
	for beat in ["intro", "lavandaio_intro"]:
		GameState.memories_read[beat] = true
	var main: Node = load("res://scenes/main.tscn").instantiate()
	main.show_title = false
	main.start_room = "bonifica"
	add_child(main)
	var p: Player = main.player
	p.global_position = Vector2(19 * TILE, 21 * TILE)
	await _wait(60)
	p.invuln_t = 999.0
	var c: LavandaioCapo = main.room.get_children().filter(func(n: Node) -> bool: return n is LavandaioCapo)[0]
	p.global_position = Vector2(24 * TILE, 21 * TILE)
	await _wait(40)
	_shot("0_walk")
	c._turn = 0
	c._cool = 0.0
	await _until(c, LavandaioCapo.State.AIM, 200)
	p.global_position = Vector2(19 * TILE, 21 * TILE)
	main.camera.position.x += 110.0  # frame Elia, the pillar and the boss together
	await _wait(20)
	_shot("1_aim")
	await _until(c, LavandaioCapo.State.SPRAY, 100)
	await _wait(20)
	_shot("2_jet")
	main.camera.position.x -= 110.0
	await _until(c, LavandaioCapo.State.VENT, 200)
	await _wait(20)
	_shot("3_vent")
	await _until(c, LavandaioCapo.State.WALK, 300)
	c._turn = 1
	c._cool = 0.0
	await _until(c, LavandaioCapo.State.RAISE, 100)
	await _wait(25)
	_shot("4_raise")
	await _until(c, LavandaioCapo.State.STOMP, 100)
	await _wait(16)
	_shot("5_wave")
	c.state = LavandaioCapo.State.VENT
	c._state_t = 99.0
	c.hit(99, p.global_position)
	await _wait(2)
	get_tree().paused = false
	for i in 80:
		await _wait(1)
		if get_tree().paused:
			get_tree().paused = false
	_shot("6_beaten")
	print("CAPTURES ", ProjectSettings.globalize_path(DIR))
	get_tree().quit()
