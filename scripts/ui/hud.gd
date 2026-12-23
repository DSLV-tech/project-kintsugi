class_name Hud
extends CanvasLayer
## HUD: Integrity shards, Overclock bar, fragment counter, room minimap,
## contextual prompts, toasts, dialogue box (pauses the game) and fades.

signal dialogue_closed

const SPEAKERS := {
	"FIRMWARE": ["FIRMWARE", Palette.FIRMWARE],
	"ECO": ["ECO", Palette.ECO],
	"DOC": ["CARTELLA CLINICA", Palette.TEXT_DIM],
	"SISTEMA": ["SISTEMA", Palette.TEXT],
	"VALLI": ["DOTT.SSA VALLI", Palette.TEXT],
	"NORA": ["NORA", Palette.ECO],
	"ELIA": ["ELIA", Palette.GOLD_HOT],
	"MORETTI": ["MORETTI", Palette.HOSTILE],
	"BRANDO": ["BRANDO", Color("a9b18a")],  # his harness's olive drab
	"SICUREZZA": ["SICUREZZA", Palette.TEXT_DIM],
}
const MAP_CELL := Vector2(18, 10)
## The Reparto Bianco's bleach over the whole HUD (GameState.gold_suppressed).
const CLINICAL_SHADER := preload("res://shaders/hud_clinical.gdshader")
const VOICE_STEP := 6  ## characters typed per syllable of FIRMWARE
## When a line's picture goes off, back on, off again, s: its last state stays.
const CARD_FLICKER := [0.9, 1.0, 1.35, 1.45, 1.8]
const GOLD_FADE := 0.6  ## s for the gold to leave the HUD or come back
const HELP_TEXT := "A/D o frecce · muovi        Spazio · salta (giù+Spazio scende dalle passerelle)\nJ / X · attacca (in aria, giù+J: pogo)        K / Shift · scatto dorato (dopo l'innesto)\nL / Q · Neural Overdrive        E · interagisci        tieni R · ripara (10 frammenti)\nU · filo d'oro (dopo l'innesto)        I · pistola a resina (consuma overclock)\ntieni J e lascia · osteotomo, colpo forte che apre i muri crepati\nO · parata dei coni di luce (Sintonizzatore)        J nello scatto o subito dopo · contrattacco (Innesco)\nEsc / P · pausa        F1 / Tab · chiudi aiuto"

var player: Player
var root: Control
var fade: ColorRect
var name_label: Label
var tip_label: Label
var toast_label: Label
var help_label: Label
var dialog_box: Panel
var card: TextureRect  ## a line's full-screen picture, under the dialogue box
var speaker_label: Label
var text_label: Label

var _font: Font
var _lines: Array = []
var _line_i := 0
var _dialog_open := false
var _open_frame := 0
var _chars := 0.0
var _card := ""  ## its art: <name>, and <name>_off as its screen dies
var _card_t := 0.0
var _card_steady := false  ## this one stays lit
var _oc_shown := 0.0
var _boss_shown := 1.0  ## the boss bar's fill, eased towards its health
var _boss_hit := 0.0  ## flash after a blow lands, s
var _boss_hp := -1
var _t := 0.0
var _name_tween: Tween
var _toast_tween: Tween
var _gold_k := 1.0  ## 1 = the HUD is gold, 0 = all of it clinical white
var _gold_tween: Tween
var _clinical := ShaderMaterial.new()


