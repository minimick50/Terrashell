shader_type spatial;
render_mode unshaded, blend_add, depth_draw_never, depth_test_disabled, cull_disabled, shadows_disabled;
uniform vec3 col=vec3(1.0,0.7,0.4); uniform float fade=1.0; uniform float core=0.25; uniform float rays=0.0;
void vertex(){ MODELVIEW_MATRIX=VIEW_MATRIX*mat4(INV_VIEW_MATRIX[0]*length(MODEL_MATRIX[0].xyz),INV_VIEW_MATRIX[1]*length(MODEL_MATRIX[0].xyz),INV_VIEW_MATRIX[2]*length(MODEL_MATRIX[0].xyz),MODEL_MATRIX[3]); }
void fragment(){ vec2 p=(UV-0.5)*2.0; float d=length(p); float a=atan(p.y,p.x); float g=exp(-d*d*7.0)*0.5+exp(-d*d/(core*core))*1.6; g+=rays*exp(-d*3.5)*(0.5+0.5*sin(a*9.0+sin(a*4.0)*2.0+TIME*0.15))*0.25; ALBEDO=(col+vec3(exp(-d*d/(core*core*0.4))))*g*smoothstep(1.0,0.55,d)*fade; }
