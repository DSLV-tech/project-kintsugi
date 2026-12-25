class_name ControlsPage
## The pause menu's Comandi page: the keys on the left of each action, for the device in
## use (Keys), in groups. A graft's row appears once Elia owns it, and nothing on the
## page says that others exist. A row that is one action's alone can be picked, to give it
## another key (KeyBinds).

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
const RESET := "reset"  ## the last choice, there once a key has changed
const RESET_AT := Vector2(456, 342)


## `sel` is the picked action; `waiting`, its new key is being asked for.
static func draw(c: Control, sel := "", waiting := false) -> void:
	for line: Array in lines():
		var at: Vector2 = line[0]
		var row: Array = line[1]
		if row.size() == 1:
			_text(c, at + Vector2(GAP, 0), row[0], Palette.GOLD)
			continue
		var picked: bool = sel != "" and sel == line[2]
		if picked and waiting:
			_text(c, at - Vector2(_width("...") + 6, 0), "...", Palette.GOLD_HOT)
		else:
			_draw_keys(c, at, row)
		_text(c, at + Vector2(GAP, 0), row[2], Palette.GOLD_HOT if picked else Palette.TEXT)
		if picked:
			c.draw_rect(Rect2(at + Vector2(GAP, 3), Vector2(_width(row[2]), 1)), Palette.GOLD)
	if KeyBinds.changed():
		_text(c, RESET_AT, "Tasti di partenza", Palette.GOLD_HOT if sel == RESET else Palette.TEXT_DIM)


## What the page shows, top to bottom, left column first: [where its keys end, a group's
## [title] or a row, the action it lets the player change or ""].
static func lines() -> Array:
	var out := []
	var given := {}
	for side in 2:
		var at := Vector2(COLUMNS[side], TOP)
		for group: Array in groups([LEFT, RIGHT][side]):
			out.append([at, [group[0]], ""])
			at.y += STEP
			for row: Array in group.slice(1):
				var action: String = row[0][0] if row[0].size() == 1 else ""
				if given.has(action) or not KeyBinds.ACTIONS.has(action):
					action = ""
				given[action] = true
				out.append([at, row, action])
				at.y += STEP
			at.y += GROUP_GAP
	return out


## Where each choice is, by action, in the order of the page.
static func choices() -> Dictionary:
	var out := {}
	for line: Array in lines():
		if line[2] != "":
			out[line[2]] = Rect2(line[0] + Vector2(-60, -11), Vector2(60 + GAP + _width(line[1][2]), STEP - 1))
	if KeyBinds.changed():
		out[RESET] = Rect2(RESET_AT + Vector2(-4, -11), Vector2(_width("Tasti di partenza") + 8, STEP - 1))
	return out


## The choice after `from` going `dir`: up and down along the page, round its ends; left
## and right to the nearest in the other column.
static func step(from: String, dir: Vector2) -> String:
	var all := choices()
	var ids := all.keys()
	if not all.has(from):
		return ids[0]
	if dir.y != 0.0:
		return ids[wrapi(ids.find(from) + int(dir.y), 0, ids.size())]
	var best := from
	for id: String in ids:
		var across: float = (all[id].position.x - all[from].position.x) * dir.x
		if across > 100.0 and (best == from or absf(all[id].position.y - all[from].position.y) < absf(all[best].position.y - all[from].position.y)):
			best = id
	return best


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


## A row's keys, each in its own little frame or drawn as a gamepad's button, and the words before them; they end at `at.x`.
static func _draw_keys(c: Control, at: Vector2, row: Array) -> void:
	var caps := Keys.caps(row[0])
	caps.reverse()
	var x := at.x
	for key in caps:
		if Keys.pad:  # a drawn button is its own frame
			x -= _width(key)
			_text(c, Vector2(x, at.y), key, Palette.GOLD_HOT)
			x -= 3
			continue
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
