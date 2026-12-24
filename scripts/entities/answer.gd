class_name Answer
extends Node2D
## The answer Elia owes Brando, between Moretti's second body and his last. Brando owns up
## to the sluice (moretti_form3); then the lines stop, the gauges and the music go, and the
## player knocks on the floor: any three presses, in his own time. Nobody replies for as
## long as the Soglia's pause; then Brando knocks back (moretti_answer). Nothing here can go
## wrong or hurt. It counts as done only at the end: leaving before it plays it again
## (Moretti._die), and once done it never comes back.
## It has a camera of its own: Brando may be at the far end of the room, and it goes on
## moving while a dialogue holds the game.

enum Step { LINES, VOID, KNOCK, PAUSE, REPLY, LAST }

const KNOCKS := 3
const KEYS := ["attack", "jump", "interact"]
const VOID := 1.5
const GAP := 0.22  ## s between two knocks at least: a quick hand still gives three
const NUDGE := 4.0  ## s without a knock before ECO speaks up
const PROMPT := 8.0  ## and before the key shows
const AFTER := 0.6  ## s from Brando's last knock to his words
const MARGIN := Vector2(100, 40)  ## how far from the middle of the view Brando may be
## What happens as each line of moretti_form3 comes up.
const DIM := 1  ## the owner's protocol: Elia's cracks go out
const LIT := 3  ## refused: they light up again
const CONFESSION := 5  ## Brando gets up from his charge
const AWAY := 6  ## and cannot look at him

var player: Player
var brando: Brando
var step := Step.LINES
var given := 0  ## Elia's knocks
var replied := 0  ## Brando's
var _asked := 0  ## presses not turned into a knock yet, on top of `given`
var _t := 0.0  ## into this step
var _idle := 0.0
var _gap := 0.0
var _deaf := 0.0  ## a press that closed the pause menu is no knock
var _heard := false  ## this step's dialogue has opened
var _nudged := false
var _on_brando := false  ## who the camera is on
var _camera: Camera2D
var _own_camera: Camera2D
var _prompt: Control
var _glow: Tween


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	GameState.line_shown.connect(_on_line)
	GameState.set_overdrive(false)  # it would run out, and hurt him, while he kneels
	player.charge_t = 0.0
	_camera = get_viewport().get_camera_2d()
	_own_camera = Camera2D.new()
	_own_camera.zoom = _camera.zoom
	_own_camera.position = to_local(_camera.get_screen_center_position())
	_own_camera.position_smoothing_enabled = true
	add_child(_own_camera)
	_own_camera.make_current()
	_own_camera.reset_smoothing()
	var layer := CanvasLayer.new()
	layer.layer = 10
	add_child(layer)
	_prompt = Control.new()
	_prompt.visible = false
	_prompt.draw.connect(func() -> void: Hud.draw_prompt(_prompt, "[%s] Batti" % Keys.cap("attack")))
	layer.add_child(_prompt)
	GameState.request_dialogue.call_deferred("moretti_form3")


func _exit_tree() -> void:
	GameState.hushed = false
	player.kneeling = false
	player.visual.modulate = Color.WHITE
	if is_instance_valid(_camera) and _camera.is_inside_tree():
		_camera.make_current()
		_camera.reset_smoothing()


func _on_line(id: String, index: int) -> void:
	_heard = _heard or id in ["moretti_form3", "moretti_answer"]
	if id == "moretti_form3":
		match index:
			DIM:
				Sfx.play("overdrive_off", 0.0)
				_light(0.1, Color(0.5, 0.5, 0.58), 0.8)
			LIT:
				Sfx.play("overdrive_on", 0.0)
				player.light.energy = 2.4
				player.visual.modulate = Color(1.5, 1.35, 1.0)
				_light(0.8, Color.WHITE, 0.6)
			CONFESSION:
				Sfx.hush()
				_on_brando = true
				_show_brando(Brando.Pose.STAND)
			AWAY:
				_show_brando(Brando.Pose.LOOK_BACK)
	elif id == "moretti_answer" and index == 1:
		_on_brando = false


