extends "res://tests/partita_test.gd"
## The complete run of partita_test, to be watched and listened to: real speed, lines read
## at their pace, foes and bosses really fought with every move Elia owns (he cannot die).
## Each sound's name shows as it starts. B marks the last ones, with where they were, in
## user://suoni_segnati.txt; N goes on from a fight or a line. After the ending come the
## sounds the run did not happen to make, one by one: every sound of the game is heard.
## Run, with a window and the sound on: godot --path . res://tests/ascolto.tscn
## (-- --veloce plays at partita_test's speed, only to try this script.)

const MARKS := "user://suoni_segnati.txt"
const OWN_SAVE := "user://ascolto_save.json"  ## so partita_test can run meanwhile
const FIGHT := {"boss": 24.0, "foe": 6.0}  ## at most, s
const SHOWN := 5
const SIDE := 48.0  ## how close to the doors he fights, px
const VOICES := ["blip", "firmware", "firmware_off", "firmware_white"]  ## not listed as they type

var _names := {}  ## stream -> the sound's name
var _last := {}  ## player -> [stream, position]
var _sounds_heard := {}
var _recent: Array[String] = []
var _skip := false
var _fighting := false
var _inside := false  ## fighting or strolling, he does not go out of the doors
var _t := 0.0
var _list: Label
var _note: Label


func _ready() -> void:
	speed = SPEED if "--veloce" in OS.get_cmdline_user_args() else 1
	FileAccess.open(MARKS, FileAccess.WRITE).store_line("Suoni segnati")
	for sound: String in Sfx._sounds:
		_names[Sfx._sounds[sound]] = sound
	var layer := CanvasLayer.new()
	layer.layer = 100
	add_child(layer)
	_list = _label(layer, Rect2(470, 34, 164, 90), HORIZONTAL_ALIGNMENT_RIGHT)
	_note = _label(layer, Rect2(290, 5, 300, 14), HORIZONTAL_ALIGNMENT_CENTER)
	_note.text = "[B] Segna il suono   [N] Avanti"
	super()


func _label(on: Node, box: Rect2, align: HorizontalAlignment) -> Label:
	var l := Label.new()
	l.add_theme_font_override("font", Fonts.body())
	l.add_theme_font_size_override("font_size", Fonts.BODY)
	l.add_theme_color_override("font_color", Palette.GOLD_HOT)
	l.position = box.position
	l.size = box.size
	l.horizontal_alignment = align
	on.add_child(l)
	return l


func _process(delta: float) -> void:
	_t += delta
	if _fighting:
		GameState.integrity = GameState.max_integrity  # hurt, never beaten
	else:
		super(delta)
	for p: AudioStreamPlayer in Sfx._players:
		var was: Array = _last.get(p, [null, 0.0])
		var at := p.get_playback_position()
		if p.playing and _names.has(p.stream) and (p.stream != was[0] or at < was[1]):
			_heard(_names[p.stream])
		_last[p] = [p.stream, at] if p.playing else [null, 0.0]
	if Sfx._music_key != "":
		_sounds_heard[Sfx._music_key] = true


## The doors are at the sides: held SIDE from them, he never reaches one.
func _physics_process(_delta: float) -> void:
	if _inside and is_instance_valid(main) and main.room and main.player:
		var at: Vector2 = main.player.global_position
		var kept := clampf(at.x, SIDE, main.room.width * Room.TILE - SIDE)
		if kept != at.x:
			main.player.global_position.x = kept


func _heard(sound: String) -> void:
	_sounds_heard[sound] = true
	if sound in VOICES:
		return
	_recent.append(sound)
	if _recent.size() > SHOWN:
		_recent.pop_front()
	_list.text = "\n".join(_recent)


func _input(event: InputEvent) -> void:
	if not (event is InputEventKey and event.pressed and not event.echo):
		return
	if event.physical_keycode == KEY_N:
		_skip = true
	elif event.physical_keycode == KEY_B:
		var near: Array = []
		if is_instance_valid(main) and main.room:
			for p: AudioStreamPlayer2D in main.room.find_children("*", "AudioStreamPlayer2D", true, false):
				if p.playing and p.stream:
					near.append(p.stream.resource_path.get_file().get_basename())
		var line := "%d:%02d  %s  ultimi: %s  |  musica %s, ambiente %s, nella stanza: %s" % [int(_t) / 60, int(_t) % 60,
			main.room.id if is_instance_valid(main) and main.room else "-", ", ".join(_recent), Sfx._music_key, Sfx._ambient_key, near]
		var f := FileAccess.open(MARKS, FileAccess.READ_WRITE)
		f.seek_end()
		f.store_line(line)
		print("SEGNATO ", line)
		_note.text = "Segnato"
		await get_tree().create_timer(1.0).timeout
		_note.text = "[B] Segna il suono   [N] Avanti"


