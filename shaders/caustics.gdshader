shader_type canvas_item;
render_mode blend_add, unshaded;
// Light rippling on a wall above water: thin bright cell edges, in whole texels
// and a few levels, fading out towards the rect's borders.

uniform vec4 tint : source_color = vec4(0.45, 0.8, 0.85, 1.0);
uniform float density = 0.25;
uniform vec2 size = vec2(320.0, 180.0);

void fragment() {
	vec2 p = floor(UV * size * 2.0) / 2.0;  // 2 texels per world px
	float t = floor(TIME * 10.0) / 10.0;
	vec2 q = p / vec2(9.0, 5.5);
	float a = sin(q.x + sin(q.y * 1.3 + t * 0.7) * 1.4 + t * 0.35);
	float b = sin(q.y * 1.7 + sin(q.x * 0.9 - t * 0.5) * 1.6 - t * 0.45);
	float line = pow(1.0 - abs(a + b) * 0.5, 7.0);
	vec2 edge = min(UV, 1.0 - UV);
	float fade = smoothstep(0.0, 0.2, edge.x) * smoothstep(0.0, 0.25, edge.y);
	float v = floor(line * fade * 5.0 + 0.5) / 5.0;
	COLOR = vec4(tint.rgb, v * density);
}
