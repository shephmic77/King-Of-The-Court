shader_type spatial;
render_mode ambient_light_disabled, specular_disabled;
uniform vec4 pigment : source_color;
uniform bool spotted;
void fragment(){
	vec3 coat = pigment.rgb;
	if (spotted) coat *= mix(vec3(.15,.14,.16),vec3(1.),smoothstep(.06,.95,COLOR.r));
	ALBEDO = coat;
	float edge = pow(1.-max(0.,dot(NORMAL,VIEW)),3.);
	float sky = smoothstep(-.7,.6,(INV_VIEW_MATRIX*vec4(NORMAL,0.)).y);
	EMISSION = coat*mix(vec3(.47,.41,.43),vec3(.68,.69,.76),sky)
		+ vec3(.028,.028,.04)*sky + edge*sky*vec3(.095,.084,.09);
}
void light(){
	float facing = dot(NORMAL,LIGHT);
	float planes = .35*smoothstep(-.15,.04,facing)+.27*smoothstep(.37,.56,facing)+.15*max(facing,0.);
	DIFFUSE_LIGHT += ALBEDO*LIGHT_COLOR*ATTENUATION*planes/PI;
}