func _pause(seconds: float) -> void:
	_skip = false
	var end := Time.get_ticks_msec() + int(seconds * 1000.0 / speed)
	while Time.get_ticks_msec() < end and not _skip:
		await get_tree().process_frame


## A line to its last letter, and a moment more; an ending's picture for a while.
func _read() -> void:
	if is_instance_valid(main) and main.hud._dialog_open:
		var text: Label = main.hud.text_label
		await _until(func() -> bool: return text.visible_characters >= text.get_total_character_count() or _skip, 4.0)
		await _pause(0.9)
	else:
		await _pause(3.0)
	await _tap("interact")


func _title_and_back() -> void:
	pass


func _release() -> void:
	for action in ["move_left", "move_right", "move_up", "move_down", "attack", "grapple"]:
		Input.action_release(action)


## Lets go of everything; free of the doors only once still, or a dash would carry him out.
func _stand() -> void:
	_release()
	await _until(func() -> bool: return absf(main.player.velocity.x) < 1.0 and not main.player.dashing, 2.0)
	_inside = false


func _hold(action: String, seconds: float) -> void:
	Input.action_press(action)
	await _pause(seconds)
	Input.action_release(action)


## Fights `foe` with all that Elia has, until `over`, N or `seconds`.
func _fight(foe: Node2D, seconds: float, over: Callable) -> void:
	_skip = false
	var skipped := false
	var end := Time.get_ticks_msec() + int(seconds * 1000.0 / speed)
	var n := 0
	while Time.get_ticks_msec() < end and not skipped and is_instance_valid(foe) and not over.call():
		if main.hud._dialog_open or main._busy or get_tree().paused:
			_fighting = false
			await _stand()
			await _settle()
			continue
		_fighting = true
		_inside = true
		var p: Player = main.player
		var to := foe.global_position - p.global_position
		var ahead := "move_right" if to.x > 0.0 else "move_left"
		if foe is Archivista and foe.state == Archivista.State.WARM and foe._state_t < 0.2 and GameState.has_ability("tuner"):
			await _tap("parry")
		elif absf(to.x) > 34.0:
			Input.action_release("move_left" if to.x > 0.0 else "move_right")
			Input.action_press(ahead)
			n += 1
			if n % 40 == 0 and GameState.has_ability("dash"):
				await _tap("dash")
			elif n % 55 == 0 and GameState.has_ability("resin"):
				await _tap("resin")
			elif n % 70 == 0 and GameState.has_ability("grapple"):
				await _hold("grapple", 0.3)
			elif n % 50 == 0 or p.is_on_wall():
				await _tap("jump")
			else:
				await get_tree().physics_frame
		else:
			_release()
			if signf(to.x) != p.facing:
				await _tap(ahead)
			n += 1
			if n % 9 == 0 and GameState.overclock >= GameState.OVERDRIVE_MIN and not GameState.overdrive:
				await _tap("overdrive")
			elif n % 5 == 0 and GameState.has_ability("chisel"):
				await _hold("attack", 0.7)
			elif n % 4 == 0 or to.y < -50.0:
				await _tap("jump")
				await _tap("attack")
			else:
				await _tap("attack")
			skipped = _skip
			await _pause(0.25)
		skipped = skipped or _skip
	_fighting = false
	await _stand()
	_skip = false


func _foes() -> void:
	var kinds := {}
	for e in _nodes(Enemy):  # untyped: some die in the fights before their turn
		if not is_instance_valid(e) or e.is_in_group("boss") or e is Moretti or e is Valli or e is Archivista.Relay or BOSSES.has(main.room.id):
			continue
		var kind: String = e.get_script().get_global_name()
		if kinds.has(kind):
			e.queue_free()
			continue
		kinds[kind] = true
		var at: Vector2 = e.global_position - Vector2(40, 0)
		_put(Vector2(maxf(at.x, SIDE), at.y))  # further left he would stand in the door
		await _settle()
		if not is_instance_valid(e):
			continue
		await _fight(e, FIGHT["foe"], func() -> bool: return e._dead)
		if is_instance_valid(e) and not e._dead and not e.is_queued_for_deletion():
			e._die()
		await _settle()
	await _settle()


