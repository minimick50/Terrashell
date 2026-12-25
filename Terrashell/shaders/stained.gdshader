// stained glass with the light behind it: tall windows with three medallions, and the round one at the end. cast: the colours it throws on the floor
shader_type spatial;
render_mode unshaded, cull_disabled;
uniform vec2 half_ = vec2(0.9, 2.3);     // how far it goes each way
uniform bool rose = false;
uniform float seed = 0.0;
uniform float light = 1.0;
varying vec2 uv_;
float hash(vec2 p) { p = fract(p * vec2(123.34, 456.21)); p += dot(p, p + 45.32); return fract(p.x * p.y); }
vec2 hash2(vec2 p) { return vec2(hash(p), hash(p + 31.7)); }
float vn(vec2 p) { vec2 i = floor(p), f = fract(p); f = f * f * (3.0 - 2.0 * f); return mix(mix(hash(i), hash(i + vec2(1.0, 0.0)), f.x), mix(hash(i + vec2(0.0, 1.0)), hash(i + vec2(1.0, 1.0)), f.x), f.y); }
vec3 glass_(float k) {
	k = mod(floor(k), 8.0);
	if (k < 0.5) return vec3(0.030, 0.105, 0.42); if (k < 1.5) return vec3(0.020, 0.21, 0.36); if (k < 2.5) return vec3(0.52, 0.030, 0.028); if (k < 3.5) return vec3(0.90, 0.46, 0.075);
	if (k < 4.5) return vec3(0.045, 0.27, 0.105); if (k < 5.5) return vec3(0.86, 0.66, 0.36); if (k < 6.5) return vec3(0.24, 0.055, 0.34); return vec3(0.74, 0.17, 0.035);
}
// little pieces: which one this is, and how far it is to its edge
vec3 bits(vec2 p) {
	vec2 n = floor(p), f = fract(p); vec2 mg = vec2(0.0), mr = vec2(0.0); float md = 8.0;
	for (int j = -1; j <= 1; j++) for (int i = -1; i <= 1; i++) { vec2 g = vec2(float(i), float(j)); vec2 r = g + 0.18 + 0.64 * hash2(n + g) - f; float d = dot(r, r); if (d < md) { md = d; mr = r; mg = g; } }
	md = 8.0;
	for (int j = -2; j <= 2; j++) for (int i = -2; i <= 2; i++) { vec2 g = mg + vec2(float(i), float(j)); vec2 r = g + 0.18 + 0.64 * hash2(n + g) - f; if (dot(mr - r, mr - r) > 0.0001) md = min(md, dot(0.5 * (mr + r), normalize(r - mr))); }
	return vec3(n + mg, md);
}
// a round of petals: which colour, and how near the lead
vec2 wheel(vec2 p, float R, float n, float k0) {
	float r = length(p) / R, a = atan(p.y, p.x) / TAU + 0.5; float e = 1.0; float c = k0;
	float s = fract(a * n), id = floor(a * n); float side = min(s, 1.0 - s) * TAU * r * R / n;
	if (r < 0.24) { c = 3.0; e = (0.24 - r) * R; }
	else if (r < 0.70) { float w = 0.47 * sqrt(max(0.0, 1.0 - pow(abs((r - 0.47) / 0.23), 2.0))); float in_ = w - abs(s - 0.5); if (in_ > 0.0) { c = mod(id, 2.0) < 0.5 ? 5.0 : 7.0; e = min(in_ * TAU * r * R / n, r * R); } else { c = 2.0; e = min(-in_ * TAU * r * R / n, min(r - 0.24, 0.70 - r) * R); } }
	else if (r < 0.86) { c = mod(id, 2.0) < 0.5 ? k0 : k0 + 1.0; e = min(side, min(r - 0.70, 0.86 - r) * R); }
	else { float s2 = fract(a * n * 2.0); c = 3.0; e = min(min(s2, 1.0 - s2) * TAU * r * R / (n * 2.0), min(r - 0.86, 1.0 - r) * R); }
	return vec2(c, e);
}
void vertex() { uv_ = UV; }
void fragment() {
	vec2 p = (uv_ * 2.0 - 1.0) * half_ * vec2(1.0, -1.0); float k = 0.0, e = 1.0, lead = 0.016; float id = 0.0; float out_ = 0.0;
	if (rose) {
		float R = half_.x; float r = length(p); out_ = R - r; if (out_ < 0.0) discard;
		if (r < R * 0.36) { vec2 w = wheel(p, R * 0.36, 12.0, 0.0); k = w.x; e = w.y; }
		else {
			float a = atan(p.y, p.x) / TAU + 0.5; float n = 12.0; float i = floor(a * n); float ac = (i + 0.5) / n * TAU - PI; vec2 c = vec2(cos(ac), sin(ac)) * R * 0.60; vec2 q = p - c; float rr = R * 0.150;
			float a2 = (floor(a * n + 0.5)) / n * TAU - PI; vec2 q2 = p - vec2(cos(a2), sin(a2)) * R * 0.865; float r2 = R * 0.098;
			if (length(q) < rr) { vec2 w = wheel(q, rr, 6.0, mod(i, 2.0) < 0.5 ? 0.0 : 4.0); k = w.x; e = w.y; id = i; lead = 0.014; }
			else if (length(q2) < r2) { k = mod(i + floor(a * n + 0.5), 2.0) < 0.5 ? 3.0 : 7.0; e = min(r2 - length(q2), abs(length(q2) - r2 * 0.52)); id = 40.0 + i; if (length(q2) < r2 * 0.52) k = 5.0; }
			else { vec3 b = bits(p * 5.2 + seed); k = hash(b.xy + 2.0) < 0.62 ? 0.0 : hash(b.xy + 5.0) < 0.6 ? 1.0 : 6.0; e = min(b.z / 5.2, min(length(q) - rr, length(q2) - r2)); id = hash(b.xy) * 9.0; }
			// stone between the lights
			float s = min(fract(a * n), 1.0 - fract(a * n)) * TAU * r / n; if (r < R * 0.76) e = min(e, s - 0.022); e = min(e, abs(r - R * 0.365) - 0.028);
		}
		e = min(e, out_ - 0.03);
	} else {
		float w = half_.x, top = half_.y - w * 1.25; float ed = w - abs(p.x);
		if (p.y > top) { vec2 o = vec2(abs(p.x) + w * 0.42, (p.y - top) * 0.98); ed = w * 1.42 - length(o); }
		ed = min(ed, p.y + half_.y); if (ed < 0.0) discard; out_ = ed;
		if (ed < 0.13) { float s = p.y > top ? atan(p.y - top, p.x) * w * 1.3 : p.y; float f = fract(s / 0.22); k = mod(floor(s / 0.22), 2.0) < 0.5 ? 2.0 : 3.0; e = min(min(f, 1.0 - f) * 0.22, 0.13 - ed); id = floor(s / 0.22); }
		else {
			e = ed - 0.13; bool done = false; float R = w * 0.66;
			for (int i = 0; i < 3; i++) {
				vec2 c = vec2(0.0, -half_.y + 0.30 + R + float(i) * (R * 2.0 + 0.13)); float l = length(p - c);
				if (l < R) { vec2 m = wheel(p - c, R, 6.0 + 2.0 * mod(seed + float(i) * 2.0, 4.0), mod(seed + float(i), 3.0) < 1.0 ? 0.0 : mod(seed + float(i), 3.0) < 2.0 ? 4.0 : 6.0); k = m.x; e = min(e, m.y); id = float(i) * 7.0; done = true; } else e = min(e, l - R);
			}
			if (!done) { vec3 b = bits(p * 5.6 + seed * 11.0); float h = hash(b.xy + 2.0 + seed); k = h < 0.50 ? 0.0 : h < 0.78 ? 1.0 : h < 0.90 ? 6.0 : 4.0; e = min(e, b.z / 5.6); id = hash(b.xy) * 9.0; }
			float bar = abs(fract((p.y + half_.y) / 1.02) - 0.5) * 1.02; e = min(e, (0.5 * 1.02 - bar) - 0.004);
		}
	}
	vec3 c = glass_(k); float n1 = vn(p * 3.1 + id * 3.7 + seed), n2 = vn(p * 21.0 + id);
	c *= (0.72 + 0.62 * hash(vec2(id + k, seed + 1.3))) * (0.70 + 0.55 * n1) * (0.86 + 0.24 * n2);
	float l = smoothstep(lead, lead + 0.012, e); c = mix(vec3(0.010, 0.008, 0.007), c, l); c *= 0.80 + 0.20 * smoothstep(0.0, 0.10, e);
	ALBEDO = c * light * (0.94 + 0.06 * sin(TIME * 0.21 + seed * 1.7));
}
