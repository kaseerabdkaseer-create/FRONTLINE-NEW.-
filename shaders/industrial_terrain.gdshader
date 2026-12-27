shader_type spatial;
render_mode diffuse_burley, specular_schlick_ggx;

uniform vec3 base_tone : source_color = vec3(0.32, 0.35, 0.29);
uniform vec3 mineral_tone : source_color = vec3(0.46, 0.43, 0.34);
uniform vec3 dark_tone : source_color = vec3(0.22, 0.26, 0.22);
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
	float pebble = value_noise(p * 6.4 + vec2(13.7, 4.2));
	float wear = value_noise(p * 0.052 + vec2(21.0, 9.0));
	float fissure = value_noise(p * vec2(0.34, 2.15) + vec2(7.0, 31.0));
	float aggregate = value_noise(p * 10.8 + vec2(37.4, 18.6));
	float crack_field = value_noise(p * vec2(0.16, 0.78) + vec2(42.0, 13.0));
	float strata = sin(p.y * 0.052 + broad * 2.8 + sediment * 1.1) * 0.5 + 0.5;
	float mineral_mask = smoothstep(0.31, 0.80, broad * 0.66 + strata * 0.20 + sediment * 0.14);
	vec3 ground = mix(base_tone, mineral_tone, mineral_mask * 0.46);
	ground = mix(dark_tone, ground, smoothstep(0.18, 0.78, mid));
	float damp_patch = smoothstep(0.70, 0.90, value_noise(p * 0.11 + 29.0));
	vec3 damp_tone = mix(dark_tone * 0.82, ground, 0.26);
	ground = mix(ground, damp_tone, damp_patch * 0.22);
	float erosion = smoothstep(0.68, 0.91, wear) * (1.0 - smoothstep(0.86, 0.96, broad));
	vec3 pale_wear = mix(ground, mineral_tone * 1.08, 0.34);
	ground = mix(ground, pale_wear, erosion * 0.18);
	float hairline = smoothstep(0.83, 0.97, fissure) * smoothstep(0.3, 0.8, mid);
	float broken_crust = (1.0 - smoothstep(0.025, 0.105, abs(crack_field - 0.5))) * smoothstep(0.42, 0.78, wear);
	float fractured_patch = smoothstep(0.72, 0.92, aggregate) * smoothstep(0.35, 0.74, broad);
	ground = mix(ground, dark_tone * 0.82, hairline * 0.055);
	ground = mix(ground, dark_tone * 0.90, broken_crust * 0.075);
	ground = mix(ground, mineral_tone * 1.04, fractured_patch * 0.055);
	float micro_grit = (fine - 0.5) * 0.050 + (grain - 0.5) * 0.023 + (pebble - 0.5) * 0.012 + (aggregate - 0.5) * 0.014;
	float pale_gravel = smoothstep(0.77, 0.94, grain) * 0.055;
	float mineral_speckle = smoothstep(0.84, 0.98, pebble) * 0.024 + smoothstep(0.88, 0.99, aggregate) * 0.018;
	float rusty_dust = smoothstep(0.71, 0.93, sediment) * 0.035;
	ALBEDO = clamp(ground + vec3(micro_grit + pale_gravel + rusty_dust + mineral_speckle, micro_grit + pale_gravel * 0.90 + mineral_speckle * 0.78, micro_grit + pale_gravel * 0.66 - rusty_dust * 0.45 + mineral_speckle * 0.58), vec3(0.0), vec3(1.0));
	ROUGHNESS = clamp(0.91 + (fine - 0.5) * 0.10 + damp_patch * 0.045 + erosion * 0.018 + broken_crust * 0.012, 0.78, 1.0);
	METALLIC = 0.008;
	AO = clamp(0.82 + fine * 0.16 - broken_crust * 0.025, 0.72, 1.0);
}
