extends Node
## Sound effects, room tones and music, from files in AUDIO_DIR (<name>.ogg, made
## from ElevenLabs by tools/process_audio.py). A one-shot with no file plays a
## synthesized stand-in (the dialogue blip has only that). Each wing of the
## Institute has its own room tone and music (AMBIENTS, MUSIC, swapped by
## set_area); loops are loaded the first time they are needed (loop). In the
## wings with water a drop falls in time with the music (DRIPS, BEATS): one of
## several one-shots at a varied pitch, so the tone itself has no drips.

const AUDIO_DIR := "res://assets/audio/"
const RATE := 22050
const AMBIENT_DB := -12.0
const MUSIC_DB := -10.0
## A wing's room tone; the others have "amb_ala".
const AMBIENTS := {"Serbatoi della Piena": "amb_serbatoi", "Serra dei Tessuti": "amb_serra",
		"Centralino": "amb_centralino", "Ala di Rianimazione": "amb_rianimazione",
		"Settori di Servizio": "amb_settori", "Reparto Bianco": "amb_bianco", "Direzione": "amb_settori"}
## A wing's music; the others (and the title) have "music_ala".
const MUSIC := {"Serbatoi della Piena": "music_serbatoi", "Serra dei Tessuti": "music_serra",
		"Centralino": "music_centralino", "Ala di Rianimazione": "music_rianimazione",
		"Settori di Servizio": "music_settori", "Reparto Bianco": "music_bianco",
		"Direzione": "music_settori"}
## Sounds that only exist as files: no synthesized stand-in.
const FILE_ONLY := ["wreck", "drip", "creak", "emerge", "swing", "knock", "knock_far", "monitor", "flatline", "power_on",
		"hiss", "mew", "growl", "bark", "roar", "pound", "chisel_ready", "wall_break",
		# The last bosses: Archivista, ultimo modello, Valli, Eco-0.
		"arch_lens", "arch_cone", "arch_raise", "arch_stamp", "arch_scan", "arch_bar", "arch_down",
		"model_on", "model_wind", "model_punch", "model_dash", "model_aim", "model_bolt", "model_down",
		"valli_unfold", "valli_sweep", "valli_aim", "valli_spray", "valli_coil", "valli_lunge",
		"valli_crack", "valli_down", "eco_rise", "eco_punch", "eco_dash", "eco_melt",
		# The Androide Modello 1.
		"uno_on", "uno_blade", "uno_lunge", "uno_coil", "uno_stick", "uno_slash", "uno_down",
		# Chiodo, a living dog ("growl" and "bark" are the tracking hound's).
		"dog_growl", "dog_bark", "dog_yelp", "dog_whine",
		# FIRMWARE's syllables: in command, suspended by the «No.», under the Reparto Bianco.
		"firmware", "firmware_off", "firmware_white"]
## The wings where drops fall: on the beat of the wing's music, every so many beats.
const DRIPS := {"Serbatoi della Piena": 4}
## A track's beat as measured on its file, s: (period, first beat). music_serbatoi:
## its kick, 112 BPM, steady from start to end (fitted to 209 kicks, 9 ms off on
## average); with DRIPS 4 a drop falls every bar, on the bar lines the loop is cut on.
const BEATS := {"music_serbatoi": Vector2(60.0 / 112.0, 1.92)}
## Where a track starts again after its end, s: as tools/process_audio.py cut it.
const MUSIC_LOOPS := {"music_ala": 16.15, "music_serbatoi": 12.64, "music_serra": 21.98,
		"music_centralino": 6.71, "music_rianimazione": 44.41, "music_settori": 38.99, "music_bianco": 29.75,
		"music_ending_gold": 9.25, "music_ending_white": 22.51, "music_ending_crack": 25.5}
