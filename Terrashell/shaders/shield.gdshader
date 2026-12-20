shader_type spatial;
render_mode unshaded, blend_add, depth_draw_never, cull_disabled, shadows_disabled;
instance uniform vec4 hit=vec4(0.0,0.0,1.0,0.0); uniform vec3 col=vec3(0.35,0.65,1.0); varying vec3 ln; varying vec3 vn;
void vertex(){ ln=normalize(VERTEX); vn=normalize((MODELVIEW_MATRIX*vec4(NORMAL,0.0)).xyz); }
void fragment(){ float d=acos(clamp(dot(normalize(ln),normalize(hit.xyz)),-1.0,1.0)); float k=hit.w; float ring=exp(-pow((d-(1.0-k)*1.9)*5.0,2.0)); float hex=0.6+0.4*step(0.82,max(abs(sin(ln.x*26.0+ln.y*15.0)),abs(sin(ln.y*30.0)))); float f=pow(1.0-abs(vn.z),2.0); ALBEDO=col*(ring*1.4+exp(-d*3.0)*k*1.6+f*0.35*k)*k*hex; }
