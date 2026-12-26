class_name PauseMenu
extends CanvasLayer
## Pause: Riprendi, Mappa, Memorie, Comandi, Opzioni, Torna al titolo. Opened with Esc /
## P / Start when `can_open` allows it (main: not during a dialogue or room change).
## The Mappa page is MapView's, with a room to pick. The Memorie page lists the ECO
## memories: the found ones with their lines. A cradle opens a page of its own, "travel":
## the map, on the cradles Elia can reach.

signal quit_to_title
signal travel_chosen(room: String)
signal opened
signal closed

const VIEW := Vector2(640, 360)
const COLS := 8
const SLOT := Vector2(32, 36)
const SLOT_GAP := 8.0
const GRID_TOP := 92.0
const ROW_STEP := 44.0  # slot height plus the gap between columns

## Actions that open one page straight from the game; there, going back resumes.
const SHORTCUTS := {"help": "help", "map": "map"}

## Returns true when gameplay may be paused.
var can_open: Callable = func() -> bool: return true
var page := ""  ## "" closed, "main", "map", "memories", "help", "options", "travel"
var _direct := false  ## the page was opened by its own key
var _menu: MenuList
var _root: Control
var _detail: RichTextLabel
var _map_sel := ""  ## the room highlighted on the map
var _mem_sel := 0
var _key_sel := ""  ## the action picked on the Comandi page
var _asking := false  ## the next key or button becomes that action's
var _input_from_frame := 0
var _t := 0.0


func _ready() -> void:
	layer = 15
	process_mode = Node.PROCESS_MODE_ALWAYS
	_root = Control.new()
	_root.size = VIEW
	_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.draw.connect(_draw_page)
	add_child(_root)
	_menu = MenuList.new()
	_menu.align = HORIZONTAL_ALIGNMENT_CENTER
	_menu.position = Vector2(VIEW.x * 0.5, 150)
	_menu.chosen.connect(_on_chosen)
	_root.add_child(_menu)
	_detail = RichTextLabel.new()
	_detail.bbcode_enabled = true
	_detail.scroll_active = false
	_detail.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_detail.position = Vector2(100, 192)
	_detail.size = Vector2(440, 120)
	_detail.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_detail.add_theme_font_override("normal_font", Fonts.body())
	_detail.add_theme_font_size_override("normal_font_size", Fonts.BODY)
	_detail.add_theme_color_override("default_color", Palette.TEXT)
	_detail.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.9))
	_detail.add_theme_constant_override("shadow_offset_x", 1)
	_detail.add_theme_constant_override("shadow_offset_y", 1)
	_detail.add_theme_constant_override("line_spacing", 3)
	_root.add_child(_detail)
	visible = false


func _process(delta: float) -> void:
	_t += delta
	if page == "":
		if Input.is_action_just_pressed("pause") and can_open.call():
			open()
		for action: String in SHORTCUTS:
			if page == "" and Input.is_action_just_pressed(action) and can_open.call():
				open(SHORTCUTS[action])
		return
	_root.queue_redraw()
	if Engine.get_process_frames() < _input_from_frame:
		return
	var back := MenuList._just(["pause", "ui_cancel"])
	match page:
		"main":
			if back:
				close()
		"options":
			if back:
				_leave_page("options")
		"help":
			if _asking:
				pass  # _input takes the key
			elif back or MenuList._just(["help"]):
				_leave_page("help")
			elif MenuList._just(["ui_accept", "interact", "jump"]):
				_change_key()
			else:
				_help_input()
		"map":
			if back or MenuList._just(["ui_accept", "interact", "jump", "map"]):
				_leave_page("map")
			else:
				_map_input()
		"travel":
			if back:
				_leave_page("travel")
			elif MenuList._just(["ui_accept", "interact", "jump"]):
				_travel()
			else:
				_map_input(GameState.cradles.keys())
		"memories":
			if back or MenuList._just(["ui_accept", "interact", "jump"]):
				_leave_page("memories")
			else:
				_memories_input()


