shader_type spatial;
render_mode unshaded,cull_front;
uniform float weight : hint_range(.1,2.) = 1.;
void vertex(){
	float depth = -(MODELVIEW_MATRIX*vec4(VERTEX,1.)).z;
	float radius = .019 + .0042*depth/PROJECTION_MATRIX[1][1];
	VERTEX += NORMAL * radius * weight;
}
void fragment(){ ALBEDO=vec3(.034,.022,.035); }
