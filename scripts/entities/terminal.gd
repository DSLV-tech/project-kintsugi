class_name Terminal
extends Interactable
## Wall console: plays a dialogue (environmental narrative).

var terminal_id := ""
var _light: PointLight2D


func _setup() -> void:
	prompt_text = "Leggi terminale"
	_light = Fx.make_light(Palette.FIRMWARE, 0.6, 0.45)
	_light.position = Vector2(0, -31)
	add_child(_light)


func can_interact() -> bool:
	return terminal_id != ""


func interact(_player: Player) -> void:
	Sfx.play("blip", 0.0)
	GameState.request_dialogue(terminal_id)


func _draw() -> void:
	var read := GameState.memories_read.has(terminal_id)
	var scr := Palette.AMBER if read else Palette.FIRMWARE
	scr.a = 0.65 + 0.2 * sin(_t * 4.0) + (0.15 if fmod(_t, 2.3) < 0.08 else 0.0)
	var art := Art.tex("terminal")
	if art:
		Art.draw_at_feet(self, art, Vector2(0, 1 + Art.FLOOR_SINK))
		_light.color = scr
		return
	Sprites.whole(self, Sprites.TERMINAL, Sprites.TERMINAL_OFFSET)
	draw_rect(Rect2(-3, -22, 7, 7), scr)
	for i in 3:
		draw_rect(Rect2(-3, -21 + i * 2, 2 + (i * 3 + int(_t * 2.0)) % 5, 1), Color(0, 0, 0, 0.35))
	_light.color = scr
