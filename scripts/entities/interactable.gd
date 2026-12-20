class_name Interactable
extends Area2D
## Base for things the player can use with [interact]. Origin at the feet.

var prompt_text := "Interagisci"
var _t := 0.0


func _ready() -> void:
	add_to_group("interactable")
	collision_layer = Layers.INTERACT
	collision_mask = 0
	monitoring = false
	var cs := CollisionShape2D.new()
	var s := RectangleShape2D.new()
	s.size = Vector2(28, 28)
	cs.shape = s
	cs.position = Vector2(0, -14)
	add_child(cs)
	_setup()


func _setup() -> void:
	pass


func _process(delta: float) -> void:
	_t += delta
	queue_redraw()


func can_interact() -> bool:
	return true


func interact(_player: Player) -> void:
	pass
