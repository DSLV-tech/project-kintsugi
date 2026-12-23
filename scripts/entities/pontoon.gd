class_name Pontoon
extends AnimatableBody2D
## A floating platform ('g' runs in the layouts): one-way on top, it rides the
## flood's surface and rests on its own row (on the floor below) when the water is
## lower. It never rises closer than HEADROOM to the solid above it.
## Drawn with the Gemini sprite, a deck on a float tank: every run is three tiles wide.
## It creaks ("creak", heard nearby) when it lifts off, when it settles, and now
## and then while it rides the water; the pontoons of a room take turns.

const DEPTH := 8.0  ## thickness, px
const DRAFT := 3.0  ## the deck stays this far above the water
const HEADROOM := 32.0
const CREAK_DB := -4.0
const CREAK_REACH := 360.0  ## px, where it falls silent
const STILL_AFTER := 0.25  ## s without a step: it has stopped (its steps are half-texel snaps)
const CREAK_TURN := 1500  ## ms before another pontoon may creak

## When the next creak may sound, for all pontoons (ms).
static var _quiet_until := 0

var width := 48.0
var rest := 0.0  ## deck y at rest
var ceiling := 0.0  ## highest deck y allowed
var flood: Flood
var _creak: AudioStreamPlayer2D
var _creak_t := 0.0
var _still := STILL_AFTER
var _moving := false


func _ready() -> void:
	collision_layer = Layers.ONEWAY
	collision_mask = 0
	sync_to_physics = true
	var cs := CollisionShape2D.new()
	var s := RectangleShape2D.new()
	s.size = Vector2(width, DEPTH)
	cs.shape = s
	cs.position = Vector2(width * 0.5, DEPTH * 0.5)
	cs.one_way_collision = true
	add_child(cs)
	position.y = _deck()
	var sound: AudioStream = Sfx.sounds().get("creak")
	if sound:
		_creak = AudioStreamPlayer2D.new()
		_creak.stream = sound
		_creak.bus = &"Effetti"
		_creak.volume_db = CREAK_DB
		_creak.max_distance = CREAK_REACH
		_creak.position = Vector2(width * 0.5, 0.0)
		add_child(_creak)


func _deck() -> float:
	if flood == null:
		return rest
	return clampf(snappedf(flood.level - DRAFT, 1.0 / Art.SCALE), ceiling, rest)


func _physics_process(delta: float) -> void:
	var y := _deck()
	_still += delta
	if y != position.y:
		position.y = y
		_still = 0.0
		queue_redraw()  # the sprite is cut at the floor below
	_sound(delta)


func _sound(delta: float) -> void:
	if _creak == null:
		return
	var moving := _still < STILL_AFTER
	if moving != _moving:  # lifted off, or settled
		_moving = moving
		_creak_t = randf_range(0.05, 0.4)
	if _creak_t <= 0.0:
		return
	_creak_t -= delta
	if _creak_t > 0.0:
		return
	if _moving:
		_creak_t = randf_range(4.0, 8.0)
	var now := Time.get_ticks_msec()
	if now >= _quiet_until:
		_quiet_until = now + CREAK_TURN
		_creak.pitch_scale = randf_range(0.9, 1.1)
		_creak.play()


func _draw() -> void:
	var art := Art.tex("pontoon")
	# The tank hangs deeper than the DEPTH it rests on: cut it at the floor, so
	# at rest it sits in the floor instead of over it.
	var h := minf(art.get_height() / Art.SCALE, rest + DEPTH - position.y)
	draw_texture_rect_region(art, Rect2(0, 0, width, h), Rect2(0, 0, art.get_width(), h * Art.SCALE))
