shader_type canvas_item;
render_mode blend_add, unshaded;
// The Archivista's cone: rays fanning out of the lens with a white-hot heart,
// ripples running outwards, dust caught in it. One cell per texel (beam_fx.gd).

#include "res://shaders/beam.gdshaderinc"

uniform float texels = 2.0;
uniform vec2 apex;  // local px
uniform vec2 axis = vec2(1.0, 0.0);
uniform float reach = 175.0;
uniform float half_angle = 0.2;
uniform float power = 1.0;
uniform float t = 0.0;

varying vec2 at;

void vertex() {
	at = VERTEX;
}

vec3 ramp(float v) {
	vec3 c = mix(vec3(0.0), vec3(0.42, 0.05, 0.05), smoothstep(0.0, 0.25, v));
	c = mix(c, vec3(0.85, 0.2, 0.14), smoothstep(0.25, 0.5, v));
	c = mix(c, vec3(1.0, 0.5, 0.38), smoothstep(0.5, 0.75, v));
	return mix(c, vec3(1.0, 0.94, 0.88), smoothstep(0.75, 1.0, v));
}

void fragment() {
	vec2 cell = floor(at * texels);
	vec2 p = (cell + 0.5) / texels - apex;
	float u = dot(p, axis);
	float s = dot(p, vec2(-axis.y, axis.x));
	float wide = u * tan(half_angle) + 1.0;
	float fan = s / wide;
	float v = 0.0;
	if (u > 0.0 && u < reach && abs(fan) < 1.0) {
		float tick = floor(t * 20.0) / 20.0;
		float rays = noise(vec2(fan * 6.0 + 20.0, tick * 2.5)) * 0.6 + noise(vec2(fan * 17.0 + 60.0, tick * 5.0)) * 0.4;
		float body = 0.2 + 0.42 * rays;
		float heart = exp(-fan * fan * 26.0) * 0.62;
		float ripple = 0.93 + 0.07 * sin(u * 0.3 - tick * 26.0);
		v = (body + heart) * ripple * (1.0 - smoothstep(0.7, 1.0, abs(fan)));
		v *= 1.0 - 0.45 * u / reach;
		v += exp(-u / 9.0) * 0.6;
		v *= 1.0 - smoothstep(0.86, 1.0, u / reach);
		// Dust drifting through the light.
		vec2 mote = cell + floor(vec2(-tick * 14.0, tick * 9.0));
		if (hash(mote) > 0.9965) v += 0.3;
		v = banded(clamp(v * power, 0.0, 1.0), 9.0, cell);
	}
	COLOR = vec4(ramp(v), 1.0);
}
