class_name Ending
extends CanvasLayer
## The end of the game, started by Valli's last offer on Moretti's intercom (docs/script.md, «Scelta
## finale» and «Finali»): final_choice, the two answers, the past (PastCards), the ending's lines, its
## two painted cards (`_out`, then home) with their lines, the thanks until a key, then the credits
## until another. Main then goes back to the title; the save stays just before the choice.
## It sits under the HUD, whose dialogue box and fades it uses.

signal finished

const VIEW := Vector2(640, 360)
const GOLD_MEMORIES := 12  ## ECO's memories needed to keep the cracks and stay whole
const REPAIRED := "first_repair"  ## story beat of the first gold weld on himself
const MASH := 0.6  ## s before an answer counts, so skipping lines cannot give one

var hud: Hud
var id := ""  ## the ending reached
var menu: MenuList
var _thanked := false  ## the thanks are up: a key goes on to the credits


## Which ending an answer leads to.
static func pick(keep_cracks: bool) -> String:
	if not keep_cracks:
		return "ending_white"
	if not GameState.memories_read.has(REPAIRED):
		return "ending_crack"
	return "ending_gold" if GameState.memories.size() >= GOLD_MEMORIES else "ending_white"


func _ready() -> void:
	layer = 9
	process_mode = Node.PROCESS_MODE_ALWAYS
	_run()


func _run() -> void:
	await _say("final_choice")
	var keep := await _choose()
	id = pick(keep)
	Sfx.set_ending("music_" + id)
	if id == "ending_white":
		GameState.gold_suppressed = true  # the gold leaves him
		if keep:  # he chose the cracks, but too little of him is left to hold them
			await _say("ending_faded")
	if id == "ending_crack":
		GameState.integrity = 0
		GameState.integrity_changed.emit()
		Sfx.play("wall_break")
	await _remember()
	await _say(id)
	await _show_card(id + "_out", id + "_out")
	await _show_card(id, id + "_card")
	await _wait(1.0)
	await _show_thanks()
	_thanked = true


## The past goes by, then the room is there again.
func _remember() -> void:
	await hud.fade_to(1.0, 0.8)
	hud.set_overlaid(true)
	var past := PastCards.new()
	past.ending = id
	add_child(past)
	hud.fade_to(0.0, 0.3)
	await past.done
	await hud.fade_to(1.0, 0.4)
	past.queue_free()
	hud.set_overlaid(false)
	await hud.fade_to(0.0, 0.8)


func _process(_delta: float) -> void:
	if _thanked and MenuList._just(["ui_accept", "jump", "interact", "attack", "ui_tap"]):
		_thanked = false
		var credits := Credits.new()
		credits.done.connect(finished.emit)
		add_child(credits)


## Plays a dialogue to its end. The game stays paused after it.
func _say(dialogue: String) -> void:
	GameState.request_dialogue(dialogue)
	await hud.dialogue_closed
	get_tree().paused = true


func _wait(time: float) -> void:
	await get_tree().create_timer(time).timeout


## True to keep the cracks, false for the ripristino.
func _choose() -> bool:
	var shade := ColorRect.new()
	shade.color = Color(0, 0, 0, 0.6)
	shade.size = VIEW
	add_child(shade)
	menu = MenuList.new()
	menu.align = HORIZONTAL_ALIGNMENT_CENTER
	menu.position = Vector2(320, 172)
	if Keys.touch:
		menu.times = 2
		menu.step = 26.0
	menu.active = false
	add_child(menu)
	menu.set_items([{"id": "white", "label": "Ripristino"}, {"id": "keep", "label": "Tenere le crepe"}])
	await _wait(MASH)
	menu.active = true
	var answer: Array = await menu.chosen
	while answer[1] != 0:  # left / right choose nothing here
		answer = await menu.chosen
	Sfx.play("blip", 0.0)
	menu.queue_free()
	shade.queue_free()
	return answer[0] == "keep"


## A painted card fades in over the last thing seen (black alone if it is missing), then its lines.
func _show_card(card: String, lines: String) -> void:
	await hud.fade_to(1.0, 1.2)
	hud.set_overlaid(true)
	var black := ColorRect.new()
	black.color = Color.BLACK
	black.size = VIEW
	add_child(black)
	var picture := TextureRect.new()
	picture.texture = Art.tex(card)
	picture.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	picture.size = VIEW
	add_child(picture)
	await hud.fade_to(0.0, 2.0)
	await _wait(1.0)
	await _say(lines)


## The last line over the card. It never says which ending this is.
func _show_thanks() -> void:
	var box := Control.new()
	box.modulate.a = 0.0
	add_child(box)
	var band := ColorRect.new()
	band.color = Color(0, 0, 0, 0.7)
	band.position = Vector2(0, 334 if Fonts.reading() == Fonts.BODY else 328)
	band.size = Vector2(VIEW.x, VIEW.y - band.position.y)
	box.add_child(band)
	var l := Label.new()
	l.text = "Grazie per aver giocato.  ·  %s Crediti" % Keys.go()
	l.add_theme_font_override("font", Fonts.body())
	l.add_theme_font_size_override("font_size", Fonts.reading())
	l.add_theme_color_override("font_color", Palette.TEXT)
	l.position = Vector2(0, 341 if Fonts.reading() == Fonts.BODY else 332)
	l.size.x = VIEW.x
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	box.add_child(l)
	var tw := create_tween()
	tw.tween_property(box, "modulate:a", 1.0, 1.0)
	await tw.finished