func _ready() -> void:
	layer = 10
	process_mode = Node.PROCESS_MODE_ALWAYS
	_font = Fonts.body()
	root = Control.new()
	root.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(root)
	root.draw.connect(_draw_hud)

	name_label = _label(Fonts.DISPLAY * 2, Palette.GOLD, Vector2(0, 92), Vector2(640, 30))
	name_label.add_theme_font_override("font", Fonts.display())
	tip_label = _label(Fonts.BODY, Palette.TEXT_DIM, Vector2(0, 120), Vector2(640, 14))
	toast_label = _label(Fonts.BODY, Palette.GOLD_HOT, Vector2(0, 142), Vector2(640, 14))
	for l in [name_label, tip_label, toast_label]:
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		l.modulate.a = 0.0

	card = TextureRect.new()
	card.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	card.size = Vector2(640, 360)
	card.mouse_filter = Control.MOUSE_FILTER_IGNORE
	card.visible = false
	add_child(card)

	dialog_box = Panel.new()
	var box := StyleBoxFlat.new()
	box.bg_color = Color(0.03, 0.04, 0.04, 0.9)
	box.border_color = Color(Palette.GOLD, 0.55)
	box.border_width_top = 1
	box.border_width_bottom = 1
	box.corner_radius_top_left = 3
	box.corner_radius_top_right = 3
	box.corner_radius_bottom_left = 3
	box.corner_radius_bottom_right = 3
	box.shadow_color = Color(0, 0, 0, 0.5)
	box.shadow_size = 6
	dialog_box.add_theme_stylebox_override("panel", box)
	dialog_box.position = Vector2(40, 258)
	dialog_box.size = Vector2(560, 90)
	dialog_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	dialog_box.visible = false
	add_child(dialog_box)
	speaker_label = _label(Fonts.BODY, Palette.FIRMWARE, Vector2(14, 7), Vector2(400, 12), dialog_box)
	speaker_label.add_theme_font_override("font", Fonts.mono())
	text_label = _label(Fonts.BODY, Palette.TEXT, Vector2(14, 24), Vector2(532, 60), dialog_box)
	text_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART

	help_label = _label(Fonts.BODY, Palette.TEXT, Vector2(0, 0), Vector2(640, 360))
	help_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	help_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	help_label.text = HELP_TEXT
	help_label.visible = false
	var help_bg := ColorRect.new()
	help_bg.color = Color(0, 0, 0, 0.8)
	help_bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	help_bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	help_label.add_child(help_bg)
	help_label.move_child(help_bg, 0)
	help_bg.show_behind_parent = true

	fade = ColorRect.new()
	fade.color = Color(0, 0, 0, 1)
	fade.set_anchors_preset(Control.PRESET_FULL_RECT)
	fade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(fade)

	GameState.toast_requested.connect(toast)
	GameState.dialogue_requested.connect(open_dialogue)
	GameState.ability_unlocked.connect(func(_id: String) -> void: root.queue_redraw())
	_clinical.shader = CLINICAL_SHADER
	for n in [root, name_label, tip_label, toast_label, help_label, dialog_box]:
		n.material = _clinical
	for n in dialog_box.get_children():
		(n as CanvasItem).use_parent_material = true
	GameState.gold_suppression_changed.connect(_on_gold_suppressed)
	_set_gold(0.0 if GameState.gold_suppressed else 1.0)


func _label(font_size: int, color: Color, pos: Vector2, size: Vector2, parent: Node = null) -> Label:
	var l := Label.new()
	l.add_theme_font_override("font", Fonts.body())
	l.add_theme_font_size_override("font_size", font_size)
	l.add_theme_color_override("font_color", color)
	l.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.8))
	l.add_theme_constant_override("shadow_offset_x", 1)
	l.add_theme_constant_override("shadow_offset_y", 1)
	l.position = pos
	l.size = size
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	(parent if parent else self).add_child(l)
	return l


func _on_gold_suppressed(suppressed: bool) -> void:
	if _gold_tween:
		_gold_tween.kill()
	_gold_tween = create_tween().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	_gold_tween.tween_method(_set_gold, _gold_k, 0.0 if suppressed else 1.0, GOLD_FADE)


func _set_gold(k: float) -> void:
	_gold_k = k
	_clinical.set_shader_parameter("suppression", 1.0 - k)


func _process(delta: float) -> void:
	_t += delta
	_oc_shown = lerpf(_oc_shown, GameState.overclock, minf(delta * 10.0, 1.0))
	# Help pauses on its own: never over a pause someone else holds (dialogue, pause menu).
	if Input.is_action_just_pressed("help") and not _dialog_open \
			and (help_label.visible or not get_tree().paused):
		help_label.visible = not help_label.visible
		get_tree().paused = help_label.visible
	if _dialog_open:
		_update_dialogue(delta)
		if card.visible and not _card_steady:
			_flicker_card(delta)
	root.queue_redraw()


# --- Fades & messages -------------------------------------------------------

