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
void burnt(inout vec3 lit, inout vec3 e, float rim, bool front) {
	float hot = burn.x, u = rim / burn.w; vec3 q = vp / burn.w;
	float lump = n3(q * 22.0 + burn.z) * 0.6 + n3(q * 70.0 + burn.z) * 0.4;
	// soot, thickest by the break and in patches along the hull
	float soot = clamp(smoothstep(0.30, 0.0, u + (lump - 0.5) * 0.22) + smoothstep(1.05 - burn.y * 0.75, 1.15 - burn.y * 0.35, n3(q * 7.0 + burn.z * 1.7) * 0.6 + lump * 0.5), 0.0, 1.0) * min(1.0, burn.y * 1.6);
	lit *= mix(1.0, 0.13 + 0.22 * lump, soot); e *= 1.0 - min(1.0, burn.y * 1.4);
	if (!front) {
		// what you see through the hole: decks and frames, and the fire on them
		vec3 g = abs(fract(q * vec3(34.0, 30.0, 26.0)) - 0.5); float rib = max(max(smoothstep(0.40, 0.46, g.x), smoothstep(0.36, 0.44, g.y)), smoothstep(0.42, 0.47, g.z));
		lit = vec3(0.020, 0.018, 0.017) + vec3(0.075, 0.066, 0.058) * rib * (0.5 + lump);
		lit += vec3(1.0, 0.26, 0.05) * hot * exp(-max(u, 0.0) * 9.0) * (0.25 + 1.5 * lump * lump) * (1.0 - 0.6 * rib);
	}
	// the edge itself: white, then orange, then a dull red as it cools
	float band = exp(-max(u, 0.0) * mix(260.0, 70.0, hot)), glowk = band * hot * (0.55 + 0.9 * lump);
	lit += mix(vec3(0.75, 0.07, 0.01), vec3(1.6, 0.62, 0.16), hot) * glowk * 2.2 + vec3(1.0, 0.85, 0.6) * pow(band, 3.0) * hot * hot * 1.6;
	// embers in the soot: thick by the break, a few further along, and nearly all of them out once it has cooled
	float ember = smoothstep(0.66, 0.95, n3(q * 95.0 + burn.z)) * smoothstep(0.35, 0.75, n3(q * 11.0 + burn.z * 3.0));
	lit += vec3(1.0, 0.24, 0.04) * soot * ember * (exp(-max(u, 0.0) * 7.0) * 2.6 * hot + 0.30 * hot + 0.10 * burn.y);
}
