shader_type canvas_item;
// Full-screen post effect. Always on: subtle vignette. With `intensity`
// (Neural Overdrive): the world desaturates to cold grey while warm golds stay
// lit, plus chromatic aberration and scanlines. `glitch` spikes on damage.

uniform sampler2D screen_tex : hint_screen_texture, filter_nearest;
uniform float intensity : hint_range(0.0, 1.0) = 0.0;
uniform float glitch : hint_range(0.0, 1.0) = 0.0;

float rand(vec2 p) {
	return fract(sin(dot(p, vec2(12.9898, 78.233))) * 43758.5453);
}

void fragment() {
	vec2 uv = SCREEN_UV;
	float row = floor(uv.y * 90.0);
	float band = step(1.0 - glitch * 0.25, rand(vec2(row, floor(TIME * 24.0))));
	uv.x += band * glitch * 0.03 * (rand(vec2(row, TIME)) - 0.5) * 2.0;

	float ab = intensity * 0.003 + glitch * 0.008;
	vec3 col;
	col.r = texture(screen_tex, uv + vec2(ab, 0.0)).r;
	col.g = texture(screen_tex, uv).g;
	col.b = texture(screen_tex, uv - vec2(ab, 0.0)).b;

	float lum = dot(col, vec3(0.299, 0.587, 0.114));
	float warm = clamp((col.r - col.b) * 3.0, 0.0, 1.0);
	vec3 cold = vec3(lum * 0.8, lum * 0.95, lum * 1.1);
	col = mix(col, mix(cold, col * 1.25, warm), intensity);

	vec2 d = (SCREEN_UV - 0.5) * vec2(1.0, 0.8);
	float vig = smoothstep(0.75, 0.2, length(d));
	col *= mix(1.0, vig, 0.35 + 0.35 * intensity);
	col *= 1.0 - intensity * 0.1 * step(0.5, fract(FRAGCOORD.y * 0.5));
	COLOR = vec4(col, 1.0);
}
