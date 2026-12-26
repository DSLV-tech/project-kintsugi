extends Node
## Film strips of single moves, a crop every few frames on one sheet: the dog's jump, blows
## on a feral cat (the first and the last), the pistola a resina on a wall and on a Rigetto,
## the gorilla going down, the armour plate walked, struck and torn off.
## MOVE=dog|cat|resin|gorilla|plate picks one. The window must be visible.
## Output: user://mosse/<move>.png

const TILE := 16.0
const DIR := "user://mosse"
const CROP := Vector2(150, 90)
const COLS := 5

var main: Node
var p: Player
var film: Array[Image] = []


func _wait(n: int) -> void:
	for i in n:
		await get_tree().physics_frame


func _grab(focus: Vector2) -> void:
	RenderingServer.force_draw(false)
	var vp := get_viewport()
	var cam := vp.get_camera_2d()
	var img := vp.get_texture().get_image()
	var k := float(img.get_width()) / vp.get_visible_rect().size.x
	var at := ((focus - cam.get_screen_center_position()) * cam.zoom + vp.get_visible_rect().size * 0.5) * k
	var size := Vector2i(CROP * cam.zoom * k)
	var from := (Vector2i(at) - size / 2).clamp(Vector2i.ZERO, img.get_size() - size)
	film.append(img.get_region(Rect2i(from, size)))


## `n` crops, one every `every` physics frames, round `focus` (a point or a node).
func _roll(focus: Variant, n: int, every: int, off := Vector2.ZERO) -> void:
	var last := Vector2.ZERO
	for i in n:
		if focus is Vector2:
			last = focus
		elif is_instance_valid(focus):
			last = focus.global_position
		_grab(last + off)
		await _wait(every)


func _of(t: Variant) -> Array:
	return main.room.get_children().filter(func(n: Node) -> bool: return is_instance_of(n, t))


func _ready() -> void:
	var move := OS.get_environment("MOVE")
	DirAccess.make_dir_recursive_absolute(DIR)
	GameState.save_path = "user://mosse_%s_save.json" % move
	for id in ["intro", "first_reject", "first_cat", "first_hounds", "gorilla_meet"]:
		GameState.memories_read[id] = true
	GameState.unlock("resin")
	main = load("res://scenes/main.tscn").instantiate()
	main.show_title = false
	main.start_room = {"dog": "workshop", "cat": "contain", "resin": "prova_resina", "gorilla": "recinto", "plate": "settori"}[move]
	add_child(main)
	p = main.player
	p.invuln_t = 9999.0
	await _wait(120)
	process_mode = Node.PROCESS_MODE_ALWAYS
	await call("_" + move)
	var cell := film[0].get_size()
	var sheet := Image.create(cell.x * COLS, cell.y * ceili(film.size() / float(COLS)), false, film[0].get_format())
	for i in film.size():
		sheet.blit_rect(film[i], Rect2i(Vector2i.ZERO, cell), Vector2i(i % COLS, i / COLS) * cell)
	sheet.save_png("%s/%s.png" % [DIR, move])
	print("Mosse: %s/%s.png %s" % [ProjectSettings.globalize_path(DIR), move, sheet.get_size()])
	DirAccess.remove_absolute(ProjectSettings.globalize_path(GameState.save_path))
	get_tree().quit()


## Through the lines on screen, if any.
func _close() -> void:
	for i in 200:
		if not get_tree().paused:
			return
		Input.action_press("interact")
		for k in 3:
			await get_tree().process_frame
		Input.action_release("interact")
		for k in 3:
			await get_tree().process_frame


## Up the ledge after Elia, then down again.
func _dog() -> void:
	for e in _of(Enemy):
		e.queue_free()
	var d := Chiodo.new()
	d.position = p.position
	main.room.add_child(d)
	await _wait(20)
	for side in [40, -60]:
		p.global_position += Vector2(side * 1.0, 0)
		await _wait(60)
	Input.action_press("move_right")
	Input.action_press("jump")
	for i in 400:
		await _wait(1)
		if i % 40 == 20:
			Input.action_release("jump")
		elif i % 40 == 39:
			Input.action_press("jump")
		if d._air > 0.0:
			break
	Input.action_release("jump")
	await _roll(d, 15, 3)
	Input.action_release("move_right")


func _cat() -> void:
	await _close()
	var c: WardCat = _of(WardCat).filter(func(n: WardCat) -> bool: return n.feral)[0]
	var spot := c.global_position + Vector2(-30, 0)
	c.global_position = spot
	p.global_position = spot + Vector2(-26, WardCat.HALF_H)
	p.facing = 1
	await _wait(8)
	await _close()
	c.hit(1, p.global_position)
	await _roll(spot, 10, 3, Vector2(20, -14))
	if is_instance_valid(c):
		c.hit(5, p.global_position)
	await _roll(spot, 10, 4, Vector2(45, -14))
	await _wait(130)
	await _roll(spot, 5, 4, Vector2(45, -14))


func _resin() -> void:
	GameState.overclock = 100.0
	p.global_position = Vector2(18 * TILE, 12 * TILE)
	p.facing = 1
	await _wait(10)
	Input.action_press("resin")
	await _roll(p, 15, 2, Vector2(40, -24))
	Input.action_release("resin")
	var r: Crawler = _of(Crawler)[0]
	p.global_position = r.global_position + Vector2(64, Crawler.HALF_H)
	p.facing = -1
	GameState.overclock = 100.0
	await _wait(4)
	p.facing = -1
	Input.action_press("resin")
	await _wait(8)
	await _roll(r, 5, 6, Vector2(20, -4))
	Input.action_release("resin")
	await _roll(r, 5, 40, Vector2(20, -4))


func _gorilla() -> void:
	var g: Gorilla = _of(Gorilla)[0]
	p.global_position = g.global_position + Vector2(-50, Gorilla.HALF_H)
	g.hp = 1
	g._glue_t = 1.0
	g.hit(1, p.global_position)
	await _roll(g, 10, 15, Vector2(0, -6))
	while not get_tree().paused:
		await _wait(1)
	await _close()
	await _roll(g, 15, 12, Vector2(0, -6))


func _plate() -> void:
	await _close()
	var r: Crawler = _of(Crawler).filter(func(c: Crawler) -> bool: return c.armored)[0]
	for side in [-1, 1]:
		r.dir = side
		p.global_position = r.global_position + Vector2(-side * 60.0, Crawler.HALF_H)
		await _wait(4)
		await _roll(r, 5, 9)
	r.hit(1, p.global_position)
	await _roll(r, 5, 3)
	r.yank(p.global_position + Vector2(0, -20))
	await _roll(r, 10, 6)
