class_name Brando
extends Node2D
## Brando, Soggetto 13 (C4): the saboteur from the tank beside Elia's. He is no foe and
## takes no blows. In the Ascensore ('b') he holds Elia up while brando_meet plays, then
## walks off to keep the Aurea's machines busy; in Moretti's office he kneels over his
## charge (Moretti places him). Origin at the feet. Painted (brando.png) facing right:
## standing, walking, over a charge, looking back.

enum Pose { STAND, WALK, CHARGE, LOOK_BACK }

const SCENE := "brando_meet"
const WALK := 62.0
const FLARE := 0.35

var pose := Pose.STAND
var dir := 1.0
var leaving := false
var _t := 0.0
var _flare_t := 0.0  ## his seams lit by a knock, s left
var _seams: PointLight2D


func _ready() -> void:
	get_parent().move_child.call_deferred(self, 0)  # over the floor, behind Elia and what he fights
	var eye := Fx.make_light(Color(0.85, 0.93, 1.0), 0.3, 0.25)
	eye.position = Vector2(0, -44)
	add_child(eye)
	_seams = Fx.make_light(Palette.GOLD, 0.0, 0.6)
	_seams.position = Vector2(0, -26)
	add_child(_seams)


## A knock, his or Elia's: for a moment the resin that holds him together shines. Over his
## charge it is his own hand that goes down.
func flare() -> void:
	_flare_t = FLARE


func _physics_process(delta: float) -> void:
	_t += delta
	_flare_t = maxf(_flare_t - delta, 0.0)
	_seams.energy = 1.6 * _flare_t / FLARE
	var room := get_parent() as Room
	if room and room.info.get("beat", "") == SCENE and GameState.memories_read.has(SCENE):
		leaving = true  # the tree is paused while the scene plays: this runs after it
	if leaving:
		pose = Pose.WALK
		position.x += dir * WALK * delta
		if room and room.is_door_at(position + Vector2(dir * 10.0, -8.0)):
			queue_free()
	queue_redraw()


func _draw() -> void:
	var sheet := Art.tex("brando")
	if sheet == null:
		draw_rect(Rect2(-6, -48, 12, 48), Color("3b4247"))
		return
	draw_set_transform(Vector2.ZERO, 0.0, Vector2(dir, 1.0))
	var step := sin(_t * 9.0) * 0.5 if pose == Pose.WALK else 0.0
	var dip := 1.0 / Art.SCALE if pose == Pose.CHARGE and _flare_t > FLARE * 0.6 else 0.0
	Art.draw_frame(self, sheet, 4, pose if pose != Pose.WALK or step > -0.2 else Pose.STAND,
		Vector2(0, Art.FLOOR_SINK + dip), Color.WHITE.lerp(Palette.GOLD_HOT, 0.45 * _flare_t / FLARE), Art.CHARACTER)
	draw_set_transform(Vector2.ZERO)
