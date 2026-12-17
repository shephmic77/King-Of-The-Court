shader_type spatial;
render_mode unshaded,cull_disabled;
uniform int layer = 0;
uniform float seconds;
varying vec3 p;
float hash(vec2 a){
	vec3 v=fract(a.xyx*vec3(.1031,.11369,.13787));
	v+=dot(v,v.yzx+19.19);
	return fract((v.x+v.y)*v.z);
}
float n(vec2 x){
	vec2 i=floor(x),f=fract(x);
	f=f*f*(3.-2.*f);
	return mix(mix(hash(i),hash(i+vec2(1,0)),f.x),mix(hash(i+vec2(0,1)),hash(i+1.),f.x),f.y);
}
void vertex(){
	float t=seconds;
	p=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
	if(layer==0){
		VERTEX.y+=.036*sin(p.x*3.+p.z*4.-t*3.)+.021*sin(p.z*9.-t*5.);
	}else{
		VERTEX.z+=.06*sin(p.x*6.+t*2.+UV.y*6.)*UV.y;
		VERTEX.x+=.04*sin(UV.y*9.-t*4.)*UV.y;
	}
}
void fragment(){
	float t=seconds;
	if(layer==0){
		vec2 q=p.xz*vec2(1.7,7.)-vec2(.31,1.45)*t;
		float rip=n(q)+.42*n(q*2.6+vec2(t,0.));
		float impact=length(vec2(max(abs(p.x+5.7)-2.15,0.),p.z+13.35));
		float foam=1.-smoothstep(.32,1.72,impact+.68*(rip-.64));
		if(p.y>1.) foam=.47+.41*smoothstep(-16.5,-14.9,p.z);
		float sun=smoothstep(.83,1.19,rip);
		vec3 river=mix(vec3(.038,.113,.154),vec3(.06,.34,.36),smoothstep(.59,.65,rip));
		river+=vec3(.18,.33,.25)*smoothstep(.55,.62,sun);
		float ring=sin(impact*11.-t*5.+rip*3.);
		ALBEDO=mix(river,vec3(1.,.93,.74),smoothstep(.47,.55,foam*(.35+.66*rip)+smoothstep(.88,1.,ring)*.68*sun));
	}else{
		float v=UV.y;
		float u=p.x+.045*sin(v*8.+t*1.6+p.x*3.);
		vec2 q=vec2(u*6.,v*4.-t*5.2);
		float flow=n(q)*.57+n(q*vec2(2.7,1.6))*.25+n(q*.41)*.18;
		float streak=n(vec2(u*5.,.19*t));
		float silk=smoothstep(.21,.91,flow*.8+streak*.45);
		float spray=smoothstep(.74,1.,v)*.6+.27*(1.-smoothstep(.08,.31,v));
		float band=.67*silk+spray*.76;
		vec3 water=mix(vec3(.055,.19,.27),vec3(.15,.52,.56),smoothstep(.27,.30,band));
		water=mix(water,vec3(.49,.81,.74),smoothstep(.48,.52,band));
		ALBEDO=mix(water,vec3(1.,.955,.79),smoothstep(.67,.70,band));
	}
}
