// molten metal: bright where it runs, skinned over and dull where it has stood against the cold
shader_type spatial;
render_mode unshaded, cull_disabled;
uniform vec3 at = vec3(0.0);
uniform vec2 reach = vec2(1.0);         // how far it goes each way
uniform bool disc = false;
uniform vec2 dir = vec2(0.0, 1.0);      // which way it runs, and how fast
uniform vec3 pour = vec3(0.0);          // a stream instead: how thick, how far down, how far out
uniform float heat = 1.0;
varying vec3 rp;
varying float down;
float hash(vec2 p) { p = fract(p * vec2(123.34, 456.21)); p += dot(p, p + 45.32); return fract(p.x * p.y); }
float vn(vec2 p) { vec2 i = floor(p), f = fract(p); f = f * f * (3.0 - 2.0 * f); return mix(mix(hash(i), hash(i + vec2(1.0, 0.0)), f.x), mix(hash(i + vec2(0.0, 1.0)), hash(i + vec2(1.0, 1.0)), f.x), f.y); }
float fb(vec2 p) { return vn(p) * 0.52 + vn(p * 2.1 + 3.7) * 0.30 + vn(p * 4.4 + 9.1) * 0.18; }
vec3 glow_(float t) { vec3 c = mix(vec3(0.10, 0.016, 0.008), vec3(0.62, 0.085, 0.014), smoothstep(0.0, 0.35, t)); c = mix(c, vec3(1.35, 0.36, 0.05), smoothstep(0.30, 0.68, t)); return mix(c, vec3(1.75, 0.92, 0.26), smoothstep(0.66, 1.05, t)); }
void vertex() {
	if (pour.x > 0.0) {
		float y = UV.y, a = UV.x * TAU; float r = pour.x * mix(1.0, 0.55, sqrt(y)) * (1.0 + 0.16 * sin(y * 17.0 - TIME * 9.0 + a) * y);
		VERTEX = vec3(sin(a) * r * mix(1.7, 1.0, smoothstep(0.0, 0.4, y)), sin(a + 1.57) * r * 0.45 * (1.0 - smoothstep(0.0, 0.25, y)) - pour.y * (0.30 * y + 0.70 * y * y), cos(a) * r * mix(0.7, 1.0, y) + pour.z * sqrt(y)); down = y;
	}
	rp = VERTEX + at;
}
void fragment() {
	float t;
	if (pour.x > 0.0) { t = 0.84 + 0.34 * (fb(vec2(UV.x * 9.0, sqrt(down) * 6.0 - TIME * 3.2)) - 0.5); }
	else {
		vec2 p = rp.xz - at.xz; float e = disc ? length(p / reach) : max(abs(p.x) / reach.x, abs(p.y) / reach.y); if (disc && e > 1.0) discard;
		float v = length(dir); vec2 d = v > 0.0 ? dir / v : vec2(0.0, 1.0); vec2 q = vec2(dot(p, vec2(d.y, -d.x)), dot(p, d) - TIME * v); float side = disc ? e : abs(dot(p, vec2(d.y, -d.x))) / (abs(d.y) > 0.5 ? reach.x : reach.y);
		float w = fb(q * vec2(4.2, 1.7) + 0.5 * vn(q * 1.3 + TIME * 0.1)); float skin = smoothstep(0.50, 0.36, w); float crack = smoothstep(0.05, 0.0, abs(w - 0.43));
		t = 0.80 + 0.45 * (w - 0.5) - 0.42 * skin * (0.4 + 0.6 * side) - 0.38 * smoothstep(0.62, 1.0, side) + 0.25 * crack;
	}
	ALBEDO = glow_(t * heat);
}
