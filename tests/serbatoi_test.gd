extends Node
## Plays the Serbatoi della Piena from the Archive's door 6 to the Cisterna with
## simulated input, hop by hop: each jump, swing and climb starts where the last
## one landed. On the way: the valves, the Rejects shorted by the water, the way out
## of the water with a stroke, the pontoon bridge, the Filo d'oro altar, the
## memories, the water rising in the Cisterna, and that the water levels are saved.
## Run: godot --headless --path . res://tests/serbatoi_test.tscn

const TILE := 16.0

var main: Node
var p: Player
var fails := 0
## Sounds heard so far, by name. The test cannot listen: each physics step it
## looks at what the players are playing (_listen).
var _heard := {}
var _drop_off: Array[float] = []  ## each drop as it starts: s from the music's nearest beat


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	get_tree().physics_frame.connect(_listen)
	_run.call_deferred()


func _listen() -> void:
	for pl: AudioStreamPlayer in Sfx._players:
		var drop: bool = pl.playing and pl.stream == Sfx.sounds().get("drip")
		if drop and not pl.get_meta("heard", false) and Sfx.BEATS.has(Sfx._music_key):
			var grid: Vector2 = Sfx.BEATS[Sfx._music_key]
			var t := Sfx._music.get_playback_position() + AudioServer.get_time_since_last_mix()
			_drop_off.append(fposmod(t - grid.y + grid.x * 0.5, grid.x) - grid.x * 0.5)
		pl.set_meta("heard", drop)
	for pl: AudioStreamPlayer in Sfx._players:
		for key: String in ["emerge", "swing"]:
			if pl.playing and pl.stream == Sfx.sounds().get(key):
				_heard[key] = true
	if main and main.room:
		for pt in main.room.get_children():
			if pt is Pontoon and pt._creak and pt._creak.playing:
				_heard["creak"] = true


func _check(cond: bool, msg: String) -> void:
	print(("  ok   " if cond else "  FAIL ") + msg)
	if not cond:
		fails += 1


func _steps(n: int) -> void:
	for i in n:
		await get_tree().physics_frame


func _release_all() -> void:
	for a in ["move_left", "move_right", "move_up", "move_down", "jump", "grapple", "dash", "attack", "interact"]:
		Input.action_release(a)


func _tap(action: String, wait := 20) -> void:
	Input.action_press(action)
	await _steps(2)
	Input.action_release(action)
	await _steps(wait)


func _at() -> String:
	return "(%.1f, %.1f)" % [p.global_position.x / TILE, p.global_position.y / TILE]


func _close_dialogue() -> void:
	for i in 40:
		if not get_tree().paused:
			return
		await _tap("interact", 3)


func _nodes(type: Variant) -> Array:
	return main.room.get_children().filter(func(n: Node) -> bool: return is_instance_of(n, type))


## Steps until `cond` holds, at most `limit` steps; true if it did.
func _until(cond: Callable, limit: int) -> bool:
	for i in limit:
		if cond.call():
			return true
		await _steps(1)
	return cond.call()


func _on_row(row: int) -> bool:
	return absf(p.global_position.y - row * TILE) < 1.0


func _standing(goal_x: Vector2, goal_y: float) -> bool:
	return p.is_on_floor() and absf(p.global_position.y - goal_y) < 1.0 \
		and p.global_position.x >= goal_x.x and p.global_position.x <= goal_x.y


## Walks to `x` on the ground it stands on.
func _walk_to(x: float) -> void:
	var dir := "move_left" if x < p.global_position.x else "move_right"
	Input.action_press(dir)
	await _until(func() -> bool: return absf(p.global_position.x - x) < 3.0 or p.is_on_wall(), 240)
	Input.action_release(dir)
	await _steps(8)


## Walks through a door; passes once the next room is loaded and the fade is over.
func _door(dir: String, room_id: String) -> void:
	Input.action_press(dir)
	var through: bool = await _until(func() -> bool: return main.room.id == room_id, 400)
	Input.action_release(dir)
	await get_tree().create_timer(0.7).timeout
	_check(through, "door to %s (now in %s at %s)" % [room_id, main.room.id, _at()])


