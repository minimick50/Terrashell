shader_type spatial;
render_mode unshaded, blend_add, depth_draw_never, cull_disabled, shadows_disabled;
uniform vec3 col=vec3(0.25,0.55,1.0); instance uniform float thrust=1.0; varying float t; varying vec3 nn;
void vertex(){ t=-VERTEX.z; VERTEX.z*=0.35+thrust*1.2; VERTEX.xy*=0.8+0.2*thrust; nn=normalize((MODELVIEW_MATRIX*vec4(NORMAL,0.0)).xyz); }
void fragment(){ float e=pow(abs(nn.z),1.6); float f=pow(1.0-clamp(t,0.0,1.0),2.2)*(0.9+0.1*sin(TIME*50.0+t*9.0)); ALBEDO=mix(col,vec3(1.0),f*f*0.7)*f*e*(0.4+thrust*1.2); }
