shader_type canvas_item;
render_mode blend_add, unshaded;
// A shaft of blinding light from the ceiling to the floor (PurityFilter): soft
// dithered edges, slow rays inside, dust sinking through it, a pool at its foot.

#include "res://shaders/beam.gdshaderinc"

uniform float texels = 2.0;
uniform vec2 foot;  // local px, the middle of its base
uniform float tall = 300.0;
uniform float half_wide = 40.0;
uniform vec4 tint = vec4(1.0);  // alpha: its strength
uniform float t = 0.0;

varying vec2 at;

void vertex() {
	at = VERTEX;
}

void fragment() {
	vec2 cell = floor(at * texels);
	vec2 p = (cell + 0.5) / texels - foot;
	float fan = abs(p.x) / half_wide;
	float tick = floor(t * 12.0) / 12.0;
	float edge = 1.0 - smoothstep(0.55, 1.0, fan);
	float rays = noise(vec2(p.x * 0.12 + foot.x, tick * 0.5)) * 0.6 + noise(vec2(p.x * 0.45 + foot.x, tick * 0.9)) * 0.4;
	float v = edge * (0.5 + 0.35 * rays + 0.3 * exp(-fan * fan * 5.0));
	v += edge * 0.25 * exp(p.y / 14.0);  // brighter where it meets the floor
	// Dust: a sparse grid of motes, each sinking at its own pace.
	vec2 g = vec2(floor(cell.x / 9.0), 0.0);
	float pace = 5.0 + 9.0 * hash(g + 3.0);
	vec2 fall = vec2(cell.x, cell.y - floor(tick * pace));
	vec2 block = floor(fall / 9.0);
	vec2 spot = floor(vec2(hash(block), hash(block + 17.0)) * 8.0);
	if (hash(block + 41.0) > 0.86 && all(equal(mod(fall, 9.0), spot))) v += 0.4 * edge;
	v = banded(clamp(v, 0.0, 1.0), 10.0, cell);
	vec3 c = mix(vec3(0.55, 0.85, 0.92), vec3(1.0), smoothstep(0.35, 0.8, v));
	COLOR = vec4(c * tint.rgb * tint.a * v, 1.0);
}
