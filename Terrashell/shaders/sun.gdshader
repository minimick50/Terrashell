shader_type spatial;
render_mode unshaded;
varying vec3 lp; varying vec3 n; varying vec3 wp; uniform float fade=1.0; uniform float dim=1.0; uniform vec3 a0=vec3(1.0,0.28,0.05); uniform vec3 a1=vec3(1.0,0.78,0.42);
float h(vec3 p){p=fract(p*0.3183099+0.1);p*=17.0;return fract(p.x*p.y*p.z*(p.x+p.y+p.z));}
float ns(vec3 x){x+=vec3(37.3,111.7,283.1);vec3 i=floor(x),f=fract(x);f=f*f*(3.0-2.0*f);return mix(mix(mix(h(i),h(i+vec3(1,0,0)),f.x),mix(h(i+vec3(0,1,0)),h(i+vec3(1,1,0)),f.x),f.y),mix(mix(h(i+vec3(0,0,1)),h(i+vec3(1,0,1)),f.x),mix(h(i+vec3(0,1,1)),h(i+vec3(1,1,1)),f.x),f.y),f.z);}
void vertex(){lp=normalize(VERTEX);n=normalize(MODEL_NORMAL_MATRIX*NORMAL);wp=(MODEL_MATRIX*vec4(VERTEX,1.0)).xyz;}
void fragment(){ float g=0.0,a=0.5; vec3 p=lp*5.0+TIME*0.015; for(int i=0;i<5;i++){g+=a*abs(ns(p)*2.0-1.0);p=p*2.1+g;a*=0.55;} float nv=max(0.0,dot(normalize(n),normalize(CAMERA_POSITION_WORLD-wp))); ALBEDO=mix(a0,a1,clamp(g*1.4,0.0,1.0))*(0.42+g*1.15)*(0.55+nv*0.6)*dim; }
