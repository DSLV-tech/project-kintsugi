class_name ResinShot
extends Node2D
## A drop from the pistola a resina: it flies straight from Elia's fist. On an
## enemy it sets and holds it in place (Enemy.glue); on a wall it hardens into a
## Foothold, a step Elia builds himself; anything else and it splats.

const SPEED := 360.0
const RANGE := 176.0  ## then it falls apart in the air, px
const LEN := 6.0  ## how far ahead of its centre it touches, px

var dir := 1.0
var _flown := 0.0


func _physics_process(delta: float) -> void:
	var room := get_parent() as Room
	var step := SPEED * delta
	# Sub-steps of at most half a tile: the drop must not skip a thin wall.
	var n := ceili(step / 8.0)
	for i in n:
		position.x += dir * step / n
		_flown += step / n
		var tip := global_position + Vector2(dir * LEN * 0.5, 0)
		for e in get_tree().get_nodes_in_group("enemy"):
			var foe := e as Enemy
			if foe and Rect2(foe.global_position + foe.aim_box.position, foe.aim_box.size).has_point(tip):
				foe.glue()
				_splat()
				return
		if room and room.tile_at_world(tip) == "#":
			var t := float(Room.TILE)
			var face := floorf(tip.x / t) * t + (0.0 if dir > 0.0 else t)
			var hold := Foothold.new()
			hold.position = Vector2(face - dir * Foothold.SIZE.x * 0.5, roundf(position.y))
			hold.dir = dir
			room.add_child(hold)
			Sfx.play("stick")
			queue_free()
			return
		if _blocked(tip):
			_splat()
			return
	if _flown > RANGE:
		_splat()
	queue_redraw()


## Something solid that is not a wall tile (a cracked wall, a shutter): no step
## there, since it goes away.
func _blocked(at: Vector2) -> bool:
	var q := PhysicsPointQueryParameters2D.new()
	q.position = at
	q.collision_mask = Layers.WORLD
	return not get_world_2d().direct_space_state.intersect_point(q, 1).is_empty()


func _splat() -> void:
	Fx.burst(get_parent(), global_position, Palette.AMBER, 5, 50.0)
	Sfx.play("stick")
	queue_free()


func _draw() -> void:
	var art := Art.tex("resin_drop")
	if art:
		# Painted flying right, the streak behind it; mirrored when it flies left.
		var size := Vector2(art.get_size()) / Art.SCALE
		draw_set_transform(Vector2.ZERO, 0.0, Vector2(dir, 1.0))
		draw_texture_rect(art, Rect2(Vector2(-size.x * 0.65, -size.y * 0.5), size), false)
		draw_set_transform(Vector2.ZERO)
		return
	draw_line(Vector2(-dir * 7.0, 0), Vector2.ZERO, Color(Palette.AMBER, 0.45), 2.0)
	draw_circle(Vector2.ZERO, 2.5, Palette.AMBER)
	draw_circle(Vector2(dir * 0.8, -0.8), 1.0, Palette.GOLD_HOT)


## Hardened resin on a wall face: a one-way step for LIFE seconds, blinking
## out over the last second. Origin at the centre of its top edge.
class Foothold extends StaticBody2D:
	const SIZE := Vector2(14, 5)
	const LIFE := 5.0

	var dir := 1.0  ## the way the drop flew: the wall is on this side
	var life := LIFE

	func _ready() -> void:
		collision_layer = Layers.ONEWAY
		collision_mask = 0
		var cs := CollisionShape2D.new()
		var s := RectangleShape2D.new()
		s.size = SIZE
		cs.shape = s
		cs.position = Vector2(0, SIZE.y * 0.5)
		cs.one_way_collision = true
		add_child(cs)
		Fx.burst(get_parent(), position, Palette.AMBER, 6, 40.0)

	func _physics_process(delta: float) -> void:
		life -= delta
		if life <= 0.0:
			Fx.burst(get_parent(), position, Palette.AMBER, 4, 30.0)
			queue_free()
			return
		visible = life > 1.0 or fmod(life, 0.16) < 0.1
		queue_redraw()

	func _draw() -> void:
		var art := Art.tex("resin_step")
		if art:
			# Painted with the wall on its right, flat top on the collision's top edge.
			var size := Vector2(art.get_size()) / Art.SCALE
			draw_set_transform(Vector2.ZERO, 0.0, Vector2(dir, 1.0))
			draw_texture_rect(art, Rect2(Vector2(SIZE.x * 0.5 - size.x, -1.0), size), false)
			draw_set_transform(Vector2.ZERO)
			return
		# A lump wider at the wall, thinning out towards the open side.
		var w := SIZE.x * 0.5
		var pts := PackedVector2Array([
			Vector2(dir * w, -1), Vector2(-dir * (w - 3), 0), Vector2(-dir * w, 2),
			Vector2(-dir * (w - 4), SIZE.y - 1), Vector2(dir * w, SIZE.y + 2),
		])
		draw_colored_polygon(pts, Palette.AMBER)
		draw_line(Vector2(-dir * (w - 3), 0), Vector2(dir * w, -1), Palette.GOLD_HOT, 1.0)
