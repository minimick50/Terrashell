// water coming down: a sheet that leaves the lip, stretches, and breaks up as it falls. mist: the cloud it throws up
shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never;
uniform vec3 size = vec3(4.0, 4.9, 0.8);     // how wide, how far down, how far out
uniform float seed = 0.0;
uniform bool mist = false;
uniform float ring = 0.0;                    // over the edge of a bowl this wide, all the way round
uniform vec3 light = vec3(0.44, 0.50, 0.49);
uniform vec3 warm = vec3(0.5, 0.30, 0.14);
varying float down;
float hash(vec2 p) { p = fract(p * vec2(123.34, 456.21)); p += dot(p, p + 45.32); return fract(p.x * p.y); }
float vn(vec2 p) { vec2 i = floor(p), f = fract(p); f = f * f * (3.0 - 2.0 * f); return mix(mix(hash(i), hash(i + vec2(1.0, 0.0)), f.x), mix(hash(i + vec2(0.0, 1.0)), hash(i + vec2(1.0, 1.0)), f.x), f.y); }
void vertex() {
	if (ring > 0.0) {
		float y = UV.y, a = UV.x * TAU; float q = ring + size.z * sqrt(y) + 0.02 * sin(a * 11.0 + seed * 3.0) * y;
		VERTEX = vec3(cos(a) * q, -size.y * y * y * 0.55 - size.y * y * 0.45, sin(a) * q); down = y;
	} else if (!mist) {
		float y = UV.y; float x = UV.x - 0.5; float bulge = 0.05 * sin(UV.x * 19.0 + seed * 3.0) + 0.035 * sin(UV.x * 43.0 + seed);
		VERTEX = vec3(x * size.x * (1.0 - 0.05 * y), -size.y * y * y * 0.55 - size.y * y * 0.45, size.z * sqrt(y) + bulge * smoothstep(0.0, 0.35, y) * (1.0 + sin(TIME * 1.3 + x * 9.0) * 0.25)); down = y;
	}
}
void fragment() {
	if (mist) {
		vec2 p = UV * vec2(5.0, 2.4) + vec2(TIME * 0.10 + seed, TIME * 0.22); float a = vn(p) * 0.55 + vn(p * 2.1 + 3.0) * 0.3 + vn(p * 4.3) * 0.15;
		a *= smoothstep(0.0, 0.25, UV.x) * smoothstep(1.0, 0.75, UV.x) * smoothstep(0.0, 0.75, UV.y) * smoothstep(1.0, 0.86, UV.y);
		ALBEDO = light * 0.75 + warm * 0.12; ALPHA = clamp(a * 0.42, 0.0, 1.0);
	} else {
		float w = (ring > 0.0 ? abs(UV.x - 0.5) : UV.x) * size.x; float fallen = sqrt(max(down, 0.0)) * 2.0 - TIME * 1.55;             // quicker the further it has come
		float a = vn(vec2(w * 7.0 + seed * 7.3, fallen * 1.6)), b = vn(vec2(w * 19.0 + seed * 3.1, fallen * 3.2 + 4.0)), c = vn(vec2(w * 47.0 + seed, fallen * 5.5 + 9.0)), big = vn(vec2(w * 1.7 + seed * 5.0, fallen * 0.35));
		float s = a * 0.40 + b * 0.36 + c * 0.24; float thin = mix(0.20, 0.47, smoothstep(0.05, 1.0, down)) + (big - 0.5) * 0.30 + (ring > 0.0 ? 0.13 : 0.0);
		float al = smoothstep(thin, thin + 0.30, s); float edge = ring > 0.0 ? 1.0 : smoothstep(0.0, 0.07, UV.x + (a - 0.5) * 0.05) * smoothstep(1.0, 0.93, UV.x + (b - 0.5) * 0.05); al *= edge;
		float hi = smoothstep(0.50, 0.86, s + 0.10 * down);
		vec3 col = mix(vec3(0.05, 0.17, 0.19), light * 0.62, 0.22 + 0.45 * s) + light * hi * 0.42 + warm * (0.10 + 0.22 * hi) * smoothstep(0.9, 0.0, down);
		ALBEDO = col; ALPHA = clamp(al * (0.62 + 0.30 * hi) + (ring > 0.0 ? 0.03 : 0.10) * edge, 0.0, 0.94) * smoothstep(1.0, 0.97, down);
	}
}