## Hides the gauges and the messages under a full-screen overlay (the pause menu);
## the fade stays, so fades still cover everything.
func set_overlaid(overlaid: bool) -> void:
	for n in [root, name_label, tip_label, toast_label]:
		n.visible = not overlaid

func fade_to(alpha: float, time: float) -> Signal:
	var tw := create_tween()
	tw.tween_property(fade, "color:a", alpha, time)
	return tw.finished


func show_room_name(room_name: String, tip: String) -> void:
	name_label.text = room_name
	tip_label.text = tip
	if _name_tween:
		_name_tween.kill()
	_name_tween = create_tween()
	_name_tween.tween_property(name_label, "modulate:a", 1.0, 0.4)
	_name_tween.parallel().tween_property(tip_label, "modulate:a", 1.0 if tip != "" else 0.0, 0.4)
	_name_tween.tween_interval(2.0 if tip == "" else 5.0)
	_name_tween.tween_property(name_label, "modulate:a", 0.0, 0.8)
	_name_tween.parallel().tween_property(tip_label, "modulate:a", 0.0, 0.8)


func toast(text: String) -> void:
	toast_label.text = text
	if _toast_tween:
		_toast_tween.kill()
	toast_label.modulate.a = 1.0
	_toast_tween = create_tween()
	_toast_tween.tween_interval(2.2)
	_toast_tween.tween_property(toast_label, "modulate:a", 0.0, 0.6)


# --- Dialogue -----------------------------------------------------------------

func open_dialogue(id: String) -> void:
	if not RoomsData.DIALOGUES.has(id):
		return
	_lines = RoomsData.DIALOGUES[id]
	_line_i = 0
	_dialog_open = true
	_open_frame = Engine.get_process_frames()
	dialog_box.visible = true
	get_tree().paused = true
	_show_line()


func _show_line() -> void:
	var line: Array = _lines[_line_i]
	var sp: Array = SPEAKERS.get(String(line[0]), [String(line[0]), Palette.TEXT])
	speaker_label.text = String(sp[0])
	speaker_label.add_theme_color_override("font_color", sp[1])
	var machine := String(line[0]) in ["FIRMWARE", "SISTEMA", "DOC"]
	text_label.add_theme_font_override("font", Fonts.mono() if machine else Fonts.body())
	text_label.add_theme_font_size_override("font_size", Fonts.BODY)
	text_label.text = String(line[1])
	text_label.visible_characters = 0
	_chars = 0.0
	if line.size() > 2:  # its picture stays up to the dialogue's end
		_card = String(line[2])
		_card_t = 0.0
		_card_steady = line.size() > 3
		card.texture = Art.tex(_card)
		card.visible = card.texture != null


func _flicker_card(delta: float) -> void:
	var off := func() -> bool: return CARD_FLICKER.filter(func(at: float) -> bool: return at <= _card_t).size() % 2 == 1
	var was: bool = off.call()
	_card_t += delta
	var now: bool = off.call()
	if now != was:
		card.texture = Art.tex(_card + "_off" if now else _card)
		if now:
			Sfx.play("zap")


func _update_dialogue(delta: float) -> void:
	var total := text_label.get_total_character_count()
	var before := text_label.visible_characters
	_chars = minf(_chars + delta * 55.0, float(total))
	text_label.visible_characters = int(_chars)
	var voice := _voice()
	var step := 3 if voice == "blip" else VOICE_STEP
	if text_label.visible_characters / step != before / step and text_label.visible_characters < total:
		Sfx.play(voice, 0.15 if voice == "blip" else 0.03)
	if Engine.get_process_frames() == _open_frame:
		return
	if Input.is_action_just_pressed("interact") or Input.is_action_just_pressed("jump") \
			or Input.is_action_just_pressed("attack"):
		if text_label.visible_characters < total:
			_chars = float(total)
			text_label.visible_characters = total
		elif _line_i + 1 < _lines.size():
			_line_i += 1
			_show_line()
		else:
			_close_dialogue()


