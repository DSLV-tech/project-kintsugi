class_name Title
extends CanvasLayer
## Title screen with its logotype (TitleLogo) and menu (Riattiva, Continua,
## Opzioni, Crediti, Spegni), then the intro of a new game (IntroCard). Emits `finished`
## with "new" or "continue" when the screen is black and the game can fade in.
## It opens half lit (as the web page's loading leaves it): the logotype comes together, the gold runs into it and into Elia
## (GoldSeams), and that light brings the room up. Riattiva takes the light away again,
## the gold last, down to the intro's flatline.
## Uses the painted key art ("title") when present, otherwise the lab backdrop.

signal finished(mode: String)

const VIEW := Vector2(640, 360)
const MENU_POS := Vector2(48, 208)
const LOGO_POS := Vector2(46, 62)  ## top left of the K
const HALF_LIT := 0.45  ## the dark over the room until the gold comes; the web page's too
const IDLE_LINE_AFTER := 20.0  ## seconds without input before ECO speaks
const BEAT_EVERY := 2.4  ## s, Elia's heart while the menu waits
## What moves in the painting (Backdrop's effects), in texels of its 1280x720.
const FX := [
	{"type": "alarm", "at": [844.0 / 1280, 128.0 / 720], "color": Palette.HOSTILE, "radius": 95.0},
	{"type": "lamp", "at": [537.0 / 1280, 220.0 / 720], "color": Color("7fc8c0"), "radius": 75.0},
	{"type": "bubbles", "rect": [249.0 / 1280, 298.0 / 720, 48.0 / 1280, 74.0 / 720], "color": Color("c99b78")},
	{"type": "bubbles", "rect": [392.0 / 1280, 286.0 / 720, 36.0 / 1280, 56.0 / 720], "color": Color("8d7a62")},
	{"type": "drip", "at": [615.0 / 1280, 246.0 / 720], "to": 340.0 / 720},
	{"type": "sparks", "at": [916.0 / 1280, 462.0 / 720]},
	{"type": "sparks", "at": [1084.0 / 1280, 446.0 / 720]},
	{"type": "fog", "rect": [0.0, 0.62, 0.62, 0.38], "density": 0.3},  # over the pit, not on Elia
	{"type": "dust", "rect": [0.3, 0.1, 0.7, 0.8]},
]

var _phase := "title"  # title / options / credits -> transition -> intro -> done
var _menu: MenuList
var _confirm_new := false  ## Riattiva over a save asks a second press
var _idle := 0.0
var _eco_line: Label
var _room: Backdrop
var _dark: ColorRect  ## over the room, under the gold in Elia
var _seams: GoldSeams
var _beat_in := 0.5
var _shade: TextureRect
var _logo: Control
var _word: TitleLogo
var _card: IntroCard
var _black: ColorRect
var _opening: Tween
var _ready_for_input := false


func _ready() -> void:
	layer = 20
	process_mode = Node.PROCESS_MODE_ALWAYS

	# Exactly half the 1280x720 art, never zoomed: a fractional scale makes pixel art shimmer.
	var painted := Art.tex("title") != null
	_room = Backdrop.new()
	_room.still = true
	_room.setup(Art.tex("title") if painted else Art.tex("bg_lab"), VIEW, FX if painted else [])
	_room.z_index = 0
	add_child(_room)
	_dark = _cover(1.0)
	_seams = GoldSeams.new("title")
	_seams.place(Rect2(Vector2.ZERO, VIEW), Rect2(0, 0, 1280, 720))
	add_child(_seams)

	_shade = TextureRect.new()
	_shade.texture = _gradient()
	_shade.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_shade.size = VIEW
	_shade.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	_shade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_shade)

	_logo = Control.new()
	_logo.size = VIEW
	_logo.draw.connect(_draw_logo)
	add_child(_logo)
	_word = TitleLogo.new()
	_word.position = LOGO_POS - Vector2(TitleLogo.PAD, TitleLogo.PAD)
	add_child(_word)
	_menu = MenuList.new()
	_menu.position = MENU_POS
	_menu.times = 2
	_menu.step = 22.0
	_menu.active = false
	_menu.chosen.connect(_on_chosen)
	_menu.moved.connect(_ask_again.bind(false))
	add_child(_menu)

	_eco_line = _label("...c'è qualcuno?", Fonts.body(), Fonts.BODY, Palette.ECO, Vector2(0, 336))
	_eco_line.size.x = VIEW.x
	_eco_line.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_eco_line.visible = false

	_black = _cover(0.0)
	Sfx.play("overdrive_off", 0.0)
	_main_menu()
	_open()


