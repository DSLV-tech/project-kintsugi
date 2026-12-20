extends Node
## What a frame costs, room by room, in a real window with vsync off and no fps
## cap: the build time of each room, then mean, 95th and 99th percentile frame
## time with Elia at the spawn and at the room's centre, the worst CPU time of
## process and physics in a frame (Godot keeps the worst of each second), draw
## calls, objects drawn and nodes. Also the title (and the
## logotype's build), the intro, and a Cisterna filling with water. Prints a
## table and writes it to user://perf.txt. A window that cannot be seen (covered,
## or --headless) is not drawn: Godot would then pad each frame to 6.9 ms, so the
## test turns that off and a "hidden" row is the CPU's work alone. Run it with
## the window in view for the real frame. Not part of the build.
## Run: godot --path . res://tests/perf_test.tscn

const SAMPLE := 2.0  ## s measured at each spot
const WARM := 1.2  ## s let settle first (the CPU monitors hold the worst of the last second)

var _lines: PackedStringArray = []
var _frames: PackedFloat32Array = []
var _cpu: PackedFloat32Array = []
var _phys: PackedFloat32Array = []
var _sampling := false
var _hidden := 0  ## frames sampled while the window could not be drawn
var _last := 0


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS  # the title pauses the tree
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	DisplayServer.window_set_flag(DisplayServer.WINDOW_FLAG_ALWAYS_ON_TOP, true)
	DisplayServer.window_move_to_foreground()
	Engine.max_fps = 0
	OS.low_processor_usage_mode_sleep_usec = 0  # no padding of frames not drawn
	for key in RoomsData.DIALOGUES:
		GameState.memories_read[key] = true
	for ability in ["dash", "grapple"]:
		GameState.unlock(ability)
	_out("%s, %s, window %s" % [OS.get_name(), RenderingServer.get_video_adapter_name(),
		DisplayServer.window_get_size()])
	_out("%-24s %8s %8s %8s %8s %8s %8s %6s %6s %6s" % ["", "build ms", "mean ms", "p95 ms", "p99 ms",
		"proc max", "phys max", "draws", "objs", "nodes"])
	await _title()
	var main: Node = load("res://scenes/main.tscn").instantiate()
	main.show_title = false
	main.start_room = "lab"
	add_child(main)
	await get_tree().create_timer(1.0).timeout
	for id: String in RoomsData.ROOMS:
		var t0 := Time.get_ticks_usec()
		await main._load_room(id, "P", false)
		var build := (Time.get_ticks_usec() - t0) / 1000.0
		main.hud._close_dialogue()
		get_tree().paused = false
		await _spot(main, main.room.get_spawn("P"), id + " (spawn)", build)
		await _spot(main, main.room.pixel_size() * 0.5, id + " (centre)", -1.0)
	# What the water costs: the rooms with the most leaks, without their WaterFx.
	for id in ["ducts", "galleria"]:
		await main._load_room(id, "P", false)
		main.hud._close_dialogue()
		for fx in main.room.find_children("*", "WaterFx", true, false):
			fx.process_mode = Node.PROCESS_MODE_DISABLED
			fx.visible = false
		await _spot(main, main.room.get_spawn("P"), id + " (no WaterFx)", -1.0)
	for kind in ["stream", "drip"]:
		var t0 := Time.get_ticks_usec()
		var leak := Leak.new()
		leak.kind = kind
		leak.reach = 64.0
		leak.land = 160.0
		add_child(leak)
		_out("Leak build (%s): %.1f ms" % [kind, (Time.get_ticks_usec() - t0) / 1000.0])
		leak.queue_free()
	# The heaviest moment: the Cisterna filling, its enemies shorting.
	await main._load_room("cisterna", "P", false)
	main.hud._close_dialogue()
	main.room.flood.level = 0.0
	main.room.flood.target = main.room.pixel_size().y
	await _spot(main, main.room.get_spawn("P"), "cistern flooding", -1.0)
	var f := FileAccess.open("user://perf.txt", FileAccess.WRITE)
	f.store_string("\n".join(_lines) + "\n")
	print("Perf: ", ProjectSettings.globalize_path("user://perf.txt"))
	get_tree().quit()


func _title() -> void:
	TitleLogo._built = {}
	var t0 := Time.get_ticks_usec()
	TitleLogo.build()
	_out("TitleLogo.build: %.1f ms" % ((Time.get_ticks_usec() - t0) / 1000.0))
	var main: Node = load("res://scenes/main.tscn").instantiate()
	add_child(main)
	var title: Title = main.get_children().filter(func(n: Node) -> bool: return n is Title)[0]
	await get_tree().create_timer(WARM).timeout
	await _measure("title", -1.0)
	title._start_intro()
	await get_tree().create_timer(1.0).timeout
	await _measure("intro (monitor)", -1.0)
	await get_tree().create_timer(2.0).timeout
	await _measure("intro (close-up)", -1.0)
	main.queue_free()
	get_tree().paused = false
	await get_tree().process_frame


func _spot(main: Node, at: Vector2, label: String, build: float) -> void:
	main.player.global_position = at
	main.player.velocity = Vector2.ZERO
	main.camera.reset_smoothing()
	await get_tree().create_timer(WARM).timeout
	await _measure(label, build)


func _measure(label: String, build: float) -> void:
	_frames.clear()
	_cpu.clear()
	_phys.clear()
	_hidden = 0
	_last = Time.get_ticks_usec()
	_sampling = true
	var draws := 0.0
	var objs := 0.0
	var n := 0
	var t0 := Time.get_ticks_msec()
	while Time.get_ticks_msec() - t0 < SAMPLE * 1000.0:
		await get_tree().process_frame
		draws += Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME)
		objs += Performance.get_monitor(Performance.RENDER_TOTAL_OBJECTS_IN_FRAME)
		n += 1
	_sampling = false
	var s := _frames.duplicate()
	s.sort()
	var mean := 0.0
	for v in s:
		mean += v
	mean /= maxf(s.size(), 1)
	_out("%-24s %8s %8.2f %8.2f %8.2f %8.2f %8.2f %6d %6d %6d" % [label,
		"%.0f" % build if build >= 0.0 else "", mean, s[int(s.size() * 0.95)], s[int(s.size() * 0.99)],
		_avg(_cpu), _avg(_phys), roundi(draws / n), roundi(objs / n),
		Performance.get_monitor(Performance.OBJECT_NODE_COUNT)]
		+ ("  hidden %d%%" % roundi(100.0 * _hidden / s.size()) if _hidden else ""))


func _process(_delta: float) -> void:
	if not _sampling:
		return
	var now := Time.get_ticks_usec()
	_frames.append((now - _last) / 1000.0)
	_last = now
	if not DisplayServer.window_can_draw():
		_hidden += 1
	_cpu.append(Performance.get_monitor(Performance.TIME_PROCESS) * 1000.0)
	_phys.append(Performance.get_monitor(Performance.TIME_PHYSICS_PROCESS) * 1000.0)


func _avg(a: PackedFloat32Array) -> float:
	var t := 0.0
	for v in a:
		t += v
	return t / maxf(a.size(), 1)


func _out(s: String) -> void:
	print(s)
	_lines.append(s)
