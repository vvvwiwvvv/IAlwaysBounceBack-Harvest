shader_type sky;

uniform vec3 sky_top : source_color = vec3(0.02, 0.04, 0.10);
uniform vec3 sky_horizon : source_color = vec3(0.07, 0.16, 0.24);
uniform vec3 aurora_low : source_color = vec3(0.10, 0.95, 0.55);
uniform vec3 aurora_high : source_color = vec3(0.55, 0.20, 0.95);
uniform float speed : hint_range(0.0, 3.0) = 0.25;
uniform float intensity : hint_range(0.0, 3.0) = 1.15;

float wave_noise(vec2 p) {
	return sin(p.x * 2.1 + sin(p.y * 1.7)) * 0.5 + 0.5;
}

void sky() {
	vec3 dir = normalize(EYEDIR);
	float up = clamp(dir.y, 0.0, 1.0);
	vec3 col = mix(sky_horizon, sky_top, pow(up, 0.55));

	if (dir.y > 0.02) {
		vec2 uv = dir.xz / (dir.y + 0.25);
		float t = TIME * speed;

		float curtain1 = wave_noise(uv * 1.3 + vec2(t, -t * 0.4));
		float curtain2 = wave_noise(uv * 2.4 + vec2(-t * 0.7, t * 0.5));
		float ribbons = smoothstep(0.45, 0.92, curtain1 * 0.65 + curtain2 * 0.35);

		float height_band = smoothstep(0.03, 0.22, dir.y) * (1.0 - smoothstep(0.45, 0.85, dir.y));
		vec3 aurora_grad = mix(aurora_low, aurora_high, clamp(dir.y * 2.2, 0.0, 1.0));
		col += aurora_grad * ribbons * height_band * intensity;
	}

	COLOR = col;
}
