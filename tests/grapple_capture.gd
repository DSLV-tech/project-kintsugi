extends Node
## A swing over the first pit of the Filo d'oro prototype, frame by frame, plus
## the ring marked as a target; then the wire in a fight ("prova_lotta"): a plate
## torn off, a drone pulled down. For a visual check. Not part of the build.

const DIR := "user://grapple"


func _ready() -> void:
	DirAccess.make_dir_recursive_absolute(DIR)
	GameState.unlock("dash")
	GameState.unlock("grapple")
	var main: Node = load("res://scenes/main.tscn").instantiate()
	main.show_title = false
	main.start_room = "prova_filo"
	add_child(main)
	await get_tree().create_timer(2.5).timeout
	main.hud.visible = false
	var p: Player = main.player
	p.global_position = Vector2(11.4 * 16, 12 * 16)
	await get_tree().create_timer(0.6).timeout
	await _shot("target")
	Input.action_press("move_right")
	Input.action_press("grapple")
	for f in 14:
		for i in 3:
			await get_tree().physics_frame
		await _shot("swing_%02d" % f)
	Input.action_release("grapple")
	for f in 6:
		for i in 3:
			await get_tree().physics_frame
		await _shot("fly_%02d" % f)
	Input.action_release("move_right")
	await _fight(main)
	get_tree().quit()


func _fight(main: Node) -> void:
	await main._load_room("prova_lotta", "P", false)
	var p: Player = main.player
	var drones: Array[Drone] = []
	var r: Crawler = null
	for n in main.room.get_children():
		if n is Drone:
			drones.append(n)
			n._cool = 999.0
		elif n is Crawler:
			n.set_physics_process(false)
			if r == null or n.position.x < r.position.x:
				r = n
	p.global_position = r.global_position + Vector2(-40, Crawler.HALF_H)
	p.facing = 1
	await get_tree().create_timer(0.8).timeout
	await _shot("fight_plate_target")
	Input.action_press("attack")
	await get_tree().physics_frame
	await get_tree().physics_frame
	Input.action_release("attack")
	await get_tree().create_timer(0.4).timeout
	Input.action_press("grapple")
	for f in 8:
		await get_tree().physics_frame
		await get_tree().physics_frame
		await _shot("fight_plate_%02d" % f)
	Input.action_release("grapple")
	await get_tree().create_timer(0.3).timeout
	await _shot("fight_plate_floor")
	var d := drones[0]
	p.global_position = Vector2(d.global_position.x - 70, 12 * 16)
	await get_tree().create_timer(0.8).timeout
	await _shot("fight_drone_target")
	Input.action_press("grapple")
	for f in 10:
		for i in 3:
			await get_tree().physics_frame
		await _shot("fight_drone_%02d" % f)
	Input.action_release("grapple")
	await get_tree().create_timer(1.0).timeout
	await _shot("fight_drone_down")
	await get_tree().create_timer(1.2).timeout
	await _shot("fight_drone_wake")


func _shot(name: String) -> void:
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("%s/%s.png" % [DIR, name])
