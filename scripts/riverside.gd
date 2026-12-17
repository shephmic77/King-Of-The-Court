extends RefCounted

# Bake the near river bank into one vertex-coloured mesh.
var surface = SurfaceTool.new()
var rng = RandomNumberGenerator.new()

func tri(a,b,c,tint):
	var normal = (c-a).cross(b-a).normalized()
	for point in [a,b,c]:
		surface.set_normal(normal)
		surface.set_color(tint)
		surface.add_vertex(point)

func quad(a,b,c,d,tint):
	tri(a,b,c,tint)
	tri(c,d,a,tint)

func boulder(center,size):
	var rings = []
	var base = Color(["594c44","66594f","454042","705e51"][rng.randi()%4])
	var turn = rng.randf_range(0.,TAU)
	for row in 4:
		var points = []
		for j in 8:
			var a = turn+j*PI/4.+row*.09
			var r = [1.,.96,.68,.19][row]*rng.randf_range(.83,1.13)
			points.append(center+size*Vector3(r*sin(a),[0.,.53,.89,1.][row]+rng.randf_range(-.06,.06),r*cos(a)))
		rings.append(points)
	for row in 3:
		for j in 8:
			var k = (j+1)%8
			var tint = Color("778037") if row==2 and rng.randf()<.7 else base
			quad(rings[row][j],rings[row+1][j],rings[row+1][k],rings[row][k],tint.lightened(rng.randf_range(0.,.085)))
	for j in 8:
		tri(rings[3][j],center+Vector3.UP*size.y,rings[3][(j+1)%8],Color("858538"))

func grass(pos,height):
	for blade in 9:
		var a = rng.randf_range(0.,TAU)
		var out = Vector3(sin(a),0,cos(a))
		var w = Vector3(out.z,0,-out.x)*height*.085
		var stem = pos+out*height*.12
		var h = Vector3.UP*height*rng.randf_range(.52,1.15)
		var bend = stem+h*.59+out*height*.18
		var tint = Color(["68742c","445324","929038","b59439"][rng.randi()%4])
		quad(stem-w,stem+w,bend+w*.63,bend-w*.63,tint.darkened(.29))
		tri(bend-w*.63,bend+w*.63,stem+h+out*height*.51,tint)

func tree(foot,side):
	# Bent trunk with spreading roots and split limbs beyond the benches.
	var bark = [Color("332622"),Color("503727"),Color("64432e")]
	var knots = [foot,foot+Vector3(.2*side,1.7,0),foot+Vector3(-.32*side,3.45,-.12),foot+Vector3(-1.5*side,5.7,-.34)]
	for part in 3:
		for j in 9:
			var a = j*TAU/9.
			var b = (j+1)*TAU/9.
			var r = [.77,.44,.33,.13]
			var u = Vector3(cos(a),0,sin(a))
			var v = Vector3(cos(b),0,sin(b))
			quad(knots[part]+u*r[part],knots[part+1]+u*r[part+1],knots[part+1]+v*r[part+1],knots[part]+v*r[part],bark[j%3])
			if part==0:
				tri(foot+u*1.33,foot+v*.74,knots[1]+u*.34,bark[j%3])
	for i in 11:
		var tip = knots[3]+Vector3(side*rng.randf_range(-1.7,2.3),rng.randf_range(-1.2,.95),rng.randf_range(-1.5,1.5))
		var axis = (tip-knots[2]).cross(Vector3.FORWARD).normalized()*.19
		tri(knots[2]-axis,knots[2]+axis,tip,bark[i%3])
		for j in 95:
			var pos = tip+Vector3(rng.randf_range(-1.16,1.16),rng.randf_range(-.59,.63),rng.randf_range(-1.,1.))
			var tint = Color(["bc5227","9e391b","df792c","f0a334"][j%4]) if side<0 else Color(["888035","585524","c1a12f","777c31"][j%4])
			var span = Vector3(.11,rng.randf_range(-.065,.065),.04)
			var axis2 = Vector3(.05,.11,rng.randf_range(-.19,.19))
			var leaf_tip = pos+axis2*1.23
			var stem = pos-axis2
			for d in [-1,1]:
				var edge = pos+span*d
				var cleft = pos+span*.48*d+axis2*.38
				tri(stem,edge,cleft,tint)
				tri(stem,cleft,leaf_tip,tint.lightened(.045))
				tri(stem,edge-axis2*.52,pos+span*.56*d,tint.darkened(.11))

