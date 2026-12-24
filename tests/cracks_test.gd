extends Node
## Open cracks charge the blows: the less Integrity Elia has, the more Overclock a blow
## that lands gives him; not in the Overdrive, nor from one that glances off. FIRMWARE
## explains it once, and mending with gold takes it away.
## Run: godot --headless --audio-driver Dummy --path . res://tests/cracks_test.tscn
## With a window and `-- --capture` it saves the HUD in user://cracks.

const DIR := "user://cracks"

var fails := 0
var capture := false
var main: Node
var p: Player


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	capture = "--capture" in OS.get_cmdline_user_args()
	_run.call_deferred()


func _check(cond: bool, msg: String) -> void:
	print(("  ok   " if cond else "  FAIL ") + msg)
	if not cond:
		fails += 1


func _steps(n: int) -> void:
	for i in n:
		await get_tree().physics_frame


func _tap(action: String, wait := 2) -> void:
	Input.action_press(action)
	await _steps(2)
	Input.action_release(action)
	await _steps(wait)


func _shot(name: String) -> void:
	if capture:
		RenderingServer.force_draw(false)
		get_viewport().get_texture().get_image().save_png("%s/%s.png" % [DIR, name])


## One punch at `foe`, who stands still in front of him: the Overclock it gave.
func _punch(foe: Crawler, integrity: int) -> float:
	GameState.integrity = integrity
	GameState.overclock = 50.0  # over PASSIVE_CAP: only blows can raise it
	foe.hp = 3
	p.global_position = foe.global_position + Vector2(-22, Crawler.HALF_H)
	p.velocity = Vector2.ZERO
	p.facing = 1
	await _steps(30)  # past the last punch's cooldown
	await _tap("attack", 4)
	return GameState.overclock - 50.0


func _run() -> void:
	DirAccess.make_dir_recursive_absolute(DIR)
	GameState.save_path = "user://cracks_test_save.json"
	GameState.memories_read["intro"] = true
	main = load("res://scenes/main.tscn").instantiate()
	main.show_title = false
	main.start_room = "lab"
	add_child(main)
	await _steps(90)
	p = main.player
	var foe: Crawler
	for n in main.room.get_children():
		if n is Crawler:
			foe = n
	foe.set_physics_process(false)  # it stands still
	foe.global_position = Vector2(26 * 16.0, 21 * 16.0 - Crawler.HALF_H)

	_check(await _punch(foe, 5) == 6.0 and not get_tree().paused, "whole: a blow gives 6")
	await _shot("0_whole")
	var got: float = await _punch(foe, 4)
	_check(got == 8.0, "a shard missing: 8 (%.0f)" % got)
	_check(get_tree().paused and GameState.memories_read.has("open_cracks"), "and FIRMWARE explains it")
	await _steps(90)
	await _shot("1_explained")
	for i in 40:
		if not get_tree().paused:
			break
		await _tap("interact", 3)
	await _steps(20)
	got = await _punch(foe, 1)
	_check(got == 14.0 and not get_tree().paused, "on his last shard: 14, and nothing more to explain (%.0f)" % got)
	await _shot("2_last_shard")
	await _steps(30)
	await _shot("3_last_shard_later")

	GameState.set_overdrive(true)
	got = await _punch(foe, 1)
	_check(got < 6.0, "in the Overdrive the cracks add nothing (%.1f, its drain included)" % got)
	await _shot("4_overdrive")
	GameState.set_overdrive(false)
	foe.armored = true
	_check(await _punch(foe, 1) == 0.0, "a blow that glances off gives nothing, cracks or not")
	foe.armored = false
	GameState.fragments = GameState.REPAIR_COST
	GameState.integrity = 4
	GameState.repair()
	_check(await _punch(foe, GameState.integrity) == 6.0, "mended with gold: 6 again")

	print("RESULT: %s (%d failures)" % ["PASS" if fails == 0 else "FAIL", fails])
	get_tree().quit(1 if fails else 0)
