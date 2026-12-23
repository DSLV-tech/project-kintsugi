class_name EcoZero
extends Boss
## Eco-0, the resin double ('E'): the secret boss in the Deposito degli Scarti, behind
## the Officina's door that opens once every memory is found. Elia's shape made of
## what was thrown away. It has no moves of its own: it plays Elia's back, DELAY
## behind him, along the very path he took. His hesitations, staged:
## - where he stopped, it comes on and catches him: touching it hurts;
## - where he struck, it strikes (its arm draws back first: the future of an echo is
##   known), and Elia there is hurt;
## - where he dashed, it dashes too and leaves resin drops on the floor (Drop), which
##   hurt for a while.
## Blows always land. Angry, the delay shrinks. In the Overdrive the echo slows like
## everything else, so it falls further behind (at most MAX_LAG).
## Beaten, it melts into a puddle; eco_zero_end plays and it is gone for good.

const HALF_H := 18.0
const DELAY := 72  ## frames behind Elia (1.2 s)
const DELAY_ANGRY := 48
const MAX_LAG := 180  ## frames: the Overdrive can leave it this far behind at most
const RISE := 0.8  ## melting down where it stood and rising in his footsteps, s
const TELL := 12  ## frames before a replayed blow when the arm draws back
const PUNCH_REACH := 30.0
const PUNCH_SHOW := 0.15
const DROP_EVERY := 3  ## frames between resin drops while it dashes

## One physics step of Elia, as recorded.
class Step:
	var feet := Vector2.ZERO
	var grounded := true
	var attack := false
	var dash := false
	var facing := 1.0

var _steps: Array[Step] = []
var _cursor := 0.0  ## index into _steps of the step being played
var _played := -1  ## last whole step played
var _rise_t := 0.0
var _punch_t := 0.0
var _hurry := 0.0  ## frames of delay still to make up (it turned angry)
var _drop_n := 0
var _air := false
var _falling := false


func _init() -> void:
	HP = 22
	TITLE = "Eco-0"
	impact = "grab"
	impact_color = Color(0.85, 0.35, 0.2)
	half_h = HALF_H
	intro_beat = "eco_zero_intro"
	end_beat = "eco_zero_end"
	spark = Palette.AMBER
	wake_sound = "eco_rise"
	down_sound = "eco_melt"
	contact_size = Vector2(12, HALF_H * 2.0)
	aim_box = Rect2(-12, -24, 24, 42)


func _setup() -> void:
	super._setup()
	drop = 40
	var glow := Fx.make_light(Color(0.85, 0.35, 0.2), 0.35, 0.35)
	glow.position = Vector2(0, -10)
	add_child(glow)


func _on_notice() -> void:
	super._on_notice()
	_rise_t = RISE + float(DELAY) / 60.0


func _physics_process(delta: float) -> void:
	var player := get_tree().get_first_node_in_group("player") as Player
	if player and _noticed and not _dead:
		_record(player)  # also while the resin holds it: his path has no gaps
	super._physics_process(delta)


func _on_angry() -> void:
	super._on_angry()
	_hurry = DELAY - DELAY_ANGRY


func _record(player: Player) -> void:
	var s := Step.new()
	s.feet = player.global_position
	s.grounded = player.is_on_floor()
	s.attack = player.attack_t > 0.0
	s.dash = player.dashing
	s.facing = float(player.facing)
	_steps.append(s)


func _fight(dt: float, player: Player) -> void:
	_rise_t = maxf(_rise_t - dt, 0.0)
	_punch_t = maxf(_punch_t - dt, 0.0)
	var delay := DELAY_ANGRY if _angry else DELAY
	if _steps.size() <= delay:
		return  # still melting where it stood
	if _played < 0:
		_cursor = 0.0
	var pace := GameState.world_time_scale()
	var gain := minf(_hurry, 0.25 * pace)
	_hurry -= gain
	# Past MAX_LAG it keeps up, and after the resin let it go it runs his path at double
	# speed until it is back within it: it never skips a piece.
	_cursor += clampf(_steps.size() - 1 - MAX_LAG - _cursor, pace, 2.0) + gain
	_cursor = minf(_cursor, _steps.size() - 1 - delay)
	var at := int(_cursor)
	while _played < at:
		_played += 1
		_replay(_played, player)
	# Forget what it has played (keeping the tell's look-ahead intact).
	if _played > 120:
		_steps.assign(_steps.slice(60))
		_played -= 60
		_cursor -= 60.0


func _replay(i: int, player: Player) -> void:
	var s: Step = _steps[i]
	var prev: Step = _steps[i - 1] if i > 0 else s
	_air = not s.grounded
	_falling = _air and s.feet.y > prev.feet.y
	dir = s.facing
	velocity.x = (s.feet.x - prev.feet.x) * 60.0
	if s.attack and not prev.attack:
		_punch(player)
	if s.dash:
		_drop_n += 1
		if _drop_n % DROP_EVERY == 0:
			var d := Drop.new()
			d.position = get_parent().to_local(s.feet + Vector2(-dir * 6.0, -8.0))
			get_parent().add_child(d)
		if _drop_n == 1:
			Sfx.play("eco_dash")
	else:
		_drop_n = 0
	global_position = s.feet - Vector2(0, HALF_H)


