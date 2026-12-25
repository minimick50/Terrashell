// one piece, with its colours on its corners: shared by the far-off models and the far-off ones that are breaking up
#include "res://shaders/studio.gdshaderinc"
instance uniform vec4 paint = vec4(1.0, 1.0, 1.0, 0.0);
instance uniform vec4 trim = vec4(1.0, 1.0, 1.0, 0.0);
instance uniform float glow = 1.0;
instance uniform float gain = 1.0;
instance uniform vec3 tint = vec3(1.0);
varying vec4 bk; varying vec4 em; varying vec3 wn; varying vec3 wp;
#ifdef BROKEN
// not used here. a wreck's glass is drawn by broken.gdshader, and the two must list what they share in the same order or the engine mixes them up
instance uniform vec4 limb = vec4(0.0);
instance uniform float phase = 0.0;
#include "res://shaders/breakup.gdshaderinc"
#endif
void vertex() {
#ifdef BROKEN
	vp = VERTEX;
#endif
	bk = CUSTOM0; em = CUSTOM1; wn = normalize(MODEL_NORMAL_MATRIX * NORMAL); wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; }
void fragment() {
#ifdef BROKEN
	float rim = seam(vp);
	if (rim < 0.0) discard;
#endif
	float r_ = COLOR.a; float code = floor(em.a * 255.0 + 0.5); int role = int(code / 64.0); float metal = (code - float(role) * 64.0) / 63.0;
	vec3 alb = COLOR.rgb * COLOR.rgb; float lum = dot(alb, vec3(0.3, 0.59, 0.11));
	if (role == 1 && paint.a > 0.0) alb = mix(alb, paint.rgb * paint.rgb * max(lum * 2.4, lum * 1.3 + 0.17), paint.a);
	if (role == 2 && trim.a > 0.0) alb = mix(alb, trim.rgb * trim.rgb * lum * 2.2, trim.a);
	alb *= tint;
	vec3 n = normalize(wn); vec3 v = normalize(CAMERA_POSITION_WORLD - wp); float nv = clamp(dot(n, v), 0.0, 1.0); vec3 r = reflect(-v, n);
	float ao = clamp(dot(bk.rgb, vec3(0.33)) * 3.2, 0.0, 1.0);
	vec3 L = (max(bk.rgb * 2.5, vec3(0.36, 0.34, 0.34)) + vec3(1.0, 0.88, 0.72) * max(dot(n, normalize(vec3(-0.45, 0.72, 0.53))), 0.0) * 1.1 * mix(1.0, ao, 0.45)) * gain;
	vec3 f0 = mix(vec3(0.04), alb, metal); float fr = pow(1.0 - nv, 5.0); vec3 F = f0 + (max(vec3(1.0 - r_), f0) - f0) * fr;
	vec3 dif = alb * (1.0 - metal * 0.55) * L;
	vec3 spec = F * (studio(r, r_) * ao * gain + L * (1.0 - r_) * 1.1 * (0.55 + 0.45 * n.y));
	vec3 lit = dif + spec; float top = max(lit.r, max(lit.g, lit.b)); if (top > 0.72) lit *= (0.72 + (top - 0.72) / (1.0 + (top - 0.72) * 2.6)) / top;
	vec3 e = em.rgb * em.rgb * 8.0 * (role == 3 ? glow : 1.0);
#ifdef BROKEN
	burnt(lit, e, rim, FRONT_FACING);
#endif
	vec3 out_c = lit + e * tint; ALBEDO = any(isnan(out_c)) || any(isinf(out_c)) ? alb * 0.4 : out_c;
}