## What the typing sounds like: FIRMWARE speaks in syllables of its own, the others
## in blips. Its voice drops once Elia's «No.» suspends it (the mode changes as the
## dialogue starts, the voice only after he says it), and thins out in the Reparto Bianco.
func _voice() -> String:
	if String(_lines[_line_i][0]) != "FIRMWARE":
		return "blip"
	if GameState.gold_suppressed:
		return "firmware_white"
	if GameState.firmware_mode == GameState.FirmwareMode.ENFORCED:
		return "firmware"
	if _lines == RoomsData.DIALOGUES[GameState.FIRMWARE_RELEASE] and _line_i < _lines.find(["ELIA", "No."]):
		return "firmware"
	return "firmware_off"


func _close_dialogue() -> void:
	_dialog_open = false
	dialog_box.visible = false
	card.visible = false
	get_tree().paused = false
	GameState.lock_input(0.15)
	dialogue_closed.emit()


# --- Drawing --------------------------------------------------------------------

func _draw_hud() -> void:
	var c := root
	_draw_status(c)
	_draw_minimap(c)
	_draw_bottom(c)
	_draw_boss(c)
	if _dialog_open and text_label.visible_characters >= text_label.get_total_character_count():
		var bob := 1.0 if fmod(_t, 0.8) < 0.4 else 0.0
		var b := Vector2(586, 338 + bob)
		c.draw_colored_polygon(PackedVector2Array([b, b + Vector2(6, 0), b + Vector2(3, 4)]), Palette.AMBER)


## Pixel-font text; `align` 0 left, 1 centre, 2 right of `pos.x`.
func _ptext(c: Control, pos: Vector2, text: String, color: Color, align := 0) -> float:
	var f := Fonts.pixel()
	text = text.to_upper()
	var w := f.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, Fonts.PIXEL_SIZE).x
	var x := pos.x - (w * 0.5 if align == 1 else (w if align == 2 else 0.0))
	c.draw_string(f, Vector2(roundf(x), pos.y), text, HORIZONTAL_ALIGNMENT_LEFT, -1, Fonts.PIXEL_SIZE, color)
	return w


## A gold-trimmed square slot, the frame used by the ability icons.
func _slot(c: Control, r: Rect2, lit: bool, hot := false) -> void:
	c.draw_rect(r, Color(0.03, 0.04, 0.04, 0.85))
	var edge := Palette.GOLD_HOT if hot else (Palette.GOLD if lit else Palette.CONCRETE_EDGE.lightened(0.2))
	c.draw_rect(r, edge, false, 1.0)
	c.draw_rect(r.grow(-2.0), Color(edge, 0.25), false, 1.0)


func _icon(c: Control, name: String, r: Rect2, modulate := Color.WHITE) -> bool:
	var t := Art.tex(name)
	if not t:
		return false
	var k := minf(r.size.x / t.get_width(), r.size.y / t.get_height())
	var size := Vector2(t.get_size()) * k
	c.draw_texture_rect(t, Rect2(r.get_center() - size * 0.5, size), false, modulate)
	return true



