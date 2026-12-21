extends Node
## Renders the osteotomo prototype for real: the cracked wall, the blade charging
## at the fist, the strike breaking the wall, the passage open. Output:
## user://chisel (path printed at the end). The window must be visible.

const DIR := "user://chisel"
const TILE := 16.0


func _wait(n: int) -> void:
	for i in n:
		await get_tree().physics_frame


func _shot(name: String) -> void:
	RenderingServer.force_draw(false)
	get_viewport().get_texture().get_image().save_png("%s/%s.png" % [DIR, name])


func _ready() -> void:
	DirAccess.make_dir_recursive_absolute(DIR)
	GameState.save_path = "user://chisel_capture_save.json"
	GameState.memories_read["intro"] = true
	GameState.unlock("chisel")
	var main: Node = load("res://scenes/main.tscn").instantiate()
	main.show_title = false
	main.start_room = "prova_osteotomo"
	add_child(main)
	await _wait(120)
	var p: Player = main.player
	p.invuln_t = 999.0
	p.global_position = Vector2(23.3 * TILE, 12 * TILE)
	p.facing = 1
	await _wait(30)
	_shot("1_wall")
	Input.action_press("attack")
	await _wait(int(Player.CHARGE_TIME * 60.0) + 6)
	_shot("2_charged")
	Input.action_release("attack")
	await _wait(3)
	_shot("3_break")
	await _wait(60)
	_shot("4_open")
	print("Chisel: ", ProjectSettings.globalize_path(DIR))
	DirAccess.remove_absolute(ProjectSettings.globalize_path(GameState.save_path))
	get_tree().quit()
