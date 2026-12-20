shader_type canvas_item;
// Drifting low fog in pixel-art style: value noise sampled once per world pixel,
// posterized to a few density levels with a 4x4 ordered dither between them,
// faded out at the top and the sides of the rect.

uniform vec4 tint : source_color = vec4(0.55, 0.7, 0.68, 1.0);
uniform float density = 0.35;
uniform float speed = 0.02;
uniform float scale = 3.0;
uniform vec2 size = vec2(320.0, 60.0);   // rect size in world pixels
const float LEVELS = 3.0;

float hash(vec2 p) {
	return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453);
}

float noise(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	vec2 u = f * f * (3.0 - 2.0 * f);
	return mix(mix(hash(i), hash(i + vec2(1.0, 0.0)), u.x),
		mix(hash(i + vec2(0.0, 1.0)), hash(i + vec2(1.0, 1.0)), u.x), u.y);
}

float bayer4(vec2 p) {
	int x = int(mod(p.x, 4.0));
	int y = int(mod(p.y, 4.0));
	int m[16] = int[](0, 8, 2, 10, 12, 4, 14, 6, 3, 11, 1, 9, 15, 7, 13, 5);
	return (float(m[y * 4 + x]) + 0.5) / 16.0;
}

void fragment() {
	vec2 cell = floor(UV * size);
	vec2 uv = (cell + 0.5) / size;
	vec2 p = uv * vec2(scale * 2.0, scale);
	// Time steps a few times a second so the drift moves in whole pixels.
	float t = floor(TIME * 8.0) / 8.0;
	float n = noise(p + vec2(t * speed * 10.0, 0.0)) * 0.6
		+ noise(p * 2.1 - vec2(t * speed * 17.0, t * speed * 3.0)) * 0.4;
	float band = smoothstep(0.0, 0.7, uv.y) * smoothstep(0.0, 0.15, uv.x) * smoothstep(1.0, 0.85, uv.x);
	float a = smoothstep(0.35, 0.85, n) * band * LEVELS;
	float level = floor(a) + step(bayer4(cell), fract(a));
	COLOR = vec4(tint.rgb, level / LEVELS * density);
}
