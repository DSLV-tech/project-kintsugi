extends Node
## The whole game in one run, from the title to the credits, with main as the current scene
## and nothing given: every graft, gate and line comes from playing. The act tests start from
## a prepared state; this one checks that the game really brings Elia to each of those states.
## - Breve: only what the way up asks for. No memories, no repairs, no optional room: Crepa;
##   then Continua, one repair, and the cracks no longer hold (ending_faded).
## - Completa: every memory, graft, cradle and terminal, the Lavandaio, the Scarti with
##   Eco-0: Oro; then Continua and the Ripristino.
## On the way: what the route ahead needs is already in hand, no gate is open too soon or
## shut too late, the save is the run, Torna al titolo and Continua bring back the same run
## and a way back to where it was, and no line in RoomsData is left that nobody ever hears.
## It does not check the jumps (the act tests, hop by hop) nor the fights (one test each):
## here Elia is set down by each thing he uses, and bosses fall at once.
## Run: godot --headless --audio-driver Dummy --path . res://tests/partita_test.tscn

const SAVE := "user://partita_test_save.json"
const SPEED := 4  ## times real time, with as many more physics steps: same step length
const WAY := ["lab", "ducts", "contain", "workshop", "archive", "sfioratore", "vasca", "pompe", "calata",
	"galleria", "cisterna", "camera_stagna", "vivaio", "colture", "pozzo", "recinto", "dorsale", "smistamento",
	"studio_valli", "centralino", "linee", "quadro", "varco", "corsia", "rianimazione", "settori", "avamposto",
	"sala_moduli", "ascensore", "collaudo", "atrio_bianco", "soglia", "sala_operatoria", "montacarichi", "direzione"]
## What each act test takes for granted, by the room it starts from.
const IN_HAND := {
	"archive": ["dash"],
	"calata": ["dash", "grapple"],
	"cisterna": ["dash", "grapple"],
	"pozzo": ["dash", "grapple", "resin"],
	"centralino": ["dash", "grapple", "resin", "chisel"],
	"settori": ["dash", "grapple", "resin", "chisel", "chorus"],
}
const REQUIRED := ["dash", "grapple", "resin", "chisel", "chorus"]  ## the way up is shut without them
const TITLE_AFTER := ["archive", "cisterna", "recinto", "rianimazione", "soglia", "montacarichi"]
const BOSSES := {"archive": "custode_end", "calata": "first_android_end", "bonifica": "lavandaio_end",
	"recinto": "gorilla_end", "quadro": "cantore_end", "sala_moduli": "archivista_end",
	"collaudo": "last_model_end", "sala_operatoria": "boss_defeat", "direzione": "moretti_end", "scarti": "eco_zero_end"}

var speed := SPEED  ## ascolto.gd plays at 1
var main: Node
var fails := 0
var full := false
var heard := {}  ## every dialogue of both runs
var played: Array[String] = []  ## this run's, in order


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	process_priority = -100
	Engine.physics_ticks_per_second = 60 * speed
	Engine.max_physics_steps_per_frame = 8 * speed
	GameState.dialogue_requested.connect(func(id: String) -> void:
		heard[id] = true
		played.append(id))
	_run.call_deferred()


func _process(_delta: float) -> void:
	if Engine.time_scale == 1.0:  # a hitstop puts it back to 1
		Engine.time_scale = speed
	if is_instance_valid(main) and main.player:
		main.player.invuln_t = 2.0  # the fights are not what is tested here


func _check(cond: bool, msg: String) -> void:
	if not cond:
		fails += 1
		print("  FAIL ", msg)


func _frames(n: int) -> void:
	for i in n:
		await get_tree().process_frame


## The clock after `seconds` at SPEED, later if it plays slower, ms.
func _from_now(seconds: float) -> int:
	return Time.get_ticks_msec() + int(seconds * 1000.0 * SPEED / speed)


## Goes on from a line or a picture; ascolto.gd takes its time over it.
func _read() -> void:
	await _tap("interact")


