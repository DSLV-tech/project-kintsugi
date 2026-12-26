class_name MapView
## The map of the Institute, from RoomsData.ROOMS ("map", "layout", "doors") and what
## Elia has seen (GameState.visited_rooms). Two views of the same drawing: the HUD's
## minimap, his wing alone, and the pause menu's Mappa page, wing under wing.
## Only visited rooms are drawn. An exit he has not taken yet gets an arrow, unless it is
## shut; one that waits for the memories is a secret and gets none, open or not.

const SCREEN := Vector2(40, 23)  ## tiles in a screen, the unit of "map"
const MINI_CELL := Vector2(16, 10)  ## px a screen takes on the minimap
const MINI_CORNER := Vector2(634, 6)  ## its top right
const PAD := Vector2(8, 5)  ## round the rooms: the arrows stick out of them
const PAGE := Rect2(70, 54, 500, 226)  ## where the page stacks the wings
const PAGE_ROOMS := 160.0  ## from a wing's left edge to its rooms; the name comes first
const PAGE_CELL_MAX := 26.0  ## how tall a screen gets there while the wings are few
const PAGE_CELL_RATIO := 2.6  ## and how wide for its height, at most
const WING_GAP := 3.0
const LEGEND_Y := 324.0

static var _plans := {}


# --- What Elia knows ----------------------------------------------------------------

## A room's shape, read once from its layout: "rect" in screens, on its wing's grid;
## "exits" as [target room, door digit, on the right side, height 0-1]; "cradle", 0-1.
static func plan(id: String) -> Dictionary:
	if _plans.has(id):
		return _plans[id]
	var info: Dictionary = RoomsData.ROOMS[id]
	var layout: Array = info["layout"]
	var size := Vector2(String(layout[0]).length(), layout.size())
	var doors := {}  # digit -> [on the right, its first row, its last]
	var out := {"rect": Rect2(Vector2(info["map"][0], info["map"][1]), size / SCREEN), "exits": []}
	for y in layout.size():
		var row := String(layout[y])
		for x in row.length():
			if row[x] == "K":
				out["cradle"] = Vector2(x + 0.5, y + 0.5) / size
			elif row[x].is_valid_int():
				var door: Array = doors.get_or_add(row[x], [x > 0, y, y])
				door[2] = y
	for digit: String in doors:
		if info["doors"].has(digit):
			var door: Array = doors[digit]
			out["exits"].append([String(info["doors"][digit][0]), digit, door[0], (door[1] + door[2] + 1) * 0.5 / size.y])
	_plans[id] = out
	return out


static func area(id: String) -> String:
	return RoomsData.area_of(RoomsData.ROOMS[id])


## The visited rooms, in the order of the story; of one wing only, if named.
static func rooms(wing := "") -> Array[String]:
	var out: Array[String] = []
	for id: String in RoomsData.ROOMS:
		if GameState.visited_rooms.has(id) and (wing == "" or area(id) == wing):
			out.append(id)
	return out


## The wings Elia has set foot in, in the order of the story.
static func wings() -> Array[String]:
	var out: Array[String] = []
	for id in rooms():
		if not out.has(area(id)):
			out.append(area(id))
	return out


## True when an exit of a visited room leads somewhere new that Elia may go to.
static func unexplored(id: String, exit: Array) -> bool:
	if GameState.visited_rooms.has(exit[0]):
		return false
	var gate: Array = RoomsData.ROOMS[id].get("gate", [])
	return gate.is_empty() or gate[0] != exit[1] or (gate[1] is String and Room._gate_open(gate))


# --- Geometry -----------------------------------------------------------------------

## The visited rooms' span on their wing's grid, in screens.
static func _span(wing: String) -> Rect2:
	var out := Rect2()
	for id in rooms(wing):
		var r: Rect2 = plan(id)["rect"]
		out = r if out.size == Vector2.ZERO else out.merge(r)
	return out


## Where a wing's visited rooms go, by id, with the span's top left corner at `at`.
static func _place(wing: String, at: Vector2, cell: Vector2) -> Dictionary:
	var out := {}
	var from := _span(wing).position
	for id in rooms(wing):
		var r: Rect2 = plan(id)["rect"]
		var a := at + ((r.position - from) * cell).round()
		var b := at + ((r.end - from) * cell).round()
		out[id] = Rect2(a, b - a - Vector2(2, 2))  # the gap between rooms
	return out


