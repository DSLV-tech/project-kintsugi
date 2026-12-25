extends Node
## The pipes' water in play: 2.4 s of the pour and the drips in the ducts, one frame in
## 1/30 s, without HUD or Elia (user://water). Not part of the build.

const DIR := "user://water"
const FRAMES := 72


func _ready() -> void:
	DirAccess.make_dir_recursive_absolute(DIR)
	for beat in ["intro", "c4_mark"]:
		GameState.memories_read[beat] = true
	var main: Node = load("res://scenes/main.tscn").instantiate()
	main.show_title = false
	main.start_room = "ducts"
	add_child(main)
	for i in 40: await get_tree().physics_frame
	main.hud.visible = false
	main.player.process_mode = Node.PROCESS_MODE_DISABLED
	main.player.visible = false
	var cam := Camera2D.new()
	cam.zoom = main.camera.zoom
	cam.position = Vector2(19 * 16, 17.3 * 16)
	main.room.add_child(cam)
	cam.make_current()
	var shots: Array[Image] = []
	for f in FRAMES:  # kept in memory: writing between frames would slow the water down
		await get_tree().create_timer(1.0 / 30.0).timeout
		await RenderingServer.frame_post_draw
		shots.append(get_viewport().get_texture().get_image())
	WorkerThreadPool.wait_for_group_task_completion(WorkerThreadPool.add_group_task(
		func(f: int) -> void: shots[f].save_png("%s/w_%02d.png" % [DIR, f]), FRAMES, 4))
	print("Water: ", ProjectSettings.globalize_path(DIR))
	get_tree().quit()
