extends Node
## What plays where: every sound the scripts name exists; each wing has a room tone
## and a track that loops from inside itself; the endings play their own music alone,
## and the title's comes back; FIRMWARE's voice changes at the «No.» and in the
## Reparto Bianco. It cannot tell how anything sounds.
## Run: godot --headless --audio-driver Dummy --path . res://tests/audio_test.tscn

var fails := 0


func _ready() -> void:
	_run.call_deferred()


func _check(cond: bool, msg: String) -> void:
	print(("  ok   " if cond else "  FAIL ") + msg)
	if not cond:
		fails += 1


## The .gd files under `dir`.
func _scripts(dir: String) -> Array[String]:
	var found: Array[String] = []
	for f in DirAccess.get_files_at(dir):
		if f.ends_with(".gd"):
			found.append(dir + "/" + f)
	for d in DirAccess.get_directories_at(dir):
		found.append_array(_scripts(dir + "/" + d))
	return found


func _wait(seconds: float) -> void:
	await get_tree().create_timer(seconds).timeout


func _run() -> void:
	var named := RegEx.create_from_string("(?:Sfx\\.play\\(|(?:wake|down)_sound :?= )\"(\\w+)\"")
	var missing: Array[String] = []
	var count := 0
	for path in _scripts("res://scripts") + _scripts("res://autoload"):
		for m in named.search_all(FileAccess.get_file_as_string(path)):
			count += 1
			if not Sfx.sounds().has(m.get_string(1)):
				missing.append("%s in %s" % [m.get_string(1), path])
	_check(count > 50 and missing.is_empty(), "the %d sounds the scripts name exist %s" % [count, missing])
	for key: String in Sfx.FILE_ONLY:
		if not Sfx.sounds().has(key):
			missing.append(key)
	_check(missing.is_empty(), "so do the ones that are only files %s" % [missing])

	var tracks: Array = Sfx.MUSIC.values() + ["music_ala", "music_ending_gold", "music_ending_white", "music_ending_crack"]
	for key: String in tracks:
		var s := Sfx.loop(key)
		var from: float = s.get("loop_offset") if s else 0.0
		_check(s != null and s.get("loop") and from > 0.0 and from + 30.0 < s.get_length(),
				"%s loops from %.2f s of %.2f" % [key, from, s.get_length() if s else 0.0])

	for area: String in ["Centralino", "Ala di Rianimazione", "Settori di Servizio", "Reparto Bianco"]:
		Sfx.set_area(area)
		await _wait(1.4)
		_check(Sfx._music.playing and Sfx._music.stream == Sfx.loop(Sfx.MUSIC[area])
				and Sfx._ambient.playing and Sfx._ambient.stream == Sfx.loop(Sfx.AMBIENTS[area]),
				"%s plays its own track and room tone" % area)

	Sfx.set_ending("music_ending_white")
	await _wait(1.4)
	_check(Sfx._music.stream == Sfx.loop("music_ending_white") and not Sfx._ambient.playing, "an ending's music plays alone")
	Sfx.set_ending("music_ending_gold")
	Sfx.set_area("")
	await _wait(1.4)
	_check(Sfx._music.stream == Sfx.loop("music_ala") and Sfx._ambient.playing
			and Sfx._ambient.stream == Sfx.loop("amb_ala"), "back at the title, even mid-fade: its music and room tone")

	var hud: Node = load("res://scripts/ui/hud.gd").new()
	hud._lines = RoomsData.DIALOGUES[GameState.FIRMWARE_RELEASE]
	GameState.firmware_mode = GameState.FirmwareMode.SUSPENDED  # as the dialogue starts
	var no: int = hud._lines.find(["ELIA", "No."])
	var right := no > 0
	var after := 0
	for i: int in hud._lines.size():
		hud._line_i = i
		var want := "blip"
		if String(hud._lines[i][0]) == "FIRMWARE":
			want = "firmware" if i < no else "firmware_off"
			after += int(i > no)
		right = right and hud._voice() == want
	_check(right and after > 0, "FIRMWARE's voice drops only after the «No.» (%d lines after it)" % after)
	hud._lines = [["FIRMWARE", "Prova."], ["ELIA", "Prova."]]
	hud._line_i = 0
	GameState.firmware_mode = GameState.FirmwareMode.ENFORCED
	_check(hud._voice() == "firmware", "in command elsewhere")
	GameState.gold_suppressed = true
	_check(hud._voice() == "firmware_white", "thin in the Reparto Bianco")
	GameState.gold_suppressed = false
	hud.free()
	print("RESULT ", "PASS" if fails == 0 else "%d FAIL" % fails)
	get_tree().quit(fails)