## Top-left: brain icon, segmented Integrity bar, Neural Overdrive and graft slots.
func _draw_status(c: Control) -> void:
	var low := GameState.integrity <= 1
	var brain_tint := Color.WHITE.lerp(Palette.HOSTILE, 0.5 + 0.5 * sin(_t * 8.0)) if low else Color.WHITE
	if not _icon(c, "ui_brain", Rect2(6, 6, 38, 34), brain_tint):
		c.draw_circle(Vector2(25, 22), 14.0, Palette.SKIN.darkened(0.3))

	_ptext(c, Vector2(50, 13), "Integrità", Palette.TEXT)
	# Each Integrity point is four segments, like the reference's long gauge.
	var per := 4
	var segs := GameState.max_integrity * per
	var bar := Rect2(50, 17, segs * 5 + 3, 11)
	c.draw_rect(bar, Color(0, 0, 0, 0.75))
	c.draw_rect(bar, Palette.GOLD, false, 1.0)
	for i in segs:
		var r := Rect2(bar.position.x + 2 + i * 5, bar.position.y + 2, 4, 7)
		if i < GameState.integrity * per:
			var col := Palette.GOLD
			if low:
				col = col.lerp(Palette.HOSTILE, 0.5 + 0.4 * sin(_t * 8.0))
			c.draw_rect(r, col)
			c.draw_rect(Rect2(r.position, Vector2(4, 2)), Palette.GOLD_HOT)
		else:
			c.draw_rect(r, Color(Palette.CONCRETE_EDGE, 0.9))
		if i % per == per - 1 and i < segs - 1:
			c.draw_line(Vector2(r.end.x + 0.5, bar.position.y + 1), Vector2(r.end.x + 0.5, bar.end.y - 1), Color(0, 0, 0, 0.9), 1.0)

	_ptext(c, Vector2(50, 41), "Neural Overdrive", Palette.TEXT)
	# Slot 1: Overdrive. Overclock fills it from the bottom; lit once it can fire.
	var od := Rect2(50, 45, 22, 22)
	var ready := GameState.overclock >= GameState.OVERDRIVE_MIN
	var hot := GameState.overdrive and fmod(_t, 0.25) < 0.15
	_slot(c, od, ready, hot)
	var fill := od.grow(-1.0)
	var k := _oc_shown / GameState.MAX_OVERCLOCK
	c.draw_rect(Rect2(fill.position.x, fill.end.y - fill.size.y * k, fill.size.x, fill.size.y * k),
		Color(Palette.AMBER, 0.45 if not GameState.overdrive else 0.7))
	var th := fill.end.y - fill.size.y * GameState.OVERDRIVE_MIN / GameState.MAX_OVERCLOCK
	c.draw_line(Vector2(fill.position.x, th), Vector2(fill.end.x, th), Color(Palette.TEXT, 0.5), 1.0)
	if not _icon(c, "ui_overdrive", od.grow(-3.0), Color.WHITE if ready else Color(0.45, 0.45, 0.45)):
		c.draw_circle(od.get_center(), 5.0, Palette.GOLD if ready else Palette.TEXT_DIM)
	_ptext(c, Vector2(od.get_center().x, od.end.y + 10), "L", Palette.TEXT_DIM, 1)
	# Slot 2: the golden dash graft, dark until the altar is reached.
	var dash := Rect2(78, 45, 22, 22)
	var has_dash := GameState.has_ability("dash")
	_slot(c, dash, has_dash)
	if not _icon(c, "ui_dash", dash.grow(-3.0), Color.WHITE if has_dash else Color(0.18, 0.18, 0.18)):
		c.draw_line(dash.get_center() - Vector2(5, 0), dash.get_center() + Vector2(5, 0), Palette.GOLD, 2.0)
	if has_dash:
		_ptext(c, Vector2(dash.get_center().x, dash.end.y + 10), "K", Palette.TEXT_DIM, 1)
	# Slot 3: the Filo d'oro, a gold thread ending in a hook.
	var wire := Rect2(106, 45, 22, 22)
	var has_wire := GameState.has_ability("grapple")
	_slot(c, wire, has_wire)
	if not _icon(c, "ui_grapple", wire.grow(-3.0), Color.WHITE if has_wire else Color(0.18, 0.18, 0.18)):
		var wc := Palette.GOLD if has_wire else Color(0.18, 0.18, 0.18)
		var o := wire.position
		c.draw_line(o + Vector2(5, 17), o + Vector2(14, 8), wc, 2.0)
		c.draw_arc(o + Vector2(14, 11), 3.5, -PI * 0.5, PI * 0.6, 8, wc, 2.0)
	if has_wire:
		_ptext(c, Vector2(wire.get_center().x, wire.end.y + 10), "U", Palette.TEXT_DIM, 1)
	# Slot 4: the pistola a resina, an amber drop; dim while overclock is short of a shot.
	var gun := Rect2(134, 45, 22, 22)
	var has_gun := GameState.has_ability("resin")
	var can_fire := has_gun and GameState.overclock >= Player.RESIN_COST
	_slot(c, gun, can_fire)
	var gun_k := Color.WHITE if can_fire else (Color(0.4, 0.4, 0.4) if has_gun else Color(0.18, 0.18, 0.18))
	if not _icon(c, "ui_resin", gun.grow(-3.0), gun_k):
		var rc := Palette.AMBER if can_fire else (Palette.AMBER.darkened(0.6) if has_gun else Color(0.18, 0.18, 0.18))
		var g := gun.get_center()
		c.draw_circle(g + Vector2(0, 2.5), 4.5, rc)
		c.draw_colored_polygon(PackedVector2Array([g + Vector2(-4, 1), g + Vector2(0, -7), g + Vector2(4, 1)]), rc)
	if has_gun:
		_ptext(c, Vector2(gun.get_center().x, gun.end.y + 10), "I", Palette.TEXT_DIM, 1)
	# Later grafts, in the order they are met, each shown only once it is owned (the
	# Saldatura completa is the longer Integrity bar): the glove, dark until it has
	# recharged, the parry and the counter-blow, hot while it is ready to land.
	var x := gun.end.x + 6.0
	for g: Array in [["glove", "ui_glove", ""], ["tuner", "ui_tuner", "O"], ["trench", "ui_trench", "J"]]:
		if not GameState.has_ability(g[0]):
			continue
		var r := Rect2(x, 45, 22, 22)
		var lit: bool = g[0] != "glove" or player == null or player.glove_cd <= 0.0
		_slot(c, r, lit, g[0] == "trench" and player != null and player.trench_t > 0.0)
		# The glove and the fist are painted in black rubber: lifted to read on the dark slot.
		var gain := 1.0 if g[0] == "tuner" else 2.4
		_icon(c, g[1], r.grow(-2.0), Color(gain, gain, gain) if lit else Color(0.8, 0.8, 0.8))
		_ptext(c, Vector2(r.get_center().x, r.end.y + 10), g[2], Palette.TEXT_DIM, 1)
		x = r.end.x + 6.0