## px a screen takes on the page: as much as lets every wing in.
static func _page_cell() -> Vector2:
	var seen := wings()
	var screens := Vector2(1, 0)
	for wing in seen:
		var size := _span(wing).size
		screens = Vector2(maxf(screens.x, size.x), screens.y + size.y)
	var tall := PAGE.size.y - seen.size() * (PAD.y * 2 - 2 + WING_GAP) + WING_GAP
	var y := minf(floorf(tall / maxf(screens.y, 1.0)), PAGE_CELL_MAX)
	return Vector2(minf(floorf((PAGE.size.x - PAGE_ROOMS - PAD.x) / screens.x), roundf(y * PAGE_CELL_RATIO)), y)


## The page's wings, one under the other in the middle of PAGE: name -> its panel.
static func _panels(cell: Vector2) -> Dictionary:
	var out := {}
	var y := 0.0
	for wing in wings():
		var h := roundf(_span(wing).size.y * cell.y) - 2 + PAD.y * 2
		out[wing] = Rect2(PAGE.position.x, y, PAGE.size.x, h)
		y += h + WING_GAP
	var top := PAGE.position.y + floorf(maxf(PAGE.size.y - (y - WING_GAP), 0.0) * 0.5)
	for wing: String in out:
		out[wing].position.y += top
	return out


## Every room on the page, by id.
static func page_rooms() -> Dictionary:
	var out := {}
	var cell := _page_cell()
	var panels := _panels(cell)
	for wing: String in panels:
		out.merge(_place(wing, panels[wing].position + Vector2(PAGE_ROOMS, PAD.y), cell))
	return out


## The room the page opens on.
static func first() -> String:
	if RoomsData.ROOMS.has(GameState.current_room):
		return GameState.current_room
	return "" if rooms().is_empty() else rooms()[0]


## The room next to `from` on the page, towards `dir`: left and right stay in the wing.
## `from` itself when there is none. `only`, if given, are the rooms it may stop at.
static func step(from: String, dir: Vector2, only: Array = []) -> String:
	var placed := page_rooms()
	var order := wings()
	var best := from
	var least := INF
	for id: String in placed:
		if not placed.has(from) or (dir.x != 0.0 and area(id) != area(from)) or not (only.is_empty() or id in only):
			continue
		var d: Vector2 = placed[id].get_center() - placed[from].get_center()
		var along := d.dot(dir)
		if along <= 0.5:
			continue
		var cost := along + (d - dir * along).length()
		if dir.x == 0.0:  # up and down never skip a wing
			cost += along * 2.0 + absi(order.find(area(id)) - order.find(area(from))) * PAGE.size.x * 2.0
		if cost < least:
			least = cost
			best = id
	return best


# --- Drawing ------------------------------------------------------------------------

## The minimap: the wing Elia is in, in a panel as big as what he has seen of it.
static func draw_mini(c: Control, player: Player, t: float) -> void:
	if not RoomsData.ROOMS.has(GameState.current_room):
		return  # a test room is on no map
	var wing := area(GameState.current_room)
	var size := (_span(wing).size * MINI_CELL).round() - Vector2(2, 2) + PAD * 2
	var panel := Rect2(MINI_CORNER - Vector2(size.x, 0), size)
	c.draw_rect(panel, Color(Hud.OUTLINE, 0.85))
	c.draw_rect(panel, Palette.GOLD, false, 1.0)
	_draw_rooms(c, _place(wing, panel.position + PAD, MINI_CELL), player, t, false)