## Holds `dir` and jumps (a full jump) each time x passes the next of `jump_at`;
## passes when standing on ground with top `goal_y`, x in `goal_x`, dry and unhurt.
func _run_jumps(name: String, dir: String, jump_at: Array, goal_x: Vector2, goal_y: float, unhurt := true) -> void:
	var s := 1.0 if dir == "move_right" else -1.0
	var hp := GameState.integrity
	var wet := false
	var next := 0
	var held := 0
	Input.action_press(dir)
	for i in 600:
		await _steps(1)
		wet = wet or p.in_water
		if held > 0:
			held -= 1
			if held == 0:
				Input.action_release("jump")
		elif next < jump_at.size() and p.is_on_floor() and (p.global_position.x - float(jump_at[next])) * s >= 0.0:
			Input.action_press("jump")
			held = 20
			next += 1
		elif next == jump_at.size() and _standing(goal_x, goal_y):
			break
	_release_all()
	await _steps(6)
	_check(next == jump_at.size() and _standing(goal_x, goal_y) and not wet and (GameState.integrity == hp or not unhurt),
		"%s: %d jumps, lands at %s (wet %s, integrity %d/%d)" % [name, next, _at(), wet, GameState.integrity, hp])


## One jump from where Elia stands, drifting towards `dir` until over the goal;
## passes when standing on the ground or catwalk with top `goal_y`, x in `goal_x`.
func _jump_to(name: String, dir: String, goal_x: Vector2, goal_y: float) -> void:
	var hp := GameState.integrity
	var wet := false
	Input.action_press("jump")
	if dir != "":
		Input.action_press(dir)
	for i in 120:
		await _steps(1)
		wet = wet or p.in_water
		var x := p.global_position.x
		if dir != "" and x > goal_x.x + 6.0 and x < goal_x.y - 6.0:
			Input.action_release(dir)
		if i > 30:
			Input.action_release("jump")
		if i > 6 and p.is_on_floor():
			break
	_release_all()
	await _steps(6)
	_check(_standing(goal_x, goal_y) and not wet and GameState.integrity == hp,
		"%s: lands at %s (wet %s, integrity %d/%d)" % [name, _at(), wet, GameState.integrity, hp])


## Runs towards `dir`, catching every ring ahead that is short of the goal and
## letting go `release_past` px past it on the way up; passes standing on the goal,
## never wet. Same driving as tests/grapple_test.gd's crossings.
func _swing(name: String, dir: String, goal_x: Vector2, goal_y: float, release_past := 40.0, unhurt := true) -> void:
	var s := 1.0 if dir == "move_right" else -1.0
	var hp := GameState.integrity
	var wet := false
	var catches := 0
	var since_press := 99
	var landed := false
	Input.action_press(dir)
	for i in 500:
		await _steps(1)
		wet = wet or p.in_water
		since_press += 1
		if p.anchor:
			var past := (p.global_position.x - p.anchor.global_position.x) * s
			if past > release_past and p.velocity.y < 0.0:
				Input.action_release("grapple")
		elif Input.is_action_pressed("grapple"):
			if since_press > 2:  # a press reaches the player one step later: hold it that long
				Input.action_release("grapple")
		elif p._target is Anchor and (p._target.global_position.x - p.global_position.x) * s > 8.0 \
				and (p._target.global_position.x - (goal_x.x if s > 0.0 else goal_x.y)) * s < 0.0:
			Input.action_press("grapple")
			since_press = 0
			catches += 1
		if _standing(goal_x, goal_y):
			landed = true
			break
	_release_all()
	await _steps(6)
	_check(landed and not wet and (GameState.integrity == hp or not unhurt),
		"%s: %d catches, lands at %s (wet %s, integrity %d/%d)" % [name, catches, _at(), wet, GameState.integrity, hp])


## From under a ring: catch it, let the swing settle, climb the wire to the top,
## jump off towards `dir` and stop drifting once over the goal.
func _climb(name: String, dir: String, goal_x: Vector2, goal_y: float) -> void:
	Input.action_press("grapple")
	await _steps(4)
	var caught := p.anchor != null
	var still := func() -> bool: return absf(p.velocity.x) < 12.0
	await _until(still, 120)
	Input.action_press("move_up")
	await _until(func() -> bool: return p.rope_len <= Player.ROPE_MIN + 0.5, 150)
	Input.action_release("move_up")
	await _until(still, 120)
	Input.action_press(dir)
	Input.action_press("jump")
	await _steps(4)
	Input.action_release("grapple")
	for i in 120:
		await _steps(1)
		var x := p.global_position.x
		if x > goal_x.x + 6.0 and x < goal_x.y - 6.0:
			Input.action_release(dir)
		if i > 6 and _standing(goal_x, goal_y):
			break
	_release_all()
	await _steps(6)
	_check(caught and _standing(goal_x, goal_y), "%s: caught %s, climbed and landed at %s" % [name, caught, _at()])


