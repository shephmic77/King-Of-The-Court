shader_type spatial;
render_mode unshaded, cull_disabled;
uniform float spin;
void fragment(){
	vec2 q=UV*2.-1.;
	float r=length(q);
	if(r>1.)discard;
	vec2 v=mat2(vec2(cos(spin),sin(spin)),vec2(-sin(spin),cos(spin)))*q;
	float seam=min(abs(v.x+.15-.17*v.y*v.y),abs(v.y-.08+.17*v.x*v.x));
	seam=min(seam,abs(abs(v.x+.08)-.51-.38*v.y*v.y));
	vec3 ink=vec3(.052,.023,.028);
	vec3 paint=vec3(1.,.345,.04);
	if(length(q+vec2(.24,.39))>1.)paint=vec3(.70,.154,.026);
	if(length(q+vec2(.24,.32))<.46)paint=vec3(1.,.57,.09);
	if(length((q+vec2(.33,.54))*vec2(.65,1.6))<.15)paint=vec3(1.,.85,.41);
	ALBEDO=mix(ink,paint,smoothstep(.018,.088,seam)*(1.-smoothstep(.81,.92,r)));
}