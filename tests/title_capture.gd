extends Node
## The title screen and the intro of a new game, frame by frame, for a visual
## check (user://title). Not part of the build.

const DIR := "user://title"


func _shot(name: String) -> void:
	RenderingServer.force_draw(false)
	get_viewport().get_texture().get_image().save_png("%s/%s.png" % [DIR, name])


func _ready() -> void:
	DirAccess.make_dir_recursive_absolute(DIR)
	for f in DirAccess.get_files_at(DIR):
		DirAccess.remove_absolute(DIR + "/" + f)
	var main: Node = load("res://scenes/main.tscn").instantiate()
	add_child(main)
	var title: Title = main.get_children().filter(func(n: Node) -> bool: return n is Title)[0]
	var t0 := Time.get_ticks_msec()
	var k := 0
	# The title as it appears, then held.
	while Time.get_ticks_msec() - t0 < 4000:
		await get_tree().create_timer(0.25).timeout
		_shot("title_%02d" % k)
		k += 1
	title._start_intro()
	t0 = Time.get_ticks_msec()
	k = 0
	while is_instance_valid(title) and title._phase != "done" and Time.get_ticks_msec() - t0 < 30000:
		await get_tree().create_timer(0.25).timeout
		_shot("intro_%02d" % k)
		k += 1
	print("Title: ", ProjectSettings.globalize_path(DIR), " (", k, " intro frames)")
	get_tree().quit()