## In the water: strokes towards `dir` until standing on `goal_y`; the shorts it
## costs are allowed, up to `max_loss`.
func _swim_out(name: String, dir: String, goal_x: Vector2, goal_y: float, max_loss: int) -> void:
	var hp := GameState.integrity
	Input.action_press(dir)
	for i in 400:
		if i % 16 == 0 and p.in_water:  # strokes only: a press in the air would buffer a jump
			Input.action_press("jump")
		elif i % 16 == 3:
			Input.action_release("jump")
		await _steps(1)
		if not p.in_water and _standing(goal_x, goal_y):
			break
	_release_all()
	await _until(func() -> bool: return p.is_on_floor(), 90)
	await _steps(6)
	_check(_standing(goal_x, goal_y) and hp - GameState.integrity <= max_loss,
		"%s: out of the water at %s (integrity %d -> %d)" % [name, _at(), hp, GameState.integrity])
	GameState.integrity = GameState.max_integrity  # back to full for the next hops
	GameState.integrity_changed.emit()
	await _steps(60)  # the hurt invulnerability wears off


func _turn(v: Valve, target_row: int) -> void:
	await _until(func() -> bool: return p.interactable == v, 10)
	_check(p.interactable == v, "standing at the valve (at %s)" % _at())
	await _tap("interact", 4)
	_check(is_equal_approx(main.room.flood.target, target_row * TILE),
		"the valve sends the water to row %d (target %.0f)" % [target_row, main.room.flood.target / TILE])


func _links() -> void:
	print("== Doors link both ways")
	for id in RoomsData.ROOMS:
		var info: Dictionary = RoomsData.ROOMS[id]
		var links: Dictionary = info.get("doors", {})
		for digit in links:
			var link: Array = links[digit]
			var there: Dictionary = RoomsData.ROOMS.get(String(link[0]), {})
			var back: Array = (there.get("doors", {}) as Dictionary).get(String(link[1]), [])
			var has_tile := (there.get("layout", []) as Array).any(func(row: String) -> bool: return row.contains(String(link[1])))
			_check(has_tile and back.size() == 2 and back[0] == id and back[1] == digit,
				"%s door %s -> %s door %s and back" % [id, digit, link[0], link[1]])


## Walks to `x` on the floor, jumping over `foe` when it is close ahead.
func _walk_over(foe: Crawler, x: float) -> void:
	var dir := "move_left" if x < p.global_position.x else "move_right"
	var s := 1.0 if dir == "move_right" else -1.0
	var foe_id := foe.get_instance_id()
	var held := 0
	Input.action_press(dir)
	for i in 600:
		await _steps(1)
		if held > 0:
			held -= 1
			if held == 0:
				Input.action_release("jump")
			continue
		if not p.is_on_floor():
			continue
		if (p.global_position.x - x) * s >= -2.0:
			break
		if is_instance_id_valid(foe_id):
			var ahead := (foe.global_position.x - p.global_position.x) * s
			if ahead > 0.0 and ahead < 40.0:
				Input.action_press("jump")
				held = 20
	_release_all()
	await _steps(8)


## Stands its ground facing the Lavandaio `w` and swings the sword whenever it is
## in reach, until it is gone (cut down, or knocked into the water). Its death plays
## first_washer the first time. Passes if it is gone and Elia is dry.
func _fight(w: Washer, name: String, limit := 1800) -> void:
	var id := w.get_instance_id()
	var threw := false
	for i in limit:
		if not is_instance_id_valid(id) or get_tree().paused:
			break
		threw = threw or w._windup > 0.0
		var dx := w.global_position.x - p.global_position.x
		if absf(dx) > 30.0 and p.is_on_floor() and absf(w.global_position.y + Washer.HALF_H - p.global_position.y) < 2.0:
			Input.action_press("move_left" if dx < 0.0 else "move_right")  # same ledge: close in
		else:
			_release_all()
		if absf(dx) < 30.0:
			if signf(dx) != float(p.facing):  # turn to it
				var toward := "move_left" if dx < 0.0 else "move_right"
				Input.action_press(toward)
				await _steps(2)
				Input.action_release(toward)
			await _tap("attack", 10)
		else:
			await _steps(1)
	_release_all()
	await _steps(10)  # the death line is requested deferred: let it open
	var wet := p.in_water
	_check(not is_instance_id_valid(id) and not wet,
		"%s (it wound up a throw: %s; at %s, integrity %d)" % [name, threw, _at(), GameState.integrity])
	await _close_dialogue()
	# Closing a dialogue locks the input for a moment of real time.
	await _until(func() -> bool: return Time.get_ticks_msec() > GameState.input_lock_until, 600)


## Waits until every acid puddle in the room has dried out.
func _puddles_dry() -> void:
	await _until(func() -> bool: return _nodes(Washer.Puddle).is_empty(), 400)


