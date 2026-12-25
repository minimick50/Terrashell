// the sky, two ways. drawn: a chart in gold ink on dark blue, with its figures joined up. sky: the real one, through the slit
shader_type spatial;
render_mode unshaded, cull_disabled;
uniform vec2 half_ = vec2(1.3, 1.8);
uniform float seed = 0.0;
uniform bool sky = false;
float hash(vec2 p) { p = fract(p * vec2(123.34, 456.21)); p += dot(p, p + 45.32); return fract(p.x * p.y); }
vec2 hash2(vec2 p) { return vec2(hash(p), hash(p + 31.7)); }
float vn(vec2 p) { vec2 i = floor(p), f = fract(p); f = f * f * (3.0 - 2.0 * f); return mix(mix(hash(i), hash(i + vec2(1.0, 0.0)), f.x), mix(hash(i + vec2(0.0, 1.0)), hash(i + vec2(1.0, 1.0)), f.x), f.y); }
float fb(vec2 p) { return vn(p) * 0.5 + vn(p * 2.03 + 3.1) * 0.27 + vn(p * 4.1 + 7.7) * 0.15 + vn(p * 8.3 + 1.9) * 0.08; }
float stars(vec2 p, float cell, float size, float thin) { vec2 n = floor(p / cell); float s = 0.0; for (int j = -1; j <= 1; j++) for (int i = -1; i <= 1; i++) { vec2 g = n + vec2(float(i), float(j)); if (hash(g + 9.1 + seed) < thin) continue; vec2 c = (g + 0.15 + 0.7 * hash2(g + seed)) * cell; float m = size * (0.35 + 0.85 * pow(hash(g + 4.4), 3.0)); float d = length(p - c); s = max(s, smoothstep(m, m * 0.35, d) + 0.22 * exp(-d / m * 1.3)); } return s; }
float seg(vec2 p, vec2 a, vec2 b) { vec2 q = p - a, d = b - a; return length(q - d * clamp(dot(q, d) / dot(d, d), 0.0, 1.0)); }
vec2 at(vec2 g, float cell) { return (g + 0.12 + 0.76 * hash2(g + seed * 3.3)) * cell; }
void fragment() {
	vec2 p = (UV * 2.0 - 1.0) * half_ * vec2(1.0, -1.0); vec3 c;
	if (sky) {
		vec2 q = p * 0.42 + vec2(TIME * 0.0035, seed); float band = exp(-pow(p.x * 0.55 + p.y * 0.20 - 0.1 + (fb(q * 1.4) - 0.5) * 1.3, 2.0) * 1.7); float dust = smoothstep(0.42, 0.66, fb(q * 3.4 + 4.0));
		c = vec3(0.012, 0.020, 0.052) + band * (vec3(0.075, 0.085, 0.16) + vec3(0.17, 0.115, 0.105) * fb(q * 5.0)) * (1.0 - 0.72 * dust); vec2 o = p + vec2(TIME * 0.006, 0.0);
		float tw = 0.85 + 0.15 * sin(TIME * 2.0 + floor(p.x * 7.0) * 2.1 + floor(p.y * 7.0)); c += vec3(0.85, 0.90, 1.05) * (stars(o, 0.42, 0.030, 0.45) * 1.15 * tw + stars(o + 5.0, 0.17, 0.0115, 0.40) * 0.65 + stars(o + 9.0, 0.075, 0.0055, 0.25) * 0.36 * (0.5 + band)); c += vec3(1.1, 0.62, 0.32) * stars(o + 21.0, 0.9, 0.042, 0.62) * 0.8;
	} else {
		float age = fb(p * 2.2 + seed); c = mix(vec3(0.016, 0.030, 0.070), vec3(0.028, 0.050, 0.105), age); float ink = 0.0; vec2 o = vec2(0.0, -half_.y * 0.15);
		for (int i = 1; i < 5; i++) ink = max(ink, smoothstep(0.007, 0.002, abs(length(p - o) - float(i) * 0.42)) * 0.30); float a = atan(p.y - o.y, p.x - o.x); float r = length(p - o); ink = max(ink, smoothstep(0.006, 0.002, abs(fract(a / TAU * 12.0 + 0.5) - 0.5) / 12.0 * TAU * r) * 0.22 * step(0.10, r)); ink = max(ink, smoothstep(0.008, 0.003, abs(length(p - o - vec2(0.24, 0.16)) - 1.18)) * 0.45 * step(0.4, fract(a * 9.0)));
		float cell = 0.46; vec2 n = floor(p / cell);
		for (int j = -1; j <= 1; j++) for (int i = -1; i <= 1; i++) { vec2 g = n + vec2(float(i), float(j)); float h = hash(g + seed * 1.7); vec2 s0 = at(g, cell); if (h < 0.52) ink = max(ink, smoothstep(0.0095, 0.003, seg(p, s0, at(g + vec2(1.0, h < 0.26 ? 0.0 : 1.0), cell))) * 0.62); if (h > 0.70) ink = max(ink, smoothstep(0.0095, 0.003, seg(p, s0, at(g + vec2(0.0, 1.0), cell))) * 0.62); }
		c += vec3(0.78, 0.50, 0.17) * ink * (0.75 + 0.35 * age);
		for (int j = -1; j <= 1; j++) for (int i = -1; i <= 1; i++) { vec2 g = n + vec2(float(i), float(j)); vec2 s0 = at(g, cell) - p; float m = 0.018 + 0.024 * pow(hash(g + 6.6), 2.0); float rr = length(s0), an = atan(s0.y, s0.x); float st = m * (0.62 + 0.38 * cos(an * 5.0)); c = mix(c, vec3(1.05, 0.86, 0.52), smoothstep(st + 0.004, st - 0.004, rr)); }
		c += vec3(0.62, 0.52, 0.36) * stars(p, 0.13, 0.0075, 0.45) * 0.55; vec2 e = half_ - abs(p); float ed = min(e.x, e.y); c = mix(c, vec3(0.62, 0.40, 0.14), smoothstep(0.012, 0.004, abs(ed - 0.07)) * 0.8 + smoothstep(0.006, 0.002, abs(ed - 0.10)) * 0.6);
		c *= 1.05;
	}
	ALBEDO = c;
}
