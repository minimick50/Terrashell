// people. the bones are moved here, from a table of motion capture, so a full theatre costs next to nothing. lit by the room they're in
uniform sampler2D pic : source_color, filter_linear_mipmap_anisotropic, repeat_disable;      // colour, and in alpha the cloth each copy can have in its own colour (on hair, how solid it is)
uniform sampler2D moves : filter_nearest, repeat_disable;      // a row for each moment, three texels for each bone
uniform vec4 clips[21];        // first row, how many, how many seconds
uniform float cloth = 0.3;     // how light that cloth is as it stands
uniform vec3 key_dir = vec3(-0.45, 0.72, 0.53);
uniform vec3 key_col = vec3(1.02, 0.88, 0.70);
uniform vec3 sky = vec3(0.44, 0.43, 0.44);
uniform vec3 ground = vec3(0.21, 0.175, 0.145);
uniform vec4 lamp1 = vec4(0.0); uniform vec3 lamp1c = vec3(0.0);      // where, how far it reaches, and its colour
uniform vec4 lamp2 = vec4(0.0); uniform vec3 lamp2c = vec3(0.0);
instance uniform vec4 act = vec4(2.0, 2.0, 0.0, 0.0);      // what they're doing, what comes next, how far between the two, and how far along (seconds)
instance uniform vec4 dye = vec4(0.0);
instance uniform vec4 limb = vec4(0.0);      // set by City.skin on anybody who walks: w is how fast
instance uniform float phase = 0.0;
instance uniform vec3 tint = vec3(1.0);
instance uniform float gain = 1.0;
instance uniform float glow = 1.0;
varying vec3 wn; varying vec3 wp; varying float ao; varying vec4 dy;
void take(int row, vec3 ix, vec3 w, float k, inout vec4 x, inout vec4 y, inout vec4 z) {
	for (int i = 0; i < 3; i++) {
		if (w[i] <= 0.004) continue;
		int c = int(ix[i]) * 3; float q = w[i] * k;
		x += texelFetch(moves, ivec2(c, row), 0) * q; y += texelFetch(moves, ivec2(c + 1, row), 0) * q; z += texelFetch(moves, ivec2(c + 2, row), 0) * q;
	}
}
void play(float what, float t, vec3 ix, vec3 w, float k, inout vec4 x, inout vec4 y, inout vec4 z) {
	vec4 c = clips[int(what + 0.5)]; float f = fract(t / c.z) * c.y; float a = floor(f); float b = mod(a + 1.0, c.y); float m = f - a;
	take(int(c.x + a), ix, w, k * (1.0 - m), x, y, z); take(int(c.x + b), ix, w, k * m, x, y, z);
}
void pose(inout vec3 v, inout vec3 n, vec4 c0, vec4 c1, vec4 inst, vec4 ic, out float ao_, out vec4 dy_) {
	vec3 ix = floor(c0.rgb * 255.0 + 0.5); vec3 w = c1.rgb / max(c1.r + c1.g + c1.b, 0.001); ao_ = c0.a;
	vec4 A = act; dy_ = dye;
	if (inst.w > 0.0) { A = vec4(inst.xyz, inst.w - 1.0); dy_ = ic; }
	float t = TIME + A.w; vec4 x = vec4(0.0), y = vec4(0.0), z = vec4(0.0);
	if (limb.z > 0.0) { float r = clips[0].z * limb.w / 7.6; play(0.0, TIME * r + phase * 9.0, ix, w, 1.0, x, y, z); }
	else {
		if (A.z < 0.996) play(A.x, t, ix, w, 1.0 - A.z, x, y, z);
		if (A.z > 0.004) play(A.y, t, ix, w, A.z, x, y, z);
	}
	vec4 p = vec4(v, 1.0); v = vec3(dot(x, p), dot(y, p), dot(z, p)); n = normalize(vec3(dot(x.xyz, n), dot(y.xyz, n), dot(z.xyz, n)));
}
vec3 lamp(vec4 l, vec3 c, vec3 n, float shade) {
	if (l.w <= 0.0) return vec3(0.0);
	vec3 d = l.xyz - wp; float r = length(d); float f = 1.0 / (1.0 + (r * r) / (l.w * l.w)); return c * f * max((dot(n, d / r) + 0.25) / 1.25, 0.0) * shade;
}
vec3 shade_person(vec4 t, vec3 cam, bool hair, vec3 vx, vec3 vy) {
	vec3 a = t.rgb; float lu = dot(a, vec3(0.3, 0.59, 0.11));
	if (!hair && dy.a > 0.0) a = mix(a, dy.rgb * dy.rgb * clamp(lu / max(cloth * cloth * 1.15, 0.004), 0.05, 3.0) * 0.74, t.a * dy.a);
	a *= tint; vec3 n = normalize(wn); vec3 v = normalize(cam - wp);
	float skin = smoothstep(0.10, 0.35, (a.r - a.b) / max(a.r, 0.02)) * smoothstep(0.02, 0.10, a.r) * (1.0 - t.a);
	if (hair) { skin = 0.0; if (dot(n, v) < 0.0) n = -n; n = normalize(n + vec3(0.0, 0.7, 0.0)); }      // strands have two sides, and light gets through them
	// the weave and the creases catch the light
	vec3 dx = vx, dyy = vy; float h = sqrt(max(lu, 0.0)); float hx = dFdx(h), hy = dFdy(h); vec3 r1 = cross(dyy, n), r2 = cross(n, dx); float det = dot(dx, r1);
	if (!hair && abs(det) > 1e-10) n = normalize(abs(det) * n - mix(0.0085, 0.0020, skin) * sign(det) * (hx * r1 + hy * r2));
	float s = mix(0.35, 1.0, ao); float k = dot(n, normalize(key_dir));
	vec3 L = mix(ground, sky, n.y * 0.5 + 0.5) * mix(0.42, 1.0, ao);
	L += key_col * max((k + 0.18) / 1.18, 0.0) * s; L += vec3(0.30, 0.07, 0.03) * skin * smoothstep(-0.35, 0.1, k) * (1.0 - smoothstep(0.1, 0.55, k)) * s * key_col;
	L += lamp(lamp1, lamp1c, n, s) + lamp(lamp2, lamp2c, n, s);
	float nv = clamp(dot(n, v), 0.0, 1.0); vec3 hv = normalize(v + normalize(key_dir)); float sp = pow(max(dot(n, hv), 0.0), hair ? 40.0 : mix(18.0, 26.0, skin)) * (hair ? 0.10 : mix(0.05, 0.075, skin));
	vec3 c = a * L + key_col * sp * s + sky * pow(1.0 - nv, 4.0) * 0.16 * ao;
	c *= gain; float top = max(c.r, max(c.g, c.b)); if (top > 0.72) c *= (0.72 + (top - 0.72) / (1.0 + (top - 0.72) * 2.2)) / top;
	return any(isnan(c)) ? a * 0.4 : c;
}