func _run() -> void:
	_links()
	main = load("res://scenes/main.tscn").instantiate()
	main.show_title = false
	main.start_room = "archive"
	GameState.memories_read["custode_end"] = true  # Act I's boss already beaten
	add_child(main)
	await get_tree().create_timer(1.0).timeout
	p = main.player
	# As at the end of Act I: the weld taken, its lines heard.
	GameState.unlock("dash")
	# first_hounds too: the pack in the Sfioratore's basin is checked by its own lines below.
	for beat in ["intro", "open_cracks", "first_reject", "first_cradle", "first_repair", "dash_unlock", "archive_file", "lab_log", "first_hounds"]:
		GameState.memories_read[beat] = true

	print("== Archive -> Sfioratore")
	p.global_position = Vector2(4 * TILE, 21 * TILE)
	await _steps(6)
	GameState.integrity = GameState.max_integrity  # the start drops Elia mid-room, onto the fluid
	GameState.integrity_changed.emit()
	await _steps(60)
	await _door("move_left", "sfioratore")
	_check(get_tree().paused and GameState.memories_read.has("flood_enter"), "entering plays flood_enter")
	await _close_dialogue()
	_check(_standing(Vector2(40, 43) * TILE, 14 * TILE), "arrives on the right shore (%s)" % _at())
	var hud_area := RoomsData.area_of(RoomsData.ROOMS["sfioratore"])
	_check(hud_area == "Serbatoi della Piena", "the HUD names the new wing (%s)" % hud_area)
	_check(Sfx._ambient_key == "amb_serbatoi", "the room tone turns to water (%s)" % Sfx._ambient_key)
	_check(Sfx.sounds().has("drip") and Sfx.DRIPS.has(Sfx._area), "and drops fall")
	await _sfioratore()
	await _door("move_left", "vasca")
	_check(get_tree().paused and GameState.memories_read.has("voce_2"), "entering, the voice is there again")
	await _close_dialogue()
	await _steps(20)  # input stays locked briefly after a dialogue closes
	await _vasca()
	await _door("move_left", "pompe")
	await _pompe()
	await _door("move_left", "calata")
	await _calata()
	await _door("move_left", "galleria")
	await _galleria()
	await _door("move_left", "cisterna")
	await _cisterna()
	await _saved_levels()

	print("\nRESULT: %s (%d failures)" % ["PASS" if fails == 0 else "FAIL", fails])
	get_tree().quit(1 if fails else 0)


func _sfioratore() -> void:
	print("== Sfioratore")
	var valves := _nodes(Valve)
	var rejects := _nodes(Crawler)
	_check(valves.size() == 2 and rejects.size() == 2 and main.room.flood.level == 20 * TILE,
		"two valves, two Rejects in the dry basin")
	var right: Valve = valves[1]
	# Chiodo sits by the cradle, on the way to the valve: dog_meet, then he follows.
	var dog: Array = _nodes(Chiodo)
	_check(dog.size() == 1 and dog[0].waiting, "Chiodo waits by the cradle")
	Input.action_press("move_left")
	var met: bool = await _until(func() -> bool: return get_tree().paused, 120)
	_release_all()
	_check(met and GameState.memories_read.has("dog_meet"), "walking in, Elia meets him: dog_meet")
	await _close_dialogue()
	await _steps(4)
	await _walk_to(right.global_position.x + 8.0)
	await _turn(right, 14)
	var gurgle: AudioStreamPlayer = main.room.flood._gurgle
	await _steps(30)
	_check(gurgle.playing and main.room.flood._loud > 0.5, "the water gurgles as it rises")
	var shorted: bool = await _until(func() -> bool: return rejects.all(func(r: Variant) -> bool: return r.broken), 400)
	_check(shorted, "the water shorts both Rejects in the basin; their wrecks stay")
	var pack := _nodes(Hound)
	_check(pack.size() == 3 and pack.all(func(h: Variant) -> bool: return h.broken),
		"and the pack of three hounds with them (%d hounds)" % pack.size())
	await _until(func() -> bool: return main.room.flood.level == 14 * TILE, 300)
	await _until(func() -> bool: return not gurgle.playing, 200)
	_check(not gurgle.playing, "and falls quiet once it has settled")
	await _run_jumps("catwalks to the left shore", "move_left", [32 * TILE + 6, 23 * TILE + 6, 13 * TILE + 6],
		Vector2(1, 9.6) * TILE, 14 * TILE)

	print("== Out of the water with a stroke")
	await _walk_to(9.5 * TILE)
	Input.action_press("move_right")
	await _until(func() -> bool: return p.in_water, 60)
	Input.action_release("move_right")
	_check(p.in_water, "off the shore into the basin (%s)" % _at())
	_heard.erase("emerge")
	await _swim_out("back onto the left shore", "move_left", Vector2(1, 9.6) * TILE, 14 * TILE, 2)
	_check(_heard.has("emerge"), "the water runs off him on the shore")
	var worst: float = _drop_off.reduce(func(m: float, o: float) -> float: return maxf(m, absf(o)), 0.0)
	_check(_drop_off.size() >= 3 and worst < 0.1,
		"the drops fall on the beat of the music (%d drops, at most %d ms off)" % [_drop_off.size(), roundi(worst * 1000.0)])

	print("== Drained, the basin is a way across too")
	var left: Valve = valves[0]
	await _walk_to(left.global_position.x + 8.0)
	await _turn(left, 20)
	await _until(func() -> bool: return main.room.flood.level == 20 * TILE, 300)
	await _walk_to(9.5 * TILE)
	Input.action_press("move_right")
	await _until(func() -> bool: return p.is_on_floor() and p.global_position.y > 19.5 * TILE, 120)
	Input.action_release("move_right")
	_check(_on_row(20), "down on the basin floor (%s)" % _at())
	await _run_jumps("basin floor to the right shore", "move_right", [28 * TILE - 4, 31 * TILE - 4],
		Vector2(32.4, 42) * TILE, 14 * TILE)
	await _run_jumps("catwalks back to the left shore", "move_left", [32 * TILE + 6, 23 * TILE + 6, 13 * TILE + 6],
		Vector2(1, 9.6) * TILE, 14 * TILE)


