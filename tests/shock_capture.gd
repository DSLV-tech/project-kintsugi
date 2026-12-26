extends Node
## The Cantore's arc of current as a film strip: the warning, the strike and what it leaves,
## one frame in 1/30 s (user://shock/f_NN.png). With "-- wave", its other current instead:
## the ripple along the floor, from the drum to Elia and past him. Not part of the build.

const DIR := "user://shock"
const FRAMES := 44


func _ready() -> void:
	DirAccess.make_dir_recursive_absolute(DIR)
	for f in DirAccess.get_files_at(DIR):
		DirAccess.remove_absolute(DIR + "/" + f)
	for beat in ["intro", "cantore_intro"]:
		GameState.memories_read[beat] = true
	var main: Node = load("res://scenes/main.tscn").instantiate()
	main.show_title = false
	main.start_room = "quadro"
	add_child(main)
	for i in 60: await get_tree().physics_frame
	var c: Cantore = main.room.get_children().filter(func(n: Node) -> bool: return n is Cantore)[0]
	var p: Player = main.player
	p.global_position = Vector2(c.global_position.x + 80.0, c.floor_y - 1.0)
	p.facing = -1
	p.invuln_t = 999.0
	main.hud.visible = false
	var wave := "wave" in OS.get_cmdline_user_args()
	if wave:
		c.set_physics_process(false)
		c.global_position.y = c.floor_y - Cantore.SING_UP
		p.global_position.x = c.global_position.x + 90.0
		for i in 40: await get_tree().physics_frame
		c._beat = 3
		c._sing(p)
	for i in (0 if wave else 400):
		await get_tree().physics_frame
		if not get_tree().get_nodes_in_group("cantore_column").is_empty():
			break
	var shots: Array[Image] = []
	for f in FRAMES:
		await get_tree().create_timer(1.0 / 30.0).timeout
		await RenderingServer.frame_post_draw
		shots.append(get_viewport().get_texture().get_image())
	WorkerThreadPool.wait_for_group_task_completion(WorkerThreadPool.add_group_task(
		func(f: int) -> void: shots[f].save_png("%s/f_%02d.png" % [DIR, f]), FRAMES, 4))
	print("Shock: ", ProjectSettings.globalize_path(DIR))
	get_tree().quit()