## Stand-ins for the sounds with no file, by name: [from Hz, to Hz, s, wave,
## volume(, swell)] for _synth. The dialogue blip has only this.
const SYNTH := {
	"jump": [220.0, 440.0, 0.08, "square", 0.18],
	"land": [140.0, 60.0, 0.06, "noise", 0.25],
	"attack": [1800.0, 300.0, 0.09, "noise", 0.28],
	"hit": [320.0, 70.0, 0.12, "square", 0.32],
	"kill": [500.0, 40.0, 0.35, "noise", 0.4],
	"hurt": [200.0, 45.0, 0.3, "saw", 0.4],
	"dash": [300.0, 2200.0, 0.15, "noise", 0.3],
	"pickup": [660.0, 1320.0, 0.14, "sine", 0.35],
	"blip": [1400.0, 1300.0, 0.025, "square", 0.06],
	"overdrive_on": [70.0, 700.0, 0.4, "saw", 0.3],
	"overdrive_off": [700.0, 70.0, 0.3, "saw", 0.22],
	"overload": [500.0, 30.0, 0.6, "noise", 0.5],
	"shoot": [900.0, 300.0, 0.14, "square", 0.16],
	"charge": [200.0, 900.0, 0.45, "sine", 0.12],
	"death": [320.0, 25.0, 1.0, "saw", 0.45],
	"repair": [440.0, 880.0, 0.45, "sine", 0.32],
	"unlock": [220.0, 1320.0, 0.9, "sine", 0.4],
	"deny": [160.0, 140.0, 0.12, "square", 0.15],
	"zap": [2600.0, 600.0, 0.1, "noise", 0.2],
	"wire": [700.0, 2400.0, 0.07, "sine", 0.14],  # the Filo d'oro shoots out
	"hook": [2300.0, 1600.0, 0.12, "square", 0.12],  # and catches a ring
	"clank": [1500.0, 1100.0, 0.07, "square", 0.16],  # a blow on armour plate
	"valve": [90.0, 150.0, 0.45, "saw", 0.22],  # a handwheel turning
	"flow": [70.0, 120.0, 0.9, "noise", 0.18],  # and the water starting to move
	"splash": [600.0, 120.0, 0.2, "noise", 0.24],
	"resin": [520.0, 160.0, 0.1, "noise", 0.22],  # a drop from the pistola a resina
	"stick": [240.0, 110.0, 0.12, "sine", 0.24],  # and where it sets
	"spray": [3200.0, 1400.0, 0.22, "noise", 0.2],  # a Lavandaio's lance
	"sizzle": [4200.0, 2600.0, 0.4, "noise", 0.12],  # and its acid landing
	"pressure": [400.0, 2800.0, 0.7, "noise", 0.14, true],  # its tank before a throw
	"lament": [330.0, 220.0, 0.9, "sine", 0.12, true],  # a mouth of the Cantore's choir
	# Where a blow lands on Elia (HitFx): a Rigetto's grip, a hound's or cat's rake,
	# a fist or a charge, Valli's arms sweeping through.
	"grab": [420.0, 140.0, 0.08, "square", 0.2],
	"claw": [3400.0, 900.0, 0.09, "noise", 0.24],
	"punch": [160.0, 45.0, 0.11, "square", 0.34],
	"slash": [2400.0, 500.0, 0.14, "noise", 0.24],
}

var _sounds := {}
var _loops := {}
var _players: Array[AudioStreamPlayer] = []
var _next := 0
var _ambient: AudioStreamPlayer
var _ambient_key := ""
var _music: AudioStreamPlayer
var _music_key := ""
var _area := ""
var _fades := {}  ## player -> its running crossfade
var _beat := -1  ## the music's last beat (BEATS) that has passed


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	for i in 10:
		var p := AudioStreamPlayer.new()
		p.volume_db = -6.0
		p.bus = &"Effetti"
		add_child(p)
		_players.append(p)
	for key: String in SYNTH.keys() + FILE_ONLY:
		var file := _file(key)
		if file:
			_sounds[key] = file
		elif SYNTH.has(key):
			_sounds[key] = _synth.callv(SYNTH[key])
	_ambient = AudioStreamPlayer.new()
	_ambient.volume_db = AMBIENT_DB
	_ambient.bus = &"Effetti"
	add_child(_ambient)
	_music = AudioStreamPlayer.new()
	_music.volume_db = MUSIC_DB
	_music.bus = &"Musica"
	add_child(_music)
	set_area("")


## Lets go of every stream on quit, or the engine reports the ones still held
## ("resources still in use at exit"). Headless runs report them anyway: their
## dummy audio driver never drops a stopped stream.
func _exit_tree() -> void:
	for p: AudioStreamPlayer in _players + [_ambient, _music]:
		p.stop()
		p.stream = null
	_sounds.clear()
	_loops.clear()


## The player it started on (null with no such sound), to stop a long one early.
func play(sound: String, pitch_var: float = 0.08) -> AudioStreamPlayer:
	if not _sounds.has(sound):
		return null
	var p := _players[_next]
	_next = (_next + 1) % _players.size()
	p.stream = _sounds[sound]
	p.pitch_scale = 1.0 + randf_range(-pitch_var, pitch_var)
	p.play()
	return p


## The room tone and music of `area` (RoomsData.area_of), each faded in over
## the old one if it changes.
func set_area(area: String) -> void:
	_area = area
	var amb: String = AMBIENTS.get(area, "amb_ala")
	if amb != _ambient_key:
		_ambient_key = amb
		_crossfade(_ambient, loop(amb), AMBIENT_DB, 0.3, 0.8)
	_play_track(MUSIC.get(area, "music_ala"))


## An ending's own music, alone: the room tone fades out. set_area brings it back.
func set_ending(track: String) -> void:
	_ambient_key = ""
	_crossfade(_ambient, null, AMBIENT_DB, 1.2, 0.0)
	_play_track(track)


## The music fades out and the room tone is left alone. set_area brings it back.
func hush() -> void:
	_music_key = ""
	_crossfade(_music, null, MUSIC_DB, 1.2, 0.0)


func _play_track(track: String) -> void:
	if track != _music_key:
		_music_key = track
		_crossfade(_music, loop(track), MUSIC_DB, 1.2, 2.0)


