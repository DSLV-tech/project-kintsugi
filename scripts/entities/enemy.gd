class_name Enemy
extends CharacterBody2D
## Shared enemy behaviour: health, hit flash, knockback, contact damage, drops,
## armour plate, what the Filo d'oro does to it (can_yank, yank), and what the
## water does to it (_shorted: it breaks down and the wreck stays).
## Movement is scaled by GameState.world_time_scale() (Neural Overdrive).

## The armour plate's colour, for the sparks of a blow that glances off it.
const PLATE_SPARK := Color("a9b2ad")

var hp := 3
var drop := 3
var contact_size := Vector2(14, 10)
var contact: Area2D
var _flash := 0.0
var _kb := 0.0
var _dead := false
## Wears the armour plate: every blow glances off until the Filo d'oro tears it away.
var armored := false
## Set by the player: the wire would catch this enemy now.
var targeted := false
## Where the wire takes hold, from the origin, and the box its aim brackets frame
## (the visible body; empty = the contact box). Each kind sets its own.
var hold := Vector2.ZERO
var aim_box := Rect2()
var _aim: Node2D
var _aim_t := 0.0
## Shorted out by water: the body lies where it fell, dark, sparking now and
## then. It no longer fights, hurts, takes blows or the wire. Set before the
## enemy enters the room, it is placed as a wreck (Room._place_enemy).
var broken := false
var _spark := 0.0
const WRECK := Color(0.42, 0.45, 0.5)
## Held by a drop of the pistola a resina for GLUE_TIME (world time): it does not
## move, attack or hurt, mid-air too, but blows land.
const GLUE_TIME := 3.0
var _glue_t := 0.0
## What its touch leaves where it lands on Elia (HitFx kinds; "" for nothing of its own).
var impact := ""
var impact_color := Palette.HOSTILE


func _ready() -> void:
	add_to_group("enemy")
	collision_layer = Layers.ENEMY
	var bs := CollisionShape2D.new()
	var s := RectangleShape2D.new()
	s.size = contact_size
	bs.shape = s
	add_child(bs)
	contact = Area2D.new()
	contact.collision_layer = 0
	contact.collision_mask = Layers.PLAYER
	contact.monitorable = false
	var cs := CollisionShape2D.new()
	cs.shape = s
	contact.add_child(cs)
	add_child(contact)
	# The wire's aim brackets, drawn above the enemy's own (flipped) drawing.
	if aim_box.size == Vector2.ZERO:
		aim_box = Rect2(-contact_size * 0.5, contact_size)
	_aim = Node2D.new()
	_aim.position = aim_box.get_center()
	_aim.z_index = 1
	_aim.draw.connect(_draw_aim)
	add_child(_aim)
	_setup()
	if broken:
		_wreck_body()


func _setup() -> void:
	pass


func _process(delta: float) -> void:
	_flash = maxf(_flash - delta, 0.0)
	_aim_t += delta
	queue_redraw()
	_aim.queue_redraw()


## True if the blow lands, false if it glances off: only a landed one gives overclock back.
func hit(dmg: int, from: Vector2) -> bool:
	if _dead:
		return false
	if armored:
		_kb = signf(global_position.x - from.x) * 60.0
		Sfx.play("clank")
		Fx.burst(get_parent(), global_position + Vector2(0, -8), PLATE_SPARK, 5, 60.0, Vector2(-signf(_kb), -0.5))
		return false
	hp -= dmg
	_flash = 0.12
	_kb = signf(global_position.x - from.x) * 140.0
	Sfx.play("hit")
	Fx.burst(get_parent(), global_position, Palette.HOSTILE, 6, 70.0, Vector2(signf(_kb), -0.4))
	if hp <= 0:
		_die()
	return true


func _die() -> void:
	_dead = true
	Sfx.play("kill")
	Fx.burst(get_parent(), global_position, Palette.GOLD, 16, 110.0)
	GameState.add_fragments(drop)
	_defeated()
	queue_free()