## The first two seconds and a half; a key cuts them short.
func _open() -> void:
	_word.assemble()
	_word.modulate.a = 0.0
	_logo.modulate.a = 0.0
	_menu.modulate.a = 0.0
	_opening = create_tween().set_parallel()
	_opening.tween_property(_word, "modulate:a", 1.0, 0.5)
	_opening.tween_property(_seams, "steady", 0.35, 0.9).set_delay(TitleLogo.GOLD_AT)
	_opening.tween_property(_dark, "color:a", HALF_LIT, 0.4)
	_opening.tween_property(_dark, "color:a", 0.0, 1.1).from(HALF_LIT).set_delay(TitleLogo.GOLD_AT)
	_opening.tween_property(_logo, "modulate:a", 1.0, 0.6).set_delay(TitleLogo.GOLD_AT)
	_opening.tween_property(_menu, "modulate:a", 1.0, 0.4).set_delay(1.9)
	_opening.tween_callback(func() -> void:
		_ready_for_input = true
		_menu.active = true).set_delay(1.9)


func _skip_opening() -> void:
	if _opening and _opening.is_running():
		_opening.custom_step(10.0)
		_word.finish()


func _cover(alpha: float) -> ColorRect:
	var c := ColorRect.new()
	c.color = Color(0, 0, 0, alpha)
	c.size = VIEW
	c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(c)
	return c


func _label(text: String, font: Font, size: int, color: Color, pos: Vector2) -> Label:
	var l := Label.new()
	l.text = text
	l.position = pos
	l.add_theme_font_override("font", font)
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", color)
	l.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.9))
	l.add_theme_constant_override("shadow_offset_x", 1)
	l.add_theme_constant_override("shadow_offset_y", 1)
	add_child(l)
	return l


func _process(delta: float) -> void:
	_logo.visible = _phase == "title" or _phase == "options" or _phase == "transition"
	_word.visible = _logo.visible
	_menu.visible = _logo.visible
	_idle += delta
	if _logo.visible and _phase != "transition":
		_beat_in -= delta
		if _beat_in <= 0.0:
			_beat_in = BEAT_EVERY
			_seams.beat(0.75)
	if _phase != "title":
		_eco_line.visible = false
	elif _idle >= IDLE_LINE_AFTER and not _eco_line.visible:
		_eco_line.add_theme_font_size_override("font_size", Fonts.reading())
		_eco_line.visible = true
		_eco_line.visible_ratio = 0.0
		create_tween().tween_property(_eco_line, "visible_ratio", 1.0, 1.2)
		Sfx.play("blip", 0.1)
	if not _ready_for_input:
		return
	if _phase == "intro":
		if MenuList._just(["ui_accept", "jump", "interact", "attack", "ui_tap"]):
			_finish("new")
	elif _phase == "options" and MenuList._just(["ui_cancel"]):
		_leave_options()


func _input(event: InputEvent) -> void:
	if event.is_pressed() or event is InputEventMouseMotion:
		_idle = 0.0
		_eco_line.visible = false
	if not _ready_for_input and event.is_pressed():
		_skip_opening()
		_main_menu(_menu.selected)  # the key that cut the opening short picks nothing


# --- Menu ---------------------------------------------------------------------------

func _main_menu(sel := -1) -> void:
	_phase = "title"
	_confirm_new = false
	var items: Array[Dictionary] = [{"id": "new", "label": "Riattiva"},
		{"id": "continue", "label": "Continua: salvataggio illeggibile" if GameState.save_damaged() else "Continua",
			"enabled": GameState.has_save(), "detail": GameState.save_place()},
		{"id": "options", "label": "Opzioni"},
		{"id": "credits", "label": "Crediti"}]
	if not OS.has_feature("web"):  # a browser tab is closed, not quit
		items.append({"id": "quit", "label": "Spegni"})
	_menu.set_items(items, sel if sel >= 0 else (1 if GameState.has_save() else 0))


