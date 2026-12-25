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
	vec2 p = UV * 112.0 * surface_scale;
	float broad = value_noise(p * 0.030);
	float sediment = value_noise(p * vec2(0.075, 0.19));
	float mid = value_noise(p * 0.24);
	float fine = value_noise(p * 1.15);
	float grain = value_noise(p * 3.8);
	float strata = sin(p.y * 0.052 + broad * 2.8 + sediment * 1.1) * 0.5 + 0.5;
	float mineral_mask = smoothstep(0.31, 0.80, broad * 0.66 + strata * 0.20 + sediment * 0.14);
	vec3 ground = mix(base_tone, mineral_tone, mineral_mask * 0.46);
	ground = mix(dark_tone, ground, smoothstep(0.18, 0.78, mid));
	float damp_patch = smoothstep(0.70, 0.90, value_noise(p * 0.11 + 29.0));
	vec3 damp_tone = mix(dark_tone * 0.82, ground, 0.26);
	ground = mix(ground, damp_tone, damp_patch * 0.22);
	float micro_grit = (fine - 0.5) * 0.045 + (grain - 0.5) * 0.020;
	float pale_gravel = smoothstep(0.77, 0.94, grain) * 0.055;
	float rusty_dust = smoothstep(0.71, 0.93, sediment) * 0.035;
	ALBEDO = clamp(ground + vec3(micro_grit + pale_gravel + rusty_dust, micro_grit + pale_gravel * 0.90, micro_grit + pale_gravel * 0.66 - rusty_dust * 0.45), vec3(0.0), vec3(1.0));
	ROUGHNESS = clamp(0.91 + (fine - 0.5) * 0.10 + damp_patch * 0.045, 0.78, 1.0);
	METALLIC = 0.008;
	AO = 0.84 + fine * 0.16;
}
