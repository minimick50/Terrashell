shader_type spatial;
render_mode unshaded, blend_add, cull_disabled, depth_draw_never, shadows_disabled, fog_disabled;
// the ring a big ship leaves when it goes: a hair-thin bright edge running outward, embers thrown back from it, and nothing you could mistake for a strip of card
uniform vec3 col = vec3(1.0, 0.62, 0.30);
uniform float fade = 1.0;
uniform float seed = 0.0;
float h(float x){ return fract(sin(x * 91.7 + seed) * 43758.5); }
float n(float x){ float i = floor(x); return mix(h(i), h(i + 1.0), smoothstep(0.0, 1.0, fract(x))); }
void fragment(){
	vec2 p = (UV - 0.5) * 2.0;
	float r = length(p);
	float a = atan(p.y, p.x) / 6.28318 + 0.5;
	// the same all the way round, with no seam where it meets itself
	float k = mix(n(a * 64.0), n((a - 1.0) * 64.0 + 640.0), smoothstep(0.94, 1.0, a));
	float edge = 0.955 + 0.018 * (k - 0.5);
	float d = edge - r;
	float line = exp(-d * d * 5200.0) * (0.35 + 0.95 * k);
	float tail = (d > 0.0) ? exp(-d * (9.0 + 26.0 * (1.0 - k))) * 0.24 * k : 0.0;
	ALBEDO = (col * (line * 1.5 + tail) + vec3(1.0) * line * 0.5) * fade * smoothstep(1.0, 0.985, r);
}