## `dir` is 0 for accept, -1 / +1 for left / right (they only change option values).
func _on_chosen(id: String, dir: int) -> void:
	if MenuList.change_option(id, dir):
		return
	if dir != 0:
		return
	match id:
		"new":
			if GameState.has_save() and not _confirm_new:
				_ask_again(true)
				Sfx.play("deny")
				return
			_start_intro()
		"continue":
			_finish("continue")
		"options":
			Sfx.play("blip", 0.0)
			_phase = "options"
			_menu.set_items(MenuList.options_items())
		"credits":
			_show_credits()
		"quit":
			get_tree().quit()
		"back":
			_leave_options()


## Riattiva over a save: what it costs, next to it, until the choice moves on.
func _ask_again(on: bool) -> void:
	_confirm_new = on
	for item in _menu.items:
		if item["id"] == "new":
			item["detail"] = "I progressi andranno persi. Conferma?" if on else ""
			item["warn"] = on


func _leave_options() -> void:
	Sfx.play("blip", 0.0)
	_main_menu(2)


func _show_credits() -> void:
	Sfx.play("blip", 0.0)
	_phase = "credits"
	_menu.active = false
	var credits := Credits.new()
	add_child(credits)
	await credits.done
	credits.queue_free()
	_menu.active = true
	_main_menu(3)


## Dark behind the title on the left, clear on the right, where Elia is.
func _gradient() -> Texture2D:
	var img := Image.create(256, 1, false, Image.FORMAT_RGBA8)
	for x in 256:
		var k := float(x) / 255.0
		img.set_pixel(x, 0, Color(0, 0, 0, 0.85 * pow(clampf(1.0 - k / 0.72, 0.0, 1.0), 1.1)))
	return ImageTexture.create_from_image(img)


func _draw_logo() -> void:
	var c := _logo
	# PROJECT spaced out over the logotype (TitleLogo), the institute under it.
	var x := LOGO_POS.x
	for ch in "PROJECT":
		c.draw_string(Fonts.body(), Vector2(x, LOGO_POS.y - 8), ch, HORIZONTAL_ALIGNMENT_LEFT, -1,
			Fonts.BODY * 2, Palette.TEXT_DIM)
		x += Fonts.body().get_string_size(ch, HORIZONTAL_ALIGNMENT_LEFT, -1, Fonts.BODY * 2).x + 4
	var w := _word.size.x - TitleLogo.PAD * 2 - 1
	var below := LOGO_POS.y + TitleLogo.CAP
	c.draw_rect(Rect2(LOGO_POS + Vector2(0, TitleLogo.CAP + 12), Vector2(w, 1)), Color(Palette.GOLD, 0.6))
	for shadow in [true, false]:
		c.draw_string(Fonts.body(), Vector2(LOGO_POS.x, below + (34 if Keys.touch else 28)) + (Vector2.ONE if shadow else Vector2.ZERO),
			"Istituto Ricostruttivo Aurea" if Keys.touch else "Istituto Ricostruttivo Aurea  ·  Ala di Risveglio",
			HORIZONTAL_ALIGNMENT_LEFT, -1, Fonts.reading(),
			Color(0, 0, 0, 0.9) if shadow else Palette.TEXT)


## Riattiva: the words go, then the room, then the gold in him.
func _start_intro() -> void:
	_skip_opening()
	_phase = "transition"
	_menu.active = false
	_eco_line.visible = false
	Sfx.play("blip", 0.0)
	_seams.beat()
	var tw := create_tween().set_parallel()
	for part: CanvasItem in [_logo, _word, _menu]:
		tw.tween_property(part, "modulate:a", 0.0, 0.35)
	tw.tween_property(_dark, "color:a", 1.0, 0.8)
	tw.tween_property(_seams, "steady", 0.0, 0.6).set_delay(0.9)
	tw.chain().tween_callback(func() -> void:
		if _phase == "done":
			return
		_phase = "intro"
		_room.visible = false
		_seams.visible = false
		_card = IntroCard.new()
		_card.done.connect(_finish.bind("new"))
		add_child(_card)
		move_child(_black, -1))


func _finish(mode := "new") -> void:
	if _phase == "done":
		return
	_phase = "done"
	_menu.active = false
	_eco_line.visible = false
	if _card:
		_card.hush()
	if mode == "continue":
		Sfx.play("blip", 0.0)
	var tw := create_tween()
	tw.tween_property(_black, "color:a", 1.0, 0.6)
	tw.tween_callback(func() -> void:
		finished.emit(mode)
		queue_free())
