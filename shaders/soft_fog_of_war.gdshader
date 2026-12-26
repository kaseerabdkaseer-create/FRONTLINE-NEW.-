shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, blend_mix;

uniform sampler2D fog_mask : filter_linear, repeat_disable;
uniform vec3 fog_tint : source_color = vec3(0.18, 0.22, 0.20);

void fragment() {
	// Hardware bilinear filtering softens the exploration mask without a costly multi-tap blur.
	ALBEDO = fog_tint;
	ALPHA = clamp(texture(fog_mask, UV).r, 0.0, 0.76);
}
