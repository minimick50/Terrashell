shader_type spatial;
render_mode unshaded, blend_add, depth_draw_never, depth_test_disabled, cull_disabled, shadows_disabled;
// a supply line: a faint thread with lights running along it towards home (UV.x is distance in map units)
uniform vec3 col = vec3(1.0, 0.75, 0.35);
uniform float fade = 1.0;
uniform float speed = 9.0;
void fragment() {
	float d = fract((UV.x - TIME * speed) / 14.0);
	float dot_ = smoothstep(0.12, 0.0, abs(d - 0.5));
	ALBEDO = col * (0.25 + dot_ * 1.8) * fade;
}
