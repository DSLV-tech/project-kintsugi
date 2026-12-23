class_name Crawler
extends Enemy
## Ground patroller: a Reject, a failed reanimation that walks ledges ('C'); an
## armoured one ('R') wears the armour plate on its chest.
## Origin at the centre of a body as tall as the player: feet at +HALF_H.

const HALF_H := 15.0

## Where the plate sits on the chest in "reject" (texels, from the frame's top-left
## to the plate's centre), and how the chest moves in each frame that has one.
const PLATE_AT := Vector2i(43, 41)
const CHEST_SHIFT := {1: Vector2i(0, -1), 2: Vector2i(0, -1), 3: Vector2i(-1, 2), 6: Vector2i(5, -1)}

const SPEED := 30.0
const GRAVITY := 800.0

var dir := -1.0
var _t := 0.0


func _init() -> void:
	contact_size = Vector2(14, HALF_H * 2.0)
	hold = Vector2(0, -12)  # the plate
	aim_box = Rect2(-10, -24, 20, 35)  # head to feet
	impact = "grab"
	impact_color = Color("b0643a")  # rust


func _setup() -> void:
	hp = 3
	drop = 3
	collision_mask = Layers.WORLD | Layers.ONEWAY
	floor_snap_length = 4.0
	var l := Fx.make_light(Palette.HOSTILE, 0.35, 0.25)
	add_child(l)


func _defeated() -> void:
	GameState.story_beat.call_deferred("first_reject")


func _physics_process(delta: float) -> void:
	if _shorted() or _glued(delta):
		return
	var ts := GameState.world_time_scale()
	_t += delta * ts
	var room := get_parent() as Room
	if is_on_floor() and room:
		# Only a wall ahead turns it: knocked against one behind, it would turn every frame.
		if (is_on_wall() and get_wall_normal().x * dir < 0.0) or not room.is_ground_at(global_position + Vector2(dir * 9.0, HALF_H + 1.0)) \
				or room.is_door_at(global_position + Vector2(dir * 9.0, 0)):
			dir = -dir
	_kb = move_toward(_kb, 0.0, 600.0 * delta)
	velocity.x = dir * SPEED * ts + _kb
	velocity.y = minf(velocity.y + GRAVITY * delta * ts, 300.0)
	move_and_slide()
	_touch_player()


func _draw() -> void:
	draw_set_transform(Vector2.ZERO, 0.0, Vector2(dir, 1.0))
	var art := Art.tex("reject")
	if art:
		# Sheet: 4 walk frames, wind-up, swipe, flinch. Painted facing left.
		draw_set_transform(Vector2.ZERO, 0.0, Vector2(-dir, 1.0))
		var f := 6 if _flash > 0.0 or broken else int(_t * 6.0) % 4
		Art.draw_frame(self, art, 7, f, Vector2(0, HALF_H + Art.FLOOR_SINK), _tint(Color.WHITE), Art.CHARACTER)
		if armored:
			var cell := Vector2(art.get_width() / 7, art.get_height()) / Art.SCALE
			var top_left := Vector2(-cell.x * 0.5, HALF_H - cell.y)
			Enemy.draw_plate(self, top_left + Vector2(PLATE_AT + CHEST_SHIFT.get(f, Vector2i.ZERO)) / Art.SCALE)
	else:
		var f := int(_t * 8.0) % 4
		Sprites.frame(self, Sprites.CRAWLER, f, Sprites.CRAWLER_SIZE, Sprites.CRAWLER_OFFSET + Vector2(0, HALF_H - 7.0), _tint(Color.WHITE))
		var eye := Palette.HOSTILE
		eye.a = 0.7 + 0.3 * sin(_t * 6.0)
		draw_rect(Rect2(4, -1, 2, 2), eye)
	draw_set_transform(Vector2.ZERO)
