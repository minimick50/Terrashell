// light coming in at a window: a slanting beam with dust in it, or (pool) the colour it leaves on the floor
shader_type spatial;
render_mode unshaded, blend_add, cull_disabled, depth_draw_never;
uniform vec3 col = vec3(0.10, 0.07, 0.04);
uniform bool pool = false;
uniform float seed = 0.0;
float hash(vec2 p) { p = fract(p * vec2(123.34, 456.21)); p += dot(p, p + 45.32); return fract(p.x * p.y); }
float vn(vec2 p) { vec2 i = floor(p), f = fract(p); f = f * f * (3.0 - 2.0 * f); return mix(mix(hash(i), hash(i + vec2(1.0, 0.0)), f.x), mix(hash(i + vec2(0.0, 1.0)), hash(i + vec2(1.0, 1.0)), f.x), f.y); }
void fragment() {
	vec2 u = UV; float a;
	if (pool) {
		vec2 q = u * vec2(4.0, 9.0) + seed * 3.1; float h = vn(q), g = vn(q * 1.7 + 7.0), b = vn(q * 1.4 + 19.0); a = smoothstep(0.0, 0.22, u.x) * smoothstep(1.0, 0.78, u.x) * smoothstep(0.0, 0.14, u.y) * smoothstep(1.0, 0.80, u.y);
		vec3 c = mix(vec3(0.55, 0.06, 0.05), vec3(0.06, 0.18, 0.62), smoothstep(0.35, 0.62, h)); c = mix(c, vec3(0.85, 0.48, 0.12), smoothstep(0.52, 0.72, g)); c = mix(c, vec3(0.06, 0.40, 0.22), smoothstep(0.62, 0.80, b));
		ALBEDO = c * a * 0.26;
	} else {
		a = smoothstep(0.0, 0.30, u.x) * smoothstep(1.0, 0.70, u.x) * smoothstep(1.0, 0.25, u.y) * smoothstep(0.0, 0.05, u.y); a *= 0.62 + 0.55 * vn(vec2(u.x * 7.0 + seed, u.y * 1.3 - TIME * 0.03)); float d = vn(u * vec2(90.0, 150.0) + vec2(TIME * 0.10, -TIME * 0.16)); a += a * smoothstep(0.93, 0.99, d) * 2.0;
		ALBEDO = col * a;
	}
}
