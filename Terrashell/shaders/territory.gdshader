shader_type spatial;
render_mode unshaded, blend_mix, depth_draw_never, depth_test_disabled, cull_disabled, shadows_disabled;
// your space in the galaxy: a soft fill with a bright border, like a map of who holds what
uniform sampler2D field: filter_linear, repeat_disable;   // r = yours and linked, g = yours but cut off
uniform vec3 col = vec3(1.0, 0.62, 0.22);
uniform vec3 cut = vec3(1.0, 0.25, 0.2);
uniform float fade = 1.0;
void fragment() {
	vec4 f = texture(field, UV);
	float a = smoothstep(0.42, 0.5, f.r); float e = smoothstep(0.08, 0.0, abs(f.r - 0.47));
	float b = smoothstep(0.42, 0.5, f.g); float eb = smoothstep(0.08, 0.0, abs(f.g - 0.47));
	float e2 = smoothstep(0.035, 0.0, abs(f.r - 0.47)); float eb2 = smoothstep(0.035, 0.0, abs(f.g - 0.47));
	vec3 c = col * (a * 0.07 + e2 * 0.9 + e * 0.15) + cut * (b * 0.07 + eb2 * 0.9) * (1.0 - a);
	float al = max(a * 0.07 + e2 * 0.7 + e * 0.12, (b * 0.07 + eb2 * 0.7) * (1.0 - a));
	ALBEDO = c / max(al, 0.001); ALPHA = clamp(al, 0.0, 1.0) * fade;
}
