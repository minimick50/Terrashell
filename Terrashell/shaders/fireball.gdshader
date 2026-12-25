// fire you can see into: a ball of it, brightest in the middle, that swells, goes ragged, and cools through orange and red to brown smoke
shader_type spatial;
render_mode unshaded, blend_premul_alpha, depth_draw_never, cull_disabled, shadows_disabled, fog_disabled;
instance uniform float age = 0.0;      // 0 just lit, 1 gone
instance uniform float seed = 0.0;
instance uniform float soot = 1.0;     // how much smoke it leaves
varying float r_;
float h3(vec3 p) { p = fract(p * vec3(0.1031, 0.1030, 0.0973)); p += dot(p, p.yxz + 33.33); return fract((p.x + p.y) * p.z); }
float n3(vec3 p) { vec3 i = floor(p), f = fract(p); f = f * f * (3.0 - 2.0 * f); return mix(mix(mix(h3(i), h3(i + vec3(1, 0, 0)), f.x), mix(h3(i + vec3(0, 1, 0)), h3(i + vec3(1, 1, 0)), f.x), f.y), mix(mix(h3(i + vec3(0, 0, 1)), h3(i + vec3(1, 0, 1)), f.x), mix(h3(i + vec3(0, 1, 1)), h3(i + vec3(1, 1, 1)), f.x), f.y), f.z); }
float fbm(vec3 p) { return n3(p) * 0.54 + n3(p * 2.13 + 7.1) * 0.29 + n3(p * 4.37 + 3.7) * 0.17; }
void vertex() { float s = length(MODEL_MATRIX[0].xyz); r_ = s; MODELVIEW_MATRIX = VIEW_MATRIX * mat4(INV_VIEW_MATRIX[0] * s, INV_VIEW_MATRIX[1] * s, INV_VIEW_MATRIX[2] * s, MODEL_MATRIX[3]); }
void fragment() {
	vec2 p = (UV - 0.5) * 2.0; float r = length(p);
	if (r > 1.0) discard;
	float half_ = sqrt(1.0 - r * r);
	vec3 off = vec3(seed * 13.7, seed * 5.3, seed * 9.1);
	vec3 col = vec3(0.0); float a = 0.0;
	float grow = 0.55 + 0.45 * smoothstep(0.0, 0.5, age);          // it fills the ball as it swells
	const int N = 14;
	float st = 2.0 * half_ / float(N); float jit = 0.25 + 0.5 * fract(52.9829189 * fract(dot(FRAGCOORD.xy, vec2(0.06711056, 0.00583715))));
	for (int i = 0; i < N; i++) {
		vec3 q = vec3(p, half_ - (float(i) + jit) * st);              // from the near side to the far side
		float d = length(q);
		vec3 w = q / (0.35 + 0.65 * grow) * 1.9 + off;
		float n = fbm(w + vec3(0.0, 0.0, age * 0.8) + 0.8 * n3(w * 1.3 + 11.0));
		float edge = grow * (0.62 + 0.62 * (n - 0.35)) - d;                // cauliflower outline
		float den = smoothstep(0.0, 0.24, edge) * mix(1.0, smoothstep(0.30 + age * 0.34, 0.62 + age * 0.28, n), smoothstep(0.15, 0.75, age));
		if (den <= 0.0) continue;
		// hottest inside and early on. what cools first is the outside
		float heat = clamp((0.86 - age * 1.45) + edge * 0.75 + (n - 0.48) * (1.7 + age), 0.0, 1.3);
		vec3 fire = vec3(0.75, 0.09, 0.012) * smoothstep(0.08, 0.45, heat) * 0.75 + vec3(1.0, 0.36, 0.05) * smoothstep(0.36, 0.80, heat) * 0.85 + vec3(1.0, 0.74, 0.40) * smoothstep(0.74, 1.25, heat) * 1.5;
		vec3 smoke = vec3(0.060, 0.048, 0.042) * (0.5 + n) + vec3(0.10, 0.03, 0.01) * (1.0 - age);
		float k = 1.0 - exp(-den * st * mix(5.5, 3.4 * soot, smoothstep(0.35, 0.85, age)));
		col += (1.0 - a) * k * (fire + smoke); a += (1.0 - a) * k;
		if (a > 0.985) break;
	}
	float out_ = smoothstep(1.0, 0.62, age) * smoothstep(1.0, 0.90, r);
	ALBEDO = col * out_; ALPHA = clamp(a * out_, 0.0, 1.0); PREMUL_ALPHA_FACTOR = 1.0;
}