func _vasca() -> void:
	print("== Vasca di Decantazione")
	var flood: Flood = main.room.flood
	var valves := _nodes(Valve)
	var pontoons := _nodes(Pontoon)
	var rejects := _nodes(Crawler)
	_check(valves.size() == 2 and pontoons.size() == 4 and rejects.size() == 1 and flood.level == 21 * TILE,
		"two valves, four pontoons on the floor, an armoured Reject")
	_check(_standing(Vector2(44, 47) * TILE, 6 * TILE), "arrives on the right shore (%s)" % _at())
	# Down into the basin, over the Reject, up on the step by the floor valve.
	var r: Crawler = rejects[0]
	var hp := GameState.integrity
	Input.action_press("move_left")
	var held := 0
	for i in 900:
		await _steps(1)
		# Over the step on the way down: stop drifting, land on it.
		if not p.is_on_floor() and p.velocity.y > 0.0 and p.global_position.x < 17.6 * TILE \
				and p.global_position.x > 16.3 * TILE and p.global_position.y < 20 * TILE:
			Input.action_release("move_left")
		if held > 0:
			held -= 1
			if held == 0:
				Input.action_release("jump")
			continue
		if not p.is_on_floor():
			continue
		if _on_row(20) and p.global_position.x <= 17.6 * TILE:
			break
		var ahead := p.global_position.x - r.global_position.x
		if (ahead > 0.0 and ahead < 40.0 and absf(r.global_position.y - p.global_position.y) < 24.0) \
				or (_on_row(21) and p.global_position.x < 19.2 * TILE):
			Input.action_press("jump")
			held = 20
	_release_all()
	var floor_valve: Valve = valves[1]
	await _walk_to(floor_valve.global_position.x - 4.0)
	_check(_standing(Vector2(16, 18) * TILE, 20 * TILE) and GameState.integrity == hp,
		"over the Reject and up on the step (%s, integrity %d/%d)" % [_at(), GameState.integrity, hp])
	await _turn(floor_valve, 7)
	var b: Pontoon = pontoons[1]
	Input.action_press("move_right")
	await _until(func() -> bool: return p.global_position.x > b.position.x + 10.0, 60)
	Input.action_release("move_right")
	await _steps(6)
	_check(p.is_on_floor() and absf(p.global_position.y - b.position.y) < 1.0, "one pace onto the pontoon (%s)" % _at())
	var risen: bool = await _until(func() -> bool: return flood.level == 7 * TILE, 900)
	_check(risen and absf(p.global_position.y - (7 * TILE - Pontoon.DRAFT)) < 1.0 and not p.in_water,
		"rode the pontoon up with the water (%s)" % _at())
	_check(_heard.has("creak"), "the pontoons creak as they lift")
	_check(r.broken and not r.is_in_group("enemy"), "the water shorts the armoured Reject the sword could not hurt; it lies broken")
	var a: Pontoon = pontoons[0]
	var washers := _nodes(Washer)
	_check(washers.size() == 1, "a Lavandaio patrols the left shore")
	# It throws acid at whoever waits on the last pontoon, a tile under the shore
	# and in its sight: go up while it walks away, and take it from behind.
	var w: Washer = washers[0]
	await _run_jumps("across the pontoons", "move_left", [b.position.x + 6.0],
		Vector2(a.position.x + 2.0, a.position.x + 46.0), 7 * TILE - Pontoon.DRAFT, false)
	await _until(func() -> bool: return w.dir < 0.0 and w.global_position.x < 5.0 * TILE and w._windup <= 0.0, 900)
	GameState.integrity = GameState.max_integrity  # its acid may have landed meanwhile
	GameState.integrity_changed.emit()
	await _jump_to("up on the left shore behind it", "move_left", Vector2(1, 9.6) * TILE, 6 * TILE)
	await _fight(w, "the Lavandaio is cut down on its shore")
	_check(GameState.memories_read.has("first_washer"), "its first death plays first_washer")
	await _puddles_dry()
	GameState.integrity = GameState.max_integrity  # its acid may have landed
	GameState.integrity_changed.emit()
	_check(GameState.flood_levels.get("vasca", 0.0) == 7 * TILE, "the Vasca's level is kept in GameState")


