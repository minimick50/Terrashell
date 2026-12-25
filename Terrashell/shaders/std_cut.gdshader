// models from the design pack: their own textures, our baked studio light, plus paint, glow and city light per instance. this one has holes in it
shader_type spatial;
render_mode unshaded, cull_disabled;
#define CUTOUT
#include "res://shaders/std_body.gdshaderinc"