## Waits for `cond`, at most `seconds` of real time; true if it came.
func _until(cond: Callable, seconds := 8.0) -> bool:
	var end := _from_now(seconds)
	while Time.get_ticks_msec() < end:
		if cond.call():
			return true
		await get_tree().process_frame
	return cond.call()


## Pressed at the start of a frame, and long enough for a physics step to read it.
func _tap(action: String) -> void:
	await get_tree().process_frame
	Input.action_press(action)
	await get_tree().physics_frame
	await _frames(2)
	Input.action_release(action)
	await _frames(2)


func _nodes(type: Variant) -> Array:
	return main.room.get_children().filter(func(n: Node) -> bool:
		return is_instance_of(n, type) and not n.is_queued_for_deletion())


func _where() -> String:
	return "%s %s" % [main.room.id, (main.player.global_position / 16.0).round()]


## Every line read, the room loaded, nothing about to open: Elia can move.
func _settle() -> void:
	var calm := 0
	var end := _from_now(30.0)
	while calm < 12:
		if Time.get_ticks_msec() > end:
			_check(false, "stuck in %s: dialogue %s, busy %s" % [_where(), main.hud._id if main.hud._dialog_open else "-", main._busy])
			return
		if main.hud._dialog_open:
			calm = 0
			await _read()
		elif main._busy or get_tree().paused:
			calm = 0
			await get_tree().process_frame
		else:
			calm += 1
			await get_tree().physics_frame


func _put(at: Vector2) -> void:
	main.player.global_position = at
	main.player.velocity = Vector2.ZERO
	main.player.reset_physics_interpolation()


func _scene_changed(old: int) -> bool:
	return get_tree().current_scene != null and get_tree().current_scene.get_instance_id() != old


func _title() -> Title:
	for n in get_tree().current_scene.get_children():
		if n is Title:
			return n
	return null


## From the title: Riattiva (over the save, if there is one) or Continua.
func _start(mode: String) -> void:
	await _until(func() -> bool: return _title() != null and _title()._menu != null and _title()._menu.active)
	main = get_tree().current_scene
	_title()._finish(mode)  # the menu itself has its own test (flow_test)
	await _until(func() -> bool: return main._started, 15.0)
	_check(main._started, "%s starts" % mode)
	await _settle()


## Torna al titolo, then Continua: the same run, in its last cradle, and the way back open.
func _title_and_back() -> void:
	var before := _state()
	var from: String = main.room.id
	var old := main.get_instance_id()
	await _until(func() -> bool: return main.pause_menu.can_open.call(), 3.0)
	main.pause_menu.open("main")
	main.pause_menu._on_chosen("title", 0)  # as the menu does: it saves first
	_check(await _until(_scene_changed.bind(old), 10.0), "Torna al titolo")
	await _start("continue")
	_check(main.room.id == before["checkpoint"], "Continua in the last cradle's room (%s, was %s)" % [main.room.id, before["checkpoint"]])
	for key: String in before:
		_check(_state()[key] == before[key], "Continua in %s keeps %s: %s, was %s" % [main.room.id, key, _state()[key], before[key]])
	await _go(from)


func _state() -> Dictionary:
	var sorted := func(d: Dictionary) -> Array:
		var k := d.keys()
		k.sort()
		return k
	return {"abilities": sorted.call(GameState.abilities), "memories": sorted.call(GameState.memories),
		"story": sorted.call(GameState.memories_read), "visited": sorted.call(GameState.visited_rooms),
		"cradles": sorted.call(GameState.cradles), "collected": sorted.call(GameState.collected),
		"fragments": GameState.fragments, "checkpoint": GameState.checkpoint_room}


## The rooms from here to `target`, this one left out: the doors make a tree.
func _path(target: String) -> Array:
	var from := {main.room.id: ""}
	var open: Array = [main.room.id]
	while not open.is_empty():
		var id: String = open.pop_front()
		for link: Array in RoomsData.ROOMS[id]["doors"].values():
			if not from.has(link[0]):
				from[link[0]] = id
				open.append(link[0])
	var out := []
	var at := target
	while at != main.room.id:
		out.push_front(at)
		at = from[at]
	return out


