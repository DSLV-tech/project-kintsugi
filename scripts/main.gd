extends Node2D
## Game root: loads rooms, owns the persistent player, camera shake,
## post-processing and death/respawn flow.

## World pixels are drawn this much larger: the 640x360 screen shows 320x180 of
## the room, so characters read at a good size and rooms scroll.
const CAMERA_ZOOM := 2.0
const CAMERA_AT := Vector2(0, -24)  ## camera's place over Elia's feet
const RING_MARGIN := 24.0  ## a high ring is kept this far inside the top of the view
const RING_LEAN_MAX := 80.0
const POST_SHADER := preload("res://shaders/post.gdshader")

var room: Room
var player: Player
var camera: Camera2D
var hud: Hud
var pause_menu: PauseMenu
var touch_pad: TouchPad
var post_mat: ShaderMaterial
var _trauma := 0.0
var _busy := false
var _started := false  ## the run has begun: the pause menu may open
var show_title := true  ## tests turn this off to start straight in the lab
## Tests set this to start in that room (RoomsData.info), with no intro.
var start_room := ""
var _last_integrity := 0


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_PAUSABLE
	var cm := CanvasModulate.new()
	cm.color = Color(0.62, 0.68, 0.66)
	add_child(cm)

	player = Player.new()
	add_child(player)
	camera = Camera2D.new()
	camera.position = CAMERA_AT
	camera.position_smoothing_enabled = true
	camera.position_smoothing_speed = 8.0
	camera.zoom = Vector2.ONE * CAMERA_ZOOM
	player.add_child(camera)

	var post_layer := CanvasLayer.new()
	post_layer.layer = 5
	add_child(post_layer)
	var post := ColorRect.new()
	post.set_anchors_preset(Control.PRESET_FULL_RECT)
	post.mouse_filter = Control.MOUSE_FILTER_IGNORE
	post_mat = ShaderMaterial.new()
	post_mat.shader = POST_SHADER
	post_mat.set_shader_parameter("intensity", 0.0)
	post_mat.set_shader_parameter("glitch", 0.0)
	post.material = post_mat
	post_layer.add_child(post)

	hud = Hud.new()
	hud.player = player
	add_child(hud)
	pause_menu = PauseMenu.new()
	pause_menu.can_open = func() -> bool:
		return _started and not _busy and not player.dead and not get_tree().paused
	pause_menu.quit_to_title.connect(_quit_to_title)
	pause_menu.travel_chosen.connect(_travel)
	pause_menu.opened.connect(hud.set_overlaid.bind(true))
	pause_menu.closed.connect(hud.set_overlaid.bind(false))
	add_child(pause_menu)
	touch_pad = TouchPad.new()
	touch_pad.player = player
	touch_pad.can_move = func() -> bool: return _started and not player.dead
	add_child(touch_pad)

	player.died.connect(_on_player_died)
	GameState.shake_requested.connect(func(a: float) -> void: _trauma = minf(_trauma + a, 1.0))
	GameState.overdrive_changed.connect(_on_overdrive)
	GameState.cradle_network_opened.connect(func() -> void:
		if pause_menu.can_open.call():
			pause_menu.open("travel"))
	GameState.final_choice_reached.connect(_on_final_choice)
	GameState.integrity_changed.connect(_on_integrity)
	GameState.overload.connect(func() -> void: _glitch(1.0))
	_last_integrity = GameState.integrity

	# The save file and the window mode belong to the real game, run as the main
	# scene: tests and captures add this scene under their own node and leave both alone.
	var is_game := get_parent() == get_tree().root
	if show_title:
		if is_game and not OS.has_feature("web"):  # a browser grants fullscreen only on a click or key
			GameState.apply_fullscreen()
		get_tree().paused = true
		var title := Title.new()
		add_child(title)
		var mode: String = await title.finished
		get_tree().paused = false
		GameState.autosave = is_game
		if mode == "continue":
			if not GameState.load_game():  # never a new game over a save that would not load
				_quit_to_title()
				return
			await _continue_game()
			_started = true
			return
	if start_room != "":
		await _load_room(start_room, "P", false)
		await hud.fade_to(0.0, 0.5)
		_started = true
		return
	await _load_room("lab", "P", false)
	GameState.lock_input(1.4)
	Fx.motes(room, player.global_position + Vector2(0, -12), Palette.GOLD, 30, 60.0)
	Sfx.play("overdrive_off", 0.0)
	await hud.fade_to(0.0, 1.6)
	hud.toast("Riattivazione completata")
	GameState.story_beat("intro")
	_started = true


## Continua: back in the last cradle's room, without the intro.
func _continue_game() -> void:
	await _load_room(GameState.checkpoint_room, "K", false)
	GameState.lock_input(0.6)
	Sfx.play("overdrive_off", 0.0)
	var info: Dictionary = RoomsData.ROOMS[GameState.checkpoint_room]
	hud.show_room_name(String(info["name"]), "")
	await hud.fade_to(0.0, 1.0)
	hud.toast("Riattivazione dalla culla di resina")


## Pause menu, "Torna al titolo": the run is saved, then the whole scene restarts.
func _quit_to_title() -> void:
	_busy = true
	pause_menu.visible = false
	await hud.fade_to(1.0, 0.4)
	get_tree().paused = false
	Sfx.set_area("")
	GameState.reset_run()
	get_tree().reload_current_scene()


## The end of the game. Saved first: Continua leads back to the lift, with Moretti beaten,
## for another answer.
func _on_final_choice() -> void:
	if _busy or player.dead:
		return
	_busy = true
	GameState.save_game()
	GameState.autosave = false  # the ending's lines are not part of that save
	var ending := Ending.new()
	ending.hud = hud
	add_child(ending)
	await ending.finished
	_quit_to_title()


