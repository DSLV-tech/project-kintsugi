shader_type canvas_item;
// The pour's column below the calm head, texel row by texel row, as water_fx.gd
// draws it: each row is a row of the pour sheet, cut on both sides by a share
// that grows towards the foot plus a ripple that runs down with the water.
// One quad instead of one draw command per row; the script sets the uniforms.

uniform sampler2D sheet : filter_nearest;
uniform sampler2D spans : filter_nearest;  // x: sheet row, y: frame; r = first opaque column, g = last + 1 (/255)
uniform vec2 size;      // texels drawn: frame width, rows from `calm` to the foot
uniform int frame = 0;
uniform int frame_x = 0;  // the frame's first column in the sheet
uniform int calm = 0;     // first row drawn (sheet row)
uniform int head = 0;     // first row of the body: above it, sheet rows as they are
uniform int rows = 1;     // body rows
uniform int band_start = 0;
uniform int band_len = 1;
uniform int band_row = 0;  // the band row the body starts on (it scrolls)
uniform int scroll = 0;
uniform float thin = 0.0;  // share of the width each side loses by the foot

// Godot's hash(Vector2i(x, y)) (murmur3 + fmix), so the ripple matches the script's.
uint murmur(uint k, uint seed) {
	k *= 0xcc9e2d51u;
	k = (k << 15u) | (k >> 17u);
	k *= 0x1b873593u;
	seed ^= k;
	seed = (seed << 13u) | (seed >> 19u);
	return seed * 5u + 0xe6546b64u;
}

// 0-2 texels of edge, in bands of 3 rows (WaterFx._ripple).
int ripple(int wave, int side) {
	uint h = murmur(uint(side), murmur(uint(int(floor(float(wave) / 3.0))), 0x7F07C65u));
	h ^= h >> 16u;
	h *= 0x85ebca6bu;
	h ^= h >> 13u;
	h *= 0xc2b2ae35u;
	h ^= h >> 16u;
	uint k = h % 5u;
	return k < 2u ? 0 : (k < 4u ? 1 : 2);
}

void fragment() {
	ivec2 p = ivec2(floor(UV * size));
	int y = p.y + calm;
	int src;
	float cut_share;
	float rip;
	int wave;
	if (y < head) {
		// The bend: sheet rows untouched, the ripple fading in.
		src = y;
		cut_share = 0.0;
		rip = float(y - calm) / float(head - calm);
		wave = y - head - scroll;
	} else {
		int i = y - head;
		src = band_start + (band_row + i) % band_len;
		cut_share = float(i) / float(max(rows, 1)) * thin;
		rip = 1.0;
		wave = i - scroll;
	}
	vec2 span = round(texelFetch(spans, ivec2(src, frame), 0).rg * 255.0);
	int l = int(span.x);
	int r = int(span.y) - 1;
	int cut = int(floor(cut_share * float(r - l + 1) + 0.5));
	int left = l + cut + int(floor(float(ripple(wave, 0)) * rip + 0.5));
	int right = r - cut - int(floor(float(ripple(wave, 1)) * rip + 0.5));
	if (r < l || p.x < left || p.x > right) {
		COLOR = vec4(0.0);
	} else {
		COLOR = texelFetch(sheet, ivec2(frame_x + p.x, src), 0) * COLOR;
	}
}