func _digit_to(target: String) -> String:
	for digit: String in main.room.info["doors"]:
		if main.room.info["doors"][digit][0] == target:
			return digit
	return ""


func _go(target: String) -> void:
	for id: String in _path(target):
		var digit := _digit_to(id)
		_check(not main.room._shutters.has(digit), "the door from %s to %s is open" % [main.room.id, id])
		main.room.seal_doors(false)
		_put(main.room.get_spawn(digit))
		var dir := "move_left" if main.room.door_rects[digit].position.x == 0 else "move_right"
		Input.action_press(dir)
		var there := await _until(func() -> bool: return main.room.id == id, 6.0)
		Input.action_release(dir)
		if not there:
			_check(false, "through the door from %s to %s (Elia at %s)" % [main.room.id, id, _where()])
			main._load_room(id, main.room.info["doors"][digit][1], false)
		await _settle()


## Uses the thing: stands by it until it answers, then [interact], and reads what it says.
func _use(thing: Interactable, name: String) -> void:
	_put(thing.global_position)
	var near := await _until(func() -> bool: return main.player.interactable == thing, 3.0)
	_check(near, "%s in %s answers" % [name, main.room.id])
	await _until(func() -> bool: return not GameState.input_locked(), 2.0)
	await _tap("interact")
	await _settle()


func _pick_up(thing: Node2D, name: String) -> void:
	var thing_id := thing.get_instance_id()
	var at := thing.global_position + Vector2(0, 10)
	for i in 6:  # a fall into the fluid, from the thing before, may still be carrying him off
		_put(at)
		if await _until(func() -> bool: return not is_instance_id_valid(thing_id), 0.5):
			break
	_check(not is_instance_id_valid(thing_id), "%s in %s is picked up" % [name, main.room.id])
	await _settle()


## Everything in the room this run wants, in the order a player meets it.
func _room() -> void:
	var id: String = main.room.id
	var gate: Array = main.room.info.get("gate", [])
	for ability: String in IN_HAND.get(id, []):
		_check(GameState.has_ability(ability), "%s in hand on reaching %s" % [ability, id])
	if gate:
		_check(main.room._gated and main.room._shutters.has(String(gate[0])), "%s: the way on waits for %s" % [id, gate[1]])
	await _foes()
	if main.room.id != id:
		return
	if BOSSES.has(id):
		await _boss(BOSSES[id])
	for f: PurityFilter in _nodes(PurityFilter):
		_put(main.room.get_spawn(_digit_to("sala_operatoria")))
		_check(await _until(func() -> bool: return GameState.memories_read.has("soglia_end"), 5.0), "past the shafts")
		await _settle()
	for c: Chiodo in _nodes(Chiodo):
		if c.waiting:
			_put(c.global_position)
			await _until(func() -> bool: return GameState.memories_read.has("dog_meet"), 3.0)
			await _settle()
	for a: Altar in _nodes(Altar):
		if full or a.ability in REQUIRED:
			await _use(a, a.ability)
			_check(GameState.has_ability(a.ability), "%s granted in %s" % [a.ability, id])
	if full and main.room.info.has("gate_lines"):  # up to the shut door before the terminal
		_check(_nodes(Memory).is_empty() == main.room.info.has("memory_after"), "%s: the memory waits" % id)
		var way: Rect2 = main.room.door_rects[String(gate[0])]
		_put(Vector2(way.end.x + 28.0, way.end.y))
		_check(await _until(func() -> bool: return GameState.memories_read.has(main.room.info["gate_lines"]), 3.0), "%s: the shut door says why" % id)
		await _settle()
	for t: Terminal in _nodes(Terminal):
		if not t is Moretti.Interphone and (full or gate and gate[1] is String and gate[1] == t.terminal_id):
			await _use(t, t.terminal_id)
	for f: Pickup in _nodes(Pickup):
		await _pick_up(f, "fragment")
	if full:
		for m: Memory in _nodes(Memory):
			await _pick_up(m, "memory %d" % m.index)
	for k: Cradle in _nodes(Cradle):
		await _use(k, "cradle")
		_check(GameState.checkpoint_room == id and GameState.cradles.has(id), "resting in %s" % id)
	if gate and gate[1] is String:
		_check(not main.room._gated and main.room._shutters.is_empty(), "%s: the way on is open" % id)


