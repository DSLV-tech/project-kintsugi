extends Node
## Global run state: Integrity, Overclock / Neural Overdrive, fragments,
## unlocked grafts, collected pickups, ECO memories, visited rooms and checkpoint.
## Also the save file (Continua) and the player's options.

signal integrity_changed
signal overclock_changed
signal fragments_changed
signal overdrive_changed(active: bool)
signal overload
signal ability_unlocked(id: String)
signal room_entered(id: String)
signal toast_requested(text: String)
signal dialogue_requested(id: String)
signal line_shown(id: String, index: int)  ## the HUD starts typing that line of a dialogue
signal memory_collected(n: int)
signal cradle_network_opened  ## Elia asks a cradle for the others: main opens the page
signal final_choice_reached  ## Elia answers Valli's last offer, on the intercom: main plays the Ending
signal shake_requested(amount: float)
signal firmware_mode_changed(mode: FirmwareMode)
signal gold_suppression_changed(suppressed: bool)

## FIRMWARE's hold on Elia: ENFORCED until his «No.» in the Ala di Rianimazione
## (FIRMWARE_RELEASE), SUSPENDED after it, WHITE_WARD while a room overrides it.
enum FirmwareMode { ENFORCED, SUSPENDED, WHITE_WARD }
const FIRMWARE_RELEASE := "reanimation_wing"
## Grafts a beaten boss leaves: its end lines grant them (the others come from an Altar).
const BEAT_GRAFTS := {"lavandaio_end": "glove", "last_model_end": "full_weld"}

const MAX_OVERCLOCK := 100.0
const OVERDRIVE_MIN := 25.0
const OVERDRIVE_DRAIN := 20.0
const PASSIVE_REGEN := 4.0
const PASSIVE_CAP := 30.0
const REPAIR_COST := 10
const BLOW_CHARGE := 6.0  ## overclock from a blow that lands
const CRACK_CHARGE := 2.0  ## and more for each shard of Integrity missing
const OVERDRIVE_TIME_SCALE := 0.4
const MEMORY_TOTAL := 16
## The volume options, each on its own bus (default_bus_layout.tres).
const VOLUMES := {"volume": &"Master", "music_volume": &"Musica", "effects_volume": &"Effetti"}
const VOLUME_STEP := 0.2  ## in fifths, so no volume ever shows a 7

const BASE_INTEGRITY := 5
## With the Saldatura completa. Not more: Integrity would pass through a number the author keeps out.
const FULL_INTEGRITY := 6

var max_integrity := BASE_INTEGRITY
var integrity := 5
var overclock := 30.0
var fragments := 0
var overdrive := false
## Stamped by the Archivista's cone of light: the Overdrive will not start until
## both transmission nodes in its room are broken (Archivista.Relay).
var overdrive_stamped := false
var abilities := {}
var collected := {}
var memories_read := {}  ## story beats and terminals already played, by dialogue id
var memories := {}  ## ECO memories found, by their number in docs/script.md
var visited_rooms := {}
## Water level (world y) each room's valves last sent its flood to, by room id.
var flood_levels := {}
var current_room := ""
var checkpoint_room := "lab"
## Rooms whose cradle Elia has rested in: he can go from one to another.
var cradles := {}
var input_lock_until := 0
## Set by main once the player picks Riattiva or Continua in the real game.
var autosave := false
var save_path := "user://save.json"
var options_path := "user://options.cfg"  ## apart from the save: a new game keeps them
var volume := 0.8
var music_volume := 1.0
var effects_volume := 1.0
var fullscreen := false
var screen_shake := true
var vibration := true
var firmware_mode := FirmwareMode.ENFORCED:
	set(value):
		if firmware_mode != value:
			firmware_mode = value
			firmware_mode_changed.emit(value)
## The gold leaves the HUD (rooms with "white_ward"); the values under it keep going.
var gold_suppressed := false:
	set(value):
		if gold_suppressed != value:
			gold_suppressed = value
			gold_suppression_changed.emit(value)

var hushed := false  ## no gauges on the HUD: a scene that wants silence (Answer)

var _hitstop: SceneTreeTimer = null  ## runs while the game is frozen


func _ready() -> void:
	_setup_input()
	Keys.touch = OS.has_feature("web_ios") or OS.has_feature("web_android")  # before the first tap too
	get_tree().root.window_input.connect(Keys.hear)
	Input.joy_connection_changed.connect(_on_pads_changed)
	load_options()


func _process(delta: float) -> void:
	if overdrive:
		# The Coro neurale doubles the bandwidth: the Overdrive lasts twice as long.
		add_overclock(-OVERDRIVE_DRAIN * delta * (0.5 if has_ability("chorus") else 1.0))
		if overclock <= 0.0:
			set_overdrive(false)
			overload.emit()
	elif overclock < PASSIVE_CAP:
		add_overclock(minf(PASSIVE_REGEN * delta, PASSIVE_CAP - overclock))


