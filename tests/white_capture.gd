extends Node
## The HUD before, during and after the gold leaves it (prova_bianco, "white_ward").
## Output: user://white (path printed at the end). The window must be visible.

const DIR := "user://white"


func _wait(n: int) -> void:
	for i in n:
		await get_tree().physics_frame


func _shot(name: String) -> void:
	RenderingServer.force_draw(false)
	get_viewport().get_texture().get_image().save_png("%s/%s.png" % [DIR, name])


func _ready() -> void:
	DirAccess.make_dir_recursive_absolute(DIR)
	GameState.save_path = "user://white_capture_save.json"
	GameState.memories_read["intro"] = true
	GameState.unlock("dash")
	GameState.overclock = 60.0
	var main: Node = load("res://scenes/main.tscn").instantiate()
	main.show_title = false
	main.start_room = "prova_resina"
	add_child(main)
	await _wait(150)
	_shot("1_gold")
	main._load_room("prova_bianco", "P", false)
	await _wait(18)
	_shot("2_fading")
	await _wait(150)
	_shot("3_white")
	print("White: ", ProjectSettings.globalize_path(DIR))
	DirAccess.remove_absolute(ProjectSettings.globalize_path(GameState.save_path))
	get_tree().quit()
