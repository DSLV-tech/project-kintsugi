class_name Valve
extends Interactable
## A handwheel on a riser ('V'): turning it sends the room's flood to `level`
## (world y). The arrow over it says which way the water will go.

var level := 0.0
var flood: Flood
var _angle := 0.0
var _spin := 0.0


func _setup() -> void:
	prompt_text = "Gira la valvola"


func can_interact() -> bool:
	return flood != null and absf(flood.target - level) > 0.5


func interact(_player: Player) -> void:
	flood.send(level)
	var room := get_parent() as Room
	if room:
		GameState.flood_levels[room.id] = level
	_spin = 0.9
	Sfx.play("valve")
	GameState.shake(0.12)


func _process(delta: float) -> void:
	super(delta)
	if flood:
		prompt_text = "Gira la valvola · l'acqua " + ("sale" if level < flood.target else "scende")
	if _spin > 0.0:
		_spin -= delta
		_angle += delta * TAU * 0.9


func _draw() -> void:
	var live := can_interact()
	# Sheet "valve": the wheel at 0, 30, 60, 90 degrees; three spokes repeat every 120.
	Art.draw_frame(self, Art.tex("valve"), 4, int(_angle / (PI / 6.0)) % 4, Vector2(0, 1 + Art.FLOOR_SINK),
		Color.WHITE if live else Color(0.6, 0.6, 0.6))
	_draw_arrow(live)


func _draw_arrow(live: bool) -> void:
	if live and fmod(_t, 0.8) < 0.55:
		# Arrow over the wheel: up if the water will rise, down if it will drop.
		var up := level < flood.target
		var tip := Vector2i(0, -64 if up else -54)
		for row in 4:
			for k in range(-row, row + 1):
				Art.texel(self, tip + Vector2i(k, row if up else -row), Palette.GOLD)
