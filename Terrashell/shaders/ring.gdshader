shader_type spatial;
render_mode unshaded, blend_mix, cull_disabled, depth_draw_never;
uniform vec3 col=vec3(0.6,0.5,0.38); uniform float fade=1.0;
float h(float x){return fract(sin(x*91.7)*43758.5);}
void fragment(){ float r=length(UV-0.5)*2.0; float t=(r-0.56)/0.44; if(t<0.0||t>1.0) discard; float k=mix(h(floor(t*46.0)),h(floor(t*46.0)+1.0),fract(t*46.0)); float gap=smoothstep(0.0,0.02,abs(t-0.62)); ALBEDO=col*(0.4+k*0.7); ALPHA=(0.25+0.65*k)*gap*smoothstep(0.0,0.06,t)*smoothstep(1.0,0.9,t)*fade; }
