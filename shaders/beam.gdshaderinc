// Shared by the light_* shaders: value noise, ordered dither, the texel grid.

float hash(vec2 p) {
	return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453);
}

float noise(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	return mix(mix(hash(i), hash(i + vec2(1.0, 0.0)), f.x),
		mix(hash(i + vec2(0.0, 1.0)), hash(i + vec2(1.0, 1.0)), f.x), f.y);
}

// Bayer 4x4 threshold of a texel, 0..1.
float bayer(vec2 cell) {
	ivec2 c = ivec2(mod(cell, 4.0));
	int m[16] = int[](0, 8, 2, 10, 12, 4, 14, 6, 3, 11, 1, 9, 15, 7, 13, 5);
	return (float(m[c.y * 4 + c.x]) + 0.5) / 16.0;
}

// v (0..1) in whole steps, dithered from one to the next.
float banded(float v, float steps, vec2 cell) {
	return clamp(floor(v * steps + bayer(cell)), 0.0, steps) / steps;
}
