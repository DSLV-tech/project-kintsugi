extends Node
## Renders Elia's hit reactions (hero_hurt): flinch, knocked up, falling back,
## on one knee, getting up; electrocuted; collapsing and lying after the last
## blow. Output: user://hurt (path printed at the end). The window must be visible.

const DIR := "user://hurt"
const TILE := 16.0


func _wait(n: int) -> void:
	for i in n:
		await get_tree().physics_frame


func _shot(name: String) -> void:
	RenderingServer.force_draw(false)
	get_viewport().get_texture().get_image().save_png("%s/%s.png" % [DIR, name])


func _ready() -> void:
	DirAccess.make_dir_recursive_absolute(DIR)
	GameState.save_path = "user://hurt_capture_save.json"
	GameState.memories_read["intro"] = true
	var main: Node = load("res://scenes/main.tscn").instantiate()
	main.show_title = false
	main.start_room = "lab"
	add_child(main)
	await _wait(90)
	var p: Player = main.player
	p.global_position = Vector2(26 * TILE, 21 * TILE)
	p.velocity = Vector2.ZERO
	await _wait(10)
	var from := p.global_position + Vector2(20, -10)
	p.hurt(1, from)
	for t in [[2, "0_flinch"], [8, "1_knocked"], [10, "2_falling"], [6, "3_knee"], [16, "4_up"]]:
		await _wait(t[0])
		_shot(t[1])
	await _wait(60)
	p.invuln_t = 0.0
	p.hazard_cd = 0.0
	GameState.integrity = GameState.max_integrity
	p.hazard_hit()
	await _wait(4)
	_shot("5_zap")
	await _wait(60)
	p.invuln_t = 0.0
	GameState.integrity = 1
	p.hurt(1, from)
	await _wait(8)
	_shot("6_collapse")
	await _wait(36)
	_shot("7_down")
	print("CAPTURES ", ProjectSettings.globalize_path(DIR))
	get_tree().quit()