## The Mappa page; `sel` is the highlighted room. With `to`, the page of the cradles: those
## rooms are framed, and the notes and the legend give way to what the choice does.
static func draw_page(c: Control, player: Player, sel: String, t: float, to: Array = []) -> void:
	var here := area(GameState.current_room) if RoomsData.ROOMS.has(GameState.current_room) else ""
	var panels := _panels(_page_cell())
	for wing: String in panels:
		var r: Rect2 = panels[wing]
		c.draw_rect(r, Palette.BG)
		if wing == here:
			c.draw_rect(Rect2(r.position, Vector2(2, r.size.y)), Palette.GOLD)
		PauseMenu._text(c, Vector2(r.position.x + 12, roundf(r.get_center().y) + 4), wing,
			Palette.GOLD if wing == here else Palette.TEXT, false)
	var placed := page_rooms()
	for id: String in to.filter(func(r: String) -> bool: return placed.has(r)):
		_frame(c, placed[id].grow(1.0), Palette.AMBER.darkened(0.2))
	if placed.has(sel):
		var glow := 0.7 + 0.3 * sin(t * 3.0)
		_frame(c, placed[sel].grow(2.0), Color(Palette.GOLD_HOT if to.is_empty() else Color.WHITE, glow))
		if not to.is_empty():
			_frame(c, placed[sel].grow(1.0), Color.WHITE)  # over its own frame
	_draw_rooms(c, placed, player, t, true)
	if placed.has(sel):
		var px := Fonts.reading()
		PauseMenu._text(c, Vector2(320, 300 if Keys.touch else 296), String(RoomsData.ROOMS[sel]["name"]), Palette.GOLD, true, px)
		PauseMenu._text(c, Vector2(320, 320 if Keys.touch else 308), "  ·  ".join(notes(sel)) if to.is_empty() \
			else ("Elia è qui" if sel == GameState.current_room else "%s Raggiungi questa culla" % ("Tocca ancora:" if Keys.touch else Keys.tag("interact"))), Palette.TEXT, true, px)
	if to.is_empty() and not Keys.touch:  # large, the notes take its place
		_draw_legend(c)


## What the page says of a room, under its name.
static func notes(id: String) -> Array[String]:
	var out: Array[String] = []
	if plan(id).has("cradle"):
		out.append("Culla di resina")
	var fresh := false
	for exit: Array in plan(id)["exits"]:
		if unexplored(id, exit):
			fresh = true
		elif GameState.visited_rooms.has(exit[0]) and area(exit[0]) != area(id):
			out.append("Porta verso: " + area(exit[0]))
	if fresh:
		out.append("Uscita inesplorata")
	return out


## The rooms, the ways between them, the exits still to take and Elia; `page` for the
## Mappa page's larger marks and its cradles.
static func _draw_rooms(c: Control, placed: Dictionary, player: Player, t: float, page: bool) -> void:
	var dim := Hud.OUTLINE.lerp(Palette.GOLD, 0.65)
	for id: String in placed:
		var r: Rect2 = placed[id]
		var here := id == GameState.current_room
		var fill := Hud.OUTLINE.lerp(Palette.GOLD, 0.45 if here else 0.2)
		c.draw_rect(r, Palette.GOLD if here else dim)
		c.draw_rect(r.grow(-1.0), fill)
		for exit: Array in plan(id)["exits"]:
			var seen := GameState.visited_rooms.has(exit[0])
			if not seen and not unexplored(id, exit):
				continue
			var at := _exit_at(r, exit)
			c.draw_rect(Rect2(at.x - 1 if exit[2] else at.x + 1, at.y - 1, 1, 3), fill)  # the doorway
			if placed.has(exit[0]) and area(exit[0]) == area(id):
				if id < exit[0]:
					_draw_way(c, r, exit, id, placed[exit[0]], dim)
			elif seen:  # to another wing: a stub
				c.draw_rect(Rect2(at.x if exit[2] else at.x - 3, at.y - 1, 4, 3), dim)
		if page and plan(id).has("cradle"):
			var tub: Vector2 = r.position + plan(id)["cradle"] * r.size
			_draw_cradle(c, tub.round().clamp(r.position + Vector2(5, 4), r.end - Vector2(6, 4)))
	# Over every room: an arrow may point at the next one's place.
	for id: String in placed:
		for exit: Array in plan(id)["exits"]:
			if unexplored(id, exit):
				_draw_arrow(c, _exit_at(placed[id], exit), exit[2], 3 if page else 2)
	if placed.has(GameState.current_room) and player and player.room:
		var r: Rect2 = placed[GameState.current_room]
		var at := r.position + (player.global_position / player.room.pixel_size()).clamp(Vector2.ZERO, Vector2.ONE) * r.size
		_draw_elia(c, at.round().clamp(r.position + Vector2(2, 2), r.end - Vector2(3, 3)), t)


