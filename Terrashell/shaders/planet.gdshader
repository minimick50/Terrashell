shader_type spatial;
render_mode unshaded;
varying vec3 lp; varying vec3 wn; varying vec3 wp;
uniform vec3 sun=vec3(0.75,0.45,0.45); uniform vec3 sea=vec3(0.018,0.052,0.11); uniform vec3 land=vec3(0.07,0.07,0.05); uniform vec3 land2=vec3(0.13,0.11,0.08); uniform vec3 cloud=vec3(0.5,0.56,0.62); uniform vec3 air=vec3(0.10,0.34,0.9); uniform float band=0.0; uniform float clouds=0.85; uniform float seed=0.0; uniform float lights=0.0;
float h(vec3 p){p=fract(p*0.3183099+0.1);p*=17.0;return fract(p.x*p.y*p.z*(p.x+p.y+p.z));}
float n(vec3 x){x+=vec3(37.3,111.7,283.1);vec3 i=floor(x),f=fract(x);f=f*f*(3.0-2.0*f);return mix(mix(mix(h(i),h(i+vec3(1,0,0)),f.x),mix(h(i+vec3(0,1,0)),h(i+vec3(1,1,0)),f.x),f.y),mix(mix(h(i+vec3(0,0,1)),h(i+vec3(1,0,1)),f.x),mix(h(i+vec3(0,1,1)),h(i+vec3(1,1,1)),f.x),f.y),f.z);}
float fb(vec3 p){float a=0.5,s=0.0;for(int i=0;i<6;i++){s+=a*n(p);p=p*2.07+3.1;a*=0.5;}return s;}
void vertex(){lp=normalize(VERTEX);wn=normalize(MODEL_NORMAL_MATRIX*NORMAL);wp=(MODEL_MATRIX*vec4(VERTEX,1.0)).xyz;}
void fragment(){vec3 N=normalize(wn);vec3 V=normalize(CAMERA_POSITION_WORLD-wp);float l=smoothstep(-0.15,0.9,dot(N,normalize(sun)));float nv=max(dot(N,V),0.0);
 vec3 q=lp*vec3(1.0,1.0+band*4.0,1.0)+seed+band*0.12*fb(lp*8.0); float a=fb(q*mix(3.2,2.0,band)+2.0); vec3 c=mix(sea,mix(land,land2,fb(q*9.0)),smoothstep(0.5-band*0.25,0.56+band*0.2,a)); float cl=smoothstep(0.48,0.75,fb(lp*vec3(5,9,5)+fb(lp*6.0)*1.6+9.0)); c=mix(c,cloud,cl*clouds);
 float rim=pow(1.0-nv,3.5); ALBEDO=c*(l*0.42+0.008)+air*rim*(l*1.1+0.03);
 // towns on the night side, and roads between them
 if(lights>0.0){ float nt=1.0-smoothstep(0.02,0.30,l); float t1=n(lp*26.0+seed); float t2=n(lp*90.0+seed*2.0); float town=smoothstep(0.86-lights*0.30,0.98-lights*0.18,t1)*smoothstep(0.42,0.80,t2); float road=smoothstep(0.955,1.0,1.0-abs(n(lp*13.0+seed)-0.5)*2.0)*smoothstep(0.30,0.9,lights)*0.5; ALBEDO+=vec3(1.0,0.66,0.30)*(town+road)*nt*(0.5+lights)*1.5*smoothstep(0.0,0.35,nv); }}
