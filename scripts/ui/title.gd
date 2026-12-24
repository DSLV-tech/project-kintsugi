class_name Title
extends CanvasLayer
## Title screen with its logotype (TitleLogo) and menu (Riattiva, Continua,
## Opzioni, Crediti, Spegni), then the intro of a new game (IntroCard). Emits `finished`
## with "new" or "continue" when the screen is black and the game can fade in.
## Uses the painted key art ("title") when present, otherwise the lab backdrop.

signal finished(mode: String)

const VIEW := Vector2(640, 360)
const FOG_SHADER := preload("res://shaders/fog.gdshader")
const MENU_POS := Vector2(48, 250)
const LOGO_POS := Vector2(46, 140)  ## top left of the K
const IDLE_LINE_AFTER := 20.0  ## seconds without input before ECO speaks

var _t := 0.0
var _phase := "title"  # title / options / credits -> transition -> intro -> done
var _menu: MenuList
var _confirm_new := false  ## Riattiva over a save asks a second press
var _idle := 0.0
var _eco_line: Label
var _art: TextureRect
var _shade: Control
var _logo: Control
var _word: TitleLogo
var _card: IntroCard
var _black: ColorRect
var _ready_for_input := false
var _shade_tex: Texture2D


func _ready() -> void:
	layer = 20
	process_mode = Node.PROCESS_MODE_ALWAYS

	_art = TextureRect.new()
	_art.texture = Art.tex("title") if Art.tex("title") else Art.tex("bg_lab")
	_art.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_art.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	# Exactly half the 1280x720 art: every painted texel is one view pixel. No
	# zoom on top of it: a fractional scale makes pixel art shimmer.
	_art.size = VIEW
	_art.stretch_mode = TextureRect.STRETCH_SCALE
	add_child(_art)

	var fog := ColorRect.new()
	fog.position = Vector2(0, VIEW.y * 0.5)
	fog.size = Vector2(VIEW.x, VIEW.y * 0.5)
	var mat := ShaderMaterial.new()
	mat.shader = FOG_SHADER
	mat.set_shader_parameter("density", 0.35)
	fog.material = mat
	add_child(fog)

	var dust := CPUParticles2D.new()
	dust.position = VIEW * 0.5
	dust.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
	dust.emission_rect_extents = VIEW * 0.5
	dust.amount = 50
	dust.lifetime = 7.0
	dust.gravity = Vector2(2, -3)
	dust.initial_velocity_max = 3.0
	dust.color = Color(Palette.GOLD_HOT, 0.5)
	add_child(dust)

	_shade = Control.new()
	_shade.size = VIEW
	_shade.draw.connect(_draw_shade)
	_shade.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	add_child(_shade)

	_logo = Control.new()
	_logo.size = VIEW
	_logo.draw.connect(_draw_logo)
	add_child(_logo)
	_word = TitleLogo.new()
	_word.position = LOGO_POS - Vector2(TitleLogo.PAD, TitleLogo.PAD)
	add_child(_word)
	_word.assemble()
	_menu = MenuList.new()
	_menu.position = MENU_POS
	_menu.active = false
	_menu.label_override = func(item: Dictionary) -> String:
		return "Riattiva: i progressi andranno persi. Conferma" if item["id"] == "new" and _confirm_new else ""
	_menu.chosen.connect(_on_chosen)
	_menu.moved.connect(func() -> void: _confirm_new = false)
	add_child(_menu)

	_eco_line = _label("...c'è qualcuno?", Fonts.body(), Fonts.BODY, Palette.ECO, Vector2(0, 330))
	_eco_line.size.x = VIEW.x
	_eco_line.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_eco_line.visible = false

	_black = ColorRect.new()
	_black.color = Color.BLACK
	_black.size = VIEW
	_black.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_black)
	var tw := create_tween()
	tw.tween_property(_black, "color:a", 0.0, 1.4)
	tw.tween_callback(func() -> void:
		_ready_for_input = true
		_menu.active = true)
	Sfx.play("overdrive_off", 0.0)
	_main_menu()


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
	_t += delta
	_logo.queue_redraw()
	_idle += delta
	if _phase == "title" and _idle >= IDLE_LINE_AFTER and not _eco_line.visible:
		_eco_line.visible = true
		_eco_line.visible_ratio = 0.0
		create_tween().tween_property(_eco_line, "visible_ratio", 1.0, 1.2)
		Sfx.play("blip", 0.1)
	if not _ready_for_input:
		return
	if _phase == "intro":
		if MenuList._just(["ui_accept", "jump", "interact", "attack"]):
			_finish("new")
	elif _phase == "options" and MenuList._just(["ui_cancel"]):
		_leave_options()


