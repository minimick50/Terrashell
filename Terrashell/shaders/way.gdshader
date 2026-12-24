shader_type spatial;
render_mode unshaded, blend_add, cull_disabled, depth_draw_never, shadows_disabled, fog_disabled;
// a lit road seen from very far away: a fine bright thread in a soft glow, with lamps along it and lights moving.
// NORMAL is the way along the ribbon, UV.x how far along in lamps, UV.y from one edge to the other, COLOR its colour. wide is set from how far away you are, so it never turns into a plank
uniform float wide = 1.0;
uniform float fade = 1.0;
uniform float pace = 0.10;
uniform float beads = 1.0;
varying vec4 vc;
void vertex(){
	vc = COLOR;
	vec3 eye = (inverse(MODEL_MATRIX) * vec4(CAMERA_POSITION_WORLD, 1.0)).xyz - VERTEX;
	VERTEX += normalize(cross(NORMAL, eye)) * (UV.y * 2.0 - 1.0) * wide;
}
void fragment(){
	float y = abs(UV.y * 2.0 - 1.0);
	float halo = pow(max(0.0, 1.0 - y), 3.0);
	float core = smoothstep(0.16, 0.0, y);
	float f = abs(fract(UV.x) - 0.5) * 2.0;
	float lamp = pow(1.0 - f, 9.0) * smoothstep(0.62, 0.0, y);
	float run = pow(max(0.0, 1.0 - abs(fract(UV.x * 0.5 - TIME * pace) - 0.5) * 9.0), 2.0) * smoothstep(0.30, 0.0, y);
	ALBEDO = vc.rgb * (halo * 0.16 + core * 0.55 + (lamp * 1.1 + run * 0.9) * beads) * vc.a * fade;
	ALPHA = 1.0;
}