## The dialogue holds the game: Elia and Brando are changed from here.
func _light(energy: float, tint: Color, time: float) -> void:
	if _glow:
		_glow.kill()
	_glow = create_tween().set_parallel()
	_glow.tween_property(player.light, "energy", energy, time)
	_glow.tween_property(player.visual, "modulate", tint, time)


func _show_brando(pose: Brando.Pose) -> void:
	brando.dir = signf(player.global_position.x - brando.global_position.x)
	brando.pose = pose
	brando.queue_redraw()


func _physics_process(delta: float) -> void:
	_own_camera.position = _view()
	if get_tree().paused:
		_deaf = 0.2
		_prompt.visible = false
		return
	GameState.lock_input(0.25)
	_t += delta
	_gap -= delta
	_deaf -= delta
	match step:
		Step.LINES:
			if _heard:
				GameState.hushed = true
				_on_brando = false
				_go(Step.VOID)
		Step.VOID:
			if _t >= VOID:
				player.facing = 1 if brando.global_position.x > player.global_position.x else -1
				player.kneeling = true
				_go(Step.KNOCK)
		Step.KNOCK:
			_listen(delta)
		Step.PAUSE:
			if _t >= PurityFilter.PAUSE:
				_go(Step.REPLY)
		Step.REPLY:
			_reply()
		Step.LAST:
			# Back on Elia before the fight; two seconds are more than the camera needs.
			if _heard and (_t > 2.0 or _own_camera.get_screen_center_position().distance_to(to_global(_view())) < 1.0):
				brando.pose = Brando.Pose.CHARGE
				player.rise()
				queue_free()


func _go(next: Step) -> void:
	step = next
	_t = 0.0
	_heard = false


## The player's part: every press of KEYS is a knock, whatever the time between them.
func _listen(delta: float) -> void:
	for key: String in KEYS:
		if Input.is_action_just_pressed(key) and _deaf <= 0.0:
			_asked += 1
	if _asked > 0 and _gap <= 0.0:
		_asked -= 1
		given += 1
		_gap = GAP
		_idle = 0.0
		player.knock()
		brando.flare()
		Sfx.play("knock", 0.04)
		GameState.shake(0.1)  # felt in a gamepad: too light to move the picture
		if given == KNOCKS:
			_prompt.visible = false
			_go(Step.PAUSE)
			return
	_idle += delta
	if _idle >= NUDGE and not _nudged:
		_nudged = true
		GameState.toast("ECO · Adesso le mani le hai.")
	_prompt.visible = _prompt.visible or _idle >= PROMPT


## Three knocks from the charge by the door, on the beat ECO knows, heard before he is seen.
func _reply() -> void:
	if replied < KNOCKS:
		if _t >= replied * PurityFilter.BEAT:
			replied += 1
			_on_brando = true
			brando.pose = Brando.Pose.CHARGE
			brando.flare()
			player.flare()
			Sfx.play("knock_far", 0.04)
	elif _t >= (KNOCKS - 1) * PurityFilter.BEAT + AFTER:
		_show_brando(Brando.Pose.STAND)
		Sfx.set_area(RoomsData.area_of((get_parent() as Room).info))  # the music is back
		_go(Step.LAST)
		GameState.request_dialogue("moretti_answer")


## The middle of the view, in the room: over Elia as always, or as little off him as shows Brando.
func _view() -> Vector2:
	var at := to_local(player.global_position) + _camera.position
	if _on_brando:
		var him := brando.position + _camera.position
		at = at.clamp(him - MARGIN, him + MARGIN)
	var half := get_viewport_rect().size / _own_camera.zoom * 0.5
	return at.clamp(half, (get_parent() as Room).pixel_size() - half)
