extends Node
## Captures Chiodo in the game (needs a window): waiting by the Sfioratore cradle,
## the meeting, trotting after Elia and sitting at heel in the Officina, growling
## and leaping at a Rigetto, hanging back in the Archivista's arena, and in the
## Vasca di Decantazione among water and catwalks. Crops in user://chiodo.
## Run: godot --audio-driver Dummy --path . res://tests/chiodo_capture.tscn

const TILE := 16.0
const SAVE := "user://chiodo_capture_save.json"
const DIR := "user://chiodo"
const CROP := Vector2(240, 135)

var main: Node
var p: Player


func _ready() -> void:
	_run.call_deferred()


func _frames(n: int) -> void:
	for i in n:
		await get_tree().process_frame


func _tap(action: String) -> void:
	Input.action_press(action)
	await _frames(2)
	Input.action_release(action)
	await _frames(1)


func _close_dialogue() -> void:
	for i in 40:
		if not get_tree().paused:
			return
		await _tap("interact")
		await _frames(3)
	await _frames(30)


func _room(id: String, door := "P") -> void:
	main._load_room(id, door, false)
	await _frames(5)


func _put(at: Vector2) -> void:
	p.global_position = at
	p.velocity = Vector2.ZERO
	await _frames(4)


func _dog() -> Chiodo:
	for n in main.room.get_children():
		if n is Chiodo:
			return n
	return null


func _floor(col: int, row: int) -> Vector2:
	return Vector2((col + 0.5) * TILE, (row + 1) * TILE)


func _shot(focus: Vector2, name: String, full := false) -> void:
	await _frames(1)
	var vp := get_viewport()
	var cam := vp.get_camera_2d()
	RenderingServer.force_draw(false)
	var img := vp.get_texture().get_image()
	var path := "%s/%s.png" % [DIR, name]
	if full:
		img.save_png(path)
		return
	var k := float(img.get_width()) / vp.get_visible_rect().size.x
	var sp := ((focus - cam.get_screen_center_position()) * cam.zoom + vp.get_visible_rect().size * 0.5) * k
	var size := Vector2i(CROP * cam.zoom * k)
	var r := Rect2i(Vector2i(sp) - size / 2, size)
	r.position = r.position.clamp(Vector2i.ZERO, Vector2i(img.get_width(), img.get_height()) - size)
	img.get_region(r).save_png(path)


func _mid() -> Vector2:
	return (_dog().global_position + p.global_position) * 0.5 + Vector2(0, -16)


func _run() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	DirAccess.make_dir_recursive_absolute(DIR)
	GameState.save_path = SAVE
	main = load("res://scenes/main.tscn").instantiate()
	main.show_title = false
	add_child(main)
	await _frames(200)
	p = main.player
	await _close_dialogue()
	GameState.memories_read["first_reject"] = true
	GameState.memories_read["first_hounds"] = true
	GameState.max_integrity = 99
	GameState.integrity = 99

	await _room("sfioratore", "1")
	await _close_dialogue()
	await _frames(30)
	await _shot(_mid(), "1_attende")
	var spot := _dog().global_position
	await _put(spot + Vector2(3 * TILE, 0))
	await _frames(40)
	await _shot(Vector2.ZERO, "2_incontro", true)
	await _close_dialogue()

	await _room("workshop")
	for n in main.room.get_children():
		if n is Enemy:
			n.queue_free()
	await _put(_floor(3, 18))
	await _frames(40)
	Input.action_press("move_right")
	await _frames(40)
	await _shot(_mid(), "3_trotta")
	await _frames(30)
	Input.action_release("move_right")
	await _frames(120)
	await _shot(_mid(), "4_seduto")

	await _put(_floor(3, 18))
	await _frames(90)
	var cr := Crawler.new()
	cr.position = _floor(6, 18) - Vector2(0, Crawler.HALF_H)
	main.room.add_child(cr)
	await _frames(2)
	cr.process_mode = Node.PROCESS_MODE_DISABLED
	seed(12)
	_dog()._cool = 0.0
	var growl := false
	for i in 900:
		await _frames(1)
		var d := _dog()
		if not growl and d._growl > 0.0:
			growl = true
			await _shot(d.global_position + Vector2(20, -10), "5_ringhia")
		elif d._leaping and d.velocity.y > -60.0:
			await _shot(d.global_position + Vector2(20, -10), "6_morde")
			break

	await _room("sala_moduli")
	await _frames(150)
	await _shot(_mid(), "7_boss_resta_indietro")

	await _room("vasca", "1")
	await _close_dialogue()
	await _frames(150)
	await _shot(_mid(), "8_vasca")
	DirAccess.remove_absolute(ProjectSettings.globalize_path(SAVE))
	print("CHIODO CAPTURE done: ", ProjectSettings.globalize_path(DIR))
	get_tree().quit()
