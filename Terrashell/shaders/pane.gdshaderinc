// how a bubble's glass is laid out in pieces, and the order they go in. shared by the glass that's left and the pieces that fly off
const float PANES = 3.7;
const float LEFT = 0.62;     // the far side stays up
float ph(vec3 p) { p = fract(p * vec3(0.1031, 0.1030, 0.0973)); p += dot(p, p.yxz + 33.33); return fract((p.x + p.y) * p.z); }
vec3 ph3(vec3 p) { return vec3(ph(p), ph(p + 17.3), ph(p + 41.9)); }
void pane(vec3 p, out vec3 a, out float d1, out vec3 b, out float d2) {
	vec3 f = floor(p); d1 = 9.0; d2 = 9.0; a = f; b = f;
	for (int x = -1; x < 2; x++) for (int y = -1; y < 2; y++) for (int z = -1; z < 2; z++) {
		vec3 q = f + vec3(float(x), float(y), float(z)); vec3 c = q + 0.1 + 0.8 * ph3(q); float d = distance(p, c);
		if (d < d1) { d2 = d1; b = a; d1 = d; a = c; } else if (d < d2) { d2 = d; b = c; }
	}
}
float goes(vec3 c, vec3 way) { return clamp(acos(clamp(dot(normalize(c), way), -1.0, 1.0)) / 3.1416 * 0.8 + 0.2 * ph(floor(c * 7.0)), 0.0, 1.0); }
