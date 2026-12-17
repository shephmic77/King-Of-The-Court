shader_type spatial;
render_mode unshaded,cull_disabled;
void fragment(){
	vec2 q=UV*2.-1.;
	float r=length(q);
	if(r<.685 || r>.995)discard;
	vec3 paint=q.y>.5?vec3(.86,.15,.024):vec3(1.,.34,.034);
	if(r<.76 || r>.918)paint=vec3(.061,.018,.026);
	else if(r<.81 && q.x<.38)paint=vec3(1.,.75,.27);
	ALBEDO=paint;
}