extends Node
## One frame of each Centralino room and the Recinto gate. Output: user://centralino
## (path printed at the end). The window must be visible.

const DIR := "user://centralino"
const TILE := 16.0
const SHOTS := [
	["recinto", Vector2(8, 21)], ["dorsale", Vector2(14, 21)], ["smistamento", Vector2(26, 21)],
	["studio_valli", Vector2(12, 21)], ["centralino", Vector2(30, 21)], ["centralino", Vector2(14, 9)],
	["linee", Vector2(20, 21)],
]


func _wait(n: int) -> void:
	for i in n:
		await get_tree().physics_frame


func _ready() -> void:
	DirAccess.make_dir_recursive_absolute(DIR)
	GameState.save_path = "user://centralino_capture_save.json"
	for beat in ["intro", "centralino_enter", "first_cat", "switchboard", "gorilla_intro", "gorilla_end", "first_hounds", "first_reject"]:
		GameState.memories_read[beat] = true
	var main: Node = load("res://scenes/main.tscn").instantiate()
	main.show_title = false
	main.start_room = "dorsale"
	add_child(main)
	await _wait(120)
	main.player.invuln_t = 999.0
	for i in SHOTS.size():
		main._load_room(SHOTS[i][0], "1", false)
		main.player.global_position = SHOTS[i][1] * TILE
		await _wait(45)
		RenderingServer.force_draw(false)
		get_viewport().get_texture().get_image().save_png("%s/%d_%s.png" % [DIR, i, SHOTS[i][0]])
	print("Centralino: ", ProjectSettings.globalize_path(DIR))
	DirAccess.remove_absolute(ProjectSettings.globalize_path(GameState.save_path))
	get_tree().quit()