## One of each kind beaten beside Elia, for what is said of it; the others leave.
func _foes() -> void:
	var kinds := {}
	for e: Enemy in _nodes(Enemy):
		if not is_instance_valid(e) or e.is_in_group("boss") or e is Moretti or e is Valli or e is Archivista.Relay or BOSSES.has(main.room.id):
			continue
		var kind: String = e.get_script().get_global_name()
		if kinds.has(kind):
			e.queue_free()
			continue
		kinds[kind] = true
		_put(e.global_position - Vector2(16, 0))
		await _frames(6)
		await _settle()
		if is_instance_valid(e) and not e.is_queued_for_deletion():
			e._die()
			await _settle()
	await _settle()


func _boss(end: String) -> void:
	var boss: Node2D
	for n in main.room.get_children():
		if n.has_method("boss_active"):
			boss = n
	_check(boss != null, "the boss of %s waits" % main.room.id)
	if boss == null:
		return
	_put(Vector2(boss.global_position.x + 60.0, main.room.get_spawn("1").y))
	_check(await _until(func() -> bool: return boss.boss_active(), 4.0), "%s notices Elia" % end)
	await _settle()
	for digit: String in main.room.door_rects:
		_check(main.room._shutters.has(digit), "door %s of %s shut during the fight" % [digit, main.room.id])
	if boss is Cantore:
		for c in boss._cables:
			c.cut = true
		boss._cable_cut()
		await _settle()
	elif boss is Valli:
		boss._on_angry()
		await _settle()
	elif boss is Moretti:
		for body: Moretti.Form in [Moretti.Form.MODELLO, Moretti.Form.VERSIONI]:
			boss._die()
			if body == Moretti.Form.VERSIONI:
				await _knock()
			await _settle()
			_check(await _until(func() -> bool: return boss.form == body and boss.state != Moretti.State.MORPH, 8.0), "his next body: %d" % body)
	boss._die()
	_check(await _until(func() -> bool: return GameState.memories_read.has(end), 5.0), "%s plays" % end)
	await _settle()
	if boss is Valli:
		_check(main.room._shutters.keys() == ["2"], "heard out first: only the way up is still shut")
		_check(await _until(func() -> bool: return boss._offer != null, 5.0), "on her knees, she can be heard out")
		await _use(boss._offer, "Valli")
	elif not main.room._gated:
		_check(main.room._shutters.is_empty(), "%s: the doors open again" % main.room.id)


## The three knocks (Answer), whatever step they are asked at.
func _knock() -> void:
	var answer: Answer
	_check(await _until(func() -> bool: return not _nodes(Answer).is_empty(), 3.0), "the scene of the three knocks starts")
	for a: Answer in _nodes(Answer):
		answer = a
	var end := _from_now(40.0)
	while is_instance_valid(answer) and not answer.is_queued_for_deletion() and Time.get_ticks_msec() < end:
		if main.hud._dialog_open:
			await _read()
		elif answer.step == Answer.Step.KNOCK:
			await _tap("attack")
		else:
			await get_tree().process_frame
	await _frames(2)
	_check(not is_instance_valid(answer) and GameState.memories_read.has("moretti_answer"), "and ends")
	await _settle()


func _repair_once() -> void:
	_put(main.room.get_spawn("K"))
	await _settle()
	GameState.damage(1)
	_check(GameState.can_repair(), "enough fragments for a repair (%d)" % GameState.fragments)
	Input.action_press("repair")
	await _until(func() -> bool: return GameState.memories_read.has("first_repair"), 5.0)
	Input.action_release("repair")
	await _settle()


