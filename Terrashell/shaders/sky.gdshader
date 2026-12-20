shader_type sky;
uniform float vis=1.0; uniform vec3 neb=vec3(0.016,0.024,0.045); uniform vec3 hot=vec3(0.42,0.055,0.045); uniform vec3 red_dir=vec3(0.6,0.12,-0.78);
float h(vec3 p){p=fract(p*0.3183099+0.1);p*=17.0;return fract(p.x*p.y*p.z*(p.x+p.y+p.z));}
float n(vec3 x){x+=vec3(41.7,133.2,307.9);vec3 i=floor(x),f=fract(x);f=f*f*(3.0-2.0*f);return mix(mix(mix(h(i),h(i+vec3(1,0,0)),f.x),mix(h(i+vec3(0,1,0)),h(i+vec3(1,1,0)),f.x),f.y),mix(mix(h(i+vec3(0,0,1)),h(i+vec3(1,0,1)),f.x),mix(h(i+vec3(0,1,1)),h(i+vec3(1,1,1)),f.x),f.y),f.z);}
float fb(vec3 p){float a=0.5,s=0.0;for(int i=0;i<5;i++){s+=a*n(p);p=p*2.03+7.1;a*=0.5;}return s;}
void sky(){
	vec3 d=EYEDIR; float q=fb(d*3.0+fb(d*5.0)); float m=smoothstep(0.42,0.85,q);
	vec3 c=vec3(0.0035,0.0048,0.0085)+neb*m*m;
	float r=smoothstep(0.83,1.0,dot(d,normalize(red_dir)));
	c+=r*(hot*smoothstep(0.35,0.8,fb(d*7.0+3.0))*0.34+vec3(0.9,0.35,0.2)*pow(r,30.0)*0.22);
	for(int k=0;k<3;k++){float s=90.0+float(k)*110.0; vec3 p=d*s; vec3 i=floor(p); float z=h(i+float(k)*13.0); if(z>0.982){vec3 o=vec3(h(i+3.1),h(i+5.7),h(i+9.2))*0.6+0.2; float e=length(fract(p)-o); float b=(z-0.982)/0.018; c+=mix(vec3(1.0,0.8,0.6),vec3(0.65,0.8,1.0),h(i+1.7))*smoothstep(0.16,0.0,e)*b*b*1.9;}}
	COLOR=mix(vec3(0.0016,0.0016,0.003),c,vis);
}
