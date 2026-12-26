extends Node
## Headless playtest: drives the real game with simulated input.
## Run: godot --headless --path . res://tests/smoke_test.tscn

var main: Node
var gs: Node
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


func _place(tile_x: float, floor_row: int) -> void:
	var p: Player = main.player
	p.global_position = Vector2(tile_x * 16.0, floor_row * 16.0)
	p.velocity = Vector2.ZERO
	await _frames(4)
	# What is in reach is looked for once a frame, and on a slow machine a frame takes many
	# steps: wait for a whole one (the signal comes before the nodes' _process, so twice).
	await get_tree().process_frame
	await get_tree().process_frame


func _close_dialogue() -> void:
	for i in 40:
		if not get_tree().paused:
			return
		await _tap("interact")
		await _frames(3)


## Loads a room, starts at `start` (feet), holds `dir` and jumps (when x passes
## `jump_x`, or at once), keeping jump held; passes when memory `n` is collected.
func _reach_memory(room_id: String, start: Vector2, dir: String, n: int, jump_x := -1.0) -> void:
	main._load_room(room_id, "P", false)
	await _frames(5)
	var p: Player = main.player
	p.global_position = start
	p.velocity = Vector2.ZERO
	await _frames(6)
	var on_floor := p.is_on_floor()
	if dir != "":
		Input.action_press(dir)
	for i in 120:
		p.invuln_t = 5.0
		var past := jump_x < 0.0 or (p.global_position.x <= jump_x if dir == "move_left" else p.global_position.x >= jump_x)
		if past and not Input.is_action_pressed("jump"):
			Input.action_press("jump")
		await _frames(1)
		if gs.memories.has(n):
			break
	Input.action_release("jump")
	if dir != "":
		Input.action_release(dir)
	_check(on_floor and gs.memories.has(n), "%s: memory %d reached (from %s)" % [room_id, n, start / 16.0])
	_check(gs.memories_read.has("memory_%d" % n), "%s: memory %d plays its lines" % [room_id, n])
	await _close_dialogue()
	await _frames(20)


## From standing at `start`, one jump (holding `dir` for its first part) lands on
## the floor or catwalk whose top is `top_y`. Chained hop by hop, from the room's
## floor, this proves a raised spot can really be reached.
func _ledge_from_floor(room_id: String, start: Vector2, top_y: float, dir := "") -> void:
	main._load_room(room_id, "P", false)
	await _frames(5)
	var p: Player = main.player
	p.global_position = start
	p.velocity = Vector2.ZERO
	await _frames(6)
	var on_floor := p.is_on_floor()
	Input.action_press("jump")
	if dir != "":
		Input.action_press(dir)
	await _frames(20)
	if dir != "":
		Input.action_release(dir)
	await _frames(10)
	Input.action_release("jump")
	await _frames(40)
	_check(on_floor and p.is_on_floor() and absf(p.global_position.y - top_y) < 1.0,
		"%s: from %s one jump lands at y=%d (y=%d)" % [room_id, start / 16.0, top_y, p.global_position.y])


