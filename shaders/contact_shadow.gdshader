shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, blend_mix;

uniform vec3 shadow_color : source_color = vec3(0.055, 0.065, 0.055);
uniform float shadow_opacity : hint_range(0.0, 0.4) = 0.20;

void fragment() {
	vec2 centered = UV * 2.0 - 1.0;
	float radius = length(centered);
	float soft_edge = 1.0 - smoothstep(0.16, 1.0, radius);
	ALBEDO = shadow_color;
	ALPHA = soft_edge * shadow_opacity;
}
