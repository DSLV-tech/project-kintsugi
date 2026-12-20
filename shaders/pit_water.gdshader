shader_type canvas_item;
// Electrified fluid in a pit, drawn as pixel art: one cell per world pixel,
// three-tone bands that drift, a wobbling surface line and foam specks.
// `t` comes from the script so Neural Overdrive slows the water too.

uniform vec2 size = vec2(64.0, 16.0);
uniform float t = 0.0;
uniform vec4 deep : source_color = vec4(0.03, 0.09, 0.1, 1.0);
uniform vec4 mid : source_color = vec4(0.06, 0.2, 0.22, 1.0);
uniform vec4 light : source_color = vec4(0.16, 0.42, 0.44, 1.0);
uniform vec4 glow : source_color = vec4(0.55, 0.95, 1.0, 1.0);

float hash(vec2 p) {
	return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453);
}

void fragment() {
	vec2 p = floor(UV * size);           // integer pixel cell
	// Surface: 1px steps of a slow double sine.
	float surf = 2.0 + floor(sin(p.x * 0.35 + t * 2.2) * 0.9 + sin(p.x * 0.13 - t * 1.3) * 0.9 + 0.5);
	if (p.y < surf) {
		COLOR = vec4(0.0);
	} else {
		float d = p.y - surf;
		// Drifting bands: quantized so they read as hand-placed clusters.
		float band = sin(p.x * 0.22 + d * 0.9 - t * 1.6) + sin(p.x * 0.07 + t * 0.7 + d * 0.3);
		vec4 col = mid;
		if (band > 1.1 && d < 6.0) col = light;
		if (band < -0.6 || d > 7.0) col = deep;
		if (d < 1.0) col = mix(light, glow, 0.35);   // lit surface line
		// Foam and electric specks on the surface, re-rolled a few times a second.
		float tick = floor(t * 8.0);
		float h = hash(vec2(p.x, tick));
		if (d < 2.0 && h > 0.93) col = glow;
		if (d >= 2.0 && hash(p + tick) > 0.992) col = glow;
		col.rgb *= 1.0 - clamp(d / (size.y * 1.4), 0.0, 0.55);
		COLOR = col;
	}
}
