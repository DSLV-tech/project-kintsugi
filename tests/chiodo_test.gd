extends Node
## Headless playtest of Chiodo, the companion dog: he waits in the Sfioratore,
## dog_meet plays when Elia comes near, then he follows Elia into other rooms,
## keeps up, catches up when left behind, bites a plain enemy now and then and
## keeps away from a boss.
## Run: godot --headless --audio-driver Dummy --path . res://tests/chiodo_test.tscn

const TILE := 16.0
const SAVE := "user://chiodo_test_save.json"

var main: Node
var p: Player
var fails := 0


func _ready() -> void:
	_run.call_deferred()


func _frames(n: int) -> void:
	for i in n:
		await get_tree().physics_frame


func _check(cond: bool, msg: String) -> void:
	print(("  ok   " if cond else "  FAIL ") + msg)
	if not cond:
		fails += 1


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


func _dogs() -> int:
	return main.room.get_children().filter(func(n: Node) -> bool: return n is Chiodo).size()


func _floor(col: int, row: int) -> Vector2:
	return Vector2((col + 0.5) * TILE, (row + 1) * TILE)


func _run() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	GameState.save_path = SAVE
	main = load("res://scenes/main.tscn").instantiate()
	main.show_title = false
	add_child(main)
	await _frames(200)
	p = main.player
	await _close_dialogue()
	GameState.memories_read["first_reject"] = true
	GameState.memories_read["first_hounds"] = true  # the hounds' lines would pause the meeting

	print("== Before the Serbatoi he is nowhere")
	await _room("workshop")
	_check(_dogs() == 0, "no Chiodo before dog_meet")

	print("== Sfioratore: he waits by the cradle")
	await _room("sfioratore", "1")
	await _close_dialogue()  # flood_enter
	var dog := _dog()
	_check(dog != null and dog.waiting, "Chiodo sits waiting in the Sfioratore")
	if dog == null:
		_finish()
		return
	var spot := dog.global_position
	await _put(spot + Vector2(5 * TILE, 0))
	await _frames(20)
	_check(not GameState.memories_read.has("dog_meet"), "not yet, from five tiles")
	await _put(spot + Vector2(3 * TILE, 0))
	await _frames(10)
	_check(GameState.memories_read.has("dog_meet"), "dog_meet plays when Elia comes near")
	_check(get_tree().paused, "the meeting is a dialogue")
	await _close_dialogue()
	_check(not dog.waiting, "then he follows")

	print("== Officina: he comes in with Elia and keeps up")
	await _room("workshop")
	_check(_dogs() == 1, "one Chiodo in the next room")
	for n in main.room.get_children():
		if n is Enemy:
			n.queue_free()
	await _put(_floor(3, 18))
	await _frames(30)
	dog = _dog()
	var from := dog.global_position.x
	Input.action_press("move_right")
	await _frames(70)
	Input.action_release("move_right")
	await _frames(90)
	var gap := absf(dog.global_position.x - p.global_position.x)
	_check(dog.global_position.x - from > 6 * TILE, "he trots after Elia (%.0f px)" % (dog.global_position.x - from))
	_check(gap < 50.0 and dog.global_position.x < p.global_position.x, "and stops at heel behind him (%.0f px)" % gap)
	_check(dog.is_on_floor(), "on the floor")

	print("== Left behind, he catches up")
	await _put(_floor(20, 18))
	dog.global_position = _floor(2, 18)
	await _frames(10)
	gap = dog.global_position.distance_to(p.global_position)
	_check(gap < 40.0, "from 18 tiles away he reappears at heel (%.0f px)" % gap)

	print("== He bites a plain enemy now and then")
	await _put(_floor(3, 18))
	await _frames(60)
	var cr := Crawler.new()
	cr.position = _floor(6, 18) - Vector2(0, Crawler.HALF_H)
	main.room.add_child(cr)
	await _frames(2)
	cr.process_mode = Node.PROCESS_MODE_DISABLED  # it stands still and harms no one
	var hp0 := cr.hp
	seed(12)
	dog._cool = 0.0
	var bitten := false
	for i in 1800:  # each try is a coin toss: 600 ran out now and then
		await _frames(1)
		if not is_instance_valid(cr) or cr.hp < hp0:
			bitten = true
			break
	_check(bitten, "Chiodo growls, leaps and bites the Rigetto")
	if is_instance_valid(cr):
		cr.queue_free()

	print("== A boss in the room: he hangs back")
	await _room("sala_moduli")
	dog = _dog()
	_check(dog != null and dog._boss_near(), "he knows the Archivista is there")
	dog._cool = 0.0
	var boss: Array = main.room.get_children().filter(func(n: Node) -> bool: return n is Archivista)
	_check(boss.size() == 1 and dog._prey() != boss[0], "and never picks it to bite")
	await _frames(240)
	if boss.size() == 1:
		var bx: float = boss[0].global_position.x
		var side := signf(dog.global_position.x - p.global_position.x) == signf(p.global_position.x - bx)
		_check(side and dog.is_on_floor(), "he keeps Elia between himself and the boss (dog %.0f, Elia %.0f, boss %.0f)"
			% [dog.global_position.x, p.global_position.x, bx])

	print("== Every room, every door: he comes in, stays dry, on his feet, near")
	for k in RoomsData.DIALOGUES.keys():  # no lines to pause the walk-ins
		GameState.memories_read[k] = true
	GameState.max_integrity = 99
	var odd: Array[String] = []
	var entries := 0
	for id: String in RoomsData.ROOMS.keys():
		for d: String in (RoomsData.info(id).get("doors", {}) as Dictionary).keys():
			await _room(id, d)
			get_tree().paused = false
			await _frames(85)
			var air := 0
			for i in 60:
				await _frames(1)
				dog = _dog()
				if dog and not dog.is_on_floor():
					air += 1
			GameState.integrity = 99
			entries += 1
			dog = _dog()
			if dog == null:
				odd.append("%s:%s no dog" % [id, d])
				continue
			var wet: bool = main.room.is_water_at(dog.global_position + Vector2(0, -4))
			var far := dog.global_position.distance_to(p.global_position)
			if wet or air > 15 or far > 90.0:
				odd.append("%s:%s wet %s, %d frames in the air, %.0f px" % [id, d, wet, air, far])
	_check(odd.is_empty(), "%d entries, all fine %s" % [entries, odd])

	print("== Saved")
	GameState.autosave = true
	GameState.save_game()
	GameState.autosave = false
	var text := FileAccess.get_file_as_string(SAVE)
	_check(text.contains("dog_meet"), "dog_meet is in the save")
	_finish()


func _finish() -> void:
	DirAccess.remove_absolute(ProjectSettings.globalize_path(SAVE))
	print("CHIODO %s (%d fails)" % ["PASS" if fails == 0 else "FAIL", fails])
	get_tree().quit(1 if fails else 0)
