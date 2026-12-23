shader_type spatial;
render_mode unshaded, blend_add, depth_draw_never, cull_disabled, shadows_disabled;
// the dust between the planets, lit by the sun
uniform float fade=1.0; uniform vec3 hue=vec3(0.30,0.48,0.95);
float h(vec2 p){return fract(sin(dot(p,vec2(127.1,311.7)))*43758.5453);}
float n(vec2 x){vec2 i=floor(x),f=fract(x);f=f*f*(3.0-2.0*f);return mix(mix(h(i),h(i+vec2(1,0)),f.x),mix(h(i+vec2(0,1)),h(i+vec2(1,1)),f.x),f.y);}
float fb(vec2 p){float a=0.5,s=0.0;for(int i=0;i<5;i++){s+=a*n(p);p=p*2.13+3.7;a*=0.5;}return s;}
void fragment(){
	vec2 p=(UV-0.5)*2.0; float r=length(p); if(r>1.0) discard; float a=atan(p.y,p.x);
	float w=a+log(r+0.05)*1.6+TIME*0.004; vec2 e=vec2(cos(w),sin(w));
	float lane=fb(e*1.7+vec2(r*20.0,r*5.0)); float fine=fb(e*r*9.0+vec2(r*46.0,2.0));
	float d=exp(-r*2.3)*smoothstep(1.0,0.45,r)*smoothstep(0.05,0.15,r);
	vec3 c=mix(vec3(1.0,0.56,0.26),hue,smoothstep(0.10,0.62,r));
	ALBEDO=c*d*(0.10+lane*lane*1.35)*(0.55+fine*0.8)*0.62*fade;
}
