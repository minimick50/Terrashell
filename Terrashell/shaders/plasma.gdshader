// a small sun in a bottle: bright threads twisting round a hot middle, dark between them, so there's always something to look at. ball: the same in a globe, with sparks to the glass
shader_type spatial;
render_mode unshaded, cull_back;
uniform vec3 size = vec3(1.0, 4.0, 0.0);   // how wide, how tall
uniform bool ball = false;
uniform vec3 cool = vec3(0.34, 0.045, 0.012);
uniform vec3 warm = vec3(1.15, 0.30, 0.045);
uniform vec3 hot = vec3(1.62, 0.98, 0.42);
uniform float quick = 1.0;
varying vec3 lp; varying vec3 ln;
float hash(vec3 p) { p = fract(p * vec3(0.1031, 0.1030, 0.0973)); p += dot(p, p.yxz + 33.33); return fract((p.x + p.y) * p.z); }
float vn(vec3 p) { vec3 i = floor(p), f = fract(p); f = f * f * (3.0 - 2.0 * f);
	return mix(mix(mix(hash(i), hash(i + vec3(1, 0, 0)), f.x), mix(hash(i + vec3(0, 1, 0)), hash(i + vec3(1, 1, 0)), f.x), f.y), mix(mix(hash(i + vec3(0, 0, 1)), hash(i + vec3(1, 0, 1)), f.x), mix(hash(i + vec3(0, 1, 1)), hash(i + vec3(1, 1, 1)), f.x), f.y), f.z); }
void vertex() { lp = VERTEX; ln = NORMAL; }
void fragment() {
	vec3 ro = (inverse(MODEL_MATRIX) * vec4(CAMERA_POSITION_WORLD, 1.0)).xyz; vec3 rd = normalize(lp - ro); float t = TIME * quick; float sum = 0.0, core = 0.0, arc = 0.0; float R = size.x; float far = ball ? R * 2.0 : R * 2.4; const int N = 22;
	for (int i = 0; i < N; i++) {
		vec3 p = lp + rd * far * (float(i) + 0.5) / float(N); float r = ball ? length(p) / R : length(p.xz) / R; if (r > 1.0) continue; float y = p.y;
		if (ball) {
			float tw = t * 0.5 + r * 2.5; vec3 q = vec3(p.x * cos(tw) - p.z * sin(tw), y, p.x * sin(tw) + p.z * cos(tw)) / R;
			float n = vn(q * 3.2 + vec3(0.0, t * 0.6, 0.0)); core += exp(-r * r * 26.0) * 1.7; vec3 d = p / max(length(p), 0.001); float f = abs(vn(d * 3.4 + vec3(t * 0.35)) - 0.5); arc += smoothstep(0.030, 0.0, f) * smoothstep(1.0, 0.9, r) * (0.45 + 0.55 * n) * 1.5; sum += 0.05 * (1.0 - r);
		} else {
			float tw = y * 1.15 - t * 0.9 + 1.6 * r; vec3 q = vec3(p.x * cos(tw) - p.z * sin(tw), y * 0.55 - t * 1.25, p.x * sin(tw) + p.z * cos(tw));
			float n = vn(q * 2.1 / R) * 0.62 + vn(q * 4.7 / R + 7.0) * 0.38; float f = smoothstep(0.52, 0.70, n) * smoothstep(1.0, 0.62, r); float th = 1.0 - smoothstep(0.0, 0.055, abs(vn(q * 1.6 / R + 21.0) - 0.5)); 
			sum += f * 1.05; arc += th * smoothstep(1.0, 0.55, r) * 0.95; core += exp(-r * r * (17.0 + 7.0 * sin(y * 2.3 - t * 2.1))) * 1.25;
		}
	}
	sum /= float(N); core /= float(N); arc /= float(N); float edge = pow(1.0 - clamp(dot(normalize(ln), -rd), 0.0, 1.0), 3.0);
	vec3 c = cool * (0.30 + 1.7 * sum + 0.5 * edge) + warm * (sum * 1.30 + arc * 2.0) + hot * (core * 3.1 + arc * 0.85);
	c = c / (1.0 + max(c.r - 1.35, 0.0) * 0.55);
	ALBEDO = c;
}