func _input(event: InputEvent) -> void:
	if _asking:
		_take_key(event)
		return
	if page not in ["map", "memories", "travel", "help"] or not (event is InputEventMouseMotion or event is InputEventMouseButton):
		return
	var p: Vector2 = _root.make_input_local(event).position
	var click: bool = event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT
	if page == "help":
		var choices := ControlsPage.choices()
		for action: String in choices:
			if choices[action].has_point(p):
				_select_key(action)
				if click and not Keys.touch:  # a finger has no keys to give
					_change_key()
	elif page != "memories":
		var id := _room_at(p)
		if id != "":
			var again := id == _map_sel or not Keys.touch  # no pointer to look first: a finger taps twice
			_select_room(id)
			if click and again and page == "travel":
				_travel()
				return
	else:
		for i in GameState.MEMORY_TOTAL:
			if _slot_rect(i).has_point(p) and i != _mem_sel:
				_select_memory(i)
	if click and _back_rect().grow(12.0 if Keys.touch else 0.0).has_point(p):
		_leave_page(page)


## `start`: "main", or the page to open on its own.
func open(start := "main") -> void:
	get_tree().paused = true
	visible = true
	opened.emit()
	Sfx.play("blip", 0.0)
	_direct = start != "main"
	if _direct:
		_set_page(start)
	else:
		_show_main()


func close() -> void:
	if page == "":
		return
	page = ""
	visible = false
	_menu.active = false
	get_tree().paused = false
	closed.emit()
	GameState.lock_input(0.15)  # the key that resumed must not also jump
	Sfx.play("blip", 0.0)


func _set_page(p: String) -> void:
	page = p
	_input_from_frame = Engine.get_process_frames() + 1
	_menu.visible = p == "main" or p == "options"
	_menu.active = _menu.visible
	_menu.times = 2 if Keys.touch else 1
	_menu.step = 26.0 if Keys.touch else 16.0  # lines a finger can tell apart
	_detail.visible = p == "memories"
	if p == "help":
		_key_sel = ControlsPage.choices().keys()[0]
	if p == "map" or p == "travel":
		_map_sel = MapView.first()


## The menu, on the item `id`.
func _show_main(id := "resume") -> void:
	_set_page("main")
	var items: Array[Dictionary] = [{"id": "resume", "label": "Riprendi"},
		{"id": "map", "label": "Mappa"},
		{"id": "memories", "label": "Memorie"},
		{"id": "help", "label": "Comandi"},
		{"id": "options", "label": "Opzioni"},
		{"id": "title", "label": "Torna al titolo"}]
	_menu.set_items(items, items.find_custom(func(item: Dictionary) -> bool: return item["id"] == id))


## Back from a page: to the menu, on that page's item, or to the game if the page was
## opened by its own key.
func _leave_page(id: String) -> void:
	if _direct:
		close()
		return
	_show_main(id)


func _on_chosen(id: String, dir: int) -> void:
	if MenuList.change_option(id, dir) or dir != 0:
		return
	Sfx.play("blip", 0.0)
	match id:
		"resume":
			close()
		"memories":
			_set_page("memories")
			_select_memory(_first_found())
		"map", "help":
			_set_page(id)
		"options":
			_set_page("options")
			_menu.set_items(MenuList.options_items())
		"back":
			_leave_page("options")
		"title":
			_menu.active = false
			GameState.save_game()  # any moment is a consistent snapshot
			quit_to_title.emit()


# --- Map page ----------------------------------------------------------------------

func _map_input(only: Array = []) -> void:
	for dir: Array in [[Vector2.LEFT, "left"], [Vector2.RIGHT, "right"], [Vector2.UP, "up"], [Vector2.DOWN, "down"]]:
		if MenuList._just(["ui_" + dir[1], "move_" + dir[1]]):
			_select_room(MapView.step(_map_sel, dir[0], only))
			return


## The room under the pointer, the gap round it too; under a finger, the nearest one.
func _room_at(p: Vector2) -> String:
	var placed := MapView.page_rooms()
	var best := ""
	var near := 10.0 if Keys.touch else 1.0
	for id: String in placed:
		var r: Rect2 = placed[id]
		var gap := p.distance_to(p.clamp(r.position, r.end))
		if gap <= near and (page == "map" or GameState.cradles.has(id)):
			near = gap
			best = id
	return best


func _select_room(id: String) -> void:
	if id != _map_sel:
		_map_sel = id
		Sfx.play("blip", 0.05)


## To the cradle picked on the page; the one Elia lies in is no journey.
func _travel() -> void:
	if _map_sel == GameState.current_room:
		Sfx.play("deny")
		return
	close()
	travel_chosen.emit(_map_sel)


# --- Comandi page ------------------------------------------------------------------

func _help_input() -> void:
	for dir: Array in [[Vector2.LEFT, "left"], [Vector2.RIGHT, "right"], [Vector2.UP, "up"], [Vector2.DOWN, "down"]]:
		if MenuList._just(["ui_" + dir[1], "move_" + dir[1]]):
			_select_key(ControlsPage.step(_key_sel, dir[0]))
			return


