// the look of every model from the design pack, shared by the plain hull, the one with holes cut in it, and the one that's breaking up
#include "res://shaders/studio.gdshaderinc"
uniform sampler2D albedo_tex : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform bool has_tex = false;
uniform sampler2D emis_tex : source_color, filter_linear_mipmap, repeat_enable;
uniform bool has_etex = false;
uniform vec4 albedo : source_color = vec4(1.0);
uniform float rough = 0.6;
uniform float metal = 0.3;
uniform vec3 emis : source_color = vec3(0.0);
uniform float emis_e = 0.0;
uniform float bump = 0.0;
uniform int role = 0;        // 1 hull paint, 2 fittings, 3 windows and lamps (follow the city's lights)
instance uniform vec4 paint = vec4(1.0, 1.0, 1.0, 0.0);
instance uniform vec4 trim = vec4(1.0, 1.0, 1.0, 0.0);
instance uniform float glow = 1.0;
instance uniform float gain = 1.0;
instance uniform vec3 tint = vec3(1.0);
varying vec4 bk; varying vec3 wn; varying vec3 wp;
// the same leg and arm swing the old figures use: x leg hinge, y arm hinge, z stride, w rate. Arms and legs are marked in CUSTOM1.a
instance uniform vec4 limb = vec4(0.0);
instance uniform float phase = 0.0;
void swing(inout vec3 v, inout vec3 nr, vec4 m) {
	if (limb.z <= 0.0) return;
	float part = floor(m.a * 8.0 + 0.5);
	float ph = TIME * limb.w + phase * 6.283;
	if (part > 0.5) {
		float sg = (mod(part, 2.0) < 0.5) ? -1.0 : 1.0; float arm = step(2.5, part);
		float a = sin(ph) * sg * limb.z * mix(1.0, -0.7, arm); float py = mix(limb.x, limb.y, arm); float c = cos(a), s = sin(a);
		vec3 q = v - vec3(0.0, py, 0.0); v = vec3(q.x, q.y * c - q.z * s, q.y * s + q.z * c) + vec3(0.0, py, 0.0); nr = vec3(nr.x, nr.y * c - nr.z * s, nr.y * s + nr.z * c);
	}
	v.y += abs(sin(ph)) * 0.04;
}
#ifdef BROKEN
// a hull that's coming apart. brk: which way the break faces and how far along it is. burn: how hot, how charred, a seed, and how big the model is
instance uniform vec4 brk = vec4(0.0, 0.0, 1.0, 0.0);
instance uniform vec4 burn = vec4(0.0, 0.0, 0.0, 1.0);
varying vec3 vp;
float h3(vec3 p) { p = fract(p * vec3(0.1031, 0.1030, 0.0973)); p += dot(p, p.yxz + 33.33); return fract((p.x + p.y) * p.z); }
float n3(vec3 p) { vec3 i = floor(p), f = fract(p); f = f * f * (3.0 - 2.0 * f); return mix(mix(mix(h3(i), h3(i + vec3(1, 0, 0)), f.x), mix(h3(i + vec3(0, 1, 0)), h3(i + vec3(1, 1, 0)), f.x), f.y), mix(mix(h3(i + vec3(0, 0, 1)), h3(i + vec3(1, 0, 1)), f.x), mix(h3(i + vec3(0, 1, 1)), h3(i + vec3(1, 1, 1)), f.x), f.y), f.z); }
float seam(vec3 p) {
	// plates let go whole, so the edge steps from plate to plate, and tears a little between them. both halves see the same line, from either side
	vec3 q = p / burn.w; vec3 ax = brk.xyz;
	float j = (h3(floor((q - ax * dot(q, ax)) * 26.0) + burn.z) - 0.5) * 0.050 + (n3(q * 9.0 + burn.z) - 0.5) * 0.10 + (n3(q * 60.0 + burn.z) - 0.5) * 0.014;
	return dot(p, brk.xyz) - brk.w + j * burn.w * sign(brk.x + brk.y + brk.z);
}
#endif
void vertex() {
#ifdef BROKEN
	vp = VERTEX;
#endif
	swing(VERTEX, NORMAL, CUSTOM1); bk = CUSTOM0; wn = normalize(MODEL_NORMAL_MATRIX * NORMAL); wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; }
