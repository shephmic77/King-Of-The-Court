shader_type spatial;
render_mode unshaded;
uniform vec4 pigment : source_color;
uniform bool spotted;
uniform bool painted;
uniform sampler2D panels : source_color,filter_linear_mipmap;
uniform float cloth;
uniform float skin;
uniform float fur;
void fragment(){
	vec3 n = normalize((INV_VIEW_MATRIX*vec4(NORMAL,0.)).xyz);
	vec3 base = pigment.rgb;
	if(painted){
		vec4 ink = texture(panels,UV);
		base = mix(base,ink.rgb*1.18,.82*ink.a);
	}
	if(spotted) base *= mix(vec3(.37,.33,.38),vec3(1.),smoothstep(.51,.62,COLOR.r));
	// One world-space key keeps the inked planes coherent under camera tracking.
	float facing=dot(n,normalize(vec3(-.48,.81,.39)));
	float aa=clamp(fwidth(facing)*.55,.012,.065);
	float half_tone=smoothstep(-.26-aa,-.26+aa,facing);
	float light=smoothstep(.18-aa,.18+aa,facing);
	float highlight=smoothstep(.73-aa,.73+aa,facing);
	vec3 shade = mix(vec3(.46,.37,.46),vec3(.59,.43,.41),skin);
	vec3 toned=base*(shade+half_tone*vec3(.22,.24,.24)+light*vec3(.25,.24,.18)+highlight*vec3(.18,.15,.13));
	float rim=smoothstep(.64,.71,1.-max(dot(NORMAL,VIEW),0.))*smoothstep(.08,.63,n.y);
	ALBEDO=toned+rim*vec3(.14,.11,.09)*(.46+fur*.54)+highlight*(.024*cloth+.044*fur);
}