func _select_key(action: String) -> void:
	if action != _key_sel:
		_key_sel = action
		Sfx.play("blip", 0.05)


func _change_key() -> void:
	Sfx.play("blip", 0.0)
	if _key_sel == ControlsPage.RESET:
		KeyBinds.reset()
		GameState.save_options()
		_key_sel = ControlsPage.choices().keys()[0]
		return
	_asking = true
	_input_from_frame = Engine.get_process_frames() + 1  # not the key that asked


## The next key or button goes to the picked action; the pause key, or a click, leaves it as it was.
func _take_key(event: InputEvent) -> void:
	if Engine.get_process_frames() < _input_from_frame:
		return
	if event.is_action_pressed("pause") or (event is InputEventMouseButton and event.pressed):
		Sfx.play("blip", 0.0)
	elif not KeyBinds.usable(event):
		return
	elif KeyBinds.assign(_key_sel, event):
		GameState.save_options()
		Sfx.play("repair", 0.0)
	else:
		Sfx.play("deny")
		return  # taken by a direction: still asking
	_asking = false
	_input_from_frame = Engine.get_process_frames() + 2  # the new key must not also act on the page
	get_viewport().set_input_as_handled()


# --- Memories page -----------------------------------------------------------------

func _first_found() -> int:
	for i in GameState.MEMORY_TOTAL:
		if GameState.memories.has(i + 1):
			return i
	return 0


func _memories_input() -> void:
	var col := _mem_sel % COLS
	var row := _mem_sel / COLS
	var rows := ceili(GameState.MEMORY_TOTAL / float(COLS))
	if MenuList._just(["ui_left", "move_left"]):
		col = wrapi(col - 1, 0, COLS)
	elif MenuList._just(["ui_right", "move_right"]):
		col = wrapi(col + 1, 0, COLS)
	elif MenuList._just(["ui_up", "move_up"]):
		row = wrapi(row - 1, 0, rows)
	elif MenuList._just(["ui_down", "move_down"]):
		row = wrapi(row + 1, 0, rows)
	else:
		return
	_select_memory(mini(row * COLS + col, GameState.MEMORY_TOTAL - 1))
	Sfx.play("blip", 0.05)


func _select_memory(i: int) -> void:
	_mem_sel = i
	var n := i + 1
	var lines: Array = RoomsData.DIALOGUES.get("memory_%d" % n, [])
	if not GameState.memories.has(n) or lines.is_empty():
		_detail.text = "[center][color=#%s]Memoria non ancora recuperata.[/color][/center]" \
			% Palette.TEXT_DIM.to_html(false)
		_fit_detail()
		return
	# No numbers on screen: the slots read in order, and a 7 must never show.
	var text := "[color=#%s]%s[/color]" % [Palette.GOLD.to_html(false), _room_of(n)]
	for line in lines:
		var sp: Array = Hud.SPEAKERS.get(String(line[0]), [String(line[0]), Palette.TEXT])
		text += "\n\n[color=#%s]%s[/color]\n%s" % [Color(sp[1]).to_html(false), String(sp[0]), String(line[1])]
	_detail.text = "[center]%s[/center]" % text
	_fit_detail()


## A memory's lines, as large as the device asks for if there is room, without the gaps.
func _fit_detail() -> void:
	var px := Fonts.reading()
	_detail.position = Vector2(100, 192) if px == Fonts.BODY else Vector2(20, 178)
	_detail.size = Vector2(VIEW.x - _detail.position.x * 2.0, 120 if px == Fonts.BODY else 146)
	_detail.add_theme_font_size_override("normal_font_size", px)
	if px == Fonts.BODY:
		return
	_detail.text = _detail.text.replace("\n\n", "\n")
	if _detail.get_content_height() > _detail.size.y:
		_detail.add_theme_font_size_override("normal_font_size", Fonts.BODY)


## The name of the room that holds memory `n`.
static func _room_of(n: int) -> String:
	for id in RoomsData.ROOMS:
		if int(RoomsData.ROOMS[id].get("memory", 0)) == n:
			return String(RoomsData.ROOMS[id]["name"])
	return ""


func _slot_rect(i: int) -> Rect2:
	var width := COLS * SLOT.x + (COLS - 1) * SLOT_GAP
	var x := roundf((VIEW.x - width) * 0.5) + (i % COLS) * (SLOT.x + SLOT_GAP)
	return Rect2(x, GRID_TOP + (i / COLS) * ROW_STEP, SLOT.x, SLOT.y)


