shader_type canvas_item;
render_mode unshaded;
// A story card broken into shards (past_cards.gd): each cell round one of `points` is a piece that
// can stand apart from the others, and gold can run along the breaks once they have met. Or no
// breaks at all: the people go (`empty` is the same place without them) and the colours after them.
// Everything is worked out on the card's own texels.

const vec2 SIZE = vec2(640.0, 360.0);
const vec3 GOLD_DARK = vec3(0.42, 0.24, 0.07);
const vec3 GOLD = vec3(0.949, 0.722, 0.294);
const vec3 GOLD_HOT = vec3(1.0, 0.95, 0.78);
const vec3 WHITE = vec3(0.875, 0.902, 0.886);

uniform sampler2D empty : filter_nearest;
uniform vec2 points[8];
uniform int count = 0;  // 0: whole
uniform int only = -1;  // draw this shard alone, the rest clear
uniform vec2 focus;  // the card's point shown at the shard's own, with `only`
uniform float apart = 0.0;  // px, roughly, at the card's edge
uniform float fall = 0.0;  // px
uniform float gold = 0.0;  // how far the gold has run, 0 to 1
uniform float gone = 0.0;  // the people, 0 to 1
uniform float grey = 0.0;
uniform float white = 0.0;
uniform float light = 1.0;

float hash(vec2 p) {
	p = fract(p * vec2(0.1031, 0.1030));
	p += dot(p, p.yx + 33.33);
	return fract((p.x + p.y) * p.x * 7.13);
}

float noise(vec2 p) {
	vec2 i = floor(p);
	vec2 f = smoothstep(0.0, 1.0, fract(p));
	return mix(mix(hash(i), hash(i + vec2(1.0, 0.0)), f.x),
		mix(hash(i + vec2(0.0, 1.0)), hash(i + vec2(1.0, 1.0)), f.x), f.y);
}

// The shard at p, and how far its nearest break is (px).
int shard(vec2 p, out float edge) {
	vec2 q = p + (vec2(noise(p / 46.0), noise(p / 46.0 + 40.0)) - 0.5) * 44.0
		+ (vec2(noise(p / 13.0 + 9.0), noise(p / 13.0 + 70.0)) - 0.5) * 6.0;
	int best = 0;
	float d = 1e9;
	for (int i = 0; i < count; i++) {
		float e = distance(q, points[i]);
		if (e < d) {
			d = e;
			best = i;
		}
	}
	edge = 1e9;
	for (int i = 0; i < count; i++) {
		if (i != best) {
			float e = distance(q, points[i]);
			edge = min(edge, (e * e - d * d) / (2.0 * distance(points[i], points[best])));
		}
	}
	return best;
}

vec2 shift(int i) {
	vec2 out_from = (points[i] - SIZE * 0.5) / 320.0;
	float r = hash(points[i]);
	return floor(out_from * apart + vec2(r - 0.5, hash(points[i].yx) - 0.5) * apart * 0.5
		+ vec2(0.0, fall * (0.35 + 1.3 * r)));
}

// The picture's colour at p, or the empty place's once that texel of the people has gone.
vec3 leave(vec3 c, vec2 p) {
	bool left = gone > 0.0 && hash(p) * 0.75 + noise(p / 14.0) * 0.25 < gone;
	return left ? textureLod(empty, p / SIZE, 0.0).rgb : c;
}

void fragment() {
	vec2 p = floor(UV * SIZE) + 0.5;
	vec4 c = vec4(0.0);
	float edge = 1e9;
	if (count == 0) {
		c = vec4(leave(textureLod(TEXTURE, p / SIZE, 0.0).rgb, p), 1.0);
	} else {
		for (int i = 0; i < count; i++) {
			if (only >= 0 && i != only) {
				continue;
			}
			vec2 q = p - shift(i);
			float e;
			if (q.x > 0.0 && q.y > 0.0 && q.x < SIZE.x && q.y < SIZE.y && shard(q, e) == i) {
				vec2 from = only >= 0 ? clamp(q - points[i] + focus, vec2(0.5), SIZE - 0.5) : q;
				c = vec4(textureLod(TEXTURE, (floor(from) + 0.5) / SIZE, 0.0).rgb, 1.0);
				edge = e;
			}
		}
	}
	float l = dot(c.rgb, vec3(0.3, 0.59, 0.11));
	c.rgb = mix(c.rgb, vec3(l) * vec3(0.96, 1.0, 1.02), grey);
	c.rgb = mix(c.rgb, WHITE, white) * light;
	if (count > 0 && c.a > 0.0) {
		if (gold <= 0.0) {  // the raw side of the break
			c.rgb = edge < 1.0 ? mix(c.rgb, WHITE * light, 0.45) : edge < 2.2 ? c.rgb * 0.55 : c.rgb;
		} else {  // it runs from the lower left, bright where it has just come
			float at = (p.x / SIZE.x + 1.0 - p.y / SIZE.y) * 0.5 + (noise(p / 40.0) - 0.5) * 0.12;
			float since = gold * 1.3 - 0.08 - at;
			if (since > 0.0) {
				vec3 hot = mix(GOLD_HOT, edge < 0.8 ? mix(GOLD, GOLD_HOT, 0.45) : GOLD, clamp(since * 6.0, 0.0, 1.0));
				c.rgb = edge < 1.7 ? hot * light : edge < 2.9 ? mix(c.rgb, GOLD_DARK * light, 0.75) : c.rgb;
			} else if (edge < 1.0) {
				c.rgb *= 0.3;
			}
		}
	}
	COLOR = c;
}
