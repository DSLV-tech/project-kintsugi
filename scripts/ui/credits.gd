class_name Credits
extends Control
## The credits, one page on black: from the title menu and after an ending. Emits
## `done` at any key, button or click; the owner removes it.

signal done

const VIEW := Vector2(640, 360)
## The author's name as it should read on screen. Empty: the line is not shown.
const AUTHOR := "DSLV-tech"
## What the repository states. No version or web addresses: they hold a 7.
const LINES := [
	["Un gioco di", AUTHOR],
	["Motore", "Godot Engine, licenza MIT  ·  godotengine.org/license"],
	["Immagini", "generate con Gemini"],
	["Musiche e suoni", "generati con ElevenLabs"],
	["Gocce d'acqua", "di Mystikuum  ·  Freesound, CC0"],
	["Caratteri", "Kintsugi Pixel e Kintsugi Display, fatti per il gioco"],
]
const TOP := 160.0
const STEP := 20.0
const COLUMN := 200.0  ## the headings end here, the names start after a gap

var _input_from_frame := 0
var _over := false


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	size = VIEW
	_input_from_frame = Engine.get_process_frames() + 2  # not the key that opened it
	var logo := TitleLogo.new()
	add_child(logo)
	logo.position = Vector2(roundf((VIEW.x - logo.size.x) * 0.5), 56)
	logo.assemble()
	modulate.a = 0.0
	create_tween().tween_property(self, "modulate:a", 1.0, 0.4)


func _process(_delta: float) -> void:
	queue_redraw()  # the key at the foot follows the device in use
	if MenuList._just(["ui_accept", "ui_cancel", "jump", "interact", "attack", "pause"]):
		_leave()


func _input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		_leave()


func _leave() -> void:
	if _over or Engine.get_process_frames() < _input_from_frame:
		return
	_over = true
	Sfx.play("blip", 0.0)
	done.emit()


func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, VIEW), Color.BLACK)
	var y := TOP
	for line: Array in LINES:
		if line[1] == "":
			continue
		_text(Vector2(COLUMN - _width(line[0]), y), line[0], Palette.TEXT_DIM)
		_text(Vector2(COLUMN + 16, y), line[1], Palette.TEXT)
		y += STEP
	var foot := "[%s] Torna al titolo" % Keys.cap("interact")
	_text(Vector2(roundf((VIEW.x - _width(foot)) * 0.5), 336), foot, Palette.TEXT_DIM)


func _text(at: Vector2, text: String, color: Color) -> void:
	draw_string(Fonts.body(), at, text, HORIZONTAL_ALIGNMENT_LEFT, -1, Fonts.BODY, color)


func _width(text: String) -> float:
	return Fonts.body().get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, Fonts.BODY).x
