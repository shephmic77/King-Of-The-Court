shader_type spatial;
render_mode unshaded;
uniform vec4 pigment : source_color;
void fragment(){
	float key=dot(normalize(NORMAL),normalize(vec3(-.46,.84,.34)));
	float light=.48+.36*step(.05,key)+.31*step(.55,key);
	ALBEDO=pigment.rgb*light*vec3(1.19,1.02,.88);
}