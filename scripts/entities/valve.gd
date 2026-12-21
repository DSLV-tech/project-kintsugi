class_name Valve
extends Interactable
## A handwheel on a riser ('V'): turning it sends the room's flood to `level`
## (world y). The arrow over it says which way the water will go. Painted sheet
## "valve"; the texel-grid drawing below is the fallback.

const WHEEL := Vector2(0, -16)  ## centre, from the feet
const RADIUS := 6.0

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
	var art := Art.tex("valve")
	if art:
		# Gemini sheet: the wheel at 0, 30, 60, 90 degrees; three spokes repeat every 120.
		Art.draw_frame(self, art, 4, int(_angle / (PI / 6.0)) % 4, Vector2(0, 1 + Art.FLOOR_SINK),
			Color.WHITE if live else Color(0.6, 0.6, 0.6))
		_draw_arrow(live)
		return
	# Riser pipe from the floor with a foot flange, and the valve body the wheel's
	# stem comes out of.
	draw_rect(Rect2(-2, WHEEL.y + 4, 4, -WHEEL.y - 4), Palette.PIPE)
	draw_rect(Rect2(-2, WHEEL.y + 4, 1, -WHEEL.y - 4), Palette.PIPE_HI)
	draw_rect(Rect2(-4, -2, 8, 2), Palette.PIPE_HI)
	draw_rect(Rect2(-4, -2, 8, 0.5), Palette.METAL)
	draw_rect(Rect2(-3.5, WHEEL.y + 2, 7, 5), Palette.PIPE_HI)
	draw_rect(Rect2(-3.5, WHEEL.y + 2, 7, 1), Palette.METAL)
	var rim := Palette.AMBER if live else Palette.METAL
	var dark := Color(0.05, 0.06, 0.06)
	var c := Vector2i((WHEEL * Art.SCALE).round())
	# Three spokes that turn with the wheel, a rim two texels thick, a square hub.
	var r := int(RADIUS * Art.SCALE) - 2
	for i in 3:
		var d := Vector2i((Vector2.from_angle(_angle + i * TAU / 3.0) * r).round())
		for p in Art.texel_line(c, c + d):
			Art.texel(self, p, rim.darkened(0.25))
	Art.texel_circle(self, WHEEL + Vector2(0, 0.5), RADIUS, dark)
	Art.texel_circle(self, WHEEL, RADIUS, rim)
	Art.texel_circle(self, WHEEL, RADIUS - 0.5, rim.darkened(0.35))
	draw_rect(Rect2(WHEEL - Vector2(1.5, 1.5), Vector2(3, 3)), dark)
	draw_rect(Rect2(WHEEL - Vector2(1, 1), Vector2(2, 2)), rim.lightened(0.2))
	_draw_arrow(live)


func _draw_arrow(live: bool) -> void:
	if live and fmod(_t, 0.8) < 0.55:
		# Arrow over the wheel: up if the water will rise, down if it will drop.
		var up := level < flood.target
		var tip := Vector2i(0, -64 if up else -54)
		for row in 4:
			for k in range(-row, row + 1):
				Art.texel(self, tip + Vector2i(k, row if up else -row), Palette.GOLD)
