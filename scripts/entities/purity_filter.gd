class_name PurityFilter
extends Node2D
## The Soglia's sensory filter (docs/narrativa.md): three shafts of blinding light
## under the painted panels, in the way from door 1 to door 2. By eye they are
## always lit; they burn on ECO's rhythm, three beats and a pause ("Tre colpi, una
## pausa"), and only Chiodo tells when: he growls while they burn, barks and goes
## through when they rest (Chiodo._guide). Burned, Elia loses one Integrity and is
## set down on the side he came from; dashing does not save him, and with the
## Overdrive on the shafts never rest. Once he is past them all they go out for
## good (soglia_end). With no Chiodo in the room (an old save) the shafts show it.
## Nobody can be shut in: between two shafts there is always safe floor, and the
## Overdrive always runs out.

const HALF := 30.0  ## half the width that burns, px
const WIDE := 42.0  ## half the width drawn: the soft edge does not burn
const BEAT := 0.7  ## s between two beats
const BEATS := 3
const PAUSE := 1.6  ## s of rest after them
const GRACE := 0.2  ## s from the first beat before the light burns
const CROSS := 0.8  ## s of rest Chiodo needs left to go through
const FROM := 32.0  ## top of the light: the ceiling's underside

const Beam := preload("res://scripts/beam_fx.gd")

var shafts: Array = []  ## centres, room px, in the order Elia meets them
var floor_y := 0.0
var _beams: Array[Beam] = []
var caught_t := 0.0  ## since the last burn it counts down, s
var _t := 0.0  ## into the cycle
var _k := 1.0  ## fades to 0 once passed
var _done := false
var _was_overdrive := false
var _caught := 0  ## which shaft burned last
var _side: Array[float] = []  ## where Elia last stood clear of each: 1 right, -1 left


func _ready() -> void:
	add_to_group("filter")
	z_index = 5  # over Elia: inside the light he is hard to see
	for s in shafts:
		_side.append(1.0)
		var beam := Beam.new(preload("res://shaders/light_shaft.gdshader"))
		var foot := Vector2(float(s), floor_y + Art.FLOOR_SINK)
		beam.box = Rect2(foot.x - WIDE, FROM, WIDE * 2.0, foot.y - FROM)
		beam.put({"foot": foot, "tall": foot.y - FROM, "half_wide": WIDE})
		add_child(beam)
		_beams.append(beam)


func _physics_process(delta: float) -> void:
	caught_t = maxf(caught_t - delta, 0.0)
	_glow()
	if _done:
		_k = move_toward(_k, 0.0, delta)
		if _k <= 0.0:
			queue_free()
		return
	var player := get_tree().get_first_node_in_group("player") as Player
	if player == null or player.dead:
		return
	_beat(delta)
	for i in shafts.size():
		var dx: float = player.global_position.x - float(shafts[i])
		if absf(dx) >= HALF:
			_side[i] = signf(dx)
		elif burning() and player.hazard_cd <= 0.0:
			_caught = i
			caught_t = 0.6
			player.last_safe = Vector2(float(shafts[i]) + _side[i] * (HALF + 16.0), floor_y)
			player.hazard_hit()
			return
	if player.is_on_floor() and is_nan(next_shaft(player.global_position.x)) \
			and GameState.memories_read.has("soglia_enter"):
		_done = true
		Sfx.play("overdrive_off", 0.0)
		GameState.story_beat("soglia_end")


## The clock, in real time: the Overdrive slows the world, not the filter.
func _beat(delta: float) -> void:
	if GameState.overdrive:
		if not _was_overdrive:
			_t = 0.0
			GameState.toast("Overclock rilevato: i fasci restano accesi")
		_t = minf(_t + delta, BEAT)
	else:
		var before := _t
		_t += delta
		if _t >= BEAT * BEATS + PAUSE:
			_t = 0.0
			before = -1.0
		for i in BEATS:
			if before < i * BEAT and _t >= i * BEAT:
				Sfx.play("monitor", 0.0)
	_was_overdrive = GameState.overdrive


func active() -> bool:
	return not _done


## The pause: the light is harmless.
func resting() -> bool:
	return _t >= BEAT * BEATS


func burning() -> bool:
	return not resting() and _t >= GRACE


## Enough of the pause left to go through.
func can_cross() -> bool:
	return resting() and BEAT * BEATS + PAUSE - _t >= CROSS


## The first shaft Elia, at `x`, is not past; NAN when none is left.
func next_shaft(x: float) -> float:
	for s in shafts:
		if x > float(s) - HALF:
			return s
	return NAN


func shaft_at(x: float) -> bool:
	return shafts.any(func(s: float) -> bool: return absf(x - s) < HALF + 4.0)


func _glow() -> void:
	var alone := get_tree().get_nodes_in_group("companion").is_empty()
	for i in shafts.size():
		var color := Color(1, 1, 1, 0.6)
		if caught_t > 0.0 and i == _caught:
			color = Palette.HOSTILE
		elif alone:
			color = Color(Palette.HOSTILE, 0.8) if not resting() else Color(1, 1, 1, 0.25)
		color.a *= _k
		_beams[i].put({"tint": color, "t": Time.get_ticks_msec() / 1000.0})