## Time factor applied to enemies, projectiles and hazards (the "slowed world"
## perceived by the overclocked AI).
func world_time_scale() -> float:
	return OVERDRIVE_TIME_SCALE if overdrive else 1.0


func damage(amount: int) -> void:
	integrity = maxi(integrity - amount, 0)
	if overdrive:
		add_overclock(-20.0)
	integrity_changed.emit()


func restore_full() -> void:
	integrity = max_integrity
	integrity_changed.emit()


func can_repair() -> bool:
	return integrity < max_integrity and fragments >= REPAIR_COST


func repair() -> void:
	if not can_repair():
		return
	fragments -= REPAIR_COST
	integrity += 1
	fragments_changed.emit()
	integrity_changed.emit()


func add_overclock(amount: float) -> void:
	var before := overclock
	overclock = clampf(overclock + amount, 0.0, MAX_OVERCLOCK)
	if not is_equal_approx(before, overclock):
		overclock_changed.emit()


## Shards of Integrity Elia is without: his open cracks.
func open_cracks() -> int:
	return max_integrity - integrity


## A blow landed. The more he is broken the faster the signal runs, so mending is a
## choice. Not in the Overdrive, which open cracks would keep going for good.
func charge_from_blow() -> void:
	add_overclock(BLOW_CHARGE + (0.0 if overdrive else CRACK_CHARGE * open_cracks()))


func toggle_overdrive() -> void:
	if overdrive:
		set_overdrive(false)
	elif overdrive_stamped:
		Sfx.play("deny")
		toast("Overdrive timbrato: spezza i nodi di trasmissione")
	elif overclock >= OVERDRIVE_MIN:
		set_overdrive(true)
	else:
		Sfx.play("deny")
		toast("Overclock insufficiente")


func set_overdrive(active: bool) -> void:
	if overdrive == active:
		return
	overdrive = active
	Sfx.play("overdrive_on" if active else "overdrive_off", 0.0)
	Sfx.set_overdrive(active)
	overdrive_changed.emit(active)


func add_fragments(amount: int) -> void:
	fragments += amount
	fragments_changed.emit()


func has_ability(id: String) -> bool:
	return abilities.has(id)


func unlock(id: String) -> void:
	if abilities.has(id):
		return
	abilities[id] = true
	if id == "full_weld":
		max_integrity = FULL_INTEGRITY
		restore_full()
	ability_unlocked.emit(id)


func enter_room(id: String) -> bool:
	current_room = id
	gold_suppressed = bool(RoomsData.info(id).get("white_ward", false))
	if gold_suppressed:
		firmware_mode = FirmwareMode.WHITE_WARD
	elif firmware_mode == FirmwareMode.WHITE_WARD:
		firmware_mode = _story_firmware_mode()
	var first := not visited_rooms.has(id)
	visited_rooms[id] = true
	room_entered.emit(id)
	save_game()
	return first


## Elia lies in this room's cradle: he restarts from there, and the others can reach it.
func rest_at(room: String) -> void:
	checkpoint_room = room
	cradles[room] = true
	restore_full()
	add_overclock(MAX_OVERCLOCK)


## True when the cradle of `room` has nothing left to give him and there is another to go to.
func can_travel_from(room: String) -> bool:
	return checkpoint_room == room and cradles.size() > 1 and integrity == max_integrity \
		and overclock >= MAX_OVERCLOCK and not overdrive


func collect_memory(n: int) -> void:
	if memories.has(n):
		return
	memories[n] = true
	toast("MEMORIA RECUPERATA")  # no count: it would reach a number the author keeps out
	request_dialogue("memory_%d" % n)
	memory_collected.emit(n)


func toast(text: String) -> void:
	toast_requested.emit(text)


func request_dialogue(id: String) -> void:
	memories_read[id] = true
	if id == FIRMWARE_RELEASE and firmware_mode == FirmwareMode.ENFORCED:
		firmware_mode = FirmwareMode.SUSPENDED
	if BEAT_GRAFTS.has(id):
		unlock(String(BEAT_GRAFTS[id]))
	save_game()  # a beaten boss, a graft, a memory: kept even if the game is closed right here
	dialogue_requested.emit(id)


## The mode the story has reached, outside any room's override.
func _story_firmware_mode() -> FirmwareMode:
	return FirmwareMode.SUSPENDED if memories_read.has(FIRMWARE_RELEASE) else FirmwareMode.ENFORCED


## Plays a story dialogue only the first time its moment happens.
func story_beat(id: String) -> void:
	if not memories_read.has(id):
		request_dialogue(id)