func _process(_delta: float) -> void:
	var grid: Vector2 = BEATS.get(_music_key, Vector2.ZERO)
	# Only once the wing's own track plays: in a crossfade the old one still does.
	if grid == Vector2.ZERO or not _music.playing or _music.stream != _loops.get(_music_key):
		_beat = -1
		return
	# What the next mix will reach, where a sound started now will be heard too.
	var t := _music.get_playback_position() + AudioServer.get_time_since_last_mix()
	var beat := floori((t - grid.y) / grid.x)
	# One step forward is a beat. A step back is jitter at a mix boundary: kept,
	# or the same beat would sound twice. A bigger jump (the loop going back)
	# only finds the grid again.
	if beat == _beat + 1:
		if DRIPS.has(_area) and not get_tree().paused and posmod(beat, DRIPS[_area]) == 0:
			play("drip", 0.15)
		_beat = beat
	elif absi(beat - _beat) > 1:
		_beat = beat


func _crossfade(player: AudioStreamPlayer, stream: AudioStream, db: float, out_s: float, in_s: float) -> void:
	if _fades.has(player):  # a fade still running would stop or swap what comes now
		(_fades[player] as Tween).kill()
	if stream == null:
		_fades[player] = create_tween()
		_fades[player].tween_property(player, "volume_db", -40.0, out_s)
		_fades[player].tween_callback(player.stop)
		return
	if not player.playing:
		player.stream = stream
		player.volume_db = db
		player.play()
		return
	var tw := create_tween()
	_fades[player] = tw
	tw.tween_property(player, "volume_db", -40.0, out_s)
	tw.tween_callback(func() -> void:
		player.stream = stream
		player.play())
	tw.tween_property(player, "volume_db", db, in_s)


## A looping stream, loaded on first use: "amb_ala", "amb_serbatoi", "gurgle",
## the music tracks. Null if its file is missing.
func loop(key: String) -> AudioStream:
	if not _loops.has(key):
		var file := _file(key)
		if file == null:
			return null
		file.set("loop", true)
		file.set("loop_offset", MUSIC_LOOPS.get(key, 0.0))
		# A browser decodes a whole track the first time it plays: up to 0.4 s with the
		# game frozen, and a crossfade starts it 1.2 s into the room. Done here instead,
		# while main is still loading the room behind the black.
		if OS.has_feature("web"):
			AudioServer.register_stream_as_sample(file)
		_loops[key] = file
	return _loops[key]


## <key>.ogg; or, cut from one recording, <key>_1.ogg, <key>_2.ogg... of which
## each play picks one at random.
func _file(key: String) -> AudioStream:
	var path := AUDIO_DIR + key + ".ogg"
	if ResourceLoader.exists(path):
		return load(path)
	var any := AudioStreamRandomizer.new()
	any.random_pitch = 1.0  # play() varies the pitch already
	while ResourceLoader.exists(AUDIO_DIR + "%s_%d.ogg" % [key, any.streams_count + 1]):
		any.add_stream(-1, load(AUDIO_DIR + "%s_%d.ogg" % [key, any.streams_count + 1]))
	return any if any.streams_count > 0 else null


## Every one-shot sound by name, for tests/sfx_dump.gd.
func sounds() -> Dictionary:
	return _sounds


func set_overdrive(active: bool) -> void:
	var tw := create_tween().set_parallel()
	tw.tween_property(_ambient, "pitch_scale", 0.72 if active else 1.0, 0.35)
	tw.tween_property(_music, "pitch_scale", 0.85 if active else 1.0, 0.35)


## A sweep from `f0` to `f1` Hz over `dur` s. It fades out, or with `swell` it
## builds up to the end (a telegraph) and stops short.
func _synth(f0: float, f1: float, dur: float, wave: String, vol: float, swell := false) -> AudioStreamWAV:
	var n := int(dur * RATE)
	var data := PackedByteArray()
	data.resize(n * 2)
	var phase := 0.0
	var hold := 0.0
	for i in n:
		var t := float(i) / float(n)
		var f := lerpf(f0, f1, t)
		phase = fmod(phase + f / RATE, 1.0)
		var s := 0.0
		match wave:
			"sine":
				s = sin(phase * TAU)
			"square":
				s = 1.0 if phase < 0.5 else -1.0
			"saw":
				s = phase * 2.0 - 1.0
			_:
				var period := maxi(1, int(RATE / maxf(f, 1.0)))
				if i % period == 0:
					hold = randf_range(-1.0, 1.0)
				s = hold
		var env := (1.0 - t) * (1.0 - t)
		if swell:
			env = t * t * minf(1.0, (1.0 - t) * dur / 0.03)
		var attack := minf(1.0, float(i) / (RATE * 0.004))
		data.encode_s16(i * 2, int(clampf(s * env * attack * vol, -1.0, 1.0) * 32767.0))
	var w := AudioStreamWAV.new()
	w.format = AudioStreamWAV.FORMAT_16_BITS
	w.mix_rate = RATE
	w.stereo = false
	w.data = data
	return w