## Top-right: grid minimap of visited rooms and the current area's name.
func _draw_minimap(c: Control) -> void:
	var frame := Rect2(506, 6, 128, 64)
	c.draw_rect(frame, Color(0.02, 0.03, 0.03, 0.8))
	var gx := frame.position.x + 4
	while gx < frame.end.x:
		c.draw_line(Vector2(gx, frame.position.y + 1), Vector2(gx, frame.end.y - 1), Color(Palette.GOLD, 0.08), 1.0)
		gx += 8
	var gy := frame.position.y + 4
	while gy < frame.end.y:
		c.draw_line(Vector2(frame.position.x + 1, gy), Vector2(frame.end.x - 1, gy), Color(Palette.GOLD, 0.08), 1.0)
		gy += 8
	c.draw_rect(frame, Palette.GOLD, false, 1.0)

	# Only the current wing's rooms: each wing has its own "map" grid, in screens of
	# 40 x 23 tiles, and the frame fits the whole wing.
	var rooms: Dictionary = RoomsData.ROOMS
	var area := RoomsData.area_of(rooms.get(GameState.current_room, {}))
	var span := Rect2()
	var placed := {}
	for id in rooms:
		var info: Dictionary = rooms[id]
		if RoomsData.area_of(info) != area:
			continue
		var layout: Array = info["layout"]
		var m: Array = info["map"]
		var r := Rect2(float(m[0]), float(m[1]), String(layout[0]).length() / 40.0, layout.size() / 23.0)
		span = r if placed.is_empty() else span.merge(r)
		placed[id] = r
	var cell := Vector2((frame.size.x - 16) / maxf(span.size.x, 1.0), minf(14.0, (frame.size.y - 12) / maxf(span.size.y, 1.0)))
	var origin := (frame.get_center() - span.get_center() * cell).round()
	for id in placed:
		if not GameState.visited_rooms.has(id):
			continue
		var m: Rect2 = placed[id]
		var r := Rect2((origin + m.position * cell).round(), (m.size * cell).round() - Vector2(2, 0))
		var current: bool = id == GameState.current_room
		c.draw_rect(r, Color(Palette.GOLD, 0.35 if current else 0.12))
		c.draw_rect(r, Palette.GOLD if current else Color(Palette.GOLD, 0.55), false, 1.0)
		if current and player and player.room:
			var rel := (player.global_position / player.room.pixel_size()).clamp(Vector2.ZERO, Vector2.ONE)
			var dot := (r.position + rel * r.size).round()
			var pulse := 1.0 + (1.0 if fmod(_t, 0.8) < 0.4 else 0.0)
			c.draw_rect(Rect2(dot - Vector2(1, 1), Vector2(3, 3)), Palette.GOLD_HOT)
			c.draw_rect(Rect2(dot - Vector2(3, 3) - Vector2.ONE * pulse, Vector2(7, 7) + Vector2.ONE * pulse * 2.0), Color(Palette.GOLD_HOT, 0.8), false, 1.0)
	var here: Dictionary = rooms.get(GameState.current_room, {})
	_ptext(c, Vector2(frame.end.x, frame.end.y + 12), RoomsData.area_of(here) + " - " + String(here.get("name", "")), Palette.TEXT, 2)