## What a kind does once beaten, by blows or by the water: its first-time lines.
func _defeated() -> void:
	pass


## Whether the Filo d'oro can catch this enemy now: it holds on to metal plate.
func can_yank() -> bool:
	return armored and not _dead


## Caught by the Filo d'oro and pulled towards `from` (the player's hand): the
## plate is torn off and flies to Elia, and the body stumbles after it.
func yank(from: Vector2) -> void:
	armored = false
	var toward := signf(from.x - global_position.x)
	_kb = toward * 160.0
	_flash = 0.12
	Sfx.play("clank")
	var plate := Plate.new()
	plate.position = global_position + hold
	plate.vel = Vector2(toward * 150.0, -170.0)
	get_parent().add_child(plate)


func glue() -> void:
	if _dead:
		return
	_glue_t = GLUE_TIME
	velocity = Vector2.ZERO
	_kb = 0.0


## True while the resin holds it; the kind's own behaviour stops there.
func _glued(delta: float) -> bool:
	if _glue_t <= 0.0:
		return false
	_glue_t -= delta * GameState.world_time_scale()
	velocity = Vector2.ZERO
	return true


func _draw_aim() -> void:
	if _glue_t > 0.0:
		_draw_glue()
	if targeted:
		Anchor.draw_aim(_aim, aim_box.size * 0.5 + Vector2(4, 4), _aim_t)


## The resin that holds it, drawn from the aim box's centre: poured over the body and
## pooled at its feet. The last half second it shakes and blinks.
func _draw_glue() -> void:
	var h := aim_box.size * 0.5
	var c := Palette.AMBER if _glue_t > 0.5 or fmod(_glue_t, 0.12) < 0.06 else Color(Palette.AMBER, 0.4)
	var art := Art.tex("resin_fx")
	if art:
		var k := Color.WHITE if c.a > 0.5 else Color(1, 1, 1, 0.4)
		var down := Vector2(0, ResinShot.FX_DROP)  # its frames are centred on their middle
		if _glue_t > GLUE_TIME - 0.08:
			Art.draw_frame(_aim, art, 6, 2, down, k)  # opening on it
			return
		var shake := 1.0 / Art.SCALE if _glue_t < 0.5 and fmod(_glue_t, 0.08) < 0.04 else 0.0
		for side in ([0.0] if h.x < 14.0 else [-0.5, 0.5]):
			Art.draw_frame(_aim, art, 6, 3, Vector2(side * h.x + shake, h.y - 3.0) + down, k)
		Art.draw_frame(_aim, art, 6, 4, Vector2(-shake, -h.y * 0.2) + down, k)
		if h.y > 14.0:
			var lump := Art.tex("resin_glue")
			var size := Vector2(lump.get_size()) / Art.SCALE
			for p in [Vector2(-0.45, -0.45), Vector2(0.4, 0.25)]:
				_aim.draw_texture_rect(lump, Rect2(((p * h - size * 0.5) * Art.SCALE).round() / Art.SCALE, size), false, k)
		return
	for p in [Vector2(-0.5, -0.3), Vector2(0.4, 0.1), Vector2(-0.1, 0.6), Vector2(0.55, -0.55)]:
		var at: Vector2 = p * h
		_aim.draw_circle(at, 3.5, c)
		_aim.draw_circle(at + Vector2(-1, -1), 1.2, Palette.GOLD_HOT)


## The painted armour plate ("plate"), centred at `at` (px).
static func draw_plate(ci: CanvasItem, at: Vector2) -> void:
	var art := Art.tex("plate")
	var size := Vector2(art.get_size()) / Art.SCALE
	ci.draw_texture_rect(art, Rect2(at - size * 0.5, size), false)


