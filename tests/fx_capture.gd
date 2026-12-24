extends Node
## The effects drawn in code, one row each, at five moments of their life: Fx, HitFx and
## Elia's own (fist, osteotomo, dash, repair). One pixel of the sheet is one texel.
## Output: user://fx/sheet_<n>.png. The window must be visible.
## Run: godot --audio-driver Dummy --fixed-fps 60 --path . res://tests/fx_capture.tscn

const DIR := "user://fx"
const FRAMES := [2, 6, 12, 20, 32]
const CELL := Vector2i(200, 128)  ## texels
const ROWS := 7  ## per sheet
const FLOOR := 21 * 16.0
const AT := Vector2(18 * 16.0, FLOOR)

var main: Node
var p: Player
var cells: Array = []  # rows of Images
var names: PackedStringArray = []


func _frames(n: int) -> void:
	for i in n:
		await get_tree().process_frame


func _shot(middle: Vector2) -> Image:
	RenderingServer.force_draw(false)
	var view := get_viewport()
	var img := view.get_texture().get_image()
	var k := img.get_width() / view.get_visible_rect().size.x
	var zoom: Vector2 = view.get_canvas_transform().get_scale()
	var c := Vector2i((view.get_canvas_transform() * middle * k).round())
	var px := maxi(1, roundi(zoom.x * k / Art.SCALE))  # screen pixels to a texel
	var size := CELL * px
	var out := img.get_region(Rect2i(c - size / 2, size))
	out.resize(CELL.x, CELL.y, Image.INTERPOLATE_NEAREST)
	return out


## `start` sets the effect off; `hold` is called every frame after it.
func _row(name: String, start: Callable, hold := Callable(), middle := AT + Vector2(0, -22)) -> void:
	start.call()
	var row := []
	for i in FRAMES[-1] + 1:
		await get_tree().process_frame
		if hold.is_valid():
			hold.call()
		if i in FRAMES:
			row.append(_shot(middle))
	names.append(name)
	cells.append(row)
	await _frames(50)


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	DirAccess.make_dir_recursive_absolute(DIR)
	GameState.save_path = "user://fx_capture_save.json"
	for id: String in RoomsData.DIALOGUES:
		GameState.memories_read[id] = true
	for a in ["dash", "grapple", "resin", "chisel"]:
		GameState.unlock(a)
	main = load("res://scenes/main.tscn").instantiate()
	main.show_title = false
	main.start_room = "lab"
	add_child(main)
	await _frames(150)
	p = main.player
	for n in main.room.get_children():
		if n is Enemy or n is Interactable or n is Pickup:
			n.queue_free()
	p.global_position = AT
	await _frames(90)
	p.visible = false
	var room: Node = main.room
	var body := AT + Vector2(0, -24)
	var foot := AT + Vector2(0, -2)

	await _row("colpo a segno", func() -> void: Fx.burst(room, body, Palette.HOSTILE, 6, 70.0))
	await _row("nemico battuto", func() -> void: Fx.burst(room, body, Palette.GOLD, 16, 110.0))
	await _row("corto", func() -> void: Fx.burst(room, body, Palette.ELECTRIC, 16, 120.0))
	await _row("polvere", func() -> void: Fx.dust(room, foot, 16, 110.0))
	await _row("muro", func() -> void:
		Fx.dust(room, body, 24, 130.0)
		Fx.burst(room, body, Palette.GOLD_HOT, 10, 100.0))
	await _row("acido", func() -> void: Fx.drops(room, body, Washer.ACID, 14, 90.0))
	await _row("cura", func() -> void: Fx.motes(room, body, Palette.GOLD, 24, 80.0))
	p.visible = true
	for kind: String in HitFx.LIFE:
		var tint: Color = {"grab": Color("a8522e"), "slash": Color("ffd9d0")}.get(kind, Palette.HOSTILE)
		await _row(kind, func() -> void: HitFx.play(room, AT + Vector2(-5, -float(HitFx.HEIGHT[kind])), kind, 1.0, tint))
	await _row("pugno", func() -> void: Input.action_press("attack"), func() -> void: Input.action_release("attack"))
	await _row("osteotomo", func() -> void: Input.action_press("attack"))
	Input.action_release("attack")
	await _frames(60)
	p.global_position = AT - Vector2(40, 0)
	await _frames(40)
	await _row("scatto", func() -> void: Input.action_press("dash"), func() -> void: Input.action_release("dash"), AT + Vector2(6, -22))
	p.global_position = AT
	await _frames(60)
	GameState.fragments = 50
	GameState.integrity = 1
	await _row("riparazione", func() -> void: Input.action_press("repair"))
	Input.action_release("repair")

	for s in ceili(cells.size() / float(ROWS)):
		var rows := cells.slice(s * ROWS, (s + 1) * ROWS)
		var sheet := Image.create(CELL.x * FRAMES.size(), CELL.y * rows.size(), false, rows[0][0].get_format())
		for y in rows.size():
			for x in FRAMES.size():
				sheet.blit_rect(rows[y][x], Rect2i(Vector2i.ZERO, CELL), Vector2i(x, y) * CELL)
		sheet.save_png("%s/sheet_%d.png" % [DIR, s])
		print("sheet_%d: %s" % [s, ", ".join(names.slice(s * ROWS, (s + 1) * ROWS))])
	print("Effetti: ", ProjectSettings.globalize_path(DIR))
	DirAccess.remove_absolute(ProjectSettings.globalize_path(GameState.save_path))
	get_tree().quit()
