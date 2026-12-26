class_name Hud
extends CanvasLayer
## HUD: Integrity shards with the fragments that mend them, Overclock bar, grafts,
## room minimap, contextual prompts, toasts, dialogue box (pauses the game) and fades.

signal dialogue_closed

const SPEAKERS := {
	"FIRMWARE": ["FIRMWARE", Palette.FIRMWARE],
	"ECO": ["ECO", Palette.ECO],
	"DOC": ["CARTELLA CLINICA", Palette.TEXT_DIM],
	"SISTEMA": ["SISTEMA", Palette.TEXT],
	"VALLI": ["DOTT.SSA VALLI", Palette.TEXT],
	"VOCE": ["VOCE REGISTRATA", Palette.TEXT],  # Valli, before she calls
	"MESSAGGIO": ["MESSAGGIO", Palette.ECO],  # Nora, before ECO knows her voice
	"NORA": ["NORA", Palette.ECO],
	"ELIA": ["ELIA", Palette.GOLD_HOT],
	"MORETTI": ["MORETTI", Palette.HOSTILE],
	"C4": ["C4", Color("a9b18a")],  # Brando, before he gives his name
	"BRANDO": ["BRANDO", Color("a9b18a")],  # his harness's olive drab
	"SICUREZZA": ["SICUREZZA", Palette.TEXT_DIM],
}
const OUTLINE := Color(0.03, 0.04, 0.04)  ## round the HUD's text, so it reads on any plate
const SHARD := Vector2(18, 9)  ## one Integrity point
const SEAM := 2.0  ## between two shards
## The seam's shift, row by row: a crack, not a straight cut.
const CRACK := [2, 2, 1, 0, 0, 1, 0, -1, -1]
## The gold left in a missing shard's place, its row at each column: what charges the blows.
const VEIN := [4, 4, 3, 3, 4, 5, 5, 6, 5, 4, 4, 3, 2, 3, 4, 4, 5, 4]
## The graft slots, in the order the grafts are met: ability, icon, action, brightness (the
## glove and the fist are painted in black rubber: lifted to read on the dark slot).
const GRAFTS := [["dash", "ui_dash", "dash", 1.0], ["grapple", "ui_grapple", "grapple", 1.0],
	["resin", "ui_resin", "resin", 1.0], ["glove", "ui_glove", "", 2.4],
	["tuner", "ui_tuner", "parry", 1.0], ["trench", "ui_trench", "attack", 2.4]]
## The dialogue box hangs from here, just under Elia's feet when he stands on a room's
## floor; it holds two rows of text and grows upwards for a longer line.
const DIALOG_BOTTOM := 354.0
const DIALOG_ROWS := 2
const DIALOG_TEXT_TOP := 19.0
## The Reparto Bianco's bleach over the whole HUD (GameState.gold_suppressed).
const CLINICAL_SHADER := preload("res://shaders/hud_clinical.gdshader")
const VOICE_STEP := 6  ## characters typed per syllable of FIRMWARE
## When a line's picture goes off, back on, off again, s: its last state stays.
const CARD_FLICKER := [0.9, 1.0, 1.35, 1.45, 1.8]
const GOLD_FADE := 0.6  ## s for the gold to leave the HUD or come back

var player: Player
var root: Control
var fade: ColorRect
var wait_label: Label  ## why the screen stays black, when it does
var name_label: Label
var tip_label: Label
var toast_label: Label
var dialog_box: Panel
var card: TextureRect  ## a line's full-screen picture, under the dialogue box
var speaker_label: Label
var text_label: Label

