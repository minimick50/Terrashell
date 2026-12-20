shader_type spatial;
render_mode unshaded, blend_add, depth_draw_never, cull_disabled, shadows_disabled;
uniform vec3 col=vec3(0.1,0.2,0.4); uniform float seed=0.0; varying float fd;
float h(vec2 p){return fract(sin(dot(p,vec2(127.1,311.7)))*43758.5453);}
float n(vec2 x){vec2 i=floor(x),f=fract(x);f=f*f*(3.0-2.0*f);return mix(mix(h(i),h(i+vec2(1,0)),f.x),mix(h(i+vec2(0,1)),h(i+vec2(1,1)),f.x),f.y);}
float fb(vec2 p){float a=0.5,s=0.0;for(int i=0;i<4;i++){s+=a*n(p);p=p*2.1+3.7;a*=0.5;}return s;}
void vertex(){ float s=length(MODEL_MATRIX[0].xyz); fd=smoothstep(s*0.25,s*0.9,distance(CAMERA_POSITION_WORLD,MODEL_MATRIX[3].xyz)); MODELVIEW_MATRIX=VIEW_MATRIX*mat4(INV_VIEW_MATRIX[0]*s,INV_VIEW_MATRIX[1]*s,INV_VIEW_MATRIX[2]*s,MODEL_MATRIX[3]); }
void fragment(){ vec2 p=(UV-0.5)*2.0; float r=length(p); float q=fb(p*1.7+seed+0.6*fb(p*2.6+seed*1.7+TIME*0.006)); float a=smoothstep(1.0,0.1,r)*smoothstep(0.34,0.85,q); ALBEDO=col*a*a*fd*1.5; }
