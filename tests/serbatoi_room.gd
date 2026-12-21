extends Node
## Plays the Serbatoi della Piena from the Archive, as at the end of Act I: the
## golden weld taken, the Filo d'oro still to find in the Sala pompe. Nothing is
## saved. Not part of the build.
## Run: godot --path . res://tests/serbatoi_room.tscn


func _ready() -> void:
	GameState.unlock("dash")
	for beat in ["intro", "first_reject", "first_cradle", "first_repair", "dash_unlock", "archive_file", "lab_log", "custode_end"]:
		GameState.memories_read[beat] = true
	GameState.checkpoint_room = "sfioratore"  # dying before a cradle restarts at the Piena's door
	var main: Node = load("res://scenes/main.tscn").instantiate()
	main.show_title = false
	main.start_room = "sfioratore"
	add_child(main)
