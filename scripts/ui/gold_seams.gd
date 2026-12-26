class_name GoldSeams
extends Node2D
## The gold in Elia's body on a full-screen painting (title, intro), lit over it: a steady
## glow, and heartbeats that run out from the chest along every seam and cable. It draws
## the same part of the picture as its owner does: place().

const SHADER := preload("res://shaders/gold_seams.gdshader")
const SPEED := 640.0  ## texels/s, the beat's front
const FADE := 0.55  ## s, the beat's light
const OVER := 5.0  ## s, by then it is out: the clock stops, so the shader's numbers stay small

var steady := 0.0:
	set(v):
		steady = v
		_mat.set_shader_parameter("steady", v)
var _mat := ShaderMaterial.new()
var _tex: Texture2D
var _dst := Rect2()
var _src := Rect2()
var _t := OVER  ## since the last beat
var _force := 0.0


## `painting` is the name of its picture in assets/art.
func _init(painting: String) -> void:
	_tex = Art.tex(painting + "_seams")
	_mat.shader = SHADER
	material = _mat


## Where on the screen, and which part of the painting (texels).
func place(dst: Rect2, src: Rect2) -> void:
	if dst != _dst or src != _src:
		_dst = dst
		_src = src
		queue_redraw()


func beat(force := 1.0) -> void:
	_t = 0.0
	_force = force


func _process(delta: float) -> void:
	_t = minf(_t + delta, OVER)
	_mat.set_shader_parameter("front", _t * SPEED)
	_mat.set_shader_parameter("beat", _force * exp(-_t / FADE))


func _draw() -> void:
	if _tex:
		draw_texture_rect_region(_tex, _dst, _src)
