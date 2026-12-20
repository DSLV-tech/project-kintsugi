extends Node
## Twelve frames of the workshop forge, to check the pixel fire. Not part of the build.

const DIR := "user://fire"
const ROOMS := [["workshop", "4"]]


func _ready() -> void:
	DirAccess.make_dir_recursive_absolute(DIR)
	var main: Node = load("res://scenes/main.tscn").instantiate()
	add_child(main)
	for i in 30: await get_tree().process_frame
	var title: Title = main.get_children().filter(func(n: Node) -> bool: return n is Title)[0]
	title._start_intro()
	await get_tree().create_timer(1.0).timeout
	title._finish()
	for i in 400: await get_tree().process_frame
	main.hud._close_dialogue()
	main.hud.visible = false
	for room in ROOMS:
		main._load_room(room[0], room[1], false)
		for i in 60: await get_tree().process_frame
		main.player.global_position = Vector2(8 * 16, main.player.global_position.y)
		main.player.velocity = Vector2.ZERO
		for i in 40: await get_tree().process_frame
		main.player.visible = false
		for f in main.room.find_children("*", "FireFx", true, false):
			var c := f.get_child(0) as AudioStreamPlayer2D
			print("Forge crackle: ", c != null and c.playing)
		for k in 12:
			await get_tree().create_timer(1.0 / 12.0).timeout
			get_viewport().get_texture().get_image().save_png("%s/f_%02d.png" % [DIR, k])
	print("Fire: ", ProjectSettings.globalize_path(DIR))
	get_tree().quit()