var _font: Font
var _id := ""  ## the open dialogue
var _lines: Array = []
var _line_i := 0
var _dialog_open := false
var _queue: Array[String] = []  ## asked for while another was open: they follow it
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
var _look := -1  ## the keys the texts were written with (Keys.look)
var _name_tween: Tween
var _tip_held := false  ## a dialogue has paused _name_tween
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
	tip_label = _label(Fonts.BODY, Palette.TEXT, Vector2(0, 120), Vector2(640, 14))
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
	box.shadow_color = Color(0, 0, 0, 0.5)
	box.shadow_size = 6
	dialog_box.add_theme_stylebox_override("panel", box)
	dialog_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	dialog_box.visible = false
	dialog_box.draw.connect(_draw_next_mark)
	add_child(dialog_box)
	speaker_label = _label(Fonts.BODY, Palette.FIRMWARE, Vector2(14, 5), Vector2(400, 12), dialog_box)
	speaker_label.add_theme_font_override("font", Fonts.mono())
	text_label = _label(Fonts.BODY, Palette.TEXT, Vector2(14, DIALOG_TEXT_TOP), Vector2(532, 12), dialog_box)
	text_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	# Wrapped whole before it is typed: its rows are known and no word jumps to the next.
	text_label.visible_characters_behavior = TextServer.VC_CHARS_AFTER_SHAPING

	fade = ColorRect.new()
	fade.color = Color(0, 0, 0, 1)
	fade.set_anchors_preset(Control.PRESET_FULL_RECT)
	fade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(fade)
	wait_label = _label(Fonts.BODY, Palette.GOLD_HOT, Vector2(0, 172), Vector2(640, 14))  # over the black
	wait_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	for l: Label in [tip_label, toast_label]:
		l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_fit_texts()

	GameState.toast_requested.connect(toast)
	GameState.dialogue_requested.connect(open_dialogue)
	GameState.ability_unlocked.connect(func(_id: String) -> void: root.queue_redraw())
	_clinical.shader = CLINICAL_SHADER
	for n in [root, name_label, tip_label, toast_label, dialog_box]:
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


## Everything there is to read, at the size of the device in use (Fonts.reading).
func _fit_texts() -> void:
	var px := Fonts.reading()
	for l: Label in [tip_label, toast_label, wait_label, speaker_label, text_label]:
		l.add_theme_font_size_override("font_size", px)
	var k := px / float(Fonts.BODY)
	for l: Label in [tip_label, toast_label]:
		l.size = Vector2(640, 14 * k)
	toast_label.position.y = 142 if k == 1.0 else 176  # under two rows of the tip
	dialog_box.position.x = 40 if k == 1.0 else 16
	dialog_box.size.x = 640 - dialog_box.position.x * 2.0
	text_label.position.y = DIALOG_TEXT_TOP * k
	text_label.size.x = dialog_box.size.x - 28
	_fit_dialogue()


## The box is as tall as its line, at least DIALOG_ROWS.
func _fit_dialogue() -> void:
	var rows := maxi(text_label.get_line_count(), DIALOG_ROWS)
	dialog_box.size.y = text_label.position.y + rows * (text_label.get_line_height() + text_label.get_theme_constant("line_spacing"))
	dialog_box.position.y = DIALOG_BOTTOM - dialog_box.size.y


## A text with its keys; they follow the player from one device to the other.
func _write(l: Label, text: String) -> void:
	l.set_meta("text", text)
	l.text = Keys.fill(text)


func _process(delta: float) -> void:
	_t += delta
	if _look != Keys.look():
		_look = Keys.look()
		for l: Label in [tip_label, toast_label, text_label]:
			_write(l, l.get_meta("text", ""))
		_fit_texts()
	_oc_shown = lerpf(_oc_shown, GameState.overclock, minf(delta * 10.0, 1.0))
	if _dialog_open:
		_update_dialogue(delta)
		dialog_box.queue_redraw()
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
	_write(tip_label, tip)
	if _name_tween:
		_name_tween.kill()
	_tip_held = false
	_name_tween = create_tween()
	_name_tween.tween_property(name_label, "modulate:a", 1.0, 0.4)
	_name_tween.parallel().tween_property(tip_label, "modulate:a", 1.0 if tip != "" else 0.0, 0.4)
	_name_tween.tween_interval(2.0 if tip == "" else 5.0)
	_name_tween.tween_property(name_label, "modulate:a", 0.0, 0.8)
	_name_tween.parallel().tween_property(tip_label, "modulate:a", 0.0, 0.8)


