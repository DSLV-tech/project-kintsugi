extends Node
## Captures a short frame sequence per room so ambient animations (water, shocks)
## can be checked in motion against the painted plate. Not part of the build.

const DIR := "user://anim"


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
	# Ducts from several camera positions: level objects must stay put while the
	# parallax plate slides behind them.
	main._load_room("ducts", "1", false)
	for i in 60: await get_tree().process_frame
	for tx in [6, 20, 34, 46]:
		main.player.global_position = Vector2(tx * 16, 18 * 16)
		main.player.velocity = Vector2.ZERO
		for i in 30: await get_tree().process_frame
		for f in 6:
			RenderingServer.force_draw(false)
			get_viewport().get_texture().get_image().save_png("%s/ducts_x%02d_%d.png" % [DIR, tx, f])
			await get_tree().create_timer(0.12).timeout
	for room in [["ducts", "1"], ["lab", "1"], ["archive", "5"], ["workshop", "4"]]:
		main._load_room(room[0], room[1], false)
		for i in 90: await get_tree().process_frame
		if room[0] == "workshop":
			main.player.global_position = Vector2(27 * 16, 19 * 16)
		for i in 20: await get_tree().process_frame
		main.player.set_physics_process(false)
		for f in 12:
			RenderingServer.force_draw(false)
			get_viewport().get_texture().get_image().save_png("%s/%s_%02d.png" % [DIR, room[0], f])
			await get_tree().create_timer(0.07).timeout
	print("Anim: ", ProjectSettings.globalize_path(DIR))
	get_tree().quit()
