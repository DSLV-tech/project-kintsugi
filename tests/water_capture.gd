extends Node
## Captures 3 s of the ducts at ~30 fps around the first pour and drip, so the
## water's motion can be checked frame by frame. Not part of the build.

const DIR := "user://water"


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
	main._load_room("ducts", "1", false)
	for i in 60: await get_tree().process_frame
	main.player.global_position = Vector2(20 * 16, 18 * 16)
	main.player.velocity = Vector2.ZERO
	for i in 30: await get_tree().process_frame
	main.player.set_physics_process(false)
	main.player.visible = false
	for f in 90:
		RenderingServer.force_draw(false)
		get_viewport().get_texture().get_image().save_png("%s/w_%02d.png" % [DIR, f])
		await get_tree().create_timer(1.0 / 30.0).timeout
	print("Water: ", ProjectSettings.globalize_path(DIR))
	get_tree().quit()
