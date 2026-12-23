extends Node
## Writes every synthesized sound and loop to user://sfx as WAV, to listen to
## them outside the game, and lists those that play a file instead.
## Not part of the build.

const DIR := "user://sfx"


func _ready() -> void:
	DirAccess.make_dir_recursive_absolute(DIR)
	var sounds: Dictionary = Sfx.sounds()
	# Only the synthesized ones: the others are files already, in res://assets/audio.
	for key: String in sounds:
		if sounds[key] is AudioStreamWAV:
			(sounds[key] as AudioStreamWAV).save_to_wav("%s/%s.wav" % [DIR, key])
		else:
			print("%s: file %s" % [key, (sounds[key] as AudioStream).resource_path])
	for key in ["amb_ala", "amb_serbatoi", "gurgle", "music_ala", "music_serbatoi"] + Sfx.AMBIENTS.values() + Sfx.MUSIC.values():
		Sfx._loops.erase(key)
		var t0 := Time.get_ticks_usec()
		var w := Sfx.loop(key)
		var ms := (Time.get_ticks_usec() - t0) / 1000
		if w is AudioStreamWAV:
			print("%s: built in %d ms" % [key, ms])
			(w as AudioStreamWAV).save_to_wav("%s/%s.wav" % [DIR, key])
		else:
			print("%s: file %s, %.1f s, loops from %.1f s" % [key, w.resource_path, w.get_length(), w.get("loop_offset")])
	print("wrote ", ProjectSettings.globalize_path(DIR))
	get_tree().quit()