## The torn plate: thrown towards the wire, it falls to the floor and blinks out.
class Plate extends Node2D:
	var vel := Vector2.ZERO
	var life := 1.4

	func _physics_process(delta: float) -> void:
		life -= delta
		if life <= 0.0:
			queue_free()
			return
		var room := get_parent() as Room
		if vel != Vector2.ZERO:
			vel.y += 800.0 * delta
			position += vel * delta
			if vel.y > 0.0 and room and room.is_ground_at(position + Vector2(0, 4)):
				vel = Vector2.ZERO
				# Its lower edge on the floor's dark lip, wherever in the tile the step ended.
				position.y = floorf((position.y + 4.0) / Room.TILE) * Room.TILE + Art.FLOOR_SINK \
					- Art.tex("plate").get_height() * 0.5 / Art.SCALE
				Sfx.play("clank")
		visible = life > 0.5 or fmod(life, 0.12) < 0.06
		queue_redraw()

	func _draw() -> void:
		Enemy.draw_plate(self, Vector2.ZERO)


## Water shorts out every Repaired body: true while this one lies broken, and
## the kind's own behaviour stops there. Shorting counts as beating it.
func _shorted() -> bool:
	if broken:
		_wreck(get_physics_process_delta_time())
		return true
	var room := get_parent() as Room
	if _dead or room == null or not room.is_water_at(global_position):
		return false
	Sfx.play("zap")
	Sfx.play("wreck")
	Fx.burst(get_parent(), global_position, Palette.ELECTRIC, 16, 120.0)
	GameState.add_fragments(drop)
	broken = true
	_wreck_body()
	_defeated()
	return true


## Out of the fight for good: no blows, no wire, no contact, no glow. It falls
## on its back (a quarter turn: the texel grid stays whole), and the turned
## collision box lets it settle on the floor. Shorted in water, it sinks through
## pontoons and catwalks (ONEWAY) to the solid bottom.
func _wreck_body() -> void:
	_dead = true
	targeted = false
	remove_from_group("enemy")
	collision_layer = 0
	collision_mask = Layers.WORLD
	motion_mode = CharacterBody2D.MOTION_MODE_GROUNDED
	contact.monitoring = false
	_kb = 0.0
	_flash = 0.0
	_glue_t = 0.0  # or the lumps would stay on the wreck for good
	velocity = Vector2.ZERO
	for c in get_children():
		if c is PointLight2D:
			c.queue_free()
	var d: Variant = get("dir")
	rotation = -PI * 0.5 * (float(d) if d != null else 1.0)


## A wreck sinks slowly in water and drops on dry floor; sparks now and then.
func _wreck(delta: float) -> void:
	var room := get_parent() as Room
	var wet := room != null and room.is_water_at(global_position)
	velocity.x = move_toward(velocity.x, 0.0, 400.0 * delta)
	velocity.y = minf(velocity.y + (150.0 if wet else 800.0) * delta, 40.0 if wet else 300.0)
	move_and_slide()
	_spark -= delta
	if _spark <= 0.0:
		_spark = randf_range(0.8, 2.4)
		Fx.burst(get_parent(), global_position + Vector2(randf_range(-8, 8), randf_range(-4, 4)), Palette.ELECTRIC, 3, 40.0)


## move_and_slide for a kind that leaps: its velocity stays in world time, so with
## the Overdrive on a leap keeps its height and length and only takes longer.
func _slide_world(ts: float) -> void:
	velocity *= ts
	move_and_slide()
	velocity /= ts


func _touch_player() -> void:
	for b in contact.get_overlapping_bodies():
		if b is Player:
			_strike(b, impact, impact_color)


## Hurts Elia; if the blow lands, `kind` (a HitFx) marks it on him, on the side it
## came from. True if it landed.
func _strike(player: Player, kind := "", tint := Palette.HOSTILE) -> bool:
	var side := signf(player.global_position.x - global_position.x)
	if side == 0.0:
		side = -player.facing
	var at := player.global_position + Vector2(-side * 5.0, -float(HitFx.HEIGHT.get(kind, 14.0)))
	if not player.hurt(1, global_position):
		return false
	if kind != "":
		HitFx.play(get_parent(), at, kind, side, tint)
	return true


func _tint(base: Color) -> Color:
	if broken:
		return base * WRECK
	return Sprites.FLASH if _flash > 0.0 else base
