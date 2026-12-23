class_name ControlsPage
## The pause menu's Comandi page: the keys on the left of each action, for the device in
## use (Keys), in groups. A graft's row appears once Elia owns it, and nothing on the
## page says that others exist.

## Each group: its title, then its rows: [actions, what to do with the key, text, graft].
const LEFT := [
	["Movimento", [["move_left", "move_right"], "", "Muovi", ""],
		[["jump"], "", "Salta", ""],
		[["jump"], "giù +", "Scendi dalle passerelle", ""],
		[["interact"], "", "Interagisci", ""]],
	["Combattimento", [["attack"], "", "Attacca", ""],
		[["attack"], "in aria, giù +", "Rimbalza sui nemici", ""],
		[["overdrive"], "", "Neural Overdrive", ""],
		[["repair"], "tieni", "Ripara con 10 frammenti", ""]],
]
const RIGHT := [
	["Innesti", [["dash"], "", "Scatto dorato", "dash"],
		[["grapple"], "tieni", "Filo d'oro, vicino a un anello", "grapple"],
		[["resin"], "", "Pistola a resina, usa overclock", "resin"],
		[["attack"], "tieni e lascia", "Osteotomo, colpo forte", "chisel"],
		[["parry"], "", "Parata dei coni di luce", "tuner"],
		[["attack"], "nello scatto", "Contrattacco", "trench"]],
	["Sistema", [["pause"], "", "Pausa, con mappa e memorie", ""],
		[["map"], "", "Mappa", ""],
		[["help"], "", "Comandi", ""]],
]
const TOP := 92.0
const STEP := 18.0
const GROUP_GAP := 10.0
const COLUMNS := [152.0, 448.0]  ## where the keys end and the texts begin, x
const GAP := 8.0
const CAP_HEIGHT := 13.0


static func draw(c: Control) -> void:
	for side in 2:
		var x: float = COLUMNS[side]
		var y := TOP
		for group: Array in groups([LEFT, RIGHT][side]):
			_text(c, Vector2(x + GAP, y), group[0], Palette.GOLD)
			y += STEP
			for row: Array in group.slice(1):
				_draw_keys(c, Vector2(x, y), row)
				_text(c, Vector2(x + GAP, y), row[2], Palette.TEXT)
				y += STEP
			y += GROUP_GAP


## The groups as they show now: only owned grafts, only keys this device has, no
## empty group.
static func groups(all: Array) -> Array:
	var out := []
	for group: Array in all:
		var rows := group.slice(1).filter(func(row: Array) -> bool:
			return (row[3] == "" or GameState.has_ability(row[3])) and not Keys.caps(row[0]).is_empty())
		if not rows.is_empty():
			out.append([group[0]] + rows)
	return out


## A row's keys, each in its own little frame, and the words before them; they end at `at.x`.
static func _draw_keys(c: Control, at: Vector2, row: Array) -> void:
	var caps := Keys.caps(row[0])
	caps.reverse()
	var x := at.x
	for key in caps:
		var w := _width(key) + 8
		var r := Rect2(x - w, at.y - 10, w, CAP_HEIGHT)
		c.draw_rect(r, Hud.OUTLINE)
		c.draw_rect(r, Palette.GOLD, false, 1.0)
		_text(c, Vector2(r.position.x + 4, at.y), key, Palette.GOLD_HOT)
		x = r.position.x - 3
	_text(c, Vector2(x - _width(row[1]) - 2, at.y), row[1], Palette.TEXT)


static func _text(c: Control, at: Vector2, text: String, color: Color) -> void:
	c.draw_string(Fonts.body(), at.round(), text, HORIZONTAL_ALIGNMENT_LEFT, -1, Fonts.BODY, color)


static func _width(text: String) -> float:
	return Fonts.body().get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, Fonts.BODY).x