## The bosses fight in earnest, then partita_test's _boss ends what is left of it.
func _boss(end: String) -> void:
	for n in main.room.get_children():
		if not n.has_method("boss_active"):
			continue
		var boss: Node2D = n
		_put(Vector2(boss.global_position.x + 90.0, main.room.get_spawn("1").y))
		await _until(func() -> bool: return boss.boss_active(), 4.0)
		await _settle()
		await _fight(boss, FIGHT["boss"], func() -> bool: return _nearly(boss))
		if boss is Cantore:
			for c in boss._cables:
				c.cut = true
			boss._cable_cut()
			await _settle()
			await _fight(boss, FIGHT["boss"], func() -> bool: return _nearly(boss))
		elif boss is Moretti:
			for body: Moretti.Form in [Moretti.Form.MODELLO, Moretti.Form.VERSIONI]:
				if boss.state != Moretti.State.MORPH:  # a heavy blow may have done it already
					boss._die()
				if body == Moretti.Form.VERSIONI:
					await _knock()
				await _settle()
				await _until(func() -> bool: return boss.form == body and boss.state != Moretti.State.MORPH, 8.0)
				await _fight(boss, FIGHT["boss"], func() -> bool: return _nearly(boss))
		elif boss is Valli and not boss._angry:
			boss._on_angry()
			await _settle()
		if not boss._dead:
			boss._die()
		await _until(func() -> bool: return GameState.memories_read.has(end), 5.0)
		await _settle()
		if boss is Valli:
			await _until(func() -> bool: return boss._offer != null, 5.0)
			await _use(boss._offer, "Valli")
		await _pause(1.5)
		return


## About to fall: what comes next is told by _boss.
func _nearly(boss: Node2D) -> bool:
	return boss.hp <= 2


## The room as a player crosses it: a run, a jump, a blow, a dash.
func _room() -> void:
	var id: String = main.room.id
	await _pause(1.5)
	await super()
	_inside = true
	var middle: float = main.room.width * 8.0
	for i in 2:
		var dir := "move_right" if (main.player.global_position.x < middle) == (i == 0) else "move_left"
		Input.action_press(dir)
		await _pause(0.35)
		await _tap("jump")
		await _tap("attack")
		await _pause(0.4)
		if i == 0 and GameState.has_ability("dash"):
			await _tap("dash")
		_release()
	await _stand()
	await _settle()
	_check(main.room.id == id, "still in %s" % id)


func _run() -> void:
	GameState.save_path = OWN_SAVE
	DirAccess.remove_absolute(ProjectSettings.globalize_path(OWN_SAVE))
	var first: Node = load("res://scenes/main.tscn").instantiate()
	get_tree().root.add_child(first)
	get_tree().current_scene = first
	await _pause(8.0)  # the title and its music
	full = true
	await _play_through()
	await _end(true, "ending_gold")
	await _missing()
	DirAccess.remove_absolute(ProjectSettings.globalize_path(OWN_SAVE))
	print("ASCOLTO finito in %d s, %d controlli falliti. Segnati in %s" % [int(_t), fails, ProjectSettings.globalize_path(MARKS)])
	get_tree().quit()


## Everything not heard yet, by name; the stand-ins made by code are told apart.
func _missing() -> void:
	print("MEMORIE ", GameState.memories)
	Sfx.hush()
	await _pause(2.0)
	var left := Sfx._sounds.keys().filter(func(s: String) -> bool: return not _sounds_heard.has(s))
	var made := Sfx.SYNTH.keys().filter(func(s: String) -> bool: return Sfx._file(s) == null)
	print("NON CAPITATI ", left)
	print("SINTETIZZATI ", made)
	for sound: String in left:
		_note.text = sound + ("  (sintetizzato)" if sound in made else "")
		Sfx.play(sound, 0.0)
		await _pause(1.8)
	for track: String in Sfx.MUSIC_LOOPS:
		if not _sounds_heard.has(track):
			_note.text = track
			Sfx.set_ending(track)
			await _pause(15.0)