## The way from `exit` of room `id`, at `r`, to the door of the next room, at `to`.
static func _draw_way(c: Control, r: Rect2, exit: Array, id: String, to: Rect2, color: Color) -> void:
	for back: Array in plan(exit[0])["exits"]:
		if back[0] != id:
			continue
		var a := _exit_at(r, exit)
		var b := _exit_at(to, back)
		var points := [a, Vector2(floorf((a.x + b.x) * 0.5), a.y), Vector2(floorf((a.x + b.x) * 0.5), b.y), b]
		if (b.x - a.x) * (1 if exit[2] else -1) < 0.0:  # the doors turn their backs: round the corner, between the rooms
			var between := minf(r.end.y, to.end.y)
			var ax := a.x + (1 if exit[2] else -1)
			var bx := b.x + (1 if back[2] else -1)
			points = [a, Vector2(ax, a.y), Vector2(ax, between), Vector2(bx, between), Vector2(bx, b.y), b]
		for i in points.size() - 1:
			var from := Vector2(points[i]).min(points[i + 1])
			c.draw_rect(Rect2(from, Vector2(points[i]).max(points[i + 1]) - from + Vector2.ONE), color)


## The first pixel out of an exit of the room at `r`.
static func _exit_at(r: Rect2, exit: Array) -> Vector2:
	return Vector2(r.end.x if exit[2] else r.position.x - 1, _exit_y(r, exit))


static func _exit_y(r: Rect2, exit: Array) -> float:
	return clampf(roundf(r.position.y + exit[3] * r.size.y), r.position.y + 2, r.end.y - 3)


## An exit still to take: an arrow out of the room from `at`, `half` px each way, a dark
## pixel off the wall (bleached, both are white). Cold: gold is where Elia has been.
static func _draw_arrow(c: Control, at: Vector2, right: bool, half: int) -> void:
	for h: int in [half + 1, half]:  # its outline, then the arrow
		for i in h + 1:
			var out := i + half + 1 - h
			c.draw_rect(Rect2(at.x + (out if right else -out), at.y - h + i, 1, (h - i) * 2 + 1),
				Hud.OUTLINE if h > half else Palette.ELECTRIC)


## A cradle, centred: a tub of resin.
static func _draw_cradle(c: Control, at: Vector2) -> void:
	c.draw_rect(Rect2(at.x - 4, at.y - 3, 9, 6), Hud.OUTLINE)
	c.draw_rect(Rect2(at.x - 3, at.y - 2, 7, 4), Palette.TEXT)
	c.draw_rect(Rect2(at.x - 2, at.y - 2, 5, 3), Palette.AMBER)


## Elia, with a ring that blinks.
static func _draw_elia(c: Control, at: Vector2, t: float) -> void:
	var dot := Rect2(at - Vector2(1, 1), Vector2(3, 3))
	c.draw_rect(dot.grow(1.0), Hud.OUTLINE)
	c.draw_rect(dot, Palette.GOLD_HOT)
	if fmod(t, 0.8) < 0.5:
		_frame(c, dot.grow(2.0), Palette.GOLD_HOT)


static func _draw_legend(c: Control) -> void:
	var x := 0.0
	for draw in [false, true]:  # measured first, to stand in the middle
		x = roundf((PauseMenu.VIEW.x - x + 20) * 0.5) if draw else 0.0
		for mark: String in ["Elia", "Culla di resina", "Uscita inesplorata"]:
			var at := Vector2(x + 4, LEGEND_Y - 4)
			if draw:
				match mark:
					"Elia":
						_draw_elia(c, at, 0.0)
					"Culla di resina":
						_draw_cradle(c, at)
					_:
						_draw_arrow(c, at - Vector2(1, 0), true, 3)
				PauseMenu._text(c, Vector2(x + 14, LEGEND_Y), mark, Palette.TEXT_DIM, false)
			x += 34 + Fonts.body().get_string_size(mark, HORIZONTAL_ALIGNMENT_LEFT, -1, Fonts.BODY).x


## A one-pixel frame inside `r`.
static func _frame(c: Control, r: Rect2, color: Color) -> void:
	c.draw_rect(Rect2(r.position, Vector2(r.size.x, 1)), color)
	c.draw_rect(Rect2(r.position.x, r.end.y - 1, r.size.x, 1), color)
	c.draw_rect(Rect2(r.position.x, r.position.y + 1, 1, r.size.y - 2), color)
	c.draw_rect(Rect2(r.end.x - 1, r.position.y + 1, 1, r.size.y - 2), color)
