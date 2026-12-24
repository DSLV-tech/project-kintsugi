class_name Boss
extends Enemy
## What the standing bosses of Acts IV and V share (Archivista, UltimoModello, Valli):
## it waits until Elia comes within NOTICE px, then its intro lines play and the
## shutters drop; at half health it turns angry (quicker); beaten, it falls, its end
## lines play, the doors open and the room keeps it gone (Room checks end_beat).
## A kind fills in _fight (one physics step of the fight, velocity.x included),
## _takes_blow and _draw. Origin at the body's centre: feet at +half_h.

const GRAVITY := 900.0
const NOTICE := 200.0

## Named like the other bosses' constants: the HUD's boss bar reads them.
var HP := 18
var TITLE := ""
var half_h := 30.0
var intro_beat := ""
var end_beat := ""
var spark := Palette.HOSTILE  ## its sparks when hit
var wake_sound := "charge"  ## as it notices Elia, and as it turns angry
var down_sound := "kill"
var dir := -1.0
var _t := 0.0
var _state_t := 0.0
var _noticed := false
var _angry := false
var _beaten_t := -1.0  ## since it was beaten, s; < 0 while it fights
var _hit_t := 0.0  ## the flinch pose after a blow, s left
var _clank_t := 0.0  ## a blow that glanced off, s left
var poise := 0  ## blows in a row it stands for outside its openings; 0: any number
var _blows := 0
var _blows_t := 0.0  ## until the row is forgotten, s
var _left := 0.0  ## how far it may go, room x
var _right := 0.0


func _setup() -> void:
	hp = HP
	collision_mask = Layers.WORLD
	floor_snap_length = 6.0
	var room := get_parent() as Room
	_left = Room.TILE * 3.0 if room else position.x - 300.0
	_right = room.width * Room.TILE - Room.TILE * 3.0 if room else position.x + 300.0
	add_to_group("boss")


func _physics_process(delta: float) -> void:
	var dt := delta * GameState.world_time_scale()
	_t += dt
	_hit_t = maxf(_hit_t - dt, 0.0)
	_clank_t = maxf(_clank_t - dt, 0.0)
	_blows_t = maxf(_blows_t - dt, 0.0)
	if _blows_t <= 0.0:
		_blows = 0
	velocity.y = minf(velocity.y + GRAVITY * dt, 400.0)
	if _beaten_t >= 0.0:
		_beaten_t += dt
		velocity.x = 0.0
		_slide_world(GameState.world_time_scale())
		return
	var player := get_tree().get_first_node_in_group("player") as Player
	velocity.x = 0.0
	var held := _glued(delta)
	if player and not _noticed and global_position.distance_to(player.global_position) < NOTICE:
		_noticed = true
		GameState.story_beat.call_deferred(intro_beat)
		_seal(true)
		_on_notice()
	if player and _noticed and not held:
		_state_t -= dt
		_fight(dt, player)
	_move()
	if _noticed and not held and not _dead:  # a parried cone may have just beaten it
		_touch_player()


func _fight(_dt: float, _player: Player) -> void:
	pass


## One step of movement once velocity is set: physics, within the arena.
func _move() -> void:
	_slide_world(GameState.world_time_scale())
	position.x = clampf(position.x, _left, _right)


func _on_notice() -> void:
	Sfx.play(wake_sound)


## Half health: quicker from now on.
func _on_angry() -> void:
	Sfx.play(wake_sound)
	GameState.shake(0.5)


## Whether a blow from `from` lands now; otherwise it glances off.
func _takes_blow(_from: Vector2) -> bool:
	return true


## Elia stands on a catwalk, over the blows it strikes from the floor.
func _above(player: Player) -> bool:
	return player.is_on_floor() and player.global_position.y < global_position.y + half_h - 44.0


## Whether it is in one of its openings: blows there are earned, and do not add up.
func _is_open() -> bool:
	return false


## Struck `poise` times in a row, it has had enough: true once, and the kind breaks away.
func _pressed() -> bool:
	if poise == 0 or _blows < poise:
		return false
	_blows = 0
	return true


## The room left behind it, px.
func _room_behind() -> float:
	return position.x - _left if dir > 0.0 else _right - position.x


func _seal(sealed: bool) -> void:
	var room := get_parent() as Room
	if room:
		room.seal_doors(sealed)


## The HUD shows the boss bar from the intro until it is beaten.
func boss_active() -> bool:
	return _noticed and not _dead


func _enter_state(time: float) -> void:
	_state_t = time


## Faces Elia, unless he stands right on top of it.
func _face(player: Player) -> void:
	var dx := player.global_position.x - global_position.x
	if absf(dx) > 6.0:
		dir = signf(dx)


func hit(dmg: int, from: Vector2) -> bool:
	if _dead:
		return false
	if not _takes_blow(from):
		Sfx.play("clank")
		_clank_t = 0.2
		Fx.burst(get_parent(), global_position + Vector2(signf(from.x - global_position.x) * 10.0, -10), Palette.TEXT, 4, 50.0, Vector2(signf(from.x - global_position.x), -0.5))
		return false
	if not _is_open() and _glue_t <= 0.0:
		_blows += 1
		_blows_t = 1.5
	hp -= dmg
	_flash = 0.12
	_hit_t = 0.25
	Sfx.play("hit")
	Fx.burst(get_parent(), global_position, spark, 6, 70.0, Vector2(signf(global_position.x - from.x), -0.4))
	if hp <= 0:
		_die()
	elif not _angry and hp <= HP / 2:
		_angry = true
		_on_angry()
	return true


func _die() -> void:
	_dead = true
	_seal(false)
	_glue_t = 0.0
	_beaten_t = 0.0
	remove_from_group("enemy")
	collision_layer = 0
	contact.monitoring = false
	GameState.add_fragments(drop)
	Sfx.play(down_sound)
	GameState.shake(0.8)
	Fx.burst(get_parent(), global_position, spark, 16, 110.0)
	_on_beaten()
	GameState.story_beat.call_deferred(end_beat)
	_flash = 0.0
	queue_redraw()  # the dialogue pauses the tree: draw it unflashed before that


func _on_beaten() -> void:
	pass


## Its shots of this `kind` still in the room fall apart: beaten, it hurts no more.
func _drop_shots(kind: Variant) -> void:
	for n in get_parent().get_children():
		if is_instance_of(n, kind):
			Fx.burst(get_parent(), n.position, spark, 3, 40.0)
			n.queue_free()


## A soft glow while angry, white otherwise.
func _glow(hue: Color) -> Color:
	if _angry and _beaten_t < 0.0:
		return Color.WHITE.lerp(hue, 0.12 + 0.1 * sin(_t * 8.0))
	return Color.WHITE


## Frame `f` of `sheet` (`frames` poses, painted facing left), its bottom at `feet`.
func _draw_pose(sheet: Texture2D, f: int, feet: Vector2, hue: Color, frames := 6) -> void:
	draw_set_transform(Vector2.ZERO, 0.0, Vector2(-dir, 1.0))
	Art.draw_frame(self, sheet, frames, f, feet, _tint(_glow(hue)), Art.CHARACTER)
	draw_set_transform(Vector2.ZERO)
