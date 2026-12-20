// analytic studio: two softboxes, a rim strip and a warm floor. Gives every metal and glass surface real reflections.
vec3 studio(vec3 d, float rough){
	float s=0.02+rough*0.55;
	float a=dot(d,normalize(vec3(-0.62,0.62,0.48))), b=dot(d,normalize(vec3(0.75,0.55,-0.1))), c=dot(d,normalize(vec3(0.1,0.35,-0.93)));
	float k=1.0/(1.0+rough*7.0);
	vec3 col=vec3(1.0,0.93,0.86)*smoothstep(0.80-s,0.86+s*0.5,a)*2.6*k;
	col+=vec3(0.72,0.82,1.0)*smoothstep(0.84-s,0.9+s*0.5,b)*1.7*k;
	col+=vec3(1.0,0.8,0.62)*smoothstep(0.78-s,0.92,c)*0.9*k;
	col+=mix(vec3(0.16,0.09,0.05),vec3(0.17,0.17,0.2),smoothstep(-0.6,0.8,d.y));
	return col;
}
