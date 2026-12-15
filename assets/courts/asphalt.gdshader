shader_type spatial;
render_mode specular_disabled;
uniform float dunk_radius = 1.5;
uniform bool dunk_ready = false;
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
float stroke(vec2 p,vec2 a,vec2 b){
	vec2 v=b-a;
	return length(p-a-v*clamp(dot(p-a,v)/dot(v,v),0.,1.));
}
void fragment(){
	vec2 p=court;
	float grain=noise2(p*67.);
	float mottled=.47*noise2(p*1.7)+.26*noise2(p*4.8)+.17*noise2(p*15.)+.1*grain;
	float wear=smoothstep(.26,.39,mottled+.11*(grain-.5));
	float key=rect(p+vec2(0.,2.275),vec2(3.2,3.375));
	float bound=rect(p-vec2(0.,1.225),vec2(9.6,6.875));
	float radius=length(p+vec2(0.,4.25));
	float lines=min(abs(bound),abs(key));
	lines=min(lines,abs(length(p+vec2(0.,-1.1))-1.93));
	if(bound<0.){
		lines=min(lines,abs(radius-7.85));
		if(p.y>-4.25)lines=min(lines,abs(radius-dunk_radius));
		if(abs(p.x)>3.2 && abs(p.x)<3.49 && p.y< .35 && p.y> -4.95)lines=min(lines,abs(fract(p.y+.5)-.5));
	}
	float stripe=1.-smoothstep(.032,.047+fwidth(p.y)*.42,lines);
	vec3 color=mix(vec3(.22,.205,.216),vec3(.36,.294,.257),1.-smoothstep(7.78,7.88,radius));
	float apron=1.-smoothstep(.03,.06,abs(bound-.19));
	color=mix(color,vec3(.68,.293,.092),apron*wear);
	color=mix(color,vec3(.425,.197,.147),float(key<0.)*(.25+.75*wear));
	color=mix(color,vec3(.53,.255,.16),float(radius<dunk_radius && p.y>=-4.25)*.6);
	// Worn gold crown at the top of the arc.
	vec2 mark=(p-vec2(0.,6.5))*vec2(.84,1.34);
	mark.x=abs(mark.x+mark.y*.2);
	float logo=stroke(mark,vec2(0.,-.94),vec2(.5,-.09));
	logo=min(logo,stroke(mark,vec2(.5,-.09),vec2(1.23,-.65)));
	logo=min(logo,stroke(mark,vec2(1.23,-.65),vec2(.86,.56)));
	logo=min(logo,stroke(mark,vec2(.86,.56),vec2(0.,.46)));
	logo=min(logo,stroke(mark,vec2(.85,.94),vec2(0.,.84)));
	color=mix(color,vec3(.92,.55,.21),(1.-smoothstep(.068,.095,logo))*wear*.82);
	float arc=abs(radius-7.71);
	color=mix(color,vec3(.88,.43,.12),(1.-smoothstep(.022,.042,arc))*wear*float(bound<0.));
	color=mix(color,vec3(.99,.87,.66),stripe*(.68+.32*wear));
	vec2 wind=vec2(sin(TIME*.81+p.y*.4),cos(TIME*.51+p.x*.35))*.046;
	p+=wind;
	float shade=noise2(p*.7)*.45+noise2(p*2.6)*.26+noise2(p*7.)*.19+noise2(p*14.)*.1;
	float edge=smoothstep(.3,1.,max(abs(p.x)/8.,abs(p.y+.35)/6.6));
	float leaf= smoothstep(.67,.79,shade+.3*edge);
	color*=mix(vec3(1.),vec3(.61,.66,.76),leaf);
	color*=.73+.35*mottled+.09*grain;
	color*=1.-.25*smoothstep(.0,1.3,bound);
	if(p.y>=-4.25){
		float halo = 1.-smoothstep(.0,.19,abs(radius-dunk_radius));
		color=mix(color,vec3(.88,.45,.08),halo*.1);
		if(dunk_ready){
			color=mix(color,vec3(.95,.44,.04),.47*float(radius<dunk_radius));
			EMISSION=vec3(1.,.54,.06)*halo*(.85+.15*sin(TIME*9.));
		}
	}
	ALBEDO=color;
	ROUGHNESS=1.;
}