func _process(delta: float) -> void:
	_trauma = maxf(_trauma - delta * 1.8, 0.0)
	var s := _trauma * _trauma * 7.0
	camera.offset = _shake_inside(Vector2(randf_range(-s, s), randf_range(-s, s)))
	camera.position = CAMERA_AT + Vector2(0, _ring_lean())


## The camera's limits do not hold its offset: at the edge of the room the shake
## is turned inwards, or the void past the walls would flash in.
func _shake_inside(shake: Vector2) -> Vector2:
	var at := camera.get_screen_center_position() - camera.offset
	var half := get_viewport().get_visible_rect().size / camera.zoom * 0.5
	var low := Vector2(camera.limit_left, camera.limit_top) + half - at
	var high := Vector2(camera.limit_right, camera.limit_bottom) - half - at
	for axis in 2:
		if shake[axis] < low[axis] or shake[axis] > high[axis]:
			shake[axis] = -shake[axis]
		shake[axis] = clampf(shake[axis], minf(low[axis], 0.0), maxf(high[axis], 0.0))
	return shake


## A ring the wire holds or would catch, high enough to be above the view (the
## climbing rings, a wire's length over Elia's head): the camera rises just enough
## to keep it in sight. Lower rings, as in the swings, leave the camera alone.
func _ring_lean() -> float:
	var ring: Variant = player.anchor if is_instance_valid(player.anchor) else player._target
	if not is_instance_valid(ring) or not ring is Anchor:  # a room change frees them
		return 0.0
	var top := player.global_position.y + CAMERA_AT.y - get_viewport().get_visible_rect().size.y / CAMERA_ZOOM * 0.5
	return clampf((ring as Anchor).global_position.y - RING_MARGIN - top, -RING_LEAN_MAX, 0.0)


func _load_room(id: String, door: String, with_fade: bool) -> void:
	_busy = true
	if with_fade:
		await hud.fade_to(1.0, 0.18)
	while not LaterPack.ready_for(RoomsData.info(id)):
		get_tree().paused = true  # nothing in the old room can reach him behind the black
		hud.wait_label.text = "Scarico il resto dell'Istituto…"
		await get_tree().create_timer(0.5).timeout
		get_tree().paused = false
		hud.wait_label.text = ""
	if room:
		room.queue_free()
	room = Room.new()
	room.build(id, RoomsData.info(id))
	Sfx.set_area(RoomsData.area_of(RoomsData.info(id)))
	add_child(room)
	move_child(room, 0)
	room.door_entered.connect(_on_door)
	player.room = room
	player.global_position = room.get_spawn(door)
	player.velocity.y = 0.0
	player.last_safe = player.global_position
	var size := room.pixel_size()
	camera.limit_left = 0
	camera.limit_top = 0
	camera.limit_right = int(size.x)
	camera.limit_bottom = int(size.y)
	camera.reset_smoothing()
	if GameState.memories_read.has("dog_meet"):  # Chiodo comes in with Elia
		var dog := Chiodo.new()
		dog.dir = float(player.facing)
		dog.position = player.global_position
		room.add_child(dog)
	var info: Dictionary = RoomsData.info(id)
	if GameState.enter_room(id):
		hud.show_room_name(String(info["name"]), String(info.get("tip", "")))
	if with_fade:
		await hud.fade_to(0.0, 0.25)
	_busy = false
	if info.has("beat"):  # a room's own lines, the first time the player stands in it
		GameState.story_beat(String(info["beat"]))


func _on_door(target_room: String, target_door: String) -> void:
	if _busy or player.dead:
		return
	_busy = true
	_load_room.call_deferred(target_room, target_door, true)


## From one cradle to another: Elia melts into this one's resin and gets up from the other's.
func _travel(id: String) -> void:
	if _busy or player.dead:
		return
	_busy = true
	GameState.rest_at(id)  # he comes out of it as from any rest
	GameState.lock_input(0.6)
	player.velocity = Vector2.ZERO
	player.invuln_t = Player.INVULN  # nothing in this room can still reach him
	Fx.motes(room, player.global_position + Vector2(0, -12), Palette.AMBER, 30, 60.0)
	Sfx.play("resin", 0.0)
	await hud.fade_to(1.0, 0.5)
	await _load_room(id, "K", false)
	GameState.lock_input(0.6)
	player.rise()
	Fx.motes(room, player.global_position + Vector2(0, -12), Palette.GOLD, 30, 60.0)
	Sfx.play("repair", 0.0)
	hud.show_room_name(String(RoomsData.info(id)["name"]), "")
	await hud.fade_to(0.0, 0.5)


func _on_player_died() -> void:
	_busy = true
	hud.toast("SEGNALE PERSO · riavvio dalla culla di resina")
	await hud.fade_to(1.0, 0.6)
	GameState.restore_full()
	GameState.overclock = 30.0
	GameState.overclock_changed.emit()
	_last_integrity = GameState.integrity
	await _load_room(GameState.checkpoint_room, "K", false)
	player.revive()
	await hud.fade_to(0.0, 0.6)


func _on_overdrive(active: bool) -> void:
	var from: float = post_mat.get_shader_parameter("intensity")
	create_tween().tween_method(_set_param.bind("intensity"), from, 1.0 if active else 0.0, 0.25)


func _on_integrity() -> void:
	if GameState.integrity < _last_integrity:
		_glitch(0.6)
	_last_integrity = GameState.integrity


func _glitch(amount: float) -> void:
	create_tween().tween_method(_set_param.bind("glitch"), amount, 0.0, 0.45)


func _set_param(value: float, param: String) -> void:
	post_mat.set_shader_parameter(param, value)
