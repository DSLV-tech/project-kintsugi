extends Node
## One frame of each Serra room, Elia where he comes in. Output: user://serra
## (path printed at the end). The window must be visible.

const DIR := "user://serra"
const TILE := 16.0
const SHOTS := [
	["camera_stagna", Vector2(30, 21)], ["vivaio", Vector2(36, 15)], ["colture", Vector2(20, 21)],
	["pozzo", Vector2(26, 21)], ["pozzo", Vector2(10, 6)], ["recinto", Vector2(30, 21)],
]


func _wait(n: int) -> void:
	for i in n:
		await get_tree().physics_frame


func _ready() -> void:
	DirAccess.make_dir_recursive_absolute(DIR)
	GameState.save_path = "user://serra_capture_save.json"
	for beat in ["intro", "serra_enter", "first_cat", "voce_3"]:
		GameState.memories_read[beat] = true
	var main: Node = load("res://scenes/main.tscn").instantiate()
	main.show_title = false
	main.start_room = "camera_stagna"
	add_child(main)
	await _wait(120)
	main.player.invuln_t = 999.0
	for i in SHOTS.size():
		main._load_room(SHOTS[i][0], "1", false)
		main.player.global_position = SHOTS[i][1] * TILE
		await _wait(45)
		RenderingServer.force_draw(false)
		get_viewport().get_texture().get_image().save_png("%s/%d_%s.png" % [DIR, i, SHOTS[i][0]])
	print("Serra: ", ProjectSettings.globalize_path(DIR))
	DirAccess.remove_absolute(ProjectSettings.globalize_path(GameState.save_path))
	get_tree().quit()
