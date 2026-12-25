// a tall glass of something alive: weed that sways, a jellyfish going up and down, or a coil that turns. bubbles in all of them. scope: a round green screen with a trace on it
shader_type spatial;
render_mode unshaded, cull_back;
uniform vec3 size = vec3(0.9, 3.6, 0.0);   // how wide, how tall, what's in it
uniform bool scope = false;
uniform float seed = 0.0;
varying vec3 lp; varying vec3 ln;
float hash(vec2 p) { p = fract(p * vec2(123.34, 456.21)); p += dot(p, p + 45.32); return fract(p.x * p.y); }
void vertex() { lp = VERTEX; ln = NORMAL; }
void fragment() {
	if (scope) {
		vec2 p = (UV * 2.0 - 1.0) * vec2(1.0, -1.0); float r = length(p); if (r > 1.0) discard; float t = TIME * (0.7 + 0.2 * mod(seed, 3.0)); float x = p.x * 3.4;
		float k = mod(seed, 4.0); float y = k < 1.0 ? 0.45 * sin(x * 2.2 - t * 5.0) * exp(-abs(p.x) * 0.6) : k < 2.0 ? 0.55 * exp(-pow(fract(x * 0.32 - t * 0.35) * 3.2 - 1.5, 2.0) * 14.0) - 0.10 * sin(x * 6.0 - t * 3.0) : k < 3.0 ? 0.32 * sin(x * 1.6 - t * 3.0) + 0.18 * sin(x * 5.1 + t * 4.0) : 0.42 * sign(sin(x * 2.0 - t * 2.6)) * (0.8 + 0.2 * sin(t));
		float d = abs(p.y - y * 0.9); float g = max(smoothstep(0.03, 0.0, abs(fract(p.x * 4.0) - 0.0)), smoothstep(0.03, 0.0, abs(fract(p.y * 4.0) - 0.0)));
		vec3 c = vec3(0.010, 0.045, 0.028) * (1.4 - r) + vec3(0.02, 0.10, 0.05) * g * 0.7 + vec3(0.16, 1.05, 0.42) * (smoothstep(0.035, 0.0, d) + 0.28 * exp(-d * 9.0)) * smoothstep(1.0, 0.86, r); ALBEDO = c;
	} else {
		vec3 ro = (inverse(MODEL_MATRIX) * vec4(CAMERA_POSITION_WORLD, 1.0)).xyz; vec3 rd = normalize(lp - ro); float R = size.x, h = size.y; float t = TIME + seed * 7.0; vec3 thing = vec3(0.0); float seen = 0.0; float thick = 0.0; float bub = 0.0; const int N = 30; float st = R * 2.3 / float(N);
		for (int i = 0; i < N; i++) {
			vec3 p = lp + rd * st * (float(i) + 0.5); float r = length(p.xz); if (r > R || abs(p.y) > h * 0.5) break; thick += st; float d = 9.0; vec3 col = vec3(0.0); float y = p.y + h * 0.5;
			if (size.z < 0.5) {
				for (int j = 0; j < 5; j++) { float a = float(j) * 1.257 + seed; vec2 c = vec2(cos(a), sin(a)) * R * 0.38 + vec2(sin(y * 1.5 + t * 0.7 + a * 2.0), cos(y * 1.3 + t * 0.6 + a)) * 0.11 * y / h * 2.0; float top = h * (0.58 + 0.34 * hash(vec2(a, seed))); vec2 o = p.xz - c; float an = atan(o.y, o.x) + y * 2.6; float w = 0.030 + 0.105 * pow(abs(cos(an)), 6.0) * (0.55 + 0.45 * sin(y * 15.0 + a)); d = min(d, max(length(o) - w * (1.0 - 0.55 * y / top), y - top)); }
				col = mix(vec3(0.05, 0.30, 0.10), vec3(0.42, 0.70, 0.18), y / h);
			} else if (size.z < 1.5) {
				float beat = sin(t * 1.5); vec3 c = vec3(sin(t * 0.23) * R * 0.18, (0.16 + 0.10 * sin(t * 0.31)) * h, cos(t * 0.19) * R * 0.18); vec3 o = p - c; float br = R * (0.52 + 0.06 * beat); float bell = abs(length(o * vec3(1.0, 1.35, 1.0)) - br) - 0.035; d = max(bell, -o.y - 0.10); float an = atan(o.z, o.x);
				for (int j = 0; j < 6; j++) { float a = float(j) * 1.047; vec2 q = vec2(cos(a), sin(a)) * br * 0.66 * (1.0 + 0.18 * sin(o.y * 5.0 + t * 1.5)) + vec2(sin(o.y * 4.0 + t * 1.3 + a), cos(o.y * 3.4 + t + a)) * 0.05; d = min(d, max(length(o.xz - q) - 0.024, max(o.y, -o.y - h * 0.40))); }
				col = mix(vec3(0.85, 0.32, 0.55), vec3(0.95, 0.70, 0.55), smoothstep(-0.3, 0.4, o.y));
			} else {
				float a = y * 3.4 + t * 0.5; for (int j = 0; j < 2; j++) { vec2 c = vec2(cos(a + float(j) * PI), sin(a + float(j) * PI)) * R * 0.42; d = min(d, length(p.xz - c) - 0.075); } float s = fract(y * 2.2); float al = abs(dot(p.xz, vec2(-sin(a), cos(a)))); d = min(d, max(max(al - 0.028, abs(s - 0.5) * 0.45 - 0.035), r - R * 0.42)); d = max(d, abs(p.y) - h * 0.44); col = mix(vec3(0.95, 0.62, 0.20), vec3(0.30, 0.62, 0.95), step(0.5, fract(y * 1.1)));
			}
			float a = smoothstep(0.028, -0.012, d) * (1.0 - seen); thing += col * a * (0.55 + 0.45 * y / h) * exp(-thick * 0.45); seen += a;
			vec2 cell = floor(p.xz / 0.30 + 40.0); float hs = hash(cell + seed); float by = fract(t * (0.10 + 0.10 * hs) + hs * 7.0) * h; vec2 bc = (cell - 40.0 + 0.5) * 0.30 + vec2(sin(by * 5.0 + hs * 9.0), cos(by * 4.0)) * 0.05; bub += smoothstep(0.050, 0.020, length(vec3(p.x - bc.x, y - by, p.z - bc.y))) * step(0.45, hs) * (1.0 - seen) * 0.8;
			if (seen > 0.97) break;
		}
		float up = (lp.y / h + 0.5); vec3 water = mix(vec3(0.010, 0.085, 0.095), vec3(0.075, 0.42, 0.40), smoothstep(0.0, 1.0, up)) * (0.35 + 0.42 * thick); float nv = clamp(dot(normalize(ln), -rd), 0.0, 1.0); float edge = pow(1.0 - nv, 2.5);
		vec3 c = mix(water, thing + water * 0.35, seen) + vec3(0.40, 0.75, 0.70) * min(bub, 0.8) * 0.55 + vec3(0.16, 0.30, 0.30) * edge; float gl = dot(normalize(ln), normalize(-rd + vec3(0.95, 0.10, 0.3))); c += vec3(0.50, 0.58, 0.56) * (smoothstep(0.988, 0.998, gl) * 0.42 + smoothstep(0.93, 1.0, gl) * 0.07); ALBEDO = c;
	}
}
