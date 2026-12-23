extends Node
## The map (MapView) and its page in the pause menu: which rooms and exits it shows,
## what it keeps to itself (shut gates, the secret room), the selection and the keys.
## Run: godot --headless --audio-driver Dummy --path . res://tests/map_test.tscn

const DIRS := [Vector2.LEFT, Vector2.RIGHT, Vector2.UP, Vector2.DOWN]

var fails := 0


func _ready() -> void:
	_run.call_deferred()


func _check(cond: bool, msg: String) -> void:
	print(("  ok   " if cond else "  FAIL ") + msg)
	if not cond:
		fails += 1


func _frames(n: int) -> void:
	for i in n:
		await get_tree().process_frame


func _tap(action: String) -> void:
	await get_tree().process_frame
	Input.action_press(action)
	await _frames(2)
	Input.action_release(action)
	await _frames(2)


func _visit(ids: Array) -> void:
	GameState.visited_rooms.clear()
	for id: String in ids:
		GameState.visited_rooms[id] = true


## The rooms the arrows point at.
func _leads() -> Array[String]:
	var out: Array[String] = []
	for id in MapView.rooms():
		for exit: Array in MapView.plan(id)["exits"]:
			if MapView.unexplored(id, exit):
				out.append(exit[0])
	return out


func _run() -> void:
	print("== The plans")
	var odd: Array[String] = []
	for id: String in RoomsData.ROOMS:
		var exits: Array = MapView.plan(id)["exits"]
		if exits.size() != RoomsData.ROOMS[id]["doors"].size():
			odd.append("%s: %d exits" % [id, exits.size()])
		for exit: Array in exits:
			if not MapView.plan(exit[0])["exits"].any(func(back: Array) -> bool: return back[0] == id):
				odd.append("%s -> %s has no way back" % [id, exit[0]])
	_check(odd.is_empty(), "every door is an exit, with one back %s" % [odd])
	_check(MapView.plan("lab").has("cradle") and not MapView.plan("ducts").has("cradle"), "cradles come from the layouts")

	print("== Exits still to take")
	_visit(["lab"])
	_check(_leads() == ["ducts", "archive"] or _leads() == ["archive", "ducts"], "the lab's two (%s)" % [_leads()])
	_check(MapView.wings() == ["Ala di Risveglio"], "a wing never entered stays off the map")
	_visit(["lab", "ducts", "archive"])
	_check(_leads().size() == 2 and _leads().has("contain") and _leads().has("sfioratore"), "a visited room has no arrow (%s)" % [_leads()])
	_visit(["contain", "workshop"])
	_check(not _leads().has("scarti"), "the secret room is not given away")
	for n in GameState.MEMORY_TOTAL:
		GameState.memories[n + 1] = true
	_check(not _leads().has("scarti"), "nor once its door opens")
	_check(not "".join(MapView.notes("workshop")).contains("inesplorata"), "nor in words")
	GameState.memories.clear()
	for gate in [["recinto", "gorilla_end", "dorsale"], ["quadro", "cantore_end", "varco"], ["rianimazione", "overdrive_upgrade", "settori"]]:
		_visit([gate[0]])
		GameState.memories_read.erase(gate[1])
		var shut := not _leads().has(gate[2])
		GameState.memories_read[gate[1]] = true
		_check(shut and _leads().has(gate[2]), "%s: its gate has an arrow only once open" % gate[0])

	print("== The page")
	_visit(RoomsData.ROOMS.keys())
	var placed := MapView.page_rooms()
	_check(placed.size() == RoomsData.ROOMS.size() and _leads().is_empty(), "everything visited: every room, no arrow")
	var over: Array[String] = []
	for a: String in placed:
		if not MapView.PAGE.encloses(placed[a]):
			over.append(a + " is off the page")
		for b: String in placed:
			if a < b and placed[a].intersects(placed[b]):
				over.append("%s over %s" % [a, b])
	_check(over.is_empty(), "they fit, none over another %s" % [over])
	var reached := {"lab": true}
	var queue := ["lab"]
	while not queue.is_empty():
		var from: String = queue.pop_front()
		for dir: Vector2 in DIRS:
			var to := MapView.step(from, dir)
			if not reached.has(to):
				reached[to] = true
				queue.append(to)
	_check(reached.size() == placed.size(), "the arrows reach every room (%d of %d)" % [reached.size(), placed.size()])
	var sevens := MapView.rooms().filter(func(id: String) -> bool: return "".join(MapView.notes(id)).contains("7"))
	_check(sevens.is_empty(), "no forbidden number in the notes")

	print("== In the game")
	GameState.visited_rooms.clear()
	GameState.memories_read["intro"] = true
	var main: Node = load("res://scenes/main.tscn").instantiate()
	main.show_title = false
	main.start_room = "lab"
	add_child(main)
	var end := Time.get_ticks_msec() + 6000
	while not main._started and Time.get_ticks_msec() < end:
		await get_tree().process_frame
	await _frames(5)
	GameState.visited_rooms["ducts"] = true
	GameState.visited_rooms["archive"] = true
	var pm: PauseMenu = main.pause_menu
	await _tap("map")
	_check(pm.page == "map" and get_tree().paused and pm._map_sel == "lab", "M opens the map, on Elia's room (%s)" % pm._map_sel)
	await _tap("ui_right")
	_check(pm._map_sel == "ducts", "right: the Condotti (%s)" % pm._map_sel)
	await _tap("ui_right")
	_check(pm._map_sel == "ducts", "nothing further")
	await _tap("move_left")
	await _tap("move_left")
	_check(pm._map_sel == "archive", "left, twice: the Archivio (%s)" % pm._map_sel)
	var mouse := InputEventMouseMotion.new()
	mouse.position = MapView.page_rooms()["ducts"].get_center()
	get_viewport().push_input(mouse, true)
	_check(pm._map_sel == "ducts", "the mouse picks a room (%s)" % pm._map_sel)
	await _tap("map")
	_check(pm.page == "" and not get_tree().paused, "M closes it and the game goes on")
	await _frames(15)
	await _tap("pause")
	await _tap("ui_down")
	await _tap("ui_accept")
	_check(pm.page == "map", "Mappa, second in the menu")
	await _tap("ui_cancel")
	_check(pm.page == "main" and pm._menu.items[pm._menu.selected]["id"] == "map", "back to the menu, on Mappa")
	await _tap("pause")
	_check(pm.page == "" and not get_tree().paused, "and to the game")
	GameState.current_room = "prova_filo"
	await _frames(3)
	_check(MapView.first() == "lab", "a test room is on no map")

	print("RESULT: %s (%d failures)" % ["PASS" if fails == 0 else "FAIL", fails])
	get_tree().quit(1 if fails else 0)
