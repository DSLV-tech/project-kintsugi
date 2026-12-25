shader_type canvas_item;
// Water pouring from a pipe's mouth, one quad, one cell per texel. The jet leaves the mouth
// sideways, bends over a quarter of an ellipse and falls straight. Everything on it is placed
// by how long the water has been falling (tau), not by where it is: so it speeds up as it
// falls, its streaks stretch, the jet thins out and frays into strands, with no seam and no
// repeat. At its foot, foam that boils and a little dithered mist.
// Units: texels and seconds. WaterFx.speed() is the same law for the droplets.

uniform vec2 size;      // the quad
uniform vec2 mouth;     // the mouth's centre in it
uniform float fall;     // from the mouth's centre down to where it lands
uniform float t = 0.0;
uniform float v0 = 150.0;
uniform float g = 420.0;
uniform vec2 bend = vec2(45.0, 52.0);   // the bend's half axes: the column falls at bend.x
uniform vec4 tones[5] : source_color;   // the painted jet's, dark to light
uniform vec4 foam : source_color = vec4(0.91, 0.96, 0.96, 1.0);
uniform vec4 foam_dim : source_color = vec4(0.66, 0.77, 0.8, 1.0);

const float QUARTER = 1.5707963;
const float RADIUS = 9.5;      // of the jet at the mouth
const float STRANDS = 13.0;    // streaks across it
const float FOAM_W = 23.0;
const float FOAM_H = 15.0;

float hash(vec2 p) {
	p = fract(p * vec2(0.1031, 0.1030));
	p += dot(p, p.yx + 33.33);
	return fract((p.x + p.y) * p.x * 7.13);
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

// The jet's tone at p, 0..4, or -1 outside it.
int jet(vec2 p) {
	float across;  // from the middle of the jet, positive towards the outside of the bend
	float along;   // from the mouth
	float turn = (bend.x + bend.y) * 0.5;
	if (p.y < bend.y && p.x < bend.x + 14.0) {
		vec2 q = vec2(p.x / bend.x, (bend.y - p.y) / bend.y);
		float angle = atan(q.x, q.y);
		if (angle < 0.0) return -1;
		across = (length(q) - 1.0) * mix(bend.y, bend.x, angle / QUARTER);
		along = angle * turn;
	} else {
		across = p.x - bend.x;
		along = QUARTER * turn + p.y - bend.y;
	}
	float v = sqrt(v0 * v0 + 2.0 * g * along);
	float wave = (v - v0) / g - t;   // constant for a given bit of water
	float loose = smoothstep(30.0, 330.0, along);
	float r = RADIUS * sqrt(v0 / v);
	r += loose * 3.0 * (noise(vec2(wave * 17.0, across > 0.0 ? 3.0 : 9.0)) - 0.55);
	float k = across / r;
	if (abs(k) > 1.0) return -1;
	float strand = floor((k * 0.5 + 0.5) * STRANDS);
	float h = hash(vec2(strand, 5.0));
	float bit = hash(vec2(strand, floor(wave * (6.0 + 5.0 * h) + h * 9.0) + 400.0));
	// Frayed: gaps open between the outer strands, more the further it has fallen.
	if (abs(k) > 0.35 && hash(vec2(strand, floor(wave * 13.0 + h * 5.0) + 90.0)) < loose * 0.42 * abs(k)) return -1;
	int tone = k > 0.5 ? 1 : (k < -0.25 ? 3 : 2);  // lit from the inside of the bend, as painted
	if (abs(k) > 0.86) tone = 1;
	if (bit > 0.93) return 4;
	if (bit > 0.66) tone += 1;
	if (bit < 0.3) tone -= 1;
	return clamp(tone, 0, 3);
}

void fragment() {
	vec2 cell = floor(UV * size);
	vec2 p = cell + 0.5 - mouth;
	vec4 c = vec4(0.0);
	int tone = jet(p);
	if (tone >= 0) c = tones[tone];
	float x = p.x - bend.x;
	float up = fall - p.y;
	// Mist, thinned by dither and rising in steps.
	float near = 1.0 - length(vec2(x / 36.0, up / 34.0));
	if (tone < 0 && near > 0.0) {
		float puff = noise(vec2(x * 0.09, up * 0.11 - floor(t * 10.0) * 0.13));
		if (near * puff * 1.1 > bayer4(cell)) c = vec4(foam_dim.rgb, 0.22);
	}
	// Foam: a mound that boils, highest where the jet goes in.
	float w = abs(x) / FOAM_W;
	if (w < 1.0) {
		float beat = floor(t * 14.0) / 14.0;
		float top = FOAM_H * (1.0 - pow(w, 1.5)) * (0.35 + 0.65 * noise(vec2(x * 0.3 - sign(x) * beat * 5.0, beat * 6.0)));
		if (up < top) {
			float curd = noise(vec2(x * 0.42 - sign(x) * beat * 7.0, up * 0.55 + beat * 5.0));
			c = up > top - 1.6 || curd > 0.6 ? foam : (curd > 0.34 ? foam_dim : tones[3]);
		}
	}
	COLOR = c * COLOR;
}