func build(world):
	rng.seed = 2026
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in 68:
		var x = rng.randf_range(-15.,15.)
		var h = rng.randf_range(.32,1.19)*(.36 if absf(x-6.7)<2. or absf(x+4.)<2.6 else .83)
		boulder(Vector3(x,-.23,rng.randf_range(-9.2,-8.25)),Vector3(h*1.3,h,h))
	for i in 245:
		grass(Vector3(rng.randf_range(-13.,13.),-.015,rng.randf_range(-7.52,-6.95)),rng.randf_range(.14,.58))
	for side in [-1,1]:
		tree(Vector3(side*11.67,0,-5.6),side)
		tree(Vector3(side*12.23,0,1.44),side)
		for i in 26:
			var h = rng.randf_range(.7,2.4)
			boulder(Vector3(side*rng.randf_range(12.88,14.15),-.28,rng.randf_range(-7.,7.)),Vector3(h*.74,h,h*.85))
		for i in 110:
			grass(Vector3(side*rng.randf_range(10.98,11.7),0,rng.randf_range(-6.8,7.)),rng.randf_range(.25,.83))
		for j in 7:
			var x = side*(.68+1.94*j)
			world.shape(world,"503629",Vector3(x,.46,-6.92),Vector3(.16,.92,.17))
			world.shape(world,"976243",Vector3(x,.93,-6.92),Vector3(.184,.056,.186))
			for y in [.29,.7]:
				world.shape(world,"64432e",Vector3(x+side*.97,y,-6.98),Vector3(1.94,.117,.092))
				world.shape(world,"b88d57",Vector3(x,y,-6.83),Vector3(.044,.044,.025),true)
		# Diagonal braces and a hanging team pennant on each outer rail.
		for j in [0,3,5]:
			var x = side*(.68+1.94*j)
			world.rod(world,"533728",Vector3(x,.21,-7.05),Vector3(x+side*1.94,.79,-7.05),.084)
		var p = Vector3(side*7.48,.79,-6.78)
		for i in 12:
			var u = i/12.
			var a = p+Vector3(1.56*(u-.5),0,.025*sin(PI*4*u))
			var b = p+Vector3(1.56*(u+1./12.-.5),0,.025*sin(PI*4*(u+1./12.)))
			quad(a,b,b-Vector3.UP*.66,a-Vector3.UP*.66,Color("a33d22") if i in [1,10] else Color("70291e"))
		var first = world.get_child_count()
		world.crown(p+Vector3(0,-.33,.065))
		for part in range(first,world.get_child_count()):
			world.get_child(part).material_override.albedo_color = Color("f1c484")
	world.add_child(world.cascade)
	world.cascade.build(self)
	var mesh = MeshInstance3D.new()
	mesh.mesh = surface.commit()
	var mat = ShaderMaterial.new()
	mat.shader = Shader.new()
	mat.shader.code = """
shader_type spatial;
render_mode cull_disabled, unshaded;
varying vec3 bank;
void vertex(){bank=VERTEX;}
float hash(vec2 p){
	vec3 q=fract(p.xyx*vec3(.103,.113,.157));
	q+=dot(q,q.zxy+23.5);
	return fract((q.x+q.z)*q.y);
}
float rough(vec2 p){
	vec2 f=fract(p),i=floor(p);
	f=f*f*(3.-2.*f);
	return mix(mix(hash(i),hash(i+vec2(1,0)),f.x),mix(hash(i+vec2(0,1)),hash(i+vec2(1)),f.x),f.y);
}
void fragment(){
	vec2 uv=bank.xy+bank.z*vec2(.82,1.3);
	float n=rough(uv*3.)*.44+rough(uv*14.)*.34+rough(uv*49.)*.22;
	float facing=dot(normalize(NORMAL),normalize(vec3(-.4,.83,.32)));
	float band=facing+.24*(n-.5);
	float light=.40+.34*step(.02,band)+.34*step(.57,band);
	vec3 base=COLOR.rgb;
	vec3 shade=base*vec3(1.24,1.,.85)*light;
	if (band<.02)shade=mix(shade,vec3(.085,.05,.08),.52);
	if (band>.58 && n>.54)shade+=vec3(.105,.061,.014);
	ALBEDO=mix(vec3(.062,.037,.06),shade,smoothstep(.06,.16,abs(NORMAL.z)));
	ROUGHNESS=1.;
}
"""
	mesh.material_override = mat
	world.add_child(mesh)
