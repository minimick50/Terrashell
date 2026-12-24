shader_type spatial;
render_mode unshaded, blend_mix, depth_draw_never, depth_test_disabled, cull_disabled, shadows_disabled, fog_disabled;
// a place the Long Night has: smoke with nothing behind it, that puts out the stars it lies across, and a cold light where it meets them
uniform float fade = 0.0;
uniform float seed = 0.0;
uniform float deep = 0.0;      // 1 for the middle of the night
float h(vec2 p){ return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453); }
float n(vec2 x){ vec2 i = floor(x), f = fract(x); f = f * f * (3.0 - 2.0 * f); return mix(mix(h(i), h(i + vec2(1, 0)), f.x), mix(h(i + vec2(0, 1)), h(i + vec2(1, 1)), f.x), f.y); }
float fb(vec2 p){ float a = 0.5, s = 0.0; for(int i = 0; i < 5; i++){ s += a * n(p); p = p * 2.07 + 4.1; a *= 0.5; } return s; }
void vertex(){
	float s = length(MODEL_MATRIX[0].xyz);
	MODELVIEW_MATRIX = VIEW_MATRIX * mat4(INV_VIEW_MATRIX[0] * s, INV_VIEW_MATRIX[1] * s, INV_VIEW_MATRIX[2] * s, MODEL_MATRIX[3]);
}
void fragment(){
	vec2 p = (UV - 0.5) * 2.0;
	float r = length(p);
	if(r > 1.0) discard;
	// it creeps outward, very slowly, and never the same way twice
	float t = TIME * 0.018;
	vec2 w = vec2(fb(p * 2.2 + seed + t), fb(p * 2.2 - seed - t));
	float q = fb(p * 3.0 + w * 2.4 + seed * 3.1 - normalize(p + 0.001) * t * 2.0);
	float a = atan(p.y, p.x);
	// long fingers reaching out of it, and a soft edge everywhere else
	float reach = fb(vec2(cos(a), sin(a)) * 2.6 + seed * 1.7 + t) - 0.5;
	float edge = r * (1.0 - reach * 0.9) + (q - 0.5) * 0.75;
	float body = smoothstep(0.92, 0.02, edge) * smoothstep(1.0, 0.62, r);
	float thick = 1.0 - pow(1.0 - body, 2.6);
	float rim = smoothstep(0.03, 0.30, body) * smoothstep(0.62, 0.22, body);
	// the middle turns
	float sw = pow(0.5 + 0.5 * sin(a * 3.0 + log(r + 0.05) * 5.0 + TIME * 0.12 + q * 3.0), 3.0) * smoothstep(0.95, 0.25, r);
	vec3 cold = vec3(0.20, 0.12, 0.62);
	ALBEDO = vec3(0.002, 0.001, 0.005) + cold * (rim * q * (0.16 + 0.5 * deep) + sw * deep * 0.42) + vec3(0.6, 0.5, 1.0) * deep * exp(-r * r * 260.0) * 0.8;
	ALPHA = clamp(thick * 0.96, 0.0, 1.0) * fade;
}
