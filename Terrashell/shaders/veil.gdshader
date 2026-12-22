// curtains of light in the sky, for the weather
shader_type spatial;
render_mode unshaded, blend_add, depth_draw_never, cull_disabled, shadows_disabled;
uniform vec3 col=vec3(0.1,0.8,0.5); uniform float seed=0.0; uniform float k=0.0;
float h(float p){return fract(sin(p*127.1)*43758.5453);}
float n(float x){float i=floor(x),f=fract(x);f=f*f*(3.0-2.0*f);return mix(h(i),h(i+1.0),f);}
void vertex(){ VERTEX.z+=sin(VERTEX.x*3.0+TIME*0.25+seed)*18.0/length(MODEL_MATRIX[2].xyz)*0.6; }
void fragment(){
	vec2 u=UV; float x=u.x*6.0+seed; float w=0.10*sin(u.x*7.0+TIME*0.3+seed)+0.06*n(x*2.0+TIME*0.2);
	float y=1.0-u.y-0.16-w;                                  // height above the hem
	float ray=0.45+0.55*n(x*9.0+TIME*0.5)*n(x*23.0-TIME*0.3)*1.8;
	float a=smoothstep(0.0,0.05,y)*exp(-max(y,0.0)*3.4)*ray*(0.35+0.65*n(x*1.3-TIME*0.12));
	a*=smoothstep(0.0,0.18,u.x)*smoothstep(1.0,0.82,u.x)*smoothstep(1.0,0.75,1.0-u.y);
	ALBEDO=mix(col,col.brg,clamp(y*1.3,0.0,0.7))*a*k*0.85;
}
