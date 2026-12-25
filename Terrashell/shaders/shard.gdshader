// a torn piece of hull: paint on one side, bare frame on the other, soot all over, and an edge that's still hot
shader_type spatial;
render_mode unshaded, cull_disabled;
#include "res://shaders/studio.gdshaderinc"
instance uniform vec3 tint = vec3(0.30, 0.28, 0.27);
instance uniform float heat = 0.0;
instance uniform float seed = 0.0;
varying vec3 vp; varying vec3 wn; varying vec3 wp;
float h3(vec3 p) { p = fract(p * vec3(0.1031, 0.1030, 0.0973)); p += dot(p, p.yxz + 33.33); return fract((p.x + p.y) * p.z); }
float n3(vec3 p) { vec3 i = floor(p), f = fract(p); f = f * f * (3.0 - 2.0 * f); return mix(mix(mix(h3(i), h3(i + vec3(1, 0, 0)), f.x), mix(h3(i + vec3(0, 1, 0)), h3(i + vec3(1, 1, 0)), f.x), f.y), mix(mix(h3(i + vec3(0, 0, 1)), h3(i + vec3(1, 0, 1)), f.x), mix(h3(i + vec3(0, 1, 1)), h3(i + vec3(1, 1, 1)), f.x), f.y), f.z); }
void vertex() { vp = VERTEX; wn = normalize(MODEL_NORMAL_MATRIX * NORMAL); wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; }
void fragment() {
	vec3 n = normalize(wn); vec3 v = normalize(CAMERA_POSITION_WORLD - wp); if (dot(n, v) < 0.0) n = -n;
	// COLOR.r how near the torn edge, COLOR.g 1 on the painted face
	float l = n3(vp * 3.1 + seed) * 0.6 + n3(vp * 11.0 + seed) * 0.4;
	vec2 pl = abs(fract(vp.xz * 2.3 + seed) - 0.5); float line = smoothstep(0.47, 0.495, max(pl.x, pl.y));
	vec3 alb = mix(vec3(0.045, 0.042, 0.040), tint, COLOR.g * smoothstep(0.30, 0.62, l + 0.22 * (1.0 - COLOR.r)));
	alb *= (1.0 - 0.55 * line * COLOR.g) * (0.55 + 0.75 * l);
	float sun = max(dot(n, normalize(vec3(-0.45, 0.72, 0.53))), 0.0);
	vec3 c = alb * (vec3(0.34, 0.33, 0.34) + vec3(1.0, 0.88, 0.72) * sun * 1.15) + studio(reflect(-v, n), 0.55) * 0.05;
	c += mix(vec3(0.8, 0.08, 0.01), vec3(1.5, 0.58, 0.16), heat) * pow(COLOR.r, 3.0) * heat * (0.4 + 1.1 * l) * 1.7;
	ALBEDO = c;
}
