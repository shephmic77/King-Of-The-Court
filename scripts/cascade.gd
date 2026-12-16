extends Node3D

var flow = []
var droplets = MultiMesh.new()


func water(mesh,layer):
	var body = MeshInstance3D.new()
	body.mesh = mesh
	body.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var mat = ShaderMaterial.new()
	mat.shader = preload("res://assets/courts/rapids.gdshader")
	mat.set_shader_parameter("layer",layer)
	body.material_override = mat
	flow.append(mat)
	add_child(body)
	return body

func fall(x,z,width,top,bottom):
	var sheet = SurfaceTool.new()
	sheet.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in 32:
		for j in 24:
			for corner in [Vector2.ZERO,Vector2.RIGHT,Vector2.ONE,Vector2.ONE,Vector2.DOWN,Vector2.ZERO]:
				var u = (i+corner.x)/32.
				var v = (j+corner.y)/24.
				var a = x+width*(u-.5)*(1.+.1*v)
				var lip = .12*sin(a*3.1)+.044*cos(a*9.2)
				var depth = z+1.43*v+.16*sin(a*2.)+.07*cos(a*6.4)
				sheet.set_uv(Vector2(u,v))
				sheet.add_vertex(Vector3(a,lerpf(top+lip,bottom,v*v),depth))
	water(sheet.commit(),1)

func build(bank):
	var pool = PlaneMesh.new()
	pool.size = Vector2(56,18)
	pool.subdivide_width = 140
	pool.subdivide_depth = 65
	water(pool,0).position = Vector3(0,-.29,-16.5)
	var rng = RandomNumberGenerator.new()
	rng.seed = 501
	for j in 3:
		for i in 21:
			var x = (i-10)*2.32+rng.randf_range(-.64,.64)
			var z = -16.8-4.4*j+rng.randf_range(-.7,.7)
			var h = rng.randf_range(3.,6.)+j*1.8
			if absf(x+5.7)<4.:
				h = [3.33,5.42,7.4][j]
				z -= .48
			bank.boulder(Vector3(x,-1.,z),Vector3(2.8,h,2.6))
	for i in 64:
		var x = rng.randf_range(-20.,20.)
		if absf(x+5.7)<3.4: continue
		var h = rng.randf_range(.6,2.7)
		bank.boulder(Vector3(x,-.66,rng.randf_range(-15.,-11.)),Vector3(h*1.28,h,h*.82))
	for i in 27:
		var x = rng.randf_range(-19.,19.)
		if absf(x+5.7)<4.: continue
		if i%3==0: bank.tree(Vector3(x,.4,-13.9),signf(x))
		for k in 9:
			bank.grass(Vector3(x+rng.randf_range(-.8,.8),1.3,-12.8),rng.randf_range(.4,1.18))
	for x in [-9.1,-2.45,-1.7,2.5,4.,8.2]:
		bank.boulder(Vector3(x,-.52,-11.5),Vector3(.9,.92,.73))
	fall(-6.3,-19.15,3.6,4.62,2.13)
	var upper = PlaneMesh.new()
	upper.size = Vector2(5.,3.35)
	upper.subdivide_width = 40
	upper.subdivide_depth = 20
	water(upper,0).position = Vector3(-5.73,2.46,-16.49)
	fall(-6.94,-14.89,2.56,2.49,-.47)
	fall(-4.37,-14.89,2.61,2.51,-.48)
	fall(-8.56,-15.05,.42,2.49,-.48)
	for i in 19:
		var x = rng.randf_range(-16.,16.)
		if absf(x+5.7)<4.6: continue
		bank.tree(Vector3(x,rng.randf_range(-2.35,-1.42),rng.randf_range(-15.7,-13.1)),signf(x))
	var signpost = Label3D.new()
	signpost.text = "RUN IT BACK"
	signpost.font_size = 72
	signpost.outline_size = 8
	signpost.pixel_size = .008
	signpost.modulate = Color("ffe0a6")
	signpost.outline_modulate = Color("442c21")
	signpost.position = Vector3(6.15,1.08,-9.75)
	signpost.rotation_degrees = Vector3(-9,-12,6)
	add_child(signpost)
	var panel = get_parent().shape(self,"572c1a",signpost.position-signpost.basis.z*.09,Vector3(4.1,.83,.13))
	panel.basis = signpost.basis.scaled_local(Vector3(4.1,.83,.13))
	for side in [-1,1]:
		get_parent().shape(self,"422a1e",panel.position+signpost.basis.x*side*1.61+Vector3(0,-.68,-.17),Vector3(.15,2.12,.15))
	var mist = MultiMeshInstance3D.new()
	droplets.transform_format = MultiMesh.TRANSFORM_3D
	var bead = SphereMesh.new()
	bead.radial_segments = 5
	bead.rings = 2
	var mat = StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.albedo_color = Color("d7eee7")
	bead.material = mat
	droplets.mesh = bead
	droplets.instance_count = 210
	mist.multimesh = droplets
	mist.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(mist)

func advance(clock):
	for mat in flow: mat.set_shader_parameter("seconds",clock)
	for i in droplets.instance_count:
		var t = fposmod(i*.618+clock*(1.25+.36*sin(i)),1.)
		var pos = Vector3(-8.41+fposmod(i*1.29,5.66)+.27*t*sin(i),-.31+(1.2+sin(i*2.4))*t*(1.-t),-13.61+t*(1.+.55*cos(i)))
		droplets.set_instance_transform(i,Transform3D(Basis.IDENTITY.scaled(Vector3.ONE*(.028+.067*(1.-t))),pos))
