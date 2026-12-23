shader_type canvas_item;
render_mode blend_add, unshaded;
// A laser bar between two points (the Archivista's scalpel to the wall): a white
// core in a cyan sheath, two filaments winding round it, pulses running along it
// fed by a spark from the blade's tip, and a flare where it lands. `scan`: only the tell, dashes sliding to a lit point.

#include "res://shaders/beam.gdshaderinc"

uniform float texels = 2.0;
uniform vec2 from;  // local px
uniform vec2 to;
uniform vec2 tip;  // the blade, above or below the bar
uniform float power = 1.0;  // 1 as it fires, falling to 0 as it goes out: it thins
uniform float t = 0.0;
uniform bool scan = false;

varying vec2 at;

void vertex() {
	at = VERTEX;
}

vec3 ramp(float v) {
	vec3 c = mix(vec3(0.0), vec3(0.03, 0.16, 0.42), smoothstep(0.0, 0.25, v));
	c = mix(c, vec3(0.1, 0.5, 0.9), smoothstep(0.25, 0.5, v));
	c = mix(c, vec3(0.5, 0.88, 1.0), smoothstep(0.5, 0.75, v));
	return mix(c, vec3(1.0), smoothstep(0.75, 1.0, v));
}

// A four-pointed star, r px long.
float flare(vec2 d, float r) {
	d = abs(d);
	float arms = exp(-d.y * 1.6 - d.x / r * 2.2) + exp(-d.x * 1.6 - d.y / r * 2.2);
	return arms + exp(-length(d) / r * 3.2) * 0.9;
}

void fragment() {
	vec2 cell = floor(at * texels);
	vec2 p = (cell + 0.5) / texels;
	float len = max(distance(from, to), 1.0);
	vec2 axis = (to - from) / len;
	float u = dot(p - from, axis);
	float s = dot(p - from, vec2(-axis.y, axis.x));
	float tick = floor(t * 30.0) / 30.0;
	float v = 0.0;
	if (scan) {
		if (u > 0.0 && u < len) {
			float dash = step(fract(u / 8.0 - tick * 5.0), 0.5);
			v = step(abs(s), 0.5) * (0.3 + 0.4 * dash) + exp(-abs(s) * 1.1) * 0.12;
		}
		v += flare(p - to, 4.0 + 1.5 * sin(tick * 30.0)) * 0.55;
		v *= power;
	} else {
		if (u > 0.0 && u < len) {
			float wide = 0.35 + 0.65 * power;
			float pulse = pow(0.5 + 0.5 * sin(u * 0.16 - tick * 42.0), 6.0);
			float r = (1.9 + pulse * 1.3 + noise(vec2(u * 0.25 - tick * 40.0, tick * 9.0)) * 1.1) * wide;
			v = exp(-abs(s) / r) * 0.62;
			v = max(v, 1.0 - smoothstep(0.7, 1.7, abs(s) / wide));
			// Two loose filaments, torn here and there, jittering as they run.
			float jag = noise(vec2(u * 0.35 - tick * 55.0, floor(t * 24.0))) - 0.5;
			float wind = (noise(vec2(u * 0.11 - tick * 26.0, 4.0)) - 0.5) * 15.0 + jag * 5.0;
			float wind2 = (noise(vec2(u * 0.09 - tick * 31.0, 9.0)) - 0.5) * 15.0 - jag * 6.0;
			float torn = step(0.38, noise(vec2(u * 0.13 - tick * 36.0, 21.0)));
			float strand = max(1.0 - abs(s - wind * wide), (1.0 - abs(s - wind2 * wide)) * 0.8) * torn;
			v = max(v, clamp(strand, 0.0, 1.0) * 0.55 * power);
		}
		v *= smoothstep(-2.0, 10.0, u);
		// The spark: straight from the tip to the bar, jagged on the way.
		vec2 foot = vec2(tip.x, from.y);
		float k = (p.y - tip.y) / (foot.y - tip.y);
		if (k > 0.0 && k < 1.0) {
			float bend = (noise(vec2(p.y * 0.4, floor(t * 24.0) * 7.0)) - 0.5) * 9.0 * sin(k * 3.1416);
			float off = abs(p.x - tip.x - bend);
			v = max(v, exp(-off * 0.75) * (0.45 + 0.55 * power));
		}
		v += flare(p - tip, 4.0 * power + 2.0) * 0.9;
		v += flare(p - foot, 6.0 * power + 2.0) * 0.8;
		v += flare(p - to, (9.0 + 3.0 * noise(vec2(tick * 20.0, 3.0))) * power + 2.0);
	}
	COLOR = vec4(ramp(banded(clamp(v, 0.0, 1.0), 9.0, cell)), 1.0);
}
