shader_type canvas_item;
// The HUD in the Reparto Bianco: gold and warm colours bleach to a clinical white,
// the rest desaturates. Hud drives `suppression` (GameState.gold_suppressed).

// 0.0 = oro pieno (post-Saldatura), 1.0 = bianco clinico (Reparto Bianco)
uniform float suppression : hint_range(0.0, 1.0) = 0.0;

// Soglia di luminanza per riconoscere i pixel "caldi/dorati" rispetto al resto dell'HUD
uniform float gold_bias : hint_range(0.0, 1.0) = 0.65;

// Tinta di arrivo del Reparto Bianco (leggermente fredda/asettica)
uniform vec4 clinical_white : source_color = vec4(0.93, 0.95, 0.97, 1.0);

// Micro-rumore opzionale per il passaggio di stato
uniform float scan_jitter : hint_range(0.0, 0.15) = 0.02;
uniform float pulse_speed : hint_range(0.0, 8.0) = 2.0;

float hash21(vec2 p) {
	p = fract(p * vec2(123.34, 456.21));
	p += dot(p, p + 45.32);
	return fract(p.x * p.y);
}

void fragment() {
	vec2 uv = UV;

	// Piccola vibrazione UV solo durante la transizione (massima attorno a suppression = 0.5)
	float transition_envelope = 4.0 * suppression * (1.0 - suppression);
	float tick = floor(TIME * 12.0);
	float jitter = (hash21(vec2(uv.y * 80.0, tick)) - 0.5) * 2.0;
	uv.x += jitter * scan_jitter * transition_envelope;

	vec4 tex = texture(TEXTURE, uv) * COLOR;

	// Luminanza e "calore" (quanto R+G superano B, tipico dell'oro nell'HUD)
	float luma = dot(tex.rgb, vec3(0.299, 0.587, 0.114));
	float warmth = clamp(((tex.r + tex.g) * 0.5 - tex.b) * 1.8, 0.0, 1.0);
	float gold_mask = mix(1.0, warmth, gold_bias);

	// Desaturazione verso grigio neutro prima di virare al bianco clinico
	vec3 gray = vec3(luma);
	vec3 desaturated = mix(tex.rgb, gray, clamp(suppression * 1.15, 0.0, 1.0));

	// Sbiancamento asettico mirato sulle componenti dorate/attive
	float breath = 0.96 + 0.04 * sin(TIME * pulse_speed);
	vec3 white_target = clinical_white.rgb * mix(0.72, 1.05, luma) * breath;
	vec3 final_rgb = mix(desaturated, white_target, suppression * gold_mask);

	// Lieve "nebbia" clinica sul bordo durante la soppressione
	float grain = (hash21(uv * 240.0 + TIME) - 0.5) * 0.04 * suppression;
	final_rgb = clamp(final_rgb + vec3(grain), 0.0, 1.0);

	COLOR = vec4(final_rgb, tex.a);
}
