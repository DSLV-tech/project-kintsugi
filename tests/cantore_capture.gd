extends Node
## The Quadro Generale: phase 1 (cables, a column's mark), phase 2 (singing,
## mouths and the latency wave), beaten. Output: user://cantore. Window visible.

const DIR := "user://cantore"
var main: Node


func _wait(n: int) -> void:
	for i in n:
		await get_tree().physics_frame


func _shot(name: String) -> void:
	RenderingServer.force_draw(false)
	get_viewport().get_texture().get_image().save_png("%s/%s.png" % [DIR, name])


func _close() -> void:
	for i in 40:
		if not get_tree().paused:
			return
		Input.action_press("interact")
		await _wait(2)
		Input.action_release("interact")
		await _wait(3)


func _ready() -> void:
	DirAccess.make_dir_recursive_absolute(DIR)
	GameState.save_path = "user://cantore_capture_save.json"
	for b in ["intro", "cantore_intro", "cantore_wake", "cantore_end"]:
		GameState.memories_read[b] = true
	GameState.memories_read.erase("cantore_end")
	GameState.unlock("chisel")
	GameState.max_integrity = 5
	GameState.integrity = 5
	main = load("res://scenes/main.tscn").instantiate()
	main.show_title = false
	main.start_room = "quadro"
	add_child(main)
	await _wait(90)
	var c: Cantore = main.room.get_children().filter(func(n: Node) -> bool: return n is Cantore)[0]
	var p: Player = main.player
	p.global_position = Vector2(c.global_position.x + 90.0, c.floor_y - 1.0)
	p.facing = -1
	await _wait(80)
	_shot("1_cables")
	var warned := false
	for i in 240:  # an arc of current: the dotted warning, then the strike
		await _wait(1)
		var cols := get_tree().get_nodes_in_group("cantore_column")
		if not warned and cols.any(func(n: Node) -> bool: return n._t > 0.5):
			warned = true
			_shot("1d_warn")
		if cols.any(func(n: Node) -> bool: return n._t > Cantore.Column.WARN + 0.05):
			_shot("1c_column")
			break
	c._cables[2].open()  # the one in view: sparks, then the dead stub
	await _wait(6)
	_shot("1b_cut")
	c._cables[0].open()
	c._cables[1].open()
	await _wait(70)
	_shot("2_two_cut")
	c._cables[3].open()
	await _wait(10)
	await _close()
	await _wait(150)
	_shot("3_singing")
	var shots := {"3c_opening": 0.3, "3d_flying": 0.9}
	for i in 300:  # a mouth opening at the node, then in flight
		await _wait(1)
		var sig := get_tree().get_nodes_in_group("cantore_song").filter(func(n: Node) -> bool: return n is Cantore.Mouth)
		if sig.is_empty():
			continue
		for k in shots.keys():
			if sig[0]._t >= shots[k]:
				_shot(k)
				shots.erase(k)
		if shots.is_empty():
			break
	for i in 240:  # a latency ripple on the floor
		await _wait(1)
		if get_tree().get_nodes_in_group("cantore_song").any(func(n: Node) -> bool: return n is Cantore.LatencyWave):
			await _wait(12)
			_shot("3b_wave")
			break
	await _wait(80)
	_shot("4_singing")
	c.hit(1, p.global_position)
	await _wait(3)
	_shot("4b_hit")
	c.hp = 1
	c.hit(1, p.global_position)
	await _wait(5)
	await _close()
	await _wait(60)
	_shot("5_beaten")
	print("Cantore: ", ProjectSettings.globalize_path(DIR))
	DirAccess.remove_absolute(ProjectSettings.globalize_path(GameState.save_path))
	get_tree().quit()
