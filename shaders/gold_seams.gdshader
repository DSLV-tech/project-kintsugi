shader_type canvas_item;
render_mode blend_add, unshaded;
// The gold in Elia's body (assets/art/*_seams.png, from tools/gold_seams.py): red is how
// much a texel is gold, green how far it is from the heart along the seams. A beat's front
// runs out from the heart, bright, and leaves an afterglow that dies away behind it.

uniform vec3 gold : source_color = vec3(0.95, 0.72, 0.29);
uniform vec3 hot : source_color = vec3(1.0, 0.89, 0.63);
uniform float steady = 0.0;   // glow of the whole, 0..1
uniform float beat = 0.0;     // strength of the last beat, 0..1
uniform float front = 0.0;    // how far from the heart it has come, texels
uniform float tail = 160.0;   // length of the afterglow, texels
const float LEVELS = 6.0;     // pixel art: steps of light, not a ramp

void fragment() {
	vec4 m = texture(TEXTURE, UV);
	float behind = front - m.g * 510.0;
	float wave = behind < 0.0 ? 0.0 : beat * exp(-behind / tail);
	float a = floor(m.r * min(steady + wave, 1.0) * LEVELS + 0.5) / LEVELS;
	COLOR = vec4(mix(gold, hot, wave), a);
}
