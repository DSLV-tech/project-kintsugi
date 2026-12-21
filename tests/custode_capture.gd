extends Node
## Renders the Custode Primario for real: hovering, the lens charging, the swoop,
## arms up over Elia, the slam, dazed on the floor, a blow, beaten. Output:
## user://custode (path printed at the end). The window must be visible.

const DIR := "user://custode"
const TILE := 16.0


func _wait(n: int) -> void:
	for i in n:
		await get_tree().physics_frame


func _shot(name: String) -> void:
	RenderingServer.force_draw(false)
	get_viewport().get_texture().get_image().save_png("%s/%s.png" % [DIR, name])


func _until(c: Custode, s: Custode.State, limit: int) -> void:
	for i in limit:
		if c.state == s:
			return
		await _wait(1)


func _ready() -> void:
	DirAccess.make_dir_recursive_absolute(DIR)
	GameState.save_path = "user://custode_capture_save.json"
	GameState.unlock("dash")
	for beat in ["intro", "custode_intro", "archive_file"]:
		GameState.memories_read[beat] = true
	var main: Node = load("res://scenes/main.tscn").instantiate()
	main.show_title = false
	main.start_room = "archive"
	add_child(main)
	var p: Player = main.player
	p.global_position = Vector2(33 * TILE, 21 * TILE)
	await _wait(90)
	p.invuln_t = 999.0
	var c: Custode = main.room.get_children().filter(func(n: Node) -> bool: return n is Custode)[0]
	c._cool = 99.0
	await _wait(30)
	_shot("0_hover")
	c._turn = 0
	c._cool = 0.0
	await _until(c, Custode.State.CHARGE, 200)
	await _wait(25)
	_shot("1_charge")
	await _until(c, Custode.State.SWOOP, 100)
	await _wait(14)
	_shot("2_swoop")
	await _until(c, Custode.State.HOVER, 200)
	c._turn = 1
	c._cool = 0.0
	await _until(c, Custode.State.RAISE, 100)
	await _wait(30)
	_shot("3_raise")
	await _until(c, Custode.State.DAZED, 200)
	await _wait(3)
	_shot("4_slam")
	await _wait(30)
	_shot("5_dazed")
	c.hit(1, p.global_position)
	await _wait(4)
	_shot("6_hit")
	await _wait(30)
	c.hit(99, p.global_position)
	await _wait(2)
	_shot("7_falling")
	get_tree().paused = false
	for i in 80:
		await _wait(1)
		if get_tree().paused:
			get_tree().paused = false
	await _wait(10)
	_shot("8_wreck")
	print("CAPTURES ", ProjectSettings.globalize_path(DIR))
	get_tree().quit()
