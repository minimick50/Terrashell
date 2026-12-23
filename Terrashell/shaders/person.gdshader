shader_type spatial;
render_mode unshaded, cull_back;
#include "res://shaders/person.gdshaderinc"
void vertex() { float a_; vec4 d_; pose(VERTEX, NORMAL, CUSTOM0, CUSTOM1, INSTANCE_CUSTOM, COLOR, a_, d_); ao = a_; dy = d_; wn = normalize(MODEL_NORMAL_MATRIX * NORMAL); wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; }
void fragment() { ALBEDO = shade_person(texture(pic, UV), CAMERA_POSITION_WORLD, false, mat3(INV_VIEW_MATRIX) * dFdx(VERTEX), mat3(INV_VIEW_MATRIX) * dFdy(VERTEX)); }