func toast(text: String) -> void:
	_write(toast_label, text)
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
	if _dialog_open:
		_queue.append(id)
		return
	_id = id
	_lines = RoomsData.DIALOGUES[id]
	_line_i = 0
	_dialog_open = true
	if _name_tween and _name_tween.is_running() and tip_label.text != "":
		_name_tween.pause()  # the room's tip waits for the lines to end
		_tip_held = true
	_open_frame = Engine.get_process_frames()
	dialog_box.visible = true
	get_tree().paused = true
	_show_line()


func _show_line() -> void:
	GameState.line_shown.emit(_id, _line_i)
	var line: Array = _lines[_line_i]
	var sp: Array = SPEAKERS.get(String(line[0]), [String(line[0]), Palette.TEXT])
	speaker_label.text = String(sp[0])
	speaker_label.add_theme_color_override("font_color", sp[1])
	var machine := String(line[0]) in ["FIRMWARE", "SISTEMA", "DOC"]
	text_label.add_theme_font_override("font", Fonts.mono() if machine else Fonts.body())
	_write(text_label, String(line[1]))
	text_label.visible_characters = 0
	_chars = 0.0
	_fit_dialogue()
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
			or Input.is_action_just_pressed("attack") or Input.is_action_just_pressed("ui_tap"):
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
	card.visible = false
	if not _queue.is_empty():
		open_dialogue(_queue.pop_front())
		return
	dialog_box.visible = false
	if _tip_held:
		_tip_held = false
		_name_tween.play()
	get_tree().paused = false
	GameState.lock_input(0.15)
	dialogue_closed.emit()


# --- Drawing --------------------------------------------------------------------

func _draw_hud() -> void:
	if GameState.hushed:
		return
	var c := root
	_draw_status(c)
	MapView.draw_mini(c, player, _t)
	_draw_bottom(c)
	_draw_boss(c)


## The line is all typed: a mark in the box's corner asks for the key.
func _draw_next_mark() -> void:
	if text_label.visible_characters < text_label.get_total_character_count():
		return
	var at := dialog_box.size - Vector2(14, 10.0 if fmod(_t, 0.8) < 0.4 else 11.0)
	for row in 3:
		dialog_box.draw_rect(Rect2(at + Vector2(row, row), Vector2(5 - row * 2, 1)), Palette.GOLD)


## Outlined pixel-font text; `align` 0 left, 1 centre, 2 right of `pos.x`.
static func _ptext(c: Control, pos: Vector2, text: String, color: Color, align := 0, size := Fonts.PIXEL_SIZE) -> float:
	var f := Fonts.pixel()
	text = text.to_upper()
	var w := f.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, size).x
	var at := Vector2(roundf(pos.x - (w * 0.5 if align == 1 else (w if align == 2 else 0.0))), pos.y)
	for dy in [-1, 0, 1]:
		for dx in [-1, 0, 1]:
			if dx != 0 or dy != 0:
				c.draw_string(f, at + Vector2(dx, dy), text, HORIZONTAL_ALIGNMENT_LEFT, -1, size, OUTLINE)
	c.draw_string(f, at, text, HORIZONTAL_ALIGNMENT_LEFT, -1, size, color)
	return w


## A gold-trimmed square slot, the frame used by the ability icons.
func _slot(c: Control, r: Rect2, lit: bool, hot := false) -> void:
	c.draw_rect(r, Color(0.03, 0.04, 0.04, 0.85))
	var edge := Palette.GOLD_HOT if hot else (Palette.GOLD if lit else Palette.CONCRETE_EDGE.lightened(0.2))
	c.draw_rect(r, edge, false, 1.0)
	c.draw_rect(r.grow(-2.0), Color(edge, 0.25), false, 1.0)


static func _icon(c: Control, name: String, r: Rect2, modulate := Color.WHITE) -> bool:
	var t := Art.tex(name)
	if not t:
		return false
	var k := minf(r.size.x / t.get_width(), r.size.y / t.get_height())
	var size := Vector2(t.get_size()) * k
	c.draw_texture_rect(t, Rect2(r.get_center() - size * 0.5, size), false, modulate)
	return true



