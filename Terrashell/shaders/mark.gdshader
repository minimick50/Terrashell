shader_type spatial;
render_mode unshaded, blend_add, cull_disabled, depth_draw_never, shadows_disabled;
// a place you don't want to be in a moment
uniform vec3 col=vec3(1.0,.36,.22);
uniform float charge=0.0;   // 0 just announced, 1 about to land
uniform float kind=0.0;     // 0 ball, 1 line or cone, 2 wave
varying vec3 lp;
void vertex(){ lp=VERTEX; }
void fragment(){
	float nv=abs(dot(normalize(NORMAL),normalize(VIEW)));
	float rim=pow(1.0-nv,2.6);
	float y=lp.y;
	float band=kind>0.5&&kind<1.5 ? smoothstep(.55,1.0,sin((y*9.0-TIME*(2.0+charge*7.0))*3.14159)) : smoothstep(.80,1.0,sin((atan(lp.z,lp.x)*6.0+y*7.0)+TIME*2.0));
	// lighter walls; a bright front sweeps along it to show when it lands
	float fill=kind>0.5&&kind<1.5 ? step(y+.5,charge)*.035 : charge*.035;
	float front=kind>0.5&&kind<1.5 ? smoothstep(.035,0.0,abs(y+.5-charge))*.55 : 0.0;
	float blink=charge>.72 ? .65+.35*sin(TIME*34.0) : 1.0;
	// thin and alive at the edges, with streaks running along it, and no hard end to it
	float an=atan(lp.z,lp.x);
	float st=.55+.45*sin(an*13.0+sin(y*11.0-TIME*3.0)*1.6)*sin(an*5.0-TIME*1.3);
	bool beam=kind>0.5&&kind<1.5;
	float ends=beam ? smoothstep(.5,.34,abs(y)) : 1.0;
	float a=(rim*(.15+.26*charge)*st+band*(.03+.06*charge)*(beam?st:1.0)+fill+front*(.55+.45*st)+.006)*blink*ends;
	if(kind>1.5) a=rim*.9+.015;
	ALBEDO=col*a*0.95; ALPHA=1.0;
}
