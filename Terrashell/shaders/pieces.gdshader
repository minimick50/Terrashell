// the pieces of a broken bubble, going outward and turning over. UV and UV2 hold where each one sat and a number of its own
shader_type spatial;
render_mode unshaded, blend_premul_alpha, depth_draw_never, cull_disabled, shadows_disabled;
#include "res://shaders/studio.gdshaderinc"
#include "res://shaders/pane.gdshaderinc"
instance uniform float age = 0.0;                 // seconds since it was struck
instance uniform vec3 hit = vec3(0.0, 1.0, 0.0);
const float SPAN = 9.0;
varying vec3 wn; varying vec3 wp; varying float al;
vec3 turn(vec3 v, vec3 k, float a) { return v * cos(a) + cross(k, v) * sin(a) + k * dot(k, v) * (1.0 - cos(a)); }
void vertex() {
	vec3 c = vec3(UV, UV2.x); float r = UV2.y;
	float o = clamp(acos(clamp(dot(c, hit), -1.0, 1.0)) / 3.1416 * 0.8 + 0.2 * r, 0.0, 1.0);
	float t = age - o / LEFT / 0.75;              // the glass goes at three quarters a second (City.glaze)
	float on = step(o, LEFT) * step(0.0, t); t = max(t, 0.0);
	float r2 = fract(r * 57.3), r3 = fract(r * 131.7);
	vec3 k = normalize(vec3(r - 0.5, r2 - 0.5, r3 - 0.5) + 0.001);
	float a = (1.2 + 6.0 * r2) * (1.0 - exp(-t * 0.35)) * 2.6;
	vec3 go = normalize(c + 0.45 * k + hit * 0.25);
	vec3 p = c + go * (0.35 + 2.1 * r3) * (1.0 - exp(-t * 0.42));
	VERTEX = (p + turn(VERTEX, k, a)) * on;
	vec3 n = turn(NORMAL, k, a);
	wn = normalize(MODEL_NORMAL_MATRIX * n); wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; al = on * smoothstep(SPAN, SPAN * 0.45, t);
}
void fragment() {
	vec3 v = normalize(CAMERA_POSITION_WORLD - wp); vec3 n = normalize(wn); n *= sign(dot(n, v) + 1e-5); float nv = min(1.0, abs(dot(n, v)));
	vec3 vn = normalize((VIEW_MATRIX * vec4(n, 0.0)).xyz);
	float gl = pow(max(0.0, dot(vn, normalize(vec3(-0.45, 0.55, 0.70)))), 60.0) * 1.7 + pow(max(0.0, dot(vn, normalize(vec3(0.55, -0.2, 0.80)))), 40.0) * 0.5;
	float f = pow(1.0 - nv, 2.0);
	vec3 c = studio(reflect(-v, n), 0.05) * (0.05 + f * 0.30) + vec3(0.80, 0.90, 1.0) * (0.035 + f * 0.20) + vec3(1.0, 0.95, 0.88) * gl;
	ALBEDO = c * al; ALPHA = (0.06 + f * 0.25) * al;
}
