class_name DepthLayer
extends Node2D
## Painted scenery standing between the back wall and the room: it slides at a speed halfway
## between the two and throws its shadow on the wall, which gives a flat room a little depth.
## The pieces come from the room's "depth" list as [name, x, y]: x is where the piece stands when
## the view is centred on it, and the start of the name says what it is.
##   col_    from ceiling to floor
##   hang_   hangs from y (default: from inside the ceiling's bricks)

const WALL := 0.8  ## the back wall moves at most this fast (Backdrop.max_speed), or nothing fits before it
const SHADOW := Vector2(7, 3)
const SHADE := Color(0, 0, 0, 0.35)

var _room: Vector2
var _wall: Backdrop
var _speed: float
var _pieces: Array


func setup(pieces: Array, room: Vector2, wall: Backdrop) -> DepthLayer:
	_pieces = pieces
	_room = room
	_wall = wall
	z_index = -9  # the backdrop is at -10
	return self


## After the wall's own _ready: it knows its speed only once the camera is there.
func _ready() -> void:
	_speed = (_wall.speed + 1.0) * 0.5


func _process(_delta: float) -> void:
	var cam := get_viewport().get_camera_2d()
	if cam:
		var left := cam.get_screen_center_position().x - _half_view()
		position.x = roundf(left * (1.0 - _speed))


func _draw() -> void:
	for p: Array in _pieces:
		_piece(p, SHADOW, SHADE)
		_piece(p, Vector2.ZERO, Color.WHITE)


func _piece(p: Array, off: Vector2, tint: Color) -> void:
	var tex := Art.tex("depth_" + p[0])
	var size := tex.get_size() / Art.SCALE
	var at := Vector2(roundf(p[1] * _speed + _half_view() * (1.0 - _speed) - size.x * 0.5), 0.0) + off
	if p[0].begins_with("col_"):
		# One length after the other, every second one upside down: the ends always meet.
		var turned := false
		while at.y < _room.y:
			draw_texture_rect(tex, Rect2(at, Vector2(size.x, -size.y if turned else size.y)), false, tint)
			at.y += size.y
			turned = not turned
	else:
		at.y += p[2] if p.size() > 2 else 14.0
		draw_texture_rect(tex, Rect2(at, size), false, tint)


func _half_view() -> float:
	var cam := get_viewport().get_camera_2d()
	return get_viewport_rect().size.x / (cam.zoom.x if cam else 2.0) * 0.5
