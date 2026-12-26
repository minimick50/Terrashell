// the light a ship leaves behind her. each instance is one stretch of it, written once: it bends to meet the next, faces you, and fades by itself
shader_type spatial;
render_mode unshaded, blend_add, depth_draw_never, cull_disabled, shadows_disabled, fog_disabled, skip_vertex_transform;
uniform float now = 0.0;
const float WRAP = 4.0;                          // times are kept short, or there aren't enough figures in them (Wake.WRAP)
varying float side; varying float a_; varying float hot; varying vec3 col_;
void vertex() {
	// the matrix isn't a place and a turn here: it's where the stretch starts, how far it goes, and which way the ship was heading at each end
	vec3 A = MODEL_MATRIX[3].xyz, D = MODEL_MATRIX[0].xyz, Ta = MODEL_MATRIX[1].xyz, Tb = MODEL_MATRIX[2].xyz;
	float u = VERTEX.y, u2 = u * u, u3 = u2 * u;
	vec3 p = A + D * (3.0 * u2 - 2.0 * u3) + Ta * (u3 - 2.0 * u2 + u) + Tb * (u3 - u2);
	vec3 d = D * (6.0 * u - 6.0 * u2) + Ta * (3.0 * u2 - 4.0 * u + 1.0) + Tb * (3.0 * u2 - 2.0 * u);
	float age = mod(now - mix(INSTANCE_CUSTOM.x, INSTANCE_CUSTOM.y < INSTANCE_CUSTOM.x ? INSTANCE_CUSTOM.y + WRAP : INSTANCE_CUSTOM.y, u) + WRAP, WRAP) / INSTANCE_CUSTOM.w;
	float left = clamp(1.0 - age, 0.0, 1.0); side = VERTEX.x; col_ = COLOR.rgb; hot = left * left * left * left; a_ = COLOR.a * pow(left, 1.7);
	vec3 v = CAMERA_POSITION_WORLD - p; float far = length(v); vec3 s = cross(d, v); s /= max(length(s), 1e-5);
	float w = INSTANCE_CUSTOM.z * (0.25 + 0.75 * left), least = far * 0.0013; a_ *= clamp(w / least, 0.25, 1.0); w = max(w, least);      // never thinner than you can see
	a_ *= smoothstep(4.0, 16.0, far);
	p += s * side * w; VERTEX = (VIEW_MATRIX * vec4(p, 1.0)).xyz; NORMAL = vec3(0.0, 0.0, 1.0);
}
void fragment() { float c = exp(-side * side * 5.5) - 0.004; ALBEDO = mix(col_, vec3(1.0), hot * c * 0.5) * max(c, 0.0) * a_; }
