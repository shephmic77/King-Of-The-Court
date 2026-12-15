shader_type spatial;
render_mode specular_disabled;
varying vec2 court;
void vertex(){court=(MODEL_MATRIX*vec4(VERTEX,1.)).xz;}
float hash(vec2 p){
	vec3 p3=fract(p.xyx*vec3(.1031,.11369,.13787));
	p3+=dot(p3,p3.yzx+19.19);
	return fract((p3.x+p3.y)*p3.z);
}
float noise2(vec2 p){
	vec2 i=floor(p),f=fract(p);f=f*f*(3.-2.*f);
	return mix(mix(hash(i),hash(i+vec2(1,0)),f.x),mix(hash(i+vec2(0,1)),hash(i+1.),f.x),f.y);
}
float rect(vec2 p,vec2 halfsize){
	vec2 d=abs(p)-halfsize;
	return max(d.x,d.y);
}
void fragment(){
	vec2 p=court;
	float grain=noise2(p*67.);
	float mottled=.47*noise2(p*1.7)+.26*noise2(p*4.8)+.17*noise2(p*15.)+.1*grain;
	float wear=smoothstep(.26,.39,mottled+.11*(grain-.5));
	float key=rect(p+vec2(0.,3.15),vec2(2.3,2.5));
	float bound=rect(p,vec2(7.6,5.65));
	float radius=length(p+vec2(0.,4.25));
	float lines=min(abs(bound),abs(key));
	lines=min(lines,abs(length(p+vec2(0.,.65))-1.65));
	if(bound<0.){
		lines=min(lines,abs(radius-6.65));
		if(p.y>-4.25)lines=min(lines,abs(radius-1.2));
		if(abs(p.x)>2.3 && abs(p.x)<2.55 && p.y< -1.5 && p.y> -4.95)lines=min(lines,abs(fract(p.y+.5)-.5));
	}
	float stripe=1.-smoothstep(.032,.047+fwidth(p.y)*.42,lines);
	vec3 color=mix(vec3(.37,.328,.322),vec3(.44,.249,.202),float(key<0.)*(.25+.75*wear));
	color=mix(color,vec3(.99,.87,.66),stripe*(.68+.32*wear));
	float shade=noise2(p*.7)*.45+noise2(p*2.6)*.26+noise2(p*7.)*.19+noise2(p*14.)*.1;
	float edge=smoothstep(.3,1.,max(abs(p.x)/8.,abs(p.y+.35)/6.6));
	float leaf= smoothstep(.67,.79,shade+.3*edge);
	color*=mix(vec3(1.),vec3(.61,.66,.76),leaf);
	color*=.73+.35*mottled+.09*grain;
	color*=1.-.25*smoothstep(.0,1.3,bound);
	ALBEDO=color;
	ROUGHNESS=1.;
}
