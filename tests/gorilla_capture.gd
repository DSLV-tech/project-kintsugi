extends Node
## Renders the Kintsugi gorilla for real: fists raised, the pound and its wave,
## fists glued by the resin, the chest beat of the second phase, the shutter on the door. Output:
## user://gorilla (path printed at the end). The window must be visible.

const DIR := "user://gorilla"
const TILE := 16.0


func _wait(n: int) -> void:
	for i in n:
		await get_tree().physics_frame


func _shot(name: String) -> void:
	RenderingServer.force_draw(false)
	get_viewport().get_texture().get_image().save_png("%s/%s.png" % [DIR, name])


func _ready() -> void:
	DirAccess.make_dir_recursive_absolute(DIR)
	GameState.save_path = "user://gorilla_capture_save.json"
	for beat in ["intro", "gorilla_intro"]:
		GameState.memories_read[beat] = true
	var main: Node = load("res://scenes/main.tscn").instantiate()
	main.show_title = false
	main.start_room = "recinto"
	add_child(main)
	await _wait(120)
	var p: Player = main.player
	p.invuln_t = 999.0
	var g: Gorilla = main.room.get_children().filter(func(n: Node) -> bool: return n is Gorilla)[0]
	p.global_position = g.global_position + Vector2(56, Gorilla.HALF_H)
	g._cool = 0.0
	for i in 200:
		await _wait(1)
		if g.state == Gorilla.State.RAISE and g._state_t < 0.3:
			_shot("1_raise")
			break
	for i in 120:
		await _wait(1)
		if g.state == Gorilla.State.RECOVER:
			await _wait(8)
			_shot("2_pound_wave")
			g.glue()
			await _wait(20)
			_shot("3_glued")
			break
	g._glue_t = 0.0
	g.hp = Gorilla.HP / 2 + 1
	g._glue_t = 1.0
	g.hit(1, p.global_position)
	await _wait(30)
	_shot("4_chest_beat")
	# The shutter on the door, seen from Elia's side of the fight.
	g._cool = 99.0
	p.global_position.x = 42.0 * TILE
	await _wait(40)
	_shot("5_shutter")
	print("Gorilla: ", ProjectSettings.globalize_path(DIR))
	DirAccess.remove_absolute(ProjectSettings.globalize_path(GameState.save_path))
	get_tree().quit()
