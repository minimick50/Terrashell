shader_type spatial;
render_mode unshaded, blend_premul_alpha, depth_draw_never, cull_front, shadows_disabled;
#include "res://shaders/studio.gdshaderinc"
uniform vec3 tint: source_color=vec3(0.75,0.82,0.95);
uniform float power=1.0;
uniform float inner=0.0;
varying vec3 wn; varying vec3 wp;
vec3 film(float t){ return 0.5+0.5*cos(6.28318*(t*vec3(1.0,1.28,1.55)+vec3(0.0,0.33,0.62))); }
void vertex(){ wn=normalize(MODEL_NORMAL_MATRIX*NORMAL); wp=(MODEL_MATRIX*vec4(VERTEX,1.0)).xyz; }
void fragment(){
	vec3 n=normalize(wn); vec3 v=normalize(CAMERA_POSITION_WORLD-wp); float nv=abs(dot(n,v)); if(inner>0.5) n=-n;
	float f=pow(1.0-nv,3.2); float rim=smoothstep(0.42,0.0,nv);
	vec3 r=reflect(-v,n);
	// view-space softboxes, so highlights sit top-left and lower-right like the reference sphere
	vec3 vn=normalize((VIEW_MATRIX*vec4(n,0.0)).xyz); float rad=length(vn.xy); float ang=atan(vn.y,vn.x);
	float arcL=smoothstep(0.62,0.0,abs(ang-2.45))*smoothstep(0.70,0.82,rad)*smoothstep(0.975,0.90,rad);
	float arcR=smoothstep(0.75,0.0,abs(ang+0.55))*smoothstep(0.80,0.90,rad)*smoothstep(0.99,0.95,rad);
	float top=smoothstep(0.5,0.0,abs(ang-1.45))*smoothstep(0.58,0.90,rad)*smoothstep(0.97,0.84,rad);
	float swirl=sin(vn.x*3.0+vn.y*2.0+sin(vn.y*5.0+1.0)*0.7);
	vec3 irid=film(nv*1.7+swirl*0.22+0.1);
	vec3 c=tint*(0.004+rim*rim*0.07)+studio(r,0.05)*f*0.16;
	float ia=smoothstep(0.75,0.15,nv)*smoothstep(-0.3,0.8,vn.y+vn.x*0.35);
	c+=mix(vec3(0.5),irid,0.55)*ia*0.045+mix(vec3(0.5),irid,0.8)*smoothstep(0.45,0.1,nv)*smoothstep(0.2,-0.8,vn.y)*0.045;
	c+=vec3(1.0,0.95,0.9)*arcL*0.20+vec3(0.85,0.92,1.0)*arcR*0.15+vec3(1.0,0.95,0.92)*top*0.055;
	c+=vec3(0.9,0.94,1.0)*smoothstep(0.20,0.03,nv)*0.16;
	if(inner>0.5) c*=0.35;
	ALBEDO=c*power; ALPHA=(0.01+rim*0.22)*power;
}
