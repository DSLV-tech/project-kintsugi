extends Node
## Renders the feet of everything standing on the floor (the classes floor_sink_test
## checks), up to PER_CLASS of each, across every room: user://floor/all.png, one
## 120x80 crop each with the class name; the magenta tick marks the floor's top edge.
## Look at it after adding a standing enemy or prop. The window must be visible.

const DIR := "user://floor"
const PER_CLASS := 2
const CROP := Vector2i(120, 80)
var main: Node


func _wait(k: int) -> void:
	for i in k:
		await get_tree().physics_frame
		if get_tree().paused:
			get_tree().paused = false


func _feet(e: Node2D) -> Vector2:
	var half: float = e.get_script().get_script_constant_map().get("HALF_H", 0.0)
	return e.global_position + Vector2(0, half)


func _standing(e: Node) -> bool:
	if e is Cradle or e is Terminal or e is Altar or e is Valve:
		return true
	return e is Enemy and e.get_script().get_script_constant_map().has("HALF_H") \
		and not (e is Custode or e is Cantore)


func _ready() -> void:
	DirAccess.make_dir_recursive_absolute(DIR)
	GameState.save_path = "user://floor_capture_save.json"
	for id in RoomsData.DIALOGUES:
		GameState.memories_read[id] = true  # no dialogue over the feet
	for id in ["custode_end", "gorilla_end", "cantore_end", "lavandaio_end"]:
		GameState.memories_read.erase(id)  # but the bosses still spawn
	main = load("res://scenes/main.tscn").instantiate()
	main.show_title = false
	main.start_room = "lab"
	add_child(main)
	await _wait(60)
	var count := {}
	var crops: Array[Image] = []
	var names: PackedStringArray = []
	for id: String in RoomsData.ROOMS:
		var doors: Dictionary = RoomsData.ROOMS[id].get("doors", {})
		if doors.is_empty():
			continue
		main._load_room(id, doors.keys()[0], false)
		await _wait(20)
		main.hud.visible = false
		var todo: Array[Node2D] = []
		for e in main.room.get_children():
			if _standing(e):
				var cls: String = e.get_script().get_global_name()
				if count.get(cls, 0) < PER_CLASS:
					count[cls] = count.get(cls, 0) + 1
					todo.append(e)
		for e in todo:
			e.process_mode = Node.PROCESS_MODE_DISABLED
		for e in todo:
			main.player.invuln_t = 999.0
			main.player.global_position = _feet(e) + Vector2(90, -2)
			await _wait(40)
			var vp := e.get_viewport()
			RenderingServer.force_draw(false)
			var img := vp.get_texture().get_image()
			var cam := vp.get_camera_2d()
			var k := float(img.get_width()) / vp.get_visible_rect().size.x
			var sp := ((_feet(e) - cam.get_screen_center_position()) * cam.zoom + vp.get_visible_rect().size * 0.5) * k
			var r := Rect2i(Vector2i(sp) - Vector2i(CROP.x / 2, CROP.y - 20), CROP)
			r.position = r.position.clamp(Vector2i.ZERO, Vector2i(img.get_width(), img.get_height()) - CROP)
			var crop := img.get_region(r)
			crop.convert(Image.FORMAT_RGBA8)
			var tick := int(sp.y) - r.position.y
			if tick >= 0 and tick < CROP.y:
				for x in 6:
					crop.set_pixel(x, tick, Color.MAGENTA)
			crops.append(crop)
			names.append("%s %s" % [id, e.get_script().get_global_name()])
	var cols := 4
	var sheet := Image.create(CROP.x * cols, CROP.y * ceili(crops.size() / float(cols)), false, Image.FORMAT_RGBA8)
	for i in crops.size():
		sheet.blit_rect(crops[i], Rect2i(Vector2i.ZERO, CROP), Vector2i(i % cols * CROP.x, i / cols * CROP.y))
	sheet.save_png(DIR + "/all.png")
	print("FLOOR ", ", ".join(names))
	print("CAPTURES ", ProjectSettings.globalize_path(DIR))
	get_tree().quit()
