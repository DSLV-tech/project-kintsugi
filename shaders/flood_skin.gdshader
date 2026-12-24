shader_type canvas_item;
// The flood's surface: a line of texels lifted by slow waves and by the ripples of whoever
// moves in it, with light slanting down below it and a few bubbles coming up.

uniform float level = 0.0;  // texels from the room's top
uniform float t = 0.0;
uniform vec3 ripples[4];  // x (texels), age (s), height (texels)
uniform vec4 surface : source_color = vec4(0.37, 0.61, 0.58, 1.0);
uniform vec4 glint : source_color = vec4(0.71, 0.88, 0.84, 1.0);

const int BAYER[16] = {0, 8, 2, 10, 12, 4, 14, 6, 3, 11, 1, 9, 15, 7, 13, 5};
const float REACH = 84.0;  // texels the light goes down
const float LANE = 41.0;  // texels between two bubbles' columns

varying vec2 room;

void vertex() {
	room = VERTEX * 2.0;
}

float hash(float n) {
	return fract(sin(n * 12.9898) * 43758.5453);
}

float lift(float x) {
	float h = 0.55 * sin(x * 0.21 + t * 2.2) + 0.65 * sin(x * 0.07 - t * 1.3) + 0.2;
	for (int i = 0; i < 4; i++) {
		float from = abs(x - ripples[i].x);
		float front = ripples[i].y * 80.0;
		if (from < front + 6.0) {
			h += ripples[i].z * exp(-ripples[i].y * 2.4 - from * 0.012) * cos((from - front) * 0.34);
		}
	}
	return clamp(floor(h + 0.5), 0.0, 5.0);
}

void fragment() {
	vec2 p = floor(room);
	float up = lift(p.x);
	float d = p.y - (level - up);
	vec4 c = vec4(0.0);
	if (d >= 0.0 && d < 1.0) {
		bool lit = mod(p.x + floor(t * 6.0), 29.0) < 2.0 || (up > 0.5 && mod(p.x - floor(t * 9.0), 7.0) < 3.0);
		c = lit ? glint : surface;
	} else if (d >= 1.0 && p.y < level + 1.0) {
		c = vec4(surface.rgb * 0.55, 1.0);  // the body of a wave
	} else if (d >= 1.0) {
		ivec2 q = ivec2(p) & ivec2(3);
		float gate = (float(BAYER[q.y * 4 + q.x]) + 0.5) / 16.0;
		float s = p.x + floor(d * 0.5);
		float ray = sin(s * 0.105 + t * 0.35) + sin(s * 0.047 - t * 0.22) + 0.5 * sin(s * 0.23 + t * 0.5);
		ray = clamp((ray - 0.7) * 0.8, 0.0, 1.0) * (1.0 - d / REACH);
		if (ray > gate) {
			c = vec4(glint.rgb, 0.15);
		}
		float lane = floor(p.x / LANE);
		float life = t * (0.10 + 0.08 * hash(lane)) + hash(lane + 7.3);
		float turn = floor(life);
		if (hash(lane * 3.1 + turn) < 0.45) {  // not every time
			vec2 at = vec2((lane + 0.2 + 0.6 * hash(lane + turn * 5.7)) * LANE + 2.0 * sin(t * 2.5 + lane), level + REACH * (1.0 - fract(life)));
			float wide = hash(lane + turn) < 0.4 ? 2.0 : 1.0;
			vec2 off = p - floor(at);
			if (off.x >= 0.0 && off.y >= 0.0 && off.x < wide && off.y < wide) {
				c = vec4(glint.rgb, 0.75);
			}
		}
	}
	if (c.a == 0.0) {
		discard;
	}
	COLOR = c * COLOR;
}