## The intercom, the answer, the ending with all its pictures, back to the title.
func _end(keep: bool, want: String) -> void:
	var phone: Moretti.Interphone = _nodes(Moretti.Interphone)[0]
	_put(phone.global_position)
	await _until(func() -> bool: return main.player.interactable == phone, 3.0)
	await _until(func() -> bool: return not GameState.input_locked(), 2.0)
	await _tap("interact")
	var ending: Ending
	for n in main.get_children():
		if n is Ending:
			ending = n
	_check(ending != null, "the last choice opens")
	if ending == null:
		return
	var old := main.get_instance_id()
	var chosen := false
	var end := _from_now(90.0)
	while Time.get_ticks_msec() < end and not _scene_changed(old) and is_instance_valid(ending):
		if ending.id == "" and is_instance_valid(ending.menu) and not ending.menu.is_queued_for_deletion():
			if ending.menu.active and not chosen:
				chosen = true
				if keep:
					await _tap("move_down")
				await _tap("interact")
				_check(ending.id == want, "%s: %s" % [want, ending.id])
		else:
			await _read()
		await _frames(1)
	_check(await _until(_scene_changed.bind(old), 10.0) and _title() != null, "after the credits, the title")


func _play_through() -> void:
	played.clear()
	await _start("new")
	for id: String in WAY:
		if main.room.id != id:
			await _go(id)
		_check(main.room.id == id, "in %s" % id)
		print("  %s" % id)
		await _room()
		if full and id == "galleria":
			await _go("bonifica")
			await _room()
			_check(GameState.has_ability("glove"), "the Guanto d'acido from the Lavandaio Capo")
		if full and id == "workshop":
			await _repair_once()
		if full and id == "montacarichi":
			await _go("workshop")
			_check(not main.room._shutters.has("3"), "all the memories: the Scarti are open")
			await _go("scarti")
			await _room()
		if TITLE_AFTER.has(id):
			await _title_and_back()
	var twice := {}
	for id in played:
		if played.count(id) > 1:
			twice[id] = true
	_check(twice.is_empty(), "no line plays twice: %s" % [twice.keys()])


func _run() -> void:
	GameState.save_path = SAVE
	DirAccess.remove_absolute(ProjectSettings.globalize_path(SAVE))
	var first: Node = load("res://scenes/main.tscn").instantiate()
	get_tree().root.add_child(first)
	get_tree().current_scene = first  # as when the game is launched

	print("== Breve")
	await _play_through()
	print("  heard: ", ", ".join(played))
	_check(GameState.memories.is_empty() and not GameState.memories_read.has("first_repair"), "no memories, no repairs")
	await _end(true, "ending_crack")
	print("== Breve, Continua: one repair")
	await _start("continue")
	_check(main.room.id == "montacarichi", "back in the last cradle")
	await _repair_once()
	await _use(_nodes(Cradle)[0], "cradle")
	_check(GameState.memories_read.has("missing_pieces"), "the last cradle warns: pieces are missing")
	await _go("direzione")
	await _end(true, "ending_white")
	_check(heard.has("ending_faded"), "the cracks no longer hold")

	print("== Completa")
	full = true
	await _play_through()
	print("  heard: ", ", ".join(played))
	_check(GameState.memories.size() == GameState.MEMORY_TOTAL, "all the memories (%d)" % GameState.memories.size())
	_check(GameState.max_integrity == GameState.FULL_INTEGRITY, "the Saldatura completa")
	for g: String in Altar.GRAFTS:
		_check(GameState.has_ability(g), "graft: %s" % g)
	_check(GameState.visited_rooms.size() == RoomsData.ROOMS.size(), "every room seen (%d of %d)" % [GameState.visited_rooms.size(), RoomsData.ROOMS.size()])
	await _end(true, "ending_gold")
	print("== Completa, Continua: Ripristino")
	await _start("continue")
	await _go("direzione")
	await _end(false, "ending_white")

	var silent := RoomsData.DIALOGUES.keys().filter(func(id: String) -> bool: return not heard.has(id) and id != "past")
	silent.erase("open_cracks")  # said on a blow that lands with a crack open: cracks_test
	_check(silent.is_empty(), "lines nobody ever hears: %s" % [silent])
	DirAccess.remove_absolute(ProjectSettings.globalize_path(SAVE))
	print("RESULT: %s (%d failures)" % ["PASS" if fails == 0 else "FAIL", fails])
	get_tree().quit(1 if fails else 0)
