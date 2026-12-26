class_name PastCards
extends Control
## What Elia remembers when he has chosen, before his ending speaks: six pictures, from the cup Nora
## gave him to the collapse, with a line of ECO's under each (docs/script.md, «Il passato»).
##   Oro: every picture is in shards; they meet and gold runs along the breaks. In the end the six
##        pictures are shards themselves, of one piece.
##   Bianco: no breaks. The people go from each picture, then its colours, until only white is left.
##   Crepa: the shards never meet, and in the end they fall.
## A key goes on to the next picture, pause skips them all. `done` when it is over.

signal done

const VIEW := Vector2(640, 360)
const DEAF := 0.5  ## s before a key counts: the one that answered is still down
## Each picture: its name, its shards' centres (a break never crosses a face), and the point of it
## that its own shard shows in the last one.
const CARDS := [
	["shop", [Vector2(262, 175), Vector2(372, 178), Vector2(90, 110), Vector2(120, 300), Vector2(490, 70), Vector2(560, 250), Vector2(330, 335)], Vector2(316, 200)],
	["signatures", [Vector2(210, 160), Vector2(500, 150), Vector2(70, 80), Vector2(350, 40), Vector2(345, 280), Vector2(100, 320), Vector2(610, 300)], Vector2(210, 170)],
	["sluice", [Vector2(405, 130), Vector2(130, 110), Vector2(590, 90), Vector2(215, -20), Vector2(190, 300), Vector2(610, 300)], Vector2(410, 110)],
	["cup", [Vector2(312, 165), Vector2(500, 115), Vector2(60, 280), Vector2(120, 90), Vector2(330, 20), Vector2(300, 335), Vector2(550, 300)], Vector2(316, 200)],
	["tanks", [Vector2(195, 175), Vector2(455, 175), Vector2(10, 50), Vector2(10, 310), Vector2(630, 40), Vector2(630, 320), Vector2(325, 400)], Vector2(440, 150)],
	["collapse", [Vector2(265, 245), Vector2(180, 205), Vector2(40, 150), Vector2(370, 100), Vector2(560, 170), Vector2(420, 320), Vector2(170, 25)], Vector2(225, 222)],
]
const WHOLE := [Vector2(105, 85), Vector2(325, 70), Vector2(540, 95), Vector2(95, 265), Vector2(315, 285), Vector2(535, 275)]
## Timeline of a picture, s.
const IN := 1.3  ## the shards meet
const RUN := 1.0  ## the gold runs
const GO_AT := 3.4  ## Bianco: the people go
const GO := 1.6
const PALE_AT := 4.6  ## and the colours
const LONG := 6.2
const OUT := 0.5  ## at the end of LONG
const LAST := {"ending_gold": 5.0, "ending_crack": 3.8}  ## the six together
const APART := 46.0
const LOOSE := 20.0  ## Crepa: as near as the shards get

var ending := "ending_gold"
var _i := -1  ## the picture; CARDS.size(): the six together
var _t := 0.0
var _life := 0.0
var _over := false
var _pieces: Array[TextureRect] = []
var _caption: Label
var _band: ColorRect
var _hint: Label
var _back: ColorRect


func _ready() -> void:
	size = VIEW
	_back = ColorRect.new()
	_back.color = _blank()
	_back.size = VIEW
	add_child(_back)
	_band = ColorRect.new()
	_band.color = Color(0, 0, 0, 0.75)
	_band.position = Vector2(0, 334 if Fonts.reading() == Fonts.BODY else 304)
	_band.size = Vector2(VIEW.x, VIEW.y - _band.position.y)
	add_child(_band)
	_caption = _label(Palette.ECO, HORIZONTAL_ALIGNMENT_CENTER)
	_hint = _label(Palette.TEXT_DIM, HORIZONTAL_ALIGNMENT_RIGHT)
	if Fonts.reading() > Fonts.BODY:  # a row each: large, they would meet
		_caption.position.y = 308
	_next()


func _label(color: Color, align: HorizontalAlignment) -> Label:
	var l := Label.new()
	l.add_theme_font_override("font", Fonts.body())
	l.add_theme_font_size_override("font_size", Fonts.reading())
	l.add_theme_color_override("font_color", color)
	l.position = Vector2(8, 341 if Fonts.reading() == Fonts.BODY else 332)
	l.size.x = VIEW.x - 16
	l.horizontal_alignment = align
	add_child(l)
	return l


