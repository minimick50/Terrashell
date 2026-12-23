shader_type spatial;
render_mode unshaded, cull_disabled;
#include "res://shaders/person.gdshaderinc"
void vertex() { float a_; vec4 d_; pose(VERTEX, NORMAL, CUSTOM0, CUSTOM1, INSTANCE_CUSTOM, COLOR, a_, d_); ao = a_; dy = d_; wn = normalize(MODEL_NORMAL_MATRIX * NORMAL); wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; }
void fragment() { vec4 t = texture(pic, UV); ALBEDO = shade_person(t, CAMERA_POSITION_WORLD, true, mat3(INV_VIEW_MATRIX) * dFdx(VERTEX), mat3(INV_VIEW_MATRIX) * dFdy(VERTEX)); ALPHA = t.a; ALPHA_SCISSOR_THRESHOLD = 0.42; }
