shader_type sky;
// Continuous ridges around the court. Use direction instead of longitude
// so the layers meet without a seam on the rear camera.
float ridge(vec2 d){
	return .062*sin(d.x*7.+d.y*9.)+.024*cos(d.y*26.-d.x*12.)
		+.009*sin(d.x*66.+d.y*42.)+.004*cos(d.y*173.-d.x*107.);
}
void sky(){
	vec2 d = normalize(EYEDIR.xz+vec2(.00001));
	float y = EYEDIR.y;
	float haze = smoothstep(.03,.66,y);
	vec3 c = mix(vec3(.95,.83,.68),vec3(.27,.57,.79),sqrt(haze));
	float far_peak = .24+ridge(d);
	float middle = .145+ridge(d.yx)*.77;
	float near_peak = .06+ridge(-d)*.58+.006*sin(390.*d.x+250.*d.y);
	c = mix(c,vec3(.99,.93,.85),.63*smoothstep(.012,.045,.055-abs(y-.295-ridge(-d.yx)*.42)));
	if(y<far_peak) c = mix(vec3(.71,.73,.71),vec3(.42,.53,.61),smoothstep(.04,.28,y));
	if(y<middle) c = mix(vec3(.42,.52,.5),vec3(.24,.37,.39),smoothstep(.0,.19,y));
	if(y<near_peak) c = mix(vec3(.12,.19,.18),vec3(.25,.31,.21),smoothstep(-.02,.09,y));
	COLOR=c;
}
