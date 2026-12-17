shader_type spatial;
render_mode unshaded;
uniform bool clear_arc = false;
uniform float dunk_radius = 1.5;
uniform vec3 left_shoe = vec3(0.,10.,0.);
uniform vec3 right_shoe = vec3(0.,10.,0.);
float contact_shadow(vec3 shoe, vec2 point){
	vec2 gap=(point-shoe.xz)/vec2(.24,.29);
	return exp(-dot(gap,gap)*1.8)*exp(-8.*max(0.,shoe.y-.11));
}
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
	float grain=noise2(p*vec2(6.,32.));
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
	float aa=clamp(fwidth(p.y)*.58,.004,.035);
	float stripe=1.-smoothstep(.042-aa,.042+aa,lines);
	vec3 ink=vec3(.088,.052,.077);
	vec3 gold=vec3(1.,.60,.142);
	vec3 paper=vec3(1.,.875,.64);
	// Broad printed shapes keep the possession area quiet.
	vec3 color=bound>0.?vec3(.212,.167,.204):vec3(.395,.303,.32);
	if(radius<7.85 && bound<0.)color=vec3(.60,.393,.302);
	if(key<0.)color=vec3(.80,.262,.113);
	float circle=length(p-vec2(0.,1.1));
	if(circle<1.93)color=vec3(.686,.208,.113);
	float split=p.x-.54*p.y;
	color+=vec3(.018,.014,.006)*step(.54,mottled);
	color-=vec3(.012,.01,.008)*step(mottled,.42);
	color+=vec3(.054,.04,.023)*step(2.6,split);
	float slash=step(.965,fract(split*.43))*step(.68,grain);
	color+=vec3(.125,.07,.032)*slash;
	vec2 dot_uv=mat2(vec2(.8,.6),vec2(-.6,.8))*p*7.;
	float dots=(1.-smoothstep(.16,.29,length(fract(dot_uv)-.5)))*(1.-smoothstep(.12,.35,fwidth(dot_uv.x)));
	color*=1.-.30*dots*(1.-smoothstep(.34,.57,mottled));
	// Worn gold crown at the top of the arc.
	vec2 mark=(p-vec2(0.,6.5))*vec2(.84,1.34);
	mark.x=abs(mark.x+mark.y*.2);
	float logo=stroke(mark,vec2(0.,-.94),vec2(.5,-.09));
	logo=min(logo,stroke(mark,vec2(.5,-.09),vec2(1.23,-.65)));
	logo=min(logo,stroke(mark,vec2(1.23,-.65),vec2(.86,.56)));
	logo=min(logo,stroke(mark,vec2(.86,.56),vec2(0.,.46)));
	logo=min(logo,stroke(mark,vec2(.85,.94),vec2(0.,.84)));
	float crest=1.-smoothstep(.09,.115,logo);
	color=mix(color,ink,1.-smoothstep(.13,.16,logo));
	color=mix(color,gold,crest);
	float arc=abs(radius-7.69);
	if(bound<0.)color=mix(color,gold,1.-smoothstep(.03,.06,arc));
	color=mix(color,ink,1.-smoothstep(.093-aa,.093+aa,lines));
	color=mix(color,paper,stripe);
	color=mix(color,gold,1.-smoothstep(.046,.07,abs(bound-.19)));
	vec2 wind=vec2(sin(TIME*.81+p.y*.4),cos(TIME*.51+p.x*.35))*.046;
	p+=wind;
	float shade=noise2(p*.7)*.45+noise2(p*1.55)*.26+noise2(p*3.)*.19+noise2(p*5.)*.1;
	float edge=smoothstep(.3,1.,max(abs(p.x)/8.,abs(p.y+.35)/6.6));
	float leaf=smoothstep(.685,.716,shade+.31*edge);
	color=mix(color,color*vec3(.55,.49,.66),leaf*.68);
	color*=1.-.24*dots*leaf;
	color*=1.-.25*smoothstep(.0,1.3,bound);
	float contact=max(contact_shadow(left_shoe,court),contact_shadow(right_shoe,court));
	color*=1.-.46*contact;
	if(clear_arc && bound<0.){
		float glow=1.-smoothstep(.04,.38,abs(radius-7.85));
		color=mix(color,vec3(.12,.95,1.),glow*(.74+.25*sin(TIME*7.)));
		color+=vec3(.55,.95,1.)*(1.-smoothstep(.05,.095,abs(radius-7.85)));
	}
	ALBEDO=color;
	ROUGHNESS=1.;
}
