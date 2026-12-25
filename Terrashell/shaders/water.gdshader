// water indoors: what lies under it bent and tinted, whatever is above it mirrored, and rings round anybody standing in it
shader_type spatial;
render_mode unshaded, cull_back, depth_draw_never;
uniform sampler2D scr : hint_screen_texture, repeat_disable, filter_linear_mipmap;
uniform sampler2D dep : hint_depth_texture, repeat_disable, filter_nearest;
uniform vec3 at = vec3(0.0);              // where the middle of it is in the room
uniform float disc = 0.0;                 // round, with this radius
uniform vec4 lamp[12];                    // x, y, z in the room, and how big
uniform int lamps = 0;
uniform vec3 lampc = vec3(1.5, 0.85, 0.38);
uniform vec4 who[16];                     // x, z of whoever stands in it, how wide they are, and when they last moved
uniform int whos = 0;
uniform vec4 fall = vec4(0.0);            // x, z, half as wide as it is, how hard it lands. below nothing: a ring that wide
uniform vec3 deep = vec3(0.025, 0.15, 0.155);
uniform float murk = 0.85;
uniform vec3 above = vec3(0.085, 0.068, 0.058);
uniform float wind = 1.0;
varying vec3 rp;
float hash(vec2 p) { p = fract(p * vec2(123.34, 456.21)); p += dot(p, p + 45.32); return fract(p.x * p.y); }
float vn(vec2 p) { vec2 i = floor(p), f = fract(p); f = f * f * (3.0 - 2.0 * f); return mix(mix(hash(i), hash(i + vec2(1.0, 0.0)), f.x), mix(hash(i + vec2(0.0, 1.0)), hash(i + vec2(1.0, 1.0)), f.x), f.y); }
vec2 slope(vec2 p) {
	float t = TIME; vec2 g = vec2(0.0);
	vec2 q = p + 0.35 * vec2(vn(p * 0.7 + t * 0.07), vn(p * 0.7 - t * 0.06 + 9.0));
	vec2 d = vec2(0.80, 0.60); g += d * cos(dot(q, d) * 2.1 + t * 0.9) * 0.018;
	d = vec2(-0.45, 0.89); g += d * cos(dot(q, d) * 3.7 - t * 1.25) * 0.017;
	d = vec2(0.97, -0.26); g += d * cos(dot(q, d) * 6.1 + t * 1.7) * 0.013;
	d = vec2(0.28, 0.96); g += d * cos(dot(q, d) * 9.7 + t * 2.3) * 0.010;
	g *= wind;
	for (int i = 0; i < whos; i++) {
		vec2 o = p - who[i].xy; float l = max(length(o), 0.001); float s = l - who[i].z;
		if (s > 0.0 && s < 2.6) g += o / l * cos(s * 15.0 - t * 2.6 + who[i].w) * 0.055 * exp(-s * 1.9);
	}
	// a drop from the roof now and then
	vec2 c = floor(p / 2.3);
	for (int k = 0; k < 4; k++) {
		vec2 cc = c + vec2(float(k & 1), float(k >> 1)) - step(fract(p / 2.3), vec2(0.5)); float h = hash(cc + 3.7);
		float a = fract(t * 0.21 + h); vec2 o = p - (cc + 0.25 + 0.5 * vec2(hash(cc + 1.1), hash(cc + 7.9))) * 2.3; float l = max(length(o), 0.001); float s = l - a * 1.9;
		g += o / l * cos(s * 26.0) * exp(-s * s * 45.0) * (1.0 - a) * (1.0 - a) * 0.16;
	}
	if (fall.w < 0.0) {
		vec2 o = p - fall.xy; float l = max(length(o), 0.05); float s = abs(l - fall.z); float w = -fall.w * exp(-s * 1.7);
		g += o / l * sign(l - fall.z) * cos(s * 21.0 - t * 6.5 + sin(atan(o.y, o.x) * 9.0) * 0.8) * 0.085 * w;
		g += (vec2(vn(p * 9.0 + vec2(0.0, -t * 2.6)), vn(p * 9.0 + vec2(17.0, -t * 2.3))) - 0.5) * 0.30 * w * w;
	}
	if (fall.w > 0.0) {
		vec2 o = p - fall.xy; o.x = sign(o.x) * max(abs(o.x) - fall.z, 0.0); float l = max(length(o), 0.05);
		float w = fall.w * exp(-l * 0.42);
		g += o / l * (cos(l * 8.5 - t * 5.2) + 0.7 * cos(l * 13.0 - t * 6.9 + p.x * 1.3)) * 0.075 * w;
		g += (vec2(vn(p * 5.0 + vec2(0.0, -t * 2.2)), vn(p * 5.0 + vec2(17.0, -t * 2.0))) - 0.5) * 0.42 * w * w;
	}
	return g;
}
float caustic(vec2 p) {
	float t = TIME * 0.55; vec2 i = p; float c = 0.0;
	for (int n = 0; n < 3; n++) {
		float s = t * (1.0 - 0.35 / float(n + 1));
		i = p + vec2(cos(s - i.x) + sin(s + i.y), sin(s - i.y) + cos(s + i.x));
		c += 1.0 / length(vec2(p.x / (sin(i.x + s) / 0.018), p.y / (cos(i.y + s) / 0.018)));
	}
	c = 1.17 - pow(c / 3.0, 1.4); return pow(abs(c), 8.0);
}
vec3 seen(vec2 uv, mat4 inv) { float d = texture(dep, uv).r; vec4 v = inv * vec4(uv * 2.0 - 1.0, d, 1.0); return v.xyz / v.w; }
void vertex() { rp = VERTEX + at; }
void fragment() {
	if (disc > 0.0 && length(rp.xz - at.xz) > disc) discard;
	vec2 g = slope(rp.xz); float dist = length(VERTEX);
	g /= 1.0 + dist * 0.035;                                  // far off the ripples are finer than a pixel
	vec3 n = normalize(vec3(-g.x, 1.0, -g.y)); vec3 nv = normalize((VIEW_MATRIX * vec4(n, 0.0)).xyz); vec3 V = normalize(VERTEX);
	// down through it
	vec3 b = seen(SCREEN_UV, INV_PROJECTION_MATRIX); float th = max(0.0, length(b) - dist);
	vec2 uv = SCREEN_UV + (VIEW_MATRIX * vec4(n.x, 0.0, n.z, 0.0)).xy * vec2(1.0, -1.0) * 0.55 * clamp(th, 0.0, 1.0) / max(dist, 1.0);
	vec3 b2 = seen(uv, INV_PROJECTION_MATRIX);
	if (length(b2) > dist + 0.02) { b = b2; th = length(b2) - dist; } else uv = SCREEN_UV;
	vec3 bed = texture(scr, uv).rgb; vec3 bp = rp + mat3(INV_VIEW_MATRIX) * (b - VERTEX);
	float dn = clamp(rp.y - bp.y, 0.0, 3.0);
	bed *= 1.0 + caustic(mod(bp.xz * 2.4 + bp.y * 0.8, TAU) - 250.0) * 0.75 * smoothstep(0.03, 0.5, dn);
	bed *= exp(-vec3(0.62, 0.17, 0.14) * murk * th); bed += deep * (1.0 - exp(-murk * th * 0.55));
	// and up off it: march across the picture for whatever it mirrors
	vec3 R = reflect(V, nv); vec3 rw = mat3(INV_VIEW_MATRIX) * R; if (rw.y < 0.02) { rw.y = 0.02; rw = normalize(rw); R = mat3(VIEW_MATRIX) * rw; }
	vec3 mir = above; float hit = 0.0; vec3 q = VERTEX + R * 0.05; float st = 0.14; vec2 hu = vec2(0.0);
	for (int i = 0; i < 30; i++) {
		q += R * st; vec4 c = PROJECTION_MATRIX * vec4(q, 1.0); if (c.w <= 0.0) break; hu = c.xy / c.w * 0.5 + 0.5; if (any(lessThan(hu, vec2(0.0))) || any(greaterThan(hu, vec2(1.0)))) break;
		float over = seen(hu, INV_PROJECTION_MATRIX).z - q.z;
		if (over > 0.0) {
			if (over < st * 1.6 + 0.35) {
				vec3 a = q - R * st, z = q;
				for (int k = 0; k < 5; k++) { vec3 m = (a + z) * 0.5; vec4 e = PROJECTION_MATRIX * vec4(m, 1.0); hu = e.xy / e.w * 0.5 + 0.5; if (seen(hu, INV_PROJECTION_MATRIX).z > m.z) z = m; else a = m; }
				vec2 ed = smoothstep(vec2(0.0), vec2(0.10), hu) * smoothstep(vec2(0.0), vec2(0.10), 1.0 - hu); hit = ed.x * ed.y;
			}
			break;
		}
		st *= 1.13;
	}
	vec3 lamps_ = vec3(0.0);
	for (int i = 0; i < lamps; i++) { vec3 o = lamp[i].xyz - rp; float l = length(o); float s = 1.0 - dot(o / l, rw); float w = lamp[i].w / l; lamps_ += lampc * (smoothstep(w * w * 0.75, w * w * 0.25, s) * 1.15 + 0.10 * exp(-s / (w * w * 5.0))); }
	mir = mix(above + lamps_, min(texture(scr, hu).rgb, vec3(2.2)) + lamps_ * 0.12, hit);
	float f = 0.03 + 0.97 * pow(1.0 - clamp(dot(nv, -V), 0.0, 1.0), 5.0); f = clamp(f * 1.12, 0.0, 0.92);
	vec3 c = mix(bed, mir, f);
	// a bright line where it meets something, and foam under the fall
	c += (above * 1.2 + lampc * 0.05) * smoothstep(0.05, 0.0, th) * 0.8;
	if (abs(fall.w) > 0.0) {
		vec2 o = rp.xz - fall.xy; float l = fall.w > 0.0 ? length(vec2(max(abs(o.x) - fall.z, 0.0) * 1.5, o.y * 0.8)) : abs(length(o) - fall.z) * 4.5 + 0.55; vec2 fp = rp.xz * (fall.w > 0.0 ? 3.2 : 6.5) + vec2(0.0, -TIME * 1.1);
		float fo = vn(fp) * 0.5 + vn(fp * 2.3 + 5.0) * 0.32 + vn(fp * 5.1 - TIME * 0.8) * 0.22; fo = smoothstep(0.34, 0.78, fo + (1.05 - l * 0.62) * abs(fall.w) - 0.30);
		c = mix(c, vec3(0.52, 0.58, 0.58) * (0.75 + 0.4 * vn(fp * 3.0)), clamp(fo * smoothstep(3.4, 0.4, l), 0.0, 0.88));
	}
	ALBEDO = any(isnan(c)) || any(isinf(c)) ? deep : c;
}
