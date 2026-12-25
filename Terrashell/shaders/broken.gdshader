// a hull that's breaking in two: the same model, cut along a jagged line, soot and fire along the edge, and decks inside
shader_type spatial;
render_mode unshaded, cull_disabled;
#define CUTOUT
#define BROKEN
#include "res://shaders/std_body.gdshaderinc"