func _pompe() -> void:
	print("== Sala Pompe")
	_check(_standing(Vector2(36, 39) * TILE, 7 * TILE), "arrives on the high ledge (%s)" % _at())
	Input.action_press("move_left")
	await _until(func() -> bool: return p.is_on_floor() and _on_row(19), 400)
	Input.action_release("move_left")
	await _steps(6)
	_check(_on_row(19), "down the stairs to the floor (%s)" % _at())
	Input.action_press("grapple")
	await _steps(4)
	_check(p.anchor == null, "no wire before the altar")
	_release_all()
	var altar: Altar = _nodes(Altar)[0]
	await _walk_to(altar.global_position.x + 6.0)
	_check(p.interactable == altar and altar.prompt_text == "Filo d'oro", "the altar offers the Filo d'oro")
	await _tap("interact", 4)
	_check(GameState.has_ability("grapple") and GameState.memories_read.has("grapple_unlock"), "the graft is taken, its lines play")
	await _close_dialogue()
	var cradle: Cradle = _nodes(Cradle)[0]
	await _walk_to(cradle.global_position.x + 6.0)
	await _tap("interact", 4)
	await _close_dialogue()
	_check(GameState.checkpoint_room == "pompe", "the cradle is the checkpoint")
	await _walk_to(21 * TILE)
	await _jump_to("up on the first stair", "move_right", Vector2(22, 24.9) * TILE, 16 * TILE)
	await _walk_to(24 * TILE)
	await _swing("ring over the trench onto the pump", "move_left", Vector2(6.3, 12.7) * TILE, 16 * TILE)
	_check(_heard.has("swing"), "the swing whooshes as he passes under the ring")
	await _walk_to(7 * TILE)
	await _climb("wire up to the exit ledge", "move_left", Vector2(1, 5.9) * TILE, 11 * TILE)


## The Androide Modello 1 in the way (its fight: bosses_test): shut in with it, out once it is beaten.
func _calata() -> void:
	print("== Camera di Calata")
	_check(_standing(Vector2(36, 39) * TILE, 21 * TILE), "arrives on the floor (%s)" % _at())
	Input.action_press("move_left")
	await _until(func() -> bool: return get_tree().paused, 400)
	Input.action_release("move_left")
	_check(GameState.memories_read.has("first_android"), "coming near plays first_android")
	await _close_dialogue()
	var m: ModelloUno = _nodes(ModelloUno)[0]
	_check(_nodes(Shutter).size() == 2, "both doors shut")
	await _until(func() -> bool: return m._is_open(), 600)
	m.hit(99, p.global_position)
	await _until(func() -> bool: return get_tree().paused, 60)
	_check(GameState.memories_read.has("first_android_end"), "beaten, first_android_end plays")
	_check(not main.hud.card.visible, "its first line has no picture")
	main.hud._line_i = 1
	main.hud._show_line()
	_check(main.hud.card.visible and main.hud.card.texture == Art.tex("owner_office"), "then Moretti's office")
	await get_tree().create_timer(2.2).timeout
	_check(main.hud.card.texture == Art.tex("owner_office_off"), "where Elia's monitor goes dead")
	await _close_dialogue()
	_check(not main.hud.card.visible, "the picture goes with the lines")
	GameState.integrity = GameState.max_integrity  # its blade may have landed
	GameState.integrity_changed.emit()
	await _steps(60)


