extends Node
## The Piena's water prototype ("prova_piena") at a few moments, for a visual
## check: the basin full, Elia shorting in the water, a valve, the basin drained,
## the pontoon carrying Elia up. Not part of the build.

const DIR := "user://flood"


func _ready() -> void:
	DirAccess.make_dir_recursive_absolute(DIR)
	GameState.unlock("dash")
	var main: Node = load("res://scenes/main.tscn").instantiate()
	main.show_title = false
	main.start_room = "prova_piena"
	add_child(main)
	await get_tree().create_timer(2.5).timeout
	main.hud.visible = false
	var p: Player = main.player
	var room: Room = main.room
	var valves: Array[Valve] = []
	var pontoon: Pontoon = null
	for n in room.get_children():
		if n is Valve:
			valves.append(n)
		elif n is Pontoon:
			pontoon = n
	valves.sort_custom(func(a: Node2D, b: Node2D) -> bool: return a.position.y < b.position.y)
	p.global_position = Vector2(8 * 16, 8 * 16)
	await get_tree().create_timer(0.6).timeout
	await _shot("valve_full")
	p.global_position = Vector2(26 * 16, 11.5 * 16)
	for f in 4:
		await get_tree().create_timer(0.12).timeout
		await _shot("short_%02d" % f)
	GameState.integrity = GameState.max_integrity
	p.global_position = Vector2(31 * 16, 12 * 16)
	await get_tree().create_timer(0.6).timeout
	await _shot("pontoon_full")
	room.flood.level = 17 * 16
	room.flood.target = 17 * 16
	p.global_position = Vector2(33 * 16, 17 * 16)
	await get_tree().create_timer(0.8).timeout
	await _shot("drained")
	p.global_position = Vector2(valves[2].global_position.x - 6, valves[2].global_position.y)
	await get_tree().create_timer(0.4).timeout
	await _shot("valve_bottom")
	room.flood.send(7 * 16)
	p.global_position = Vector2(pontoon.position.x + 24, pontoon.position.y)
	await get_tree().create_timer(4.0).timeout
	await _shot("riding")
	get_tree().quit()


func _shot(name: String) -> void:
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("%s/%s.png" % [DIR, name])
