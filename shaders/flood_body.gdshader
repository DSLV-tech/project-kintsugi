shader_type canvas_item;
// Under the flood's surface: what is behind it, swaying by whole texels, dimmer and
// colder the deeper it lies, in dithered bands. Unshaded: the screen is already lit.
render_mode unshaded;

uniform sampler2D screen_tex : hint_screen_texture, filter_nearest;
uniform float level = 0.0;  // of the surface, texels from the room's top
uniform float t = 0.0;

const int BAYER[16] = {0, 8, 2, 10, 12, 4, 14, 6, 3, 11, 1, 9, 15, 7, 13, 5};
const float BAND = 44.0;  // texels
const float BANDS = 4.0;

varying vec2 room;  // texels

void vertex() {
	room = VERTEX * 2.0;
}

void fragment() {
	float texel = SCREEN_PIXEL_SIZE.x / dFdx(room.x);
	vec2 p = floor(room);
	float sway = floor(1.4 * sin(p.y * 0.13 + t * 1.6) * sin(p.y * 0.041 - t * 0.7) + 0.5);
	vec3 seen = texture(screen_tex, SCREEN_UV + vec2(sway * texel, 0.0)).rgb;
	float deep = max(p.y - level, 0.0) / BAND;
	ivec2 q = ivec2(p) & ivec2(3);
	float gate = (float(BAYER[q.y * 4 + q.x]) + 0.5) / 16.0;
	float band = min(floor(deep) + step(gate, clamp((fract(deep) - 0.6) / 0.4, 0.0, 1.0)), BANDS) / BANDS;
	vec3 through = mix(vec3(0.62, 0.88, 0.86), vec3(0.30, 0.52, 0.56), band);
	vec3 murk = mix(vec3(0.020, 0.085, 0.088), vec3(0.008, 0.045, 0.055), band);
	COLOR = vec4(seen * through + murk, 1.0);
}