func _galleria() -> void:
	print("== Galleria dei Serbatoi")
	_check(_standing(Vector2(60, 63) * TILE, 12 * TILE), "arrives on the right ledge (%s)" % _at())
	var flood: Flood = main.room.flood
	_check(flood != null and flood.level == 13 * TILE, "deep water a tile under the ledges")
	var r: Crawler = _nodes(Crawler).filter(func(n: Node) -> bool: return not (n as Crawler).broken)[0]
	var hp := GameState.integrity
	await _until(func() -> bool: return p._target == r, 120)
	_check(p._target == r, "the armoured Reject on the ledge is in the wire's reach")
	await _tap("grapple", 12)
	_check(not r.armored, "the wire tears its plate off")
	for i in 12:
		if not is_instance_valid(r):
			break
		var toward := "move_left" if r.global_position.x < p.global_position.x else "move_right"
		Input.action_press(toward)
		await _steps(3)
		Input.action_release(toward)
		await _tap("attack", 18)
	_check(not is_instance_valid(r) and hp - GameState.integrity <= 1,
		"then the sword finishes it (integrity %d -> %d)" % [hp, GameState.integrity])
	GameState.integrity = GameState.max_integrity
	GameState.integrity_changed.emit()
	await _steps(60)
	await _walk_to(61 * TILE)
	await _swing("pit 1", "move_left", Vector2(42.3, 47.7) * TILE, 12 * TILE)

	var d: Drone = _nodes(Drone)[0]
	await _until(func() -> bool: return p._target == d, 240)
	_check(p._target == d, "the drone over the water comes into the wire's reach")
	await _tap("grapple", 2)
	_check(d.stunned, "the wire pulls the drone down")
	var gone: bool = await _until(func() -> bool: return d.broken, 180)
	_check(gone, "it falls in the water, shorts and sinks broken")
	GameState.integrity = GameState.max_integrity  # its bolts may have landed
	GameState.integrity_changed.emit()
	await _steps(60)
	await _walk_to(46 * TILE)
	await _swing("pit 2, two rings", "move_left", Vector2(20.3, 25.7) * TILE, 12 * TILE)
	await _walk_to(24 * TILE)
	await _swing("pit 3", "move_left", Vector2(1, 9.7) * TILE, 12 * TILE, 40.0, false)
	await _fight(_nodes(Washer)[0], "the Lavandaio on the exit ledge is gone")
	await _puddles_dry()
	GameState.integrity = GameState.max_integrity  # its acid may have landed
	GameState.integrity_changed.emit()

	print("== Memory 6, up the wire")
	await _walk_to(7 * TILE)
	await _climb("wire to the shelf", "move_left", Vector2(1, 5.9) * TILE, 6 * TILE)
	Input.action_press("move_left")
	var found: bool = await _until(func() -> bool: return GameState.memories.has(6), 120)
	Input.action_release("move_left")
	_check(found and GameState.memories_read.has("memory_6"), "memory 6 found on the shelf")
	await _close_dialogue()
	await _walk_to(5.6 * TILE)
	Input.action_press("move_right")
	await _until(func() -> bool: return p.is_on_floor() and _on_row(12), 120)
	Input.action_release("move_right")
	_check(_on_row(12), "down from the shelf to the ledge (%s)" % _at())

	print("== Out of the deep water")
	await _walk_to(9.5 * TILE)
	Input.action_press("move_right")
	await _until(func() -> bool: return p.in_water, 60)
	Input.action_release("move_right")
	await _swim_out("onto the rung at the waterline", "move_left", Vector2(9.7, 11.0) * TILE, 13 * TILE, 2)
	await _jump_to("from the rung up to the ledge", "move_left", Vector2(1, 9.7) * TILE, 12 * TILE)
	await _walk_to(9.5 * TILE)
	# Sunk four tiles deep, strokes still bring Elia up and out.
	Input.action_press("move_right")
	await _until(func() -> bool: return p.in_water, 60)
	Input.action_release("move_right")
	await _until(func() -> bool: return p.global_position.y > 17 * TILE, 120)
	_check(p.global_position.y > 17 * TILE, "sank to the bottom of the pit (%s)" % _at())
	await _swim_out("up from the bottom onto the rung", "move_left", Vector2(9.7, 11.0) * TILE, 13 * TILE, 3)
	await _jump_to("from the rung up to the ledge", "move_left", Vector2(1, 9.7) * TILE, 12 * TILE)