func shake(amount: float) -> void:
	if vibration and Keys.pad:
		for pad in Input.get_connected_joypads():
			Input.start_joy_vibration(pad, amount * 0.6, amount, 0.08 + amount * 0.25)
	if screen_shake:
		shake_requested.emit(amount)


func lock_input(seconds: float) -> void:
	input_lock_until = Time.get_ticks_msec() + int(seconds * 1000.0)


func input_locked() -> bool:
	return Time.get_ticks_msec() < input_lock_until


## Freezes the whole game for a few milliseconds of real time on impact. A second
## impact during the freeze makes it last as long as the longer of the two asks.
func hitstop(duration: float) -> void:
	if _hitstop:
		_hitstop.time_left = maxf(_hitstop.time_left, duration)
		return
	Engine.time_scale = 0.05
	_hitstop = get_tree().create_timer(duration, true, false, true)
	await _hitstop.timeout
	Engine.time_scale = 1.0
	_hitstop = null


## Back to a fresh run, for "Torna al titolo". Options and the save path stay.
func reset_run() -> void:
	set_overdrive(false)
	overdrive_stamped = false
	max_integrity = BASE_INTEGRITY
	integrity = max_integrity
	overclock = 30.0
	fragments = 0
	abilities = {}
	collected = {}
	memories_read = {}
	memories = {}
	visited_rooms = {}
	flood_levels = {}
	current_room = ""
	firmware_mode = FirmwareMode.ENFORCED
	gold_suppressed = false
	checkpoint_room = "lab"
	cradles = {}
	input_lock_until = 0
	autosave = false


# --- Save file ------------------------------------------------------------------
# A snapshot taken on entering a room, on resting in a cradle and whenever the story
# moves on (request_dialogue: bosses, grafts and memories too). Continua puts the
# player back in the last cradle's room. Pickups made after the last snapshot are
# back in place and their fragments are not counted, so the two never disagree.

func has_save() -> bool:
	return not _read_save().is_empty()


## The name of the room Continua leads to; "" without a save.
func save_place() -> String:
	var data := _read_save()
	return "" if data.is_empty() else String(RoomsData.ROOMS[data["checkpoint"]]["name"])


## There is a save file, but nothing can be read from it.
func save_damaged() -> bool:
	return FileAccess.file_exists(save_path) and not has_save()


## The save file's data; empty if it is missing or damaged.
func _read_save() -> Dictionary:
	var json := JSON.new()  # parse_string would log an error for a damaged file
	if json.parse(FileAccess.get_file_as_string(save_path)) != OK or not json.data is Dictionary \
			or not RoomsData.ROOMS.has(json.data.get("checkpoint", "")):
		return {}
	return json.data


func save_game() -> void:
	if not autosave:
		return
	var data := {
		"version": 1,
		"fragments": fragments,
		"abilities": abilities.keys(),
		"collected": collected.keys(),
		"memories": memories.keys(),
		"story": memories_read.keys(),
		"visited": visited_rooms.keys(),
		"flood": flood_levels,
		"checkpoint": checkpoint_room,
		"cradles": cradles.keys(),
	}
	# Written apart, then put in place: cut short, it leaves the last good save alone.
	var fresh := save_path + ".tmp"
	var file := FileAccess.open(fresh, FileAccess.WRITE)
	if file == null or not file.store_string(JSON.stringify(data)):
		push_warning("Save not written: %s" % error_string(FileAccess.get_open_error() if file == null else file.get_error()))
		return
	file.close()
	if save_damaged():  # set aside, never written over
		DirAccess.rename_absolute(save_path, save_path + ".damaged")
	var err := DirAccess.rename_absolute(fresh, save_path)
	if err != OK:
		push_warning("Save not put in place: %s" % error_string(err))


func load_game() -> bool:
	var data := _read_save()
	if data.is_empty():
		return false
	fragments = int(data.get("fragments", 0))
	abilities = _set_of(data.get("abilities", []))
	collected = _set_of(data.get("collected", []))
	memories_read = _set_of(data.get("story", []))
	for beat in BEAT_GRAFTS:  # saves from before these grafts: the boss is already beaten
		if memories_read.has(beat):
			abilities[BEAT_GRAFTS[beat]] = true
	max_integrity = FULL_INTEGRITY if has_ability("full_weld") else BASE_INTEGRITY
	restore_full()  # Continua starts in a cradle
	firmware_mode = _story_firmware_mode()
	visited_rooms = _set_of(data.get("visited", []))
	flood_levels = {}
	var flood: Variant = data.get("flood", {})
	if flood is Dictionary:
		for id in flood:
			flood_levels[String(id)] = float(flood[id])
	memories = {}
	for n in data.get("memories", []):
		memories[int(n)] = true  # JSON numbers come back as floats
	checkpoint_room = String(data["checkpoint"])
	# Saves from before the network: he is taken to have rested wherever he could.
	cradles = _set_of(data.get("cradles", visited_rooms.keys()))
	for room: String in cradles.keys():
		if not (visited_rooms.has(room) and RoomsData.ROOMS.has(room) and MapView.plan(room).has("cradle")):
			cradles.erase(room)
	return true


