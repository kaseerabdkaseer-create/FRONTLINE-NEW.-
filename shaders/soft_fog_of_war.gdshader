shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, blend_mix;

uniform sampler2D fog_mask : filter_linear, repeat_disable;
uniform vec3 fog_tint : source_color = vec3(0.18, 0.22, 0.20);

void fragment() {
	vec2 texel = vec2(1.0 / 24.0, 1.0 / 24.0);
	float center = texture(fog_mask, UV).r;
	float north = texture(fog_mask, UV + vec2(0.0, texel.y)).r;
	float south = texture(fog_mask, UV - vec2(0.0, texel.y)).r;
	float east = texture(fog_mask, UV + vec2(texel.x, 0.0)).r;
	float west = texture(fog_mask, UV - vec2(texel.x, 0.0)).r;
	float north_east = texture(fog_mask, UV + texel).r;
	float north_west = texture(fog_mask, UV + vec2(-texel.x, texel.y)).r;
	float south_east = texture(fog_mask, UV + vec2(texel.x, -texel.y)).r;
	float south_west = texture(fog_mask, UV - texel).r;
	float softened = (
		center * 4.0
		+ (north + south + east + west) * 2.0
		+ north_east + north_west + south_east + south_west
	) / 16.0;
	ALBEDO = fog_tint;
	ALPHA = clamp(softened, 0.0, 0.76);
}