func _cisterna() -> void:
	print("== Cisterna")
	var flood: Flood = main.room.flood
	_check(_standing(Vector2(36, 39) * TILE, 9 * TILE), "arrives on the right ledge (%s)" % _at())
	_check(flood.level == 34 * TILE, "dry while the memory is at the bottom")
	await _swing("rings across the top", "move_left", Vector2(1, 7.7) * TILE, 9 * TILE)
	var t: Terminal = _nodes(Terminal)[0]
	await _walk_to(t.global_position.x + 6.0)
	await _tap("interact", 4)
	_check(GameState.memories_read.has("cistern_end"), "the bulkhead's terminal: the way to the Serra is open")
	await _close_dialogue()

	print("== Down to memory 7")
	var c: Crawler = _nodes(Crawler)[0]
	await _walk_to(7.5 * TILE)
	Input.action_press("move_right")
	await _until(func() -> bool: return p.is_on_floor() and _on_row(33), 400)
	Input.action_release("move_right")
	# The fall carries Elia past the memory; a Reject patrols the bottom.
	var hp := GameState.integrity
	var mem_x := 20.5 * TILE
	for i in 40:
		if GameState.memories.has(7):
			break
		if is_instance_valid(c) and not c.broken and absf(c.global_position.x - p.global_position.x) < 30.0:
			var toward := "move_left" if c.global_position.x < p.global_position.x else "move_right"
			Input.action_press(toward)
			await _steps(2)
			Input.action_release(toward)
			await _tap("attack", 16)
		else:
			var dir := "move_left" if mem_x < p.global_position.x else "move_right"
			Input.action_press(dir)
			await _steps(8)
			Input.action_release(dir)
	_release_all()
	_check(GameState.memories.has(7) and hp - GameState.integrity <= 1,
		"memory 7 at the bottom, past the Reject (%s, integrity %d -> %d)" % [_at(), hp, GameState.integrity])
	_check(main.hud.toast_label.text == "MEMORIA RECUPERATA", "the toast has no count (%s)" % main.hud.toast_label.text)
	await _close_dialogue()
	_check(is_equal_approx(flood.target, 10 * TILE), "taking it sets the water rising")
	GameState.integrity = GameState.max_integrity
	GameState.integrity_changed.emit()

	print("== The climb, ahead of the water")
	await _walk_over(c, 10.5 * TILE)
	var dry := func() -> bool: return not p.in_water
	await _jump_to("up onto the first ledge", "", Vector2(8, 11.9) * TILE, 30 * TILE)
	await _jump_to("right ledge", "move_right", Vector2(13, 16.9) * TILE, 27 * TILE)
	await _walk_to(13.4 * TILE)
	await _jump_to("left ledge", "move_left", Vector2(8, 11.9) * TILE, 24 * TILE)
	await _walk_to(11.6 * TILE)
	await _jump_to("right ledge under the ring", "move_right", Vector2(13, 16.9) * TILE, 21 * TILE)
	await _walk_to(13.5 * TILE)
	await _climb("up the wire", "move_left", Vector2(8, 11.9) * TILE, 15 * TILE)
	await _walk_to(9.5 * TILE)
	await _jump_to("ledge above", "", Vector2(8, 10.9) * TILE, 12 * TILE)
	await _jump_to("onto the exit ledge", "move_left", Vector2(1, 7.9) * TILE, 9 * TILE)
	_check(dry.call() and GameState.integrity == GameState.max_integrity,
		"out ahead of the water (level at row %.1f)" % (flood.level / TILE))
	var full: bool = await _until(func() -> bool: return flood.level == 10 * TILE, 1800)
	_check(full and (not is_instance_valid(c) or c.broken), "the water stops a tile under the top ledges; the Reject at the bottom is shorted")

	print("== Back in, the Cisterna stays full")
	main._load_room("cisterna", "1", false)
	await _steps(10)
	var wrecks := _nodes(Crawler)
	_check(main.room.flood.level == 10 * TILE and not wrecks.is_empty() and wrecks.all(func(n: Node) -> bool: return (n as Crawler).broken),
		"re-entered: the water at the top at once, the Reject lies broken under it")


func _saved_levels() -> void:
	print("== Water levels survive a save")
	var path := GameState.save_path
	GameState.save_path = "user://test_serbatoi.json"
	GameState.autosave = true
	GameState.save_game()
	var kept: Dictionary = GameState.flood_levels.duplicate()
	GameState.flood_levels = {}
	_check(GameState.load_game() and GameState.flood_levels == kept and kept.has("vasca") and kept.has("sfioratore"),
		"save and load keep %s" % str(kept))
	DirAccess.remove_absolute(ProjectSettings.globalize_path(GameState.save_path))
	GameState.autosave = false
	GameState.save_path = path
