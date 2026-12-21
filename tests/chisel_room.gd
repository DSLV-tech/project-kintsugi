extends Node
## Playable prototype of the osteotomo ("prova_osteotomo"): take it at the
## altar, charge a strike (hold J) and open the cracked wall, hit the Rigetto
## behind it. Not part of the build.
## Run: godot --path . res://tests/chisel_room.tscn


func _ready() -> void:
	GameState.unlock("dash")
	GameState.unlock("grapple")
	GameState.checkpoint_room = "prova_osteotomo"  # dying here restarts in the prototype
	var main: Node = load("res://scenes/main.tscn").instantiate()
	main.show_title = false
	main.start_room = "prova_osteotomo"
	add_child(main)
