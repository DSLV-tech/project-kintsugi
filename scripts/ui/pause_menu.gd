class_name PauseMenu
extends CanvasLayer
## Pause: Riprendi, Memorie, Comandi, Opzioni, Torna al titolo. Opened with Esc / P /
## Start when `can_open` allows it (main: not during a dialogue, help or room change).
## The Memorie page lists the ECO memories: the found ones with their lines.

signal quit_to_title
signal opened
signal closed

const VIEW := Vector2(640, 360)
const COLS := 8
const SLOT := Vector2(32, 36)
const SLOT_GAP := 8.0
const GRID_TOP := 92.0
const ROW_STEP := 44.0  # slot height plus the gap between columns

## Returns true when gameplay may be paused.
var can_open: Callable = func() -> bool: return true
var page := ""  ## "" closed, "main", "memories", "help", "options"
var _menu: MenuList
var _root: Control
var _detail: RichTextLabel
var _mem_sel := 0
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
				_leave_options()
		"help":
			if back or MenuList._just(["ui_accept", "interact", "jump", "help"]):
				_show_main(2)
		"memories":
			if back or MenuList._just(["ui_accept", "interact", "jump"]):
				_show_main(1)
			else:
				_memories_input()


func _input(event: InputEvent) -> void:
	if page != "memories" or not (event is InputEventMouseMotion or event is InputEventMouseButton):
		return
	var p := _root.get_local_mouse_position()
	for i in GameState.MEMORY_TOTAL:
		if _slot_rect(i).has_point(p) and i != _mem_sel:
			_select_memory(i)
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT \
			and _back_rect().has_point(p):
		_show_main(1)


func open() -> void:
	get_tree().paused = true
	visible = true
	opened.emit()
	Sfx.play("blip", 0.0)
	_show_main(0)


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
	_detail.visible = p == "memories"


func _show_main(sel := 0) -> void:
	_set_page("main")
	_menu.set_items([{"id": "resume", "label": "Riprendi"},
		{"id": "memories", "label": "Memorie"},
		{"id": "help", "label": "Comandi"},
		{"id": "options", "label": "Opzioni"},
		{"id": "title", "label": "Torna al titolo"}], sel)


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
		"help":
			_set_page("help")
		"options":
			_set_page("options")
			_menu.set_items(MenuList.options_items())
		"back":
			_leave_options()
		"title":
			_menu.active = false
			GameState.save_game()  # any moment is a consistent snapshot
			quit_to_title.emit()


func _leave_options() -> void:
	GameState.save_options()
	_show_main(3)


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
		return
	# No numbers on screen: the slots read in order, and a 7 must never show.
	var text := "[color=#%s]%s[/color]" % [Palette.GOLD.to_html(false), _room_of(n)]
	for line in lines:
		var sp: Array = Hud.SPEAKERS.get(String(line[0]), [String(line[0]), Palette.TEXT])
		text += "\n\n[color=#%s]%s[/color]\n%s" % [Color(sp[1]).to_html(false), String(sp[0]), String(line[1])]
	_detail.text = "[center]%s[/center]" % text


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
			_text(c, Vector2(VIEW.x * 0.5, 300), RoomsData.area_of(info) + "  ·  " + String(info.get("name", "")), Palette.TEXT_DIM)
		"help":
			_title(c, "COMANDI", 112)
			var y := 150.0
			for line in Hud.HELP_TEXT.split("\n"):
				_text(c, Vector2(VIEW.x * 0.5, y), line.strip_edges(), Palette.TEXT)
				y += 18.0
			_text(c, Vector2(VIEW.x * 0.5, 340), "[Esc] Indietro", Palette.TEXT_DIM)
		"memories":
			_draw_memories(c)


func _title(c: Control, text: String, y: float) -> void:
	var f := Fonts.display()
	var size := Fonts.DISPLAY * 2
	var w := f.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, size).x
	c.draw_string(f, Vector2(roundf((VIEW.x - w) * 0.5), y), text, HORIZONTAL_ALIGNMENT_LEFT, -1, size, Palette.GOLD)


func _text(c: Control, centre: Vector2, text: String, color: Color) -> void:
	var f := Fonts.body()
	var w := f.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, Fonts.BODY).x
	c.draw_string(f, Vector2(roundf(centre.x - w * 0.5), centre.y), text, HORIZONTAL_ALIGNMENT_LEFT, -1, Fonts.BODY, color)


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
	_text(c, Vector2(VIEW.x * 0.5, 340), "[Esc] Indietro", Palette.TEXT_DIM)
