shader_type spatial;
render_mode unshaded, blend_premul_alpha, cull_disabled, depth_draw_never, shadows_disabled;
uniform vec3 col=vec3(0.3,0.6,1.0); uniform float open=1.0;
float h(vec2 p){return fract(sin(dot(p,vec2(127.1,311.7)))*43758.5453);}
float n(vec2 x){vec2 i=floor(x),f=fract(x);f=f*f*(3.0-2.0*f);return mix(mix(h(i),h(i+vec2(1,0)),f.x),mix(h(i+vec2(0,1)),h(i+vec2(1,1)),f.x),f.y);}
float fb(vec2 p){float a=0.5,s=0.0;for(int i=0;i<4;i++){s+=a*n(p);p=p*2.1+3.7;a*=0.5;}return s;}
void fragment(){ vec2 p=(UV-0.5)*2.0; float r=length(p); if(r>1.0) discard; float a=atan(p.y,p.x); float w=a+3.4/(r+0.16)*0.55-TIME*0.5;
 float q=fb(vec2(cos(w),sin(w))*2.6+vec2(log(r+0.04)*2.4+TIME*0.55)); float s=smoothstep(0.38,0.78,q); float rim=smoothstep(0.55,1.0,r); float core=exp(-r*r*16.0);
 vec3 c=col*(s*1.1+rim*0.65)+mix(col,vec3(1.0),0.65)*(core*1.7+pow(s,4.0)*0.9); float k=open*smoothstep(1.0,0.965,r); ALBEDO=c*k; ALPHA=mix(0.55*smoothstep(1.0,0.9,r),0.93*smoothstep(1.0,0.96,r),open); }
