extends Node
## Playable prototype of the pistola a resina ("prova_resina"): take it at the
## altar, climb the smooth wall on drops of resin, hold the Rigetto and the
## Custode in place. Not part of the build.
## Run: godot --path . res://tests/resin_room.tscn


func _ready() -> void:
	GameState.unlock("dash")
	GameState.unlock("grapple")
	GameState.checkpoint_room = "prova_resina"  # dying here restarts in the prototype
	var main: Node = load("res://scenes/main.tscn").instantiate()
	main.show_title = false
	main.start_room = "prova_resina"
	add_child(main)