## Top-left: the brain, then Integrity, the Overclock and the grafts, one row each.
func _draw_status(c: Control) -> void:
	var low := GameState.integrity <= 1
	var alarm := 0.5 + 0.5 * sin(_t * 8.0) if low else 0.0
	if not _icon(c, "ui_brain", Rect2(6, 4, 38, 34), Color.WHITE.lerp(Palette.HOSTILE, alarm)):
		c.draw_circle(Vector2(25, 20), 14.0, Palette.SKIN.darkened(0.3))
	_draw_integrity(c, Vector2(50, 6), alarm)
	_draw_overclock(c, Vector2(50, 23))
	_draw_grafts(c, Vector2(50, 37))


## A shard for each Integrity point: a blow takes one, a repair welds one back. The
## fragments that pay for it sit beside them.
func _draw_integrity(c: Control, at: Vector2, alarm: float) -> void:
	var n := GameState.max_integrity
	var bar := Rect2(at, Vector2(n * (SHARD.x + SEAM) - SEAM + 6, SHARD.y + 4))
	c.draw_rect(bar, Color(OUTLINE, 0.85))
	c.draw_rect(bar, Palette.GOLD, false, 1.0)
	for i in n:
		for row in int(SHARD.y):
			var left: int = 0 if i == 0 else CRACK[row]
			var right: int = 0 if i == n - 1 else CRACK[row]
			var col := Color(Palette.CONCRETE_EDGE, 0.9)
			if i < GameState.integrity:
				col = Palette.GOLD_HOT if row < 2 else (Palette.GOLD if row < SHARD.y - 2 else Palette.AMBER)
				col = col.lerp(Palette.HOSTILE, alarm * 0.9)
			c.draw_rect(Rect2(bar.position + Vector2(3 + i * (SHARD.x + SEAM) + left, 2 + row),
				Vector2(SHARD.x + right - left, 1)), col)
		if i >= GameState.integrity:
			for x in VEIN.size():  # current runs along it, still in the Overdrive
				var lit := not GameState.overdrive and posmod(x + i * VEIN.size() - int(_t * 30.0), 24) < 5
				c.draw_rect(Rect2(bar.position + Vector2(3 + i * (SHARD.x + SEAM) + x, 2 + VEIN[x]), Vector2.ONE),
					Palette.GOLD_HOT if lit else Color(Palette.GOLD, 0.45))
	var x := bar.end.x + 7
	x += _ptext(c, Vector2(x, at.y + 10), "Integrità", Palette.TEXT) + 10
	if not _icon(c, "ui_fragment", Rect2(x, at.y + 2, 7, 9)):
		c.draw_rect(Rect2(x + 1, at.y + 3, 5, 7), Palette.AMBER)
	x += 11
	x += _ptext(c, Vector2(x, at.y + (12 if Keys.touch else 10)), str(GameState.fragments), Palette.GOLD, 0, Fonts.reading()) + 8
	if GameState.can_repair() and not Keys.touch:  # there the button itself appears
		_ptext(c, Vector2(x, at.y + 10), "%s Ripara" % Keys.tag("repair"), Palette.GOLD_HOT)


## The Overclock, a pixel for each point: what the Overdrive burns and the resin costs.
## The notch is where the Overdrive can start; below it the bar is dull.
func _draw_overclock(c: Control, at: Vector2) -> void:
	var bar := Rect2(at, Vector2(GameState.MAX_OVERCLOCK + 4, 9))
	c.draw_rect(bar, Color(OUTLINE, 0.85))
	c.draw_rect(bar, Palette.AMBER, false, 1.0)
	var fill := Rect2(at + Vector2(2, 2), Vector2(roundf(_oc_shown), 5))
	var col := Palette.AMBER if GameState.overclock >= GameState.OVERDRIVE_MIN else Palette.AMBER.darkened(0.4)
	if GameState.overdrive:
		col = Palette.GOLD_HOT if fmod(_t, 0.25) < 0.15 else Palette.GOLD
	c.draw_rect(fill, col)
	c.draw_rect(Rect2(fill.position, Vector2(fill.size.x, 1)), col.lightened(0.35))
	var gained := roundf(GameState.overclock) - fill.size.x
	if gained > 0.0:  # what a blow just gave, hot until the bar catches up
		c.draw_rect(Rect2(fill.end - Vector2(0, fill.size.y), Vector2(gained, fill.size.y)), Palette.GOLD_HOT)
	c.draw_rect(Rect2(at + Vector2(2 + GameState.OVERDRIVE_MIN, 0), Vector2(1, bar.size.y)), Palette.TEXT)
	_ptext(c, Vector2(bar.end.x + 7, at.y + 8), "Overclock", Palette.TEXT)