func _run() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	gs = GameState
	main = load("res://scenes/main.tscn").instantiate()
	if main.get_script() == null:  # a script that fails to compile must not pass quietly
		print("  FAIL main scene has no script (compile error above)\n\nRESULT: FAIL (1 failures)")
		get_tree().quit(1)
		return
	main.show_title = false
	add_child(main)
	await _frames(200)
	var p: Player = main.player
	print("== Intro")
	_check(gs.memories_read.has("intro") and get_tree().paused, "intro dialogue plays on start")
	await _close_dialogue()
	_check(not get_tree().paused, "intro closes")
	print("== Lab")
	_check(gs.current_room == "lab", "starts in lab")
	_check(p.is_on_floor(), "player stands on the floor")

	print("== Terminal dialogue")
	await _place(11, 21)
	_check(p.interactable is Terminal, "terminal in reach")
	await _tap("interact")
	_check(get_tree().paused, "dialogue pauses the game")
	await _close_dialogue()
	_check(not get_tree().paused, "dialogue closes")

	print("== Walk right to ducts")
	await _place(36, 21)
	Input.action_press("move_right")
	await _frames(60)
	Input.action_release("move_right")
	await _frames(40)
	_check(gs.current_room == "ducts", "door lab -> ducts")
	_check(gs.memories_read.has("c4_mark"), "the first of Brando's marks plays its lines")
	await _close_dialogue()

	print("== Ducts pit jump")
	await _place(9, 19)
	p.invuln_t = 5.0  # ignore the crawler patrolling the landing; the fluid ignores i-frames
	var hp: int = gs.integrity
	Input.action_press("move_right")
	for i in 120:
		await _frames(1)
		if p.global_position.x > 11.7 * 16 and p.is_on_floor():
			Input.action_press("jump")
		if p.global_position.x > 19 * 16:
			break
	Input.action_release("jump")
	Input.action_release("move_right")
	await _frames(20)
	_check(gs.integrity == hp, "cleared the 4-tile pit without damage (%d -> %d, invuln %.2f)" % [hp, gs.integrity, p.invuln_t])
	_check(p.global_position.x > 16 * 16, "landed past the pit (x=%d)" % p.global_position.x)

	print("== Attack a crawler")
	var crawlers: Array = main.room.get_children().filter(func(n): return n is Crawler)
	_check(crawlers.size() == 1, "one crawler in ducts")
	var frags: int = gs.fragments
	if crawlers.size() > 0:
		var c: Crawler = crawlers[0]
		for k in 8:
			if not is_instance_valid(c):
				break
			p.invuln_t = 5.0
			p.global_position = c.global_position + Vector2(-14, 5)
			p.facing = 1
			await _frames(2)
			await _tap("attack")
			await _frames(18)
		_check(not is_instance_valid(c), "crawler destroyed")
		_check(gs.fragments > frags, "crawler dropped fragments")
		await _frames(2)
		_check(get_tree().paused and gs.memories_read.has("first_reject"), "first kill plays the Reject dialogue")
		await _close_dialogue()

	print("== Through contain to workshop")
	main._load_room("contain", "2", false)
	await _frames(5)
	_check(get_tree().paused and gs.memories_read.has("voce_1"), "entering, a voice says good morning")
	await get_tree().create_timer(6.5).timeout  # longer than a tip lasts
	await _close_dialogue()
	await _frames(40)  # input stays locked briefly after a dialogue closes
	_check(main.hud.tip_label.modulate.a > 0.9 and main.hud.tip_label.text.contains("Overdrive"), "read slowly, it leaves the room's tip to be read after")
	await _place(16.5, 10)
	_check(p.is_on_floor(), "standing on upper catwalk")
	Input.action_press("move_right")
	Input.action_press("jump")
	await _frames(14)
	Input.action_release("jump")
	await _frames(30)
	Input.action_release("move_right")
	await _frames(10)
	_check(p.global_position.y <= 8 * 16 + 1 and p.global_position.x > 20 * 16, "climbed onto the central wall")
	await _place(33, 19)
	hp = gs.integrity
	Input.action_press("move_right")
	for i in 120:
		await _frames(1)
		if p.global_position.x > 35.7 * 16 and p.is_on_floor():
			Input.action_press("jump")
	Input.action_release("jump")
	await _frames(20)
	Input.action_release("move_right")
	_check(gs.integrity == hp and p.global_position.x > 40 * 16, "cleared containment pit")
	await _place(57, 19)
	Input.action_press("move_right")
	await _frames(40)
	Input.action_release("move_right")
	await _frames(40)
	_check(gs.current_room == "workshop", "door contain -> workshop")

	print("== Graft altar")
	await _place(26.5, 16)
	_check(p.interactable is Altar, "altar in reach")
	await _tap("interact")
	await _close_dialogue()
	_check(gs.has_ability("dash"), "dash unlocked")

	print("== Dash through the arc barrier")
	await _place(30.5, 19)
	Input.action_press("move_right")
	await _frames(2)
	Input.action_release("move_right")
	await _tap("dash")
	await _frames(20)
	_check(p.global_position.x > 33 * 16, "passed workshop barrier (x=%d)" % p.global_position.x)
	await _place(28, 19)
	Input.action_press("move_right")
	await _frames(40)
	Input.action_release("move_right")
	_check(p.global_position.x < 32 * 16, "barrier blocks without dash")

	print("== Lab barrier to archive")
	gs.memories_read["custode_end"] = true  # the fight has its own test (custode_test)
	main._load_room("lab", "1", false)
	await _frames(5)
	await _place(7, 21)
	Input.action_press("move_left")
	await _frames(2)
	await _tap("dash")
	await _frames(40)
	Input.action_release("move_left")
	await _frames(40)
	_check(gs.current_room == "archive", "dash + door lab -> archive")

	print("== Electrified fluid")
	await _place(22, 21)
	p.last_safe = p.global_position
	hp = gs.integrity
	p.invuln_t = 0.0
	Input.action_press("move_left")
	for i in 60:
		await _frames(1)
		if gs.integrity != hp:
			break
	Input.action_release("move_left")
	await _frames(30)
	_check(gs.integrity == hp - 1, "hazard deals 1 damage (%d -> %d)" % [hp, gs.integrity])
	_check(p.global_position.x >= 20 * 16, "respawned on safe ground")

	print("== Repair")
	gs.fragments = 20
	await _frames(30)
	hp = gs.integrity
	Input.action_press("repair")
	await _frames(75)
	Input.action_release("repair")
	_check(gs.integrity == hp + 1 and gs.fragments == 10, "[hp %d->%d frag %d] " % [hp, gs.integrity, gs.fragments] + "repair spends 10 fragments for +1 integrity")
	_check(gs.memories_read.has("first_repair"), "first repair plays its dialogue")
	await _close_dialogue()
	await _frames(20)  # input stays locked briefly after a dialogue closes

	print("== Neural Overdrive")
	gs.overclock = 60.0
	await _tap("overdrive")
	_check(gs.overdrive, "overdrive active")
	_check(is_equal_approx(gs.world_time_scale(), 0.4), "world slowed")
	gs.overclock = 1.0
	hp = gs.integrity
	await _frames(20)
	_check(not gs.overdrive and gs.integrity == hp - 1, "overload ends overdrive and costs integrity")

	print("== Death and respawn")
	await _frames(70)
	p.invuln_t = 0.0
	gs.integrity = 1
	p.hurt(1, p.global_position + Vector2(10, 0))
	await _frames(240)
	_check(not p.dead and gs.integrity == gs.max_integrity, "revived with full integrity")
	_check(gs.current_room == gs.checkpoint_room, "respawned in checkpoint room")

	print("== ECO memories: each one reachable with a real jump")
	gs.integrity = gs.max_integrity
	await _ledge_from_floor("ducts", Vector2(3.5 * 16, 19 * 16), 16 * 16)
	# Archive: floor, then the low step, then the catwalk the memory is over.
	await _ledge_from_floor("archive", Vector2(12.5 * 16, 21 * 16), 19 * 16)
	await _ledge_from_floor("archive", Vector2(11.3 * 16, 19 * 16), 17 * 16, "move_left")
	await _reach_memory("lab", Vector2(35 * 16, 12 * 16), "move_right", 1)
	await _reach_memory("ducts", Vector2(3.5 * 16, 16 * 16), "", 2)
	await _reach_memory("contain", Vector2(14 * 16, 13 * 16), "move_left", 3, 10.2 * 16)
	await _reach_memory("workshop", Vector2(36.5 * 16, 19 * 16), "", 4)
	await _reach_memory("archive", Vector2(4 * 16, 17 * 16), "move_left", 5)
	_check(main.hud.toast_label.text == "MEMORIA RECUPERATA", "toast names the memory, no count (%s)" % main.hud.toast_label.text)

	print("== Pause menu")
	var pm: PauseMenu = main.pause_menu
	await _tap("pause")
	_check(pm.page == "main" and get_tree().paused, "Esc / P opens the pause menu and pauses")
	await _tap("ui_down")
	await _tap("ui_down")
	await _tap("ui_accept")
	_check(pm.page == "memories", "Memorie page opens (page %s)" % pm.page)
	_check(pm._detail.text.contains("terzo gradino"), "first found memory shows its ECO line")
	await _tap("ui_right")
	_check(pm._mem_sel == 1 and pm._detail.text.contains("scintille blu"), "arrows move to memory 2")
	await _tap("ui_cancel")
	_check(pm.page == "main", "Esc goes back to the pause page")
	await _tap("help")
	_check(get_tree().paused and pm.page == "main", "F1 does not unpause under the pause menu")
	await _tap("help")
	await _tap("pause")
	_check(pm.page == "" and not get_tree().paused, "pause again resumes")
	await _frames(20)
	gs.request_dialogue("first_cradle")
	await _frames(2)
	await _tap("pause")
	_check(pm.page == "", "pause menu stays shut during a dialogue")
	await _close_dialogue()
	await _frames(20)

	print("== Save and Continua")
	gs.save_path = "user://smoke_save.json"
	gs.autosave = true
	gs.checkpoint_room = "workshop"
	gs.save_game()
	gs.autosave = false
	var saved_frags: int = gs.fragments
	gs.memories = {}
	gs.abilities = {}
	gs.fragments = 0
	_check(gs.load_game(), "save file loads")
	_check(gs.memories.has(3) and gs.memories.size() == 5 and gs.has_ability("dash")
		and gs.fragments == saved_frags and gs.checkpoint_room == "workshop", "save restores memories, grafts, fragments, checkpoint")
	DirAccess.remove_absolute(ProjectSettings.globalize_path(gs.save_path))

	print("== Leaks hang from the ceiling and land on something")
	for room_id in RoomsData.ROOMS:
		var r := Room.new()
		r.build(room_id, RoomsData.ROOMS[room_id])
		for n in r.get_children():
			if n is Leak:
				var cell := Vector2i(floori(n.position.x / 16.0), floori(n.position.y / 16.0))
				var below: String = r.tile_at_world(n.position + Vector2(Leak.fall_dx(n.kind), n.land + 1))
				_check(r.tile_at(cell + Vector2i.UP) == "#" and below in ["#", "=", "^"],
					"%s leak at %s: hangs under '%s', lands on '%s'" % [room_id, cell, r.tile_at(cell + Vector2i.UP), below])
		r.free()

	print("\nRESULT: %s (%d failures)" % ["PASS" if fails == 0 else "FAIL", fails])
	get_tree().quit(1 if fails else 0)