func _set_of(items: Variant) -> Dictionary:
	var d := {}
	if items is Array:
		for item in items:
			d[String(item)] = true
	return d


# --- Options ----------------------------------------------------------------------

func load_options() -> void:
	var cfg := ConfigFile.new()
	if cfg.load(options_path) == OK:
		for id: String in VOLUMES:
			set(id, clampf(snappedf(float(cfg.get_value("audio", id, get(id))), VOLUME_STEP), 0.0, 1.0))
		fullscreen = bool(cfg.get_value("display", "fullscreen", fullscreen))
		screen_shake = bool(cfg.get_value("display", "shake", screen_shake))
		vibration = bool(cfg.get_value("input", "vibration", vibration))
	KeyBinds.load_from(cfg)
	apply_volumes()


func save_options() -> void:
	var cfg := ConfigFile.new()
	for id: String in VOLUMES:
		cfg.set_value("audio", id, get(id))
	cfg.set_value("display", "fullscreen", fullscreen)
	cfg.set_value("display", "shake", screen_shake)
	cfg.set_value("input", "vibration", vibration)
	KeyBinds.save_to(cfg)
	cfg.save(options_path)


func apply_volumes() -> void:
	for id: String in VOLUMES:
		var bus := AudioServer.get_bus_index(VOLUMES[id])
		AudioServer.set_bus_volume_db(bus, linear_to_db(get(id)))
		AudioServer.set_bus_mute(bus, get(id) <= 0.0)


## Only the real game applies it: tests and captures keep their own window.
func apply_fullscreen() -> void:
	DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN if fullscreen
		else DisplayServer.WINDOW_MODE_WINDOWED)


## A method, not a lambda: one left on Input as the game quits crashes it.
func _on_pads_changed(_device: int, _connected: bool) -> void:
	Keys.forget()


func _setup_input() -> void:
	_bind("move_left", [KEY_A, KEY_LEFT], [JOY_BUTTON_DPAD_LEFT], JOY_AXIS_LEFT_X, -1.0)
	_bind("move_right", [KEY_D, KEY_RIGHT], [JOY_BUTTON_DPAD_RIGHT], JOY_AXIS_LEFT_X, 1.0)
	_bind("move_up", [KEY_W, KEY_UP], [JOY_BUTTON_DPAD_UP], JOY_AXIS_LEFT_Y, -1.0)
	_bind("move_down", [KEY_S, KEY_DOWN], [JOY_BUTTON_DPAD_DOWN], JOY_AXIS_LEFT_Y, 1.0)
	_bind("jump", [KEY_SPACE], [JOY_BUTTON_A])
	_bind("attack", [KEY_J, KEY_X], [JOY_BUTTON_X])
	_bind("dash", [KEY_K, KEY_SHIFT, KEY_C], [JOY_BUTTON_B])
	_bind("overdrive", [KEY_L, KEY_Q], [JOY_BUTTON_RIGHT_SHOULDER])
	_bind("grapple", [KEY_U], [], JOY_AXIS_TRIGGER_RIGHT, 1.0)
	_bind("resin", [KEY_I], [], JOY_AXIS_TRIGGER_LEFT, 1.0)
	_bind("parry", [KEY_O], [JOY_BUTTON_RIGHT_STICK])
	_bind("interact", [KEY_E], [JOY_BUTTON_Y])
	_bind("repair", [KEY_R], [JOY_BUTTON_LEFT_SHOULDER])
	_bind("help", [KEY_F1, KEY_TAB], [JOY_BUTTON_BACK])
	_bind("map", [KEY_M], [])
	_bind("pause", [KEY_ESCAPE, KEY_P], [JOY_BUTTON_START])
	_bind("ui_cancel", [], [JOY_BUTTON_B])  # Godot gives it only Esc
	_bind("ui_tap", [], [])  # a finger on the screen (Keys.hear): goes on, where any key would


func _bind(action: String, keys: Array, buttons: Array, axis: int = -1, axis_value: float = 0.0) -> void:
	if not InputMap.has_action(action):
		InputMap.add_action(action)
	for k in keys:
		var ev := InputEventKey.new()
		ev.physical_keycode = k
		InputMap.action_add_event(action, ev)
	for b in buttons:
		var jb := InputEventJoypadButton.new()
		jb.device = -1  # any gamepad, not only the first
		jb.button_index = b
		InputMap.action_add_event(action, jb)
	if axis >= 0:
		var jm := InputEventJoypadMotion.new()
		jm.device = -1
		jm.axis = axis
		jm.axis_value = axis_value
		InputMap.action_add_event(action, jm)