## Bottom: fragments on the left, the interaction prompt in the middle, help hint.
## Bottom centre, above the prompts: the boss's name and health while it fights.
## Red, not gold: gold on the HUD is Elia's.
func _draw_boss(c: Control) -> void:
	var boss := get_tree().get_first_node_in_group("boss")
	if _dialog_open or boss == null or not boss.boss_active():
		_boss_shown = 1.0
		_boss_hp = -1
		return
	var k := clampf(float(boss.hp) / boss.HP, 0.0, 1.0)
	if _boss_hp >= 0 and boss.hp < _boss_hp:
		_boss_hit = 0.2
	_boss_hp = boss.hp
	_boss_hit = maxf(_boss_hit - get_process_delta_time(), 0.0)
	_boss_shown = lerpf(_boss_shown, k, minf(get_process_delta_time() * 6.0, 1.0))
	var bar := Rect2(200, 322, 240, 7)
	_ptext(c, Vector2(320, 318), boss.TITLE, Palette.TEXT, 1)
	c.draw_rect(bar.grow(1.0), Color(0, 0, 0, 0.8))
	c.draw_rect(bar.grow(1.0), Palette.HOSTILE.darkened(0.4), false, 1.0)
	# The lost part trails off behind the real health, so each blow reads.
	c.draw_rect(Rect2(bar.position, Vector2(bar.size.x * _boss_shown, bar.size.y)), Color(Palette.TEXT, 0.5))
	var col := Palette.HOSTILE
	if boss._angry:
		col = col.lerp(Palette.TEXT, 0.25 + 0.25 * sin(_t * 6.0))
	if _boss_hit > 0.0:
		col = Palette.TEXT
	c.draw_rect(Rect2(bar.position, Vector2(bar.size.x * k, bar.size.y)), col)
	c.draw_line(Vector2(bar.position.x + bar.size.x * 0.5, bar.position.y), Vector2(bar.position.x + bar.size.x * 0.5, bar.end.y), Color(0, 0, 0, 0.9), 1.0)


func _draw_bottom(c: Control) -> void:
	if _dialog_open:
		return
	if not _icon(c, "ui_fragment", Rect2(6, 332, 18, 20)):
		var f := Vector2(14, 342)
		c.draw_colored_polygon(PackedVector2Array([f + Vector2(0, -6), f + Vector2(4, 0), f + Vector2(0, 6), f + Vector2(-4, 0)]), Palette.AMBER)
	var n := _ptext(c, Vector2(28, 348), str(GameState.fragments), Palette.GOLD)
	_ptext(c, Vector2(34 + n, 348), "Frammenti", Palette.TEXT)
	if GameState.can_repair():
		var a := 0.6 + 0.4 * sin(_t * 4.0)
		_ptext(c, Vector2(28, 336), "[R] Ripara", Color(Palette.GOLD_HOT, a))

	if player and player.interactable and not player.dead:
		var txt := "[E] " + player.interactable.prompt_text
		var w := Fonts.pixel().get_string_size(txt.to_upper(), HORIZONTAL_ALIGNMENT_LEFT, -1, Fonts.PIXEL_SIZE).x
		c.draw_rect(Rect2(320 - w * 0.5 - 6, 337, w + 12, 15), Color(0, 0, 0, 0.6))
		_ptext(c, Vector2(320, 348), txt, Palette.GOLD_HOT, 1)

	_ptext(c, Vector2(634, 348), "[Esc] Pausa   [F1] Aiuto", Color(Palette.TEXT_DIM, 0.7), 2)


