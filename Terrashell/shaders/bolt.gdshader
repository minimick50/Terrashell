shader_type spatial;
render_mode unshaded, blend_add, depth_draw_never, cull_disabled, shadows_disabled;
void vertex(){ COLOR=INSTANCE_CUSTOM; }
void fragment(){ vec2 u=abs(UV-0.5)*2.0; float f=pow(max(0.0,1.0-u.x),1.5)*smoothstep(1.0,0.3,u.y); ALBEDO=(COLOR.rgb+f*0.22)*f*3.5*COLOR.a; }