void fragment() {
	vec4 t = has_tex ? texture(albedo_tex, UV) : vec4(1.0);
#ifdef CUTOUT
	if (t.a < 0.5) discard;
#endif
#ifdef BROKEN
	float rim = seam(vp);
	if (rim < 0.0) discard;
#endif
	vec3 alb = COLOR.rgb * COLOR.rgb * albedo.rgb * t.rgb;
	float lum = dot(alb, vec3(0.3, 0.59, 0.11));
	if (role == 1 && paint.a > 0.0) alb = mix(alb, paint.rgb * paint.rgb * max(lum * 2.4, lum * 1.3 + 0.17), paint.a);
	if (role == 2 && trim.a > 0.0) alb = mix(alb, trim.rgb * trim.rgb * lum * 2.2, trim.a);
	alb *= tint;
	vec3 n = normalize(wn);
	float r_ = rough;
	if (bump > 0.0 && has_tex) {
		float h = dot(t.rgb, vec3(0.333));
		vec3 dpx = dFdx(wp), dpy = dFdy(wp); float dhx = dFdx(h), dhy = dFdy(h);
		vec3 r1 = cross(dpy, n), r2 = cross(n, dpx); float det = dot(dpx, r1);
		if (abs(det) > 1e-9) n = normalize(abs(det) * n - bump * 0.35 * sign(det) * (dhx * r1 + dhy * r2));   // seen edge-on or very small there is nothing to divide by, and one bad pixel blooms white
		r_ = clamp(r_ + (0.45 - h) * 0.5, 0.1, 1.0);
	}
	vec3 v = normalize(CAMERA_POSITION_WORLD - wp); float nv = clamp(dot(n, v), 0.0, 1.0); vec3 r = reflect(-v, n);
	float ao = clamp(dot(bk.rgb, vec3(0.33)) * 3.2, 0.0, 1.0);
	vec3 L = (max(bk.rgb * 2.5, vec3(0.36, 0.34, 0.34)) + vec3(1.0, 0.88, 0.72) * max(dot(n, normalize(vec3(-0.45, 0.72, 0.53))), 0.0) * 1.1 * mix(1.0, ao, 0.45)) * gain;
	vec3 f0 = mix(vec3(0.04), alb, metal); float fr = pow(1.0 - nv, 5.0); vec3 F = f0 + (max(vec3(1.0 - r_), f0) - f0) * fr;
	vec3 dif = alb * (1.0 - metal * 0.55) * L;
	vec3 spec = F * (studio(r, r_) * ao * gain + L * (1.0 - r_) * 1.1 * (0.55 + 0.45 * n.y));
	vec3 e = emis * emis_e * (has_etex ? texture(emis_tex, UV).rgb : (has_tex ? t.rgb : vec3(1.0))) * (role == 3 ? glow : 1.0) * 0.55;
	// a lit surface never burns out to white: above this it eases off and keeps its colour. windows and lamps still glow
	vec3 lit = dif + spec; float top = max(lit.r, max(lit.g, lit.b)); if (top > 0.72) lit *= (0.72 + (top - 0.72) / (1.0 + (top - 0.72) * 2.6)) / top;
#ifdef BROKEN
	float hot = burn.x, u = rim / burn.w; vec3 q = vp / burn.w;
	float lump = n3(q * 22.0 + burn.z) * 0.6 + n3(q * 70.0 + burn.z) * 0.4;
	// soot, thickest by the break and in patches along the hull
	float soot = clamp(smoothstep(0.30, 0.0, u + (lump - 0.5) * 0.22) + smoothstep(1.05 - burn.y * 0.75, 1.15 - burn.y * 0.35, n3(q * 7.0 + burn.z * 1.7) * 0.6 + lump * 0.5), 0.0, 1.0) * min(1.0, burn.y * 1.6);
	lit *= mix(1.0, 0.13 + 0.22 * lump, soot); e *= 1.0 - min(1.0, burn.y * 1.4);
	if (!FRONT_FACING) {
		// what you see through the hole: decks and frames, and the fire on them
		vec3 g = abs(fract(q * vec3(34.0, 30.0, 26.0)) - 0.5); float rib = max(max(smoothstep(0.40, 0.46, g.x), smoothstep(0.36, 0.44, g.y)), smoothstep(0.42, 0.47, g.z));
		lit = vec3(0.020, 0.018, 0.017) + vec3(0.075, 0.066, 0.058) * rib * (0.5 + lump);
		lit += vec3(1.0, 0.26, 0.05) * hot * exp(-max(u, 0.0) * 9.0) * (0.25 + 1.5 * lump * lump) * (1.0 - 0.6 * rib);
	}
	// the edge itself: white, then orange, then a dull red as it cools
	float band = exp(-max(u, 0.0) * mix(260.0, 70.0, hot)), glowk = band * hot * (0.55 + 0.9 * lump);
	lit += mix(vec3(0.75, 0.07, 0.01), vec3(1.6, 0.62, 0.16), hot) * glowk * 2.2 + vec3(1.0, 0.85, 0.6) * pow(band, 3.0) * hot * hot * 1.6;
	// embers in the soot: thick by the break, a few further along, and nearly all of them out once it has cooled
	float em = smoothstep(0.66, 0.95, n3(q * 95.0 + burn.z)) * smoothstep(0.35, 0.75, n3(q * 11.0 + burn.z * 3.0));
	lit += vec3(1.0, 0.24, 0.04) * soot * em * (exp(-max(u, 0.0) * 7.0) * 2.6 * hot + 0.30 * hot + 0.10 * burn.y);
#endif
	vec3 out_c = lit + e * tint; ALBEDO = any(isnan(out_c)) || any(isinf(out_c)) ? alb * 0.4 : out_c;
}
