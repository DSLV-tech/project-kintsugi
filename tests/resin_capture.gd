extends Node
## Renders the pistola a resina for real: a drop in flight, the steps up the
## smooth wall, a Rigetto held by the resin. Output: user://resin (path printed
## at the end). The window must be visible.

const DIR := "user://resin"
const TILE := 16.0

var main: Node


func _shot(name: String) -> void:
	RenderingServer.force_draw(false)
	get_viewport().get_texture().get_image().save_png("%s/%s.png" % [DIR, name])


func _wait(n: int) -> void:
	for i in n:
		await get_tree().physics_frame


func _fire() -> void:
	Input.action_press("resin")
	await _wait(2)
	Input.action_release("resin")


func _ready() -> void:
	DirAccess.make_dir_recursive_absolute(DIR)
	GameState.save_path = "user://resin_capture_save.json"
	GameState.memories_read["intro"] = true
	GameState.unlock("resin")
	main = load("res://scenes/main.tscn").instantiate()
	main.show_title = false
	main.start_room = "prova_resina"
	add_child(main)
	await _wait(120)
	var p: Player = main.player
	p.invuln_t = 999.0
	GameState.overclock = 100.0
	p.global_position = Vector2(14 * TILE, 12 * TILE)
	p.facing = 1
	await _wait(10)
	await _fire()
	await _wait(6)
	_shot("drop_flight")
	p.global_position = Vector2(20.4 * TILE, 12 * TILE)
	for i in 3:
		await _fire()
		await _wait(4)
		Input.action_press("move_right")
		Input.action_press("jump")
		await _wait(30)
		Input.action_release("jump")
		Input.action_release("move_right")
		await _wait(6)
	_shot("steps_wall")
	var r: Crawler = main.room.get_children().filter(func(n: Node) -> bool: return n is Crawler)[0]
	r.glue()
	p.global_position = r.global_position + Vector2(-50, Crawler.HALF_H)
	await _wait(20)
	_shot("rigetto_held")
	print("Resin: ", ProjectSettings.globalize_path(DIR))
	DirAccess.remove_absolute(ProjectSettings.globalize_path(GameState.save_path))
	get_tree().quit()