func _blank() -> Color:
	return Color("dfe6e2") if ending == "ending_white" else Color("07090b")


func _piece(card: String) -> ShaderMaterial:
	var r := TextureRect.new()
	r.texture = Art.tex("past_" + card)
	r.size = VIEW
	r.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	r.material = ShaderMaterial.new()
	r.material.shader = preload("res://shaders/shards.gdshader")
	add_child(r)
	move_child(r, _back.get_index() + 1)
	_pieces.append(r)
	return r.material


func _next() -> void:
	for r in _pieces:
		r.queue_free()
	_pieces.clear()
	_i += 1
	_t = 0.0
	if _i > CARDS.size() or (_i == CARDS.size() and ending == "ending_white"):
		_end()
		return
	if _i == CARDS.size():
		_caption.text = ""
		for k in CARDS.size():
			var m := _piece(CARDS[k][0])
			_break(m, WHOLE)
			m.set_shader_parameter("only", k)
			m.set_shader_parameter("focus", CARDS[k][2])
	else:
		_caption.text = RoomsData.DIALOGUES["past"][_i][1]
		var m := _piece(CARDS[_i][0])
		if ending == "ending_white":
			m.set_shader_parameter("empty", Art.tex("past_%s_empty" % CARDS[_i][0]))
		else:
			_break(m, CARDS[_i][1])
	if ending == "ending_crack":
		Sfx.play("wall_break" if _i == CARDS.size() else "valli_crack", 0.1)
	_show()


func _break(m: ShaderMaterial, points: Array) -> void:
	var all := PackedVector2Array(points)
	var n := all.size()
	all.resize(8)
	m.set_shader_parameter("points", all)
	m.set_shader_parameter("count", n)


func _end() -> void:
	_over = true
	_band.hide()
	_caption.hide()
	_hint.hide()
	done.emit()


func _process(delta: float) -> void:
	if _over:
		return
	var was := _t
	_t += delta
	_life += delta
	var long := _long()
	if _life > DEAF:
		if MenuList._just(["pause", "ui_cancel"]):
			_end()
			return
		if _t < long - OUT and MenuList._just(["ui_accept", "jump", "interact", "attack", "ui_tap"]):
			_t = long - OUT
	if ending == "ending_gold" and was < IN and _t >= IN and _t < long - OUT:
		Sfx.play("repair", 0.05)
	if _t >= long:
		_next()
	else:
		_show()


func _long() -> float:
	return LAST[ending] if _i == CARDS.size() else LONG


func _show() -> void:
	var leave := clampf((_t - _long() + OUT) / OUT, 0.0, 1.0)
	var come := clampf(_t / 0.5, 0.0, 1.0)
	var here := come * (1.0 - leave)
	for r in _pieces:
		var m: ShaderMaterial = r.material
		match ending:
			"ending_white":
				var pale := clampf((_t - PALE_AT) / (LONG - OUT - PALE_AT), 0.0, 1.0)
				m.set_shader_parameter("gone", clampf((_t - GO_AT) / GO, 0.0, 1.0))
				m.set_shader_parameter("grey", pale)
				m.set_shader_parameter("white", maxf(pale * 0.7, 1.0 - here))
			"ending_gold":
				m.set_shader_parameter("apart", APART * pow(1.0 - clampf(_t / IN, 0.0, 1.0), 3.0))
				m.set_shader_parameter("gold", clampf((_t - IN) / RUN, 0.0, 1.0))
				m.set_shader_parameter("light", here)
			_:
				m.set_shader_parameter("apart", LOOSE + (APART - LOOSE) * pow(1.0 - clampf(_t / IN, 0.0, 1.0), 3.0) + _t)
				m.set_shader_parameter("grey", 0.65)
				m.set_shader_parameter("light", here * 0.8)
				if _i == CARDS.size():
					m.set_shader_parameter("fall", 190.0 * pow(maxf(_t - 1.6, 0.0), 2.0))
	_caption.modulate.a = here
	_band.modulate.a = here if _caption.text != "" else 0.0
	_hint.text = "Tocca: Avanti" if Keys.touch else "%s Avanti   %s Salta" % [Keys.tag("interact"), Keys.tag("pause")]
	_hint.modulate.a = here if _i == 0 else 0.0
