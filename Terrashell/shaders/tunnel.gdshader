shader_type canvas_item;
uniform float t=0.0; uniform vec3 col=vec3(0.35,0.6,1.0);
float h(vec2 p){return fract(sin(dot(p,vec2(127.1,311.7)))*43758.5453);}
float n(vec2 x){vec2 i=floor(x),f=fract(x);f=f*f*(3.0-2.0*f);return mix(mix(h(i),h(i+vec2(1,0)),f.x),mix(h(i+vec2(0,1)),h(i+vec2(1,1)),f.x),f.y);}
void fragment(){ vec2 p=(UV-0.5)*vec2(1.78,1.0)*2.0; float r=length(p); float a=atan(p.y,p.x)/6.28318; float k=smoothstep(0.0,0.35,t)*smoothstep(1.0,0.65,t); float z=0.5/(r+0.02)+TIME*5.0;
 float tw=a+z*0.03; float s=n(vec2(tw*40.0-floor(tw)*40.0,z*0.6))*n(vec2(fract(tw)*90.0,z*0.25)); s=smoothstep(0.25,0.8,s); float c0=smoothstep(0.55,0.0,r*(1.6-k)); COLOR=vec4(col*s*1.9*smoothstep(0.02,0.5,r)+mix(col,vec3(1.0),0.35)*c0*0.95,k); }