func _input(event: InputEvent) -> void:
	if event.is_pressed() or event is InputEventMouseMotion:
		_idle = 0.0
		_eco_line.visible = false


# --- Menu ---------------------------------------------------------------------------

func _main_menu(sel := -1) -> void:
	_phase = "title"
	var items: Array[Dictionary] = [{"id": "new", "label": "Riattiva"},
		{"id": "continue", "label": "Continua: salvataggio illeggibile" if GameState.save_damaged() else "Continua",
			"enabled": GameState.has_save()},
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
				_confirm_new = true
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


func _draw_shade() -> void:
	# Smooth left-to-right darkness so the title reads over the painting, plus a vignette.
	_shade.draw_texture_rect(_gradient(), Rect2(Vector2.ZERO, VIEW), false)


func _gradient() -> Texture2D:
	if _shade_tex:
		return _shade_tex
	# Horizontal ramp: dark behind the title on the left, clear on the right.
	var img := Image.create(256, 1, false, Image.FORMAT_RGBA8)
	for x in 256:
		var k := float(x) / 255.0
		img.set_pixel(x, 0, Color(0, 0, 0, 0.9 * pow(clampf(1.0 - k / 0.75, 0.0, 1.0), 1.4)))
	_shade_tex = ImageTexture.create_from_image(img)
	return _shade_tex


func _draw_logo() -> void:
	_menu.visible = _phase == "title" or _phase == "options"
	_word.visible = _menu.visible
	if not _menu.visible:
		return
	var c := _logo
	# PROJECT spaced out over the logotype (TitleLogo), the institute under it.
	var x := LOGO_POS.x
	for ch in "PROJECT":
		c.draw_string(Fonts.body(), Vector2(x, LOGO_POS.y - 8), ch, HORIZONTAL_ALIGNMENT_LEFT, -1,
			Fonts.BODY * 2, Palette.TEXT_DIM)
		x += Fonts.body().get_string_size(ch, HORIZONTAL_ALIGNMENT_LEFT, -1, Fonts.BODY * 2).x + 4
	var w := _word.size.x - TitleLogo.PAD * 2 - 1
	var below := LOGO_POS.y + TitleLogo.CAP
	c.draw_rect(Rect2(LOGO_POS + Vector2(0, TitleLogo.CAP + 12), Vector2(roundf(w * 0.62), 1)),
		Color(Palette.GOLD, 0.6))
	c.draw_string(Fonts.body(), Vector2(LOGO_POS.x, below + 30), "Istituto Ricostruttivo Aurea  ·  Ala di Risveglio",
		HORIZONTAL_ALIGNMENT_LEFT, -1, Fonts.BODY, Palette.TEXT_DIM)


func _start_intro() -> void:
	_phase = "transition"
	_menu.active = false
	_eco_line.visible = false
	Sfx.play("blip", 0.0)
	var tw := create_tween()
	tw.tween_property(_black, "color:a", 1.0, 0.7)
	tw.tween_callback(func() -> void:
		_phase = "intro"
		_logo.queue_redraw()
		_card = IntroCard.new()
		_card.done.connect(_finish.bind("new"))
		add_child(_card)
		move_child(_black, -1)
		_black.color.a = 0.0)  # the intro opens on black of its own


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
