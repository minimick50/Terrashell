shader_type spatial;
render_mode unshaded, cull_back;
#include "res://shaders/studio.gdshaderinc"
uniform sampler2D plate: repeat_enable, filter_linear_mipmap_anisotropic;
uniform float gain=1.0;
uniform float glow=1.0;
uniform float detail=1.0;
uniform float tscale=0.22;
uniform vec3 tint: source_color=vec3(1.0);
uniform vec2 pivot=vec2(0.0);   // leg, arm hinge heights
uniform float stride=0.0;
uniform float rate=6.0;
uniform vec3 emit_tint=vec3(1.0);
varying vec3 lp; varying vec3 ln; varying vec3 wn; varying vec3 wp; varying vec4 bk; varying vec4 mt;
void vertex(){
	bk=CUSTOM0; mt=CUSTOM1; 
	float part=floor(mt.a*8.0+0.5); mt.b=mt.b;
	if(stride>0.0 && part>0.5){
		float ph=TIME*rate+INSTANCE_CUSTOM.x*6.283; float sg=(mod(part,2.0)<0.5)?-1.0:1.0; float arm=step(2.5,part);
		float a=sin(ph)*sg*stride*mix(1.0,-0.7,arm); float py=mix(pivot.x,pivot.y,arm); float c=cos(a),s=sin(a);
		vec3 v=VERTEX-vec3(0,py,0); VERTEX=vec3(v.x,v.y*c-v.z*s,v.y*s+v.z*c)+vec3(0,py,0); NORMAL=vec3(NORMAL.x,NORMAL.y*c-NORMAL.z*s,NORMAL.y*s+NORMAL.z*c);
	}
	if(stride>0.0) VERTEX.y+=abs(sin(TIME*rate+INSTANCE_CUSTOM.x*6.283))*0.04;
	lp=VERTEX; ln=NORMAL; wn=normalize(MODEL_NORMAL_MATRIX*NORMAL); wp=(MODEL_MATRIX*vec4(VERTEX,1.0)).xyz;
}
void fragment(){
	vec3 alb=COLOR.rgb*COLOR.rgb*tint; vec3 n=normalize(wn); vec3 an=abs(ln); float rough=mt.g; float dt=floor(mt.b*4.0+0.5);
	float cav=1.0;
	if(detail>0.0 && dt>0.5){
		vec2 uv; vec3 tx,ty;
		if(an.y>an.x&&an.y>an.z){uv=lp.xz;tx=vec3(1,0,0);ty=vec3(0,0,1);} else if(an.x>an.z){uv=lp.zy*vec2(1,-1);tx=vec3(0,0,1);ty=vec3(0,-1,0);} else {uv=lp.xy*vec2(1,-1);tx=vec3(1,0,0);ty=vec3(0,-1,0);}
		vec4 t=texture(plate,uv*tscale); vec4 t2=texture(plate,uv*tscale*3.7+0.31);
		float g=(t.b+t2.b)*0.5;
		if(dt<1.5){
			vec2 d=(t.rg-0.5)*1.6; n=normalize(n+mat3(MODEL_MATRIX)*(tx*d.x+ty*d.y)/length(MODEL_MATRIX[0].xyz)*detail);
			cav=mix(1.0,clamp(t.a*1.5,0.35,1.25),detail); alb*=cav; rough=clamp(rough+(0.5-g)*0.9,0.12,1.0); alb*=0.55+g*0.9;
		} else if(dt<2.5){ alb*=0.6+t2.b*0.8; rough=clamp(0.95-g*0.5,0.3,1.0);}
		else { alb*=0.5+g*1.0; rough=clamp(rough+(0.5-g)*0.9,0.12,1.0);}
	}
	vec3 v=normalize(CAMERA_POSITION_WORLD-wp); float nv=clamp(dot(n,v),0.0,1.0); vec3 r=reflect(-v,n);
	vec3 L=bk.rgb*gain; float ao=clamp(dot(bk.rgb,vec3(0.33))*3.2,0.0,1.0); float lum=dot(L,vec3(0.33));
	vec3 f0=mix(vec3(0.04),alb,mt.r); float fr=pow(1.0-nv,5.0); vec3 F=f0+(max(vec3(1.0-rough),f0)-f0)*fr;
	vec3 dif=alb*(1.0-mt.r*0.55)*L;
	vec3 spec=F*(studio(r,rough)*ao*gain + L*(1.0-rough)*1.1*(0.55+0.45*n.y));
	float flick=1.0+0.07*sin(TIME*7.0+lp.x*4.0)*sin(TIME*3.1+lp.z*3.0);
	vec3 e=COLOR.rgb*COLOR.rgb*bk.a*glow*flick*emit_tint;
	ALBEDO=dif+spec+e;
}
