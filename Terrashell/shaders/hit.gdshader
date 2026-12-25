// a shell or a bolt striking home: a flash, and sparks thrown off it that slow down and go out. one flat picture turned to face you
shader_type spatial;
render_mode unshaded, blend_add, depth_draw_never, cull_disabled, shadows_disabled, fog_disabled;
instance uniform float age = 1.0;      // 0 just struck, 1 over
instance uniform float seed = 0.0;
instance uniform vec3 tint = vec3(1.0, 0.62, 0.24);
float h(float n) { return fract(sin(n * 127.1 + seed * 31.7) * 43758.5453); }
void vertex() { float s = length(MODEL_MATRIX[0].xyz); MODELVIEW_MATRIX = VIEW_MATRIX * mat4(INV_VIEW_MATRIX[0] * s, INV_VIEW_MATRIX[1] * s, INV_VIEW_MATRIX[2] * s, MODEL_MATRIX[3]); MODELVIEW_MATRIX[3].z += s * 0.55; }   // a little nearer than the plate it's on, or the hull would hide half of it
void fragment() {
	vec2 p = (UV - 0.5) * 2.0; float d = length(p);
	float fl = pow(1.0 - age, 5.0), hot = 1.0 - age;
	vec3 c = (vec3(1.0, 0.92, 0.78) * exp(-d * d * 60.0) * 3.0 + tint * exp(-d * d * 14.0) * 0.9) * fl;
	float a = atan(p.y, p.x) + h(3.0) * 6.283; c += tint * fl * 0.55 * pow(abs(cos(a * 2.0)), 40.0) * exp(-d * 5.0);
	float run = 1.0 - pow(1.0 - age, 2.6);
	for (int i = 0; i < 13; i++) {
		float k = float(i); float an = 6.2832 * (k + 0.9 * h(k)) / 13.0; vec2 dir = vec2(cos(an), sin(an));
		float far = 0.30 + 0.66 * h(k + 20.0), head = far * run, len = 0.05 + 0.17 * hot * h(k + 40.0), life = smoothstep(1.0, 0.45, age / (0.55 + 0.45 * h(k + 60.0)));
		float al = clamp(dot(p, dir), max(0.0, head - len), head); float off = length(p - dir * al);
		float w = 0.010 + 0.007 * h(k + 80.0); float s = smoothstep(w, w * 0.25, off) * (0.35 + 0.65 * clamp((al - head + len) / len, 0.0, 1.0));
		c += mix(tint * vec3(1.0, 0.55, 0.3), vec3(1.0, 0.86, 0.6), hot) * s * life * 1.7;
	}
	ALBEDO = c * smoothstep(1.0, 0.86, d);
}
