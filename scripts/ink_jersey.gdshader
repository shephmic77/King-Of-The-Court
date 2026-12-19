shader_type spatial;
render_mode unshaded, cull_disabled;
uniform sampler2D uniform_art : source_color, filter_linear_mipmap;
uniform vec4 region;
uniform vec3 tint : source_color = vec3(1.0);
uniform bool mirror;
uniform vec2 hem;
uniform vec2 ribs;
uniform vec2 collar;
uniform vec2 belt_axis;
uniform vec2 shoulder_axis;

void vertex(){
	float t=1.0-UV.y;
	float w=smoothstep(0.0,1.0,t);
	vec2 arc=mix(mix(hem,ribs,t),mix(ribs,collar,t),t);
	vec2 cross_axis=mix(belt_axis,shoulder_axis,w);
	VERTEX.xy=arc+(UV.x-.5)*cross_axis;
	VERTEX.z=.023+.013*t;
	UV=region.xy+vec2(mirror?1.0-UV.x:UV.x,UV.y)*region.zw;
}
void fragment(){
	vec4 ink=texture(uniform_art,UV);
	if(ink.a<.43)discard;
	ALBEDO=ink.rgb*tint;
}
