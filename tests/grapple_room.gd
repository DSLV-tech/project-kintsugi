extends Node
## Playable prototypes, with the golden dash and the Filo d'oro already grafted:
## "prova_filo" (the wire), then through doors "prova_lotta" (the wire in a fight)
## and "prova_piena" (the Piena's water, valves, a pontoon). Not part of the build.
## Run: godot --path . res://tests/grapple_room.tscn


func _ready() -> void:
	GameState.unlock("dash")
	GameState.unlock("grapple")
	GameState.checkpoint_room = "prova_filo"  # dying here restarts in the prototypes
	var main: Node = load("res://scenes/main.tscn").instantiate()
	main.show_title = false
	main.start_room = "prova_filo"
	add_child(main)