## Replays one of his blows: Elia where it lands is hurt.
func _punch(player: Player) -> void:
	_punch_t = PUNCH_SHOW
	Sfx.play("eco_punch")
	var ahead := (player.global_position.x - global_position.x) * dir
	if ahead > -4.0 and ahead < PUNCH_REACH and absf(player.global_position.y - (global_position.y + HALF_H)) < 28.0:
		_strike(player, "punch", Color(0.85, 0.35, 0.2))


## A blow coming in the next TELL steps it will play: the arm draws back.
func _tell() -> bool:
	for k in range(_played + 1, mini(_played + 1 + TELL, _steps.size())):
		if _steps[k].attack and not _steps[k - 1].attack:
			return true
	return false


## Melted down before it rises in his footsteps: nothing to hit, nothing that hurts.
func _takes_blow(_from: Vector2) -> bool:
	return _played >= 0


func _touch_player() -> void:
	if _played > 1:  # the overlaps are still those of the puddle on the first steps
		super._touch_player()


## While it replays, it goes where he went: no physics of its own.
func _move() -> void:
	if _noticed and _played >= 0:
		return
	super._move()


func _on_beaten() -> void:
	_drop_shots(Drop)


func _draw() -> void:
	var a := Art.tex("eco_zero")
	var b := Art.tex("eco_zero_b")
	if a == null or b == null:
		draw_rect(Rect2(-6, -HALF_H, 12, HALF_H * 2.0), _tint(Color(0.55, 0.18, 0.12, 0.85)))
		return
	# Sheet A (eco_zero.png): idle, run, jump, punch, dash dripping, hit.
	# Sheet B (eco_zero_b.png): idle, second run, falling, punch drawn back, melting to its
	# knees, a puddle with shards. Same scale and feet; both painted facing left.
	var sheet := a
	var f := 0
	if _beaten_t >= 0.0:
		sheet = b
		f = 4 if _beaten_t < 0.9 else 5
	elif _noticed and _played < 0:
		# Melting where it stood, then gone until it rises in his footsteps.
		if _rise_t > float(DELAY) / 60.0:
			sheet = b
			f = 4
		else:
			sheet = b
			f = 5
	elif _punch_t > 0.0:
		f = 3
	elif _hit_t > 0.0:
		f = 5
	elif _drop_n > 0:
		f = 4
	elif _air:
		sheet = b if _falling else a
		f = 2
	elif _tell():
		sheet = b
		f = 3
	elif absf(velocity.x) > 20.0:  # A1, B1
		sheet = b if int(_t * 7.0) % 2 == 1 else a
		f = 1
	else:  # A0, B0: swaying
		sheet = b if int(_t * 1.6) % 2 == 1 else a
	# Translucent resin: a little of the room shows through.
	var see := Color(1, 1, 1, 0.88)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2(-dir, 1.0))
	Art.draw_frame(self, sheet, 6, f, Vector2(0, HALF_H + Art.FLOOR_SINK), _tint(_glow(Palette.AMBER)) * see, Art.CHARACTER)
	draw_set_transform(Vector2.ZERO)


## A drop of resin shed while the echo dashes: it falls to the floor and lies there
## for LIFE, hurting Elia if he steps in it; it blinks out in its last half second.
class Drop extends Area2D:
	const LIFE := 2.5
	const GRAVITY := 700.0
	var vel := Vector2(0, -40)
	var life := LIFE
	var landed := false
	var half := 5  ## half as wide as it lies, texels
	var dark := Color(0.42, 0.12, 0.08)
	var mid := Color(0.7, 0.25, 0.14)
	var glint := Palette.GOLD_HOT * Color(1, 0.8, 0.7)

	func _ready() -> void:
		collision_layer = 0
		collision_mask = Layers.PLAYER
		monitorable = false
		var cs := CollisionShape2D.new()
		var s := RectangleShape2D.new()
		s.size = Vector2(half * 2.0 / Art.SCALE + 1.0, 4)
		cs.shape = s
		cs.position = Vector2(0, -2)
		add_child(cs)

	func _physics_process(delta: float) -> void:
		var dt := delta * GameState.world_time_scale()
		life -= dt
		var room := get_parent() as Room
		if life <= 0.0 or room == null:
			queue_free()
			return
		if not landed:
			vel.y += GRAVITY * dt
			var next := position + vel * dt
			if vel.y > 0.0 and room.is_ground_at(next):
				landed = true
				position = Vector2(snappedf(position.x, 1.0 / Art.SCALE), floorf(next.y / Room.TILE) * Room.TILE)
				Sfx.play("stick", 0.1)
			else:
				position = next
		else:
			for b in get_overlapping_bodies():
				if b is Player:
					b.corrode(1, global_position)
		queue_redraw()

	## On the texel grid: a falling drop, then a flat lump with a glint.
	func _draw() -> void:
		if life < 0.5 and fmod(life, 0.16) < 0.08:
			return
		var tx := 1.0 / Art.SCALE
		if not landed:
			draw_rect(Rect2(Vector2(-tx, -tx * 3.0), Vector2(tx * 2.0, tx * 3.0)), mid)
			return
		draw_rect(Rect2(Vector2(-tx * half, -tx * 2.0), Vector2(tx * half * 2.0, tx * 2.0)), dark)
		draw_rect(Rect2(Vector2(-tx * (half - 2), -tx * 3.0), Vector2(tx * (half - 2) * 2.0, tx)), mid)
		draw_rect(Rect2(Vector2(-tx, -tx * 3.0), Vector2(tx, tx)), glint)
