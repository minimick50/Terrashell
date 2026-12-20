shader_type spatial;
render_mode unshaded, blend_add, depth_draw_never, depth_test_disabled, cull_disabled, shadows_disabled;
uniform float fade=1.0; uniform float size=2.2; uniform vec3 tint=vec3(1.0);
varying vec3 c;
void vertex(){ c=COLOR.rgb*COLOR.a; float tw=fract(sin(dot(VERTEX.xy,vec2(12.98,78.23)))*43758.5); POINT_SIZE=max(1.0,size*(0.6+tw*tw*2.4)*VIEWPORT_SIZE.y/900.0); }
void fragment(){ float d=length(POINT_COORD-0.5)*2.0; ALBEDO=c*tint*exp(-d*d*3.5)*smoothstep(1.0,0.7,d)*fade; }
