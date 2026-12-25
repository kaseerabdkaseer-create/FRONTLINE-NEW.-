shader_type spatial;
render_mode diffuse_burley, specular_schlick_ggx;

uniform vec3 base_tone : source_color = vec3(0.22, 0.27, 0.25);
uniform vec3 mineral_tone : source_color = vec3(0.34, 0.32, 0.26);
uniform vec3 dark_tone : source_color = vec3(0.13, 0.18, 0.17);
uniform float surface_scale = 1.0;

float hash21(vec2 p) {
	p = fract(p * vec2(123.34, 456.21));
	p += dot(p, p + 45.32);
	return fract(p.x * p.y);
}

float value_noise(vec2 p) {
	vec2 cell = floor(p);
	vec2 local = fract(p);
	local = local * local * (3.0 - 2.0 * local);
	float a = hash21(cell);
	float b = hash21(cell + vec2(1.0, 0.0));
	float c = hash21(cell + vec2(0.0, 1.0));
	float d = hash21(cell + vec2(1.0, 1.0));
	return mix(mix(a, b, local.x), mix(c, d, local.x), local.y);
}

void fragment() {
	vec2 p = UV * 82.0 * surface_scale;
	float broad = value_noise(p * 0.035);
	float mid = value_noise(p * 0.22);
	float fine = value_noise(p * 0.92);
	float strata = sin(p.y * 0.065 + broad * 2.0) * 0.5 + 0.5;
	float mineral_mask = smoothstep(0.32, 0.78, broad * 0.78 + strata * 0.22);
	vec3 ground = mix(base_tone, mineral_tone, mineral_mask * 0.40);
	ground = mix(dark_tone, ground, smoothstep(0.22, 0.78, mid));
	float fleck = (fine - 0.5) * 0.035;
	ALBEDO = clamp(ground + vec3(fleck * 0.8, fleck, fleck * 0.7), vec3(0.0), vec3(1.0));
	ROUGHNESS = 0.95 + (fine - 0.5) * 0.035;
	METALLIC = 0.015;
}
