#include "res://shaders/studio.gdshaderinc"
uniform vec3 tint: source_color=vec3(0.75,0.82,0.95);
uniform float power=1.0;
uniform float inner=0.0;
varying vec3 wn; varying vec3 wp;
#ifdef BROKEN
// glass that has been hit. it's laid out in pieces like any broken pane: cracks run through them from where it was struck, and then they go, the nearest first
instance uniform float broke = 0.0;               // 0 all there, 1 as much gone as goes
instance uniform float crk = 0.0;                 // how far the cracks have run
instance uniform vec3 hit = vec3(0.0, 1.0, 0.0);  // where it was struck, seen from the middle
varying vec3 ol;
#include "res://shaders/pane.gdshaderinc"
#endif
vec3 film(float t){ return 0.5+0.5*cos(6.28318*(t*vec3(1.0,1.28,1.55)+vec3(0.0,0.33,0.62))); }
void vertex(){
#ifdef BROKEN
	ol=VERTEX;
#endif
	wn=normalize(MODEL_NORMAL_MATRIX*NORMAL); wp=(MODEL_MATRIX*vec4(VERTEX,1.0)).xyz; }
void fragment(){
#ifdef BROKEN
	vec3 ca, cb; float d1, d2; pane(normalize(ol) * PANES, ca, d1, cb, d2);
	float oa = goes(ca, hit), ob = goes(cb, hit), gone = broke * LEFT;
	if (oa < gone) discard;
	float e = d2 - d1, fw = fwidth(d2) + 0.004;
	float line = smoothstep(0.016 + fw, 0.004, e) * smoothstep(crk * 1.05, crk * 1.05 - 0.12, min(oa, ob));
	float lip = ob < gone ? smoothstep(0.07 + fw, 0.02, e) : 0.0;
#endif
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
#ifdef BROKEN
	// every piece has shifted a little, so each takes the light its own way
	float tilt = fract(sin(dot(ca, vec3(12.9, 78.2, 37.7))) * 43758.5) * crk; c *= 1.0 + tilt * 1.6 * step(oa, crk);
	c += vec3(0.80, 0.90, 1.0) * (line * 0.42 + lip * (0.35 + 0.65 * arcL + 0.4 * top)) * (inner > 0.5 ? 0.45 : 1.0);
	rim = max(rim, max(line, lip) * 0.8);
#endif
	ALBEDO=c*power; ALPHA=(0.01+rim*0.22)*power;
}
