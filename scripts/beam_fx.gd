extends Node2D
## A beam of light drawn by a shader on the texel grid, whatever its angle: nothing
## is painted small and stretched or turned, so its texels match everything else's.
## Added on the room, unlit (it is the light). The owner sets `box`, the rect it may
## cover (local px), and the shader's parameters with put(). Shaders: light_cone,
## light_bar, light_shaft.

const TEXELS := "texels"  ## every beam shader's grid, texels per px

var box := Rect2()


func _init(shader: Shader) -> void:
	var m := ShaderMaterial.new()
	m.shader = shader
	m.set_shader_parameter(TEXELS, Art.SCALE)
	material = m


func put(values: Dictionary) -> void:
	for k: String in values:
		(material as ShaderMaterial).set_shader_parameter(k, values[k])
	queue_redraw()


func _draw() -> void:
	if box.has_area():
		draw_rect(box, Color.WHITE)