func _back_rect() -> Rect2:
	return Rect2(VIEW.x * 0.5 - 50, 330, 100, 16)


# --- Drawing -----------------------------------------------------------------------

func _draw_page() -> void:
	var c := _root
	c.draw_rect(Rect2(Vector2.ZERO, VIEW), Color(0.01, 0.02, 0.02, 0.82))
	match page:
		"main", "options":
			_title(c, "PAUSA", 112)
			var info: Dictionary = RoomsData.ROOMS.get(GameState.current_room, {})
			_text(c, Vector2(VIEW.x * 0.5, 340 if Keys.touch else 300), RoomsData.area_of(info) + "  ·  " + String(info.get("name", "")), Palette.TEXT_DIM, true, Fonts.reading())
		"help":
			_title(c, "COMANDI", 58)
			ControlsPage.draw(c, _key_sel, _asking)
			if not Keys.touch:
				_text(c, Vector2(VIEW.x * 0.5, 75), "Premi il nuovo tasto  ·  %s Annulla" % Keys.tag("pause") if _asking \
					else "%s Cambia il tasto scelto" % Keys.tag("interact"), Palette.GOLD_HOT if _asking else Palette.TEXT_DIM)
			_draw_back(c)
		"map":
			_title(c, "MAPPA", 44)
			MapView.draw_page(c, get_tree().get_first_node_in_group("player") as Player, _map_sel, _t)
			_draw_back(c)
		"travel":
			_title(c, "RETE DELLE CULLE", 44)
			MapView.draw_page(c, get_tree().get_first_node_in_group("player") as Player, _map_sel, _t, GameState.cradles.keys())
			_draw_back(c)
		"memories":
			_draw_memories(c)


func _title(c: Control, text: String, y: float) -> void:
	var f := Fonts.display()
	var size := Fonts.DISPLAY * 2
	var w := f.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, size).x
	c.draw_string(f, Vector2(roundf((VIEW.x - w) * 0.5), y), text, HORIZONTAL_ALIGNMENT_LEFT, -1, size, Palette.GOLD)


## Plain text, in the middle of `at` or starting there.
static func _text(c: Control, at: Vector2, text: String, color: Color, centred := true, size := Fonts.BODY) -> void:
	var f := Fonts.body()
	var w := f.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, size).x if centred else 0.0
	c.draw_string(f, Vector2(roundf(at.x - w * 0.5), at.y), text, HORIZONTAL_ALIGNMENT_LEFT, -1, size, color)


func _draw_back(c: Control) -> void:
	_text(c, Vector2(VIEW.x * 0.5, 342), "Indietro" if Keys.touch else "%s Indietro" % Keys.tag("ui_cancel"), Palette.TEXT_DIM, true, Fonts.reading())


func _draw_memories(c: Control) -> void:
	_title(c, "MEMORIE DI ECO", 58)
	# No count: the lit slots say it, and a count would reach a number kept off screen.
	_text(c, Vector2(VIEW.x * 0.5, 76), "Quelle ritrovate brillano", Palette.TEXT_DIM)
	var art := Art.tex("memory")
	for i in GameState.MEMORY_TOTAL:
		var r := _slot_rect(i)
		var found := GameState.memories.has(i + 1)
		var hot := i == _mem_sel
		c.draw_rect(r, Color(0.03, 0.04, 0.04, 0.9))
		var edge := Palette.GOLD if found else Palette.CONCRETE_EDGE.lightened(0.2)
		c.draw_rect(r, edge, false, 1.0)
		if hot:
			# Same frame as the HUD's lit slots, plus a breathing outer ring.
			c.draw_rect(r.grow(-2.0), Color(Palette.GOLD_HOT, 0.35), false, 1.0)
			c.draw_rect(r.grow(2.0), Color(Palette.GOLD_HOT, 0.6 + 0.4 * sin(_t * 3.0)), false, 1.0)
		if art:
			# Found shards turn slowly when highlighted; missing ones are dark outlines.
			var frames := 6
			var f := int(_t * 6.0) % frames if hot and found else 0
			var cell := Vector2(art.get_width() / frames, art.get_height())
			var pos := (r.get_center() - cell * 0.5).round()
			c.draw_texture_rect_region(art, Rect2(pos, cell), Rect2(Vector2(cell.x * f, 0), cell),
				Color.WHITE if found else Color(0.13, 0.15, 0.15))
	_draw_back(c)
