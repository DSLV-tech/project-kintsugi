extends Node
## Renders the robot animals for real: the calm cat in the Condotti, the feral one
## hissing and leaping, the hounds galloping and lunging in the Sfioratore basin.
## Output: user://beasts (path printed at the end). The window must be visible.

const DIR := "user://beasts"
const TILE := 16.0

var main: Node


func _shot(name: String) -> void:
	RenderingServer.force_draw(false)
	get_viewport().get_texture().get_image().save_png("%s/%s.png" % [DIR, name])


func _wait(n: int) -> void:
	for i in n:
		await get_tree().physics_frame


func _ready() -> void:
	DirAccess.make_dir_recursive_absolute(DIR)
	GameState.save_path = "user://beasts_capture_save.json"
	for beat in ["intro", "first_cat", "first_hounds", "flood_enter", "voce_1"]:
		GameState.memories_read[beat] = true
	main = load("res://scenes/main.tscn").instantiate()
	main.show_title = false
	add_child(main)
	await _wait(120)
	var p: Player = main.player
	p.invuln_t = 999.0

	main._load_room("ducts", "1", false)
	p.global_position = Vector2(34 * TILE, 19 * TILE)
	await _wait(30)
	_shot("cat_sitting")
	p.global_position = Vector2(38 * TILE, 19 * TILE)
	await _wait(14)
	_shot("cat_running")

	main._load_room("contain", "2", false)
	var cat: WardCat = main.room.get_children().filter(func(n: Node) -> bool: return n is WardCat)[0]
	p.global_position = cat.global_position + Vector2(-28, cat.HALF_H)
	for i in 90:
		await _wait(1)
		if cat._hiss > 0.0 and cat._hiss < 0.3:
			_shot("feral_hiss")
			break
	for i in 60:
		await _wait(1)
		if cat._leaping:
			await _wait(4)
			_shot("feral_leap")
			break

	main._load_room("sfioratore", "1", false)
	p.global_position = Vector2(15 * TILE, 20 * TILE)
	await _wait(20)
	_shot("hounds_gallop")
	var pack: Array = main.room.get_children().filter(func(n: Node) -> bool: return n is Hound)
	for i in 120:
		await _wait(1)
		if pack.any(func(h: Hound) -> bool: return h._crouch > 0.0):
			_shot("hounds_crouch")
			break
	for i in 60:
		await _wait(1)
		if pack.any(func(h: Hound) -> bool: return h._lunging):
			await _wait(5)
			_shot("hounds_lunge")
			break
	print("Beasts: ", ProjectSettings.globalize_path(DIR))
	DirAccess.remove_absolute(ProjectSettings.globalize_path(GameState.save_path))
	get_tree().quit()
