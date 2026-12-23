shader_type spatial;
render_mode unshaded, blend_add, depth_draw_never, depth_test_disabled, cull_disabled, shadows_disabled;
uniform float fade=1.0; uniform vec4 look=vec4(0.0); uniform vec3 hue=vec3(0.0);
varying vec4 cd;
float h(vec2 p){return fract(sin(dot(p,vec2(127.1,311.7)))*43758.5453);}
float n(vec2 x){vec2 i=floor(x),f=fract(x);f=f*f*(3.0-2.0*f);return mix(mix(h(i),h(i+vec2(1,0)),f.x),mix(h(i+vec2(0,1)),h(i+vec2(1,1)),f.x),f.y);}
float fb(vec2 p){float a=0.5,s=0.0;for(int i=0;i<5;i++){s+=a*n(p);p=p*2.13+3.7;a*=0.5;}return s;}
void vertex(){ cd=look.w>0.0?look:INSTANCE_CUSTOM; }
void fragment(){
	vec2 p=(UV-0.5)*2.0; float r=length(p); if(r>1.0) discard; float a=atan(p.y,p.x); float seed=cd.x*40.0; float arms=cd.y>0.75?3.0:2.0; float ell=step(cd.y,0.22);
	float w=a+log(r+0.02)*3.1; float arm=pow(0.5+0.5*cos(w*arms),2.2); float q=fb(vec2(cos(a),sin(a))*r*7.0+seed); float q2=fb(p*16.0+seed);
	float dust=smoothstep(0.25,0.75,fb(p*9.0+vec2(cos(w),sin(w))+seed))*pow(0.5+0.5*cos(w*arms+0.9),3.0);
	float disc=exp(-r*3.0)*smoothstep(1.0,0.55,r); float b=disc*(0.10+arm*1.5*(0.35+q))*(0.55+q2*0.9); b*=1.0-dust*0.75*(1.0-ell); b=mix(b,exp(-r*5.5)*0.45,ell);
	float core=exp(-r*r*190.0)*0.55+exp(-r*10.0)*0.18;
	vec3 cool=mix(vec3(0.36,0.55,1.0),vec3(0.75,0.42,0.95),cd.z); cool=mix(cool,hue,step(0.001,hue.r+hue.g+hue.b)*0.72); vec3 warm=vec3(1.0,0.74,0.46); vec3 c=mix(warm,cool,smoothstep(0.08,0.5,r)*(1.0-ell*0.8))*b; c+=vec3(1.0,0.25,0.35)*pow(arm,4.0)*smoothstep(0.62,0.75,q2)*disc*0.9*(1.0-ell); c+=vec3(1.0,0.85,0.66)*core;
	ALBEDO=c*fade*cd.w;
}
