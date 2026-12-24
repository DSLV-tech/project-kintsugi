shader_type canvas_item;
// What the dash leaves behind: his pose in three golds, coming apart texel by texel
// (ordered dither) as its alpha falls, never see-through.
render_mode unshaded;

const int BAYER[16] = {0, 8, 2, 10, 12, 4, 14, 6, 3, 11, 1, 9, 15, 7, 13, 5};
varying float there;

void vertex() {
	there = COLOR.a;
}

void fragment() {
	vec4 t = texture(TEXTURE, UV);
	ivec2 p = ivec2(floor(UV / TEXTURE_PIXEL_SIZE));
	float gate = (float(BAYER[(p.y & 3) * 4 + (p.x & 3)]) + 0.5) / 16.0;
	if (t.a < 0.5 || gate > there) {
		discard;
	}
	float lum = dot(t.rgb, vec3(0.299, 0.587, 0.114));
	vec3 gold = lum > 0.42 ? vec3(0.949, 0.722, 0.294) : (lum > 0.16 ? vec3(0.604, 0.408, 0.133) : vec3(0.290, 0.188, 0.078));
	COLOR = vec4(gold, 1.0);
}