## The Overdrive, there from the start, then the grafts Elia owns. A slot is lit while
## its graft can be used and hot while it is at work.
func _draw_grafts(c: Control, at: Vector2) -> void:
	var overdrive_ready := GameState.overclock >= GameState.OVERDRIVE_MIN and not GameState.overdrive_stamped
	_draw_graft(c, at, "ui_overdrive", "overdrive", 1.0, overdrive_ready or GameState.overdrive,
		GameState.overdrive and fmod(_t, 0.25) < 0.15)
	for g: Array in GRAFTS:
		if not GameState.has_ability(g[0]):
			continue
		at.x += 28
		var lit := true
		match g[0]:
			"resin":
				lit = GameState.overclock >= Player.RESIN_COST
			"glove":
				lit = player == null or player.glove_cd <= 0.0
		_draw_graft(c, at, g[1], g[2], g[3], lit, g[0] == "trench" and player != null and player.trench_t > 0.0)


func _draw_graft(c: Control, at: Vector2, icon: String, action: String, gain: float, lit: bool, hot: bool) -> void:
	var r := Rect2(at, Vector2(22, 22))
	_slot(c, r, lit, hot)
	var k := gain if lit else gain * 0.4
	if not _icon(c, icon, r.grow(-3.0), Color(k, k, k)):
		c.draw_rect(r.grow(-7.0), Palette.GOLD if lit else Palette.TEXT_DIM)
	if action != "" and not Keys.touch:
		_ptext(c, Vector2(r.get_center().x, r.end.y + 10), Keys.cap(action), Palette.TEXT, 1)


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


## A key and what it does, bottom middle. For a finger it is large, in two rows if need be,
## between the buttons (TouchPad.PROMPT, which can be tapped).
static func draw_prompt(c: Control, txt: String) -> void:
	var f := Fonts.pixel()
	var px := Fonts.reading()
	var rows := [txt.to_upper()]
	if Keys.touch and f.get_string_size(rows[0], HORIZONTAL_ALIGNMENT_LEFT, -1, px).x > TouchPad.PROMPT.size.x:
		var words := txt.to_upper().split(" ")
		var best := INF
		for i in range(1, words.size()):  # where the two halves are most alike
			var two := [" ".join(words.slice(0, i)), " ".join(words.slice(i))]
			var wide := maxf(_wide(two[0], px), _wide(two[1], px))
			if wide < best:
				best = wide
				rows = two
	var w := 0.0
	for row: String in rows:
		w = maxf(w, _wide(row, px))
	var x := TouchPad.PROMPT.get_center().x if Keys.touch else 320.0
	var high := 2.0 * px if Keys.touch else 15.0
	if Keys.touch and rows.size() == 1:
		high = px + 4.0
	c.draw_rect(Rect2(x - w * 0.5 - 6, 352 - high, w + 12, high), Color(0, 0, 0, 0.6))
	for i in rows.size():
		_ptext(c, Vector2(x, 348 - (rows.size() - 1 - i) * px), rows[i], Palette.GOLD_HOT, 1, px)


static func _wide(text: String, px: int) -> float:
	return Fonts.pixel().get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, px).x


## Bottom: the interaction prompt in the middle; the keys for pause and help until Elia
## leaves his first room.
func _draw_bottom(c: Control) -> void:
	if _dialog_open:
		return
	if player and player.interactable and not player.dead:
		var what: String = player.interactable.prompt_text
		draw_prompt(c, what if Keys.touch else "%s %s" % [Keys.tag("interact"), what])  # the button itself appears

	if GameState.visited_rooms.size() <= 1 and not Keys.touch:
		_ptext(c, Vector2(634, 348), "%s Pausa   %s Aiuto" % [Keys.tag("pause"), Keys.tag("help")], Palette.TEXT, 2)


