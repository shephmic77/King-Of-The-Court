extends Node3D
const DARK = "201e2b"
const WHITE = "fff4dc"
const TEAL = "00c5ae"
var camera = Camera3D.new()
var torso = Node3D.new()
var arms = []
var legs = []

func shape(parent, color, pos, size, round_shape=false):
	var m = MeshInstance3D.new()
	m.mesh = SphereMesh.new() if round_shape else BoxMesh.new()
	var mat = StandardMaterial3D.new()
	mat.albedo_color = Color(color)
	m.material_override = mat
	parent.add_child(m)
	m.position = pos
	m.scale = size
	return m

func line(a,b,width=.055,color=WHITE):
	var m = shape(self,color,(a+b)/2,Vector3(width,.012,a.distance_to(b)))
	m.rotation.y = atan2(b.x-a.x,b.z-a.z)

func arc(center,radius,start,angle,count):
	var last = center + Vector3(cos(start),0,sin(start))*radius
	for i in range(1,count+1):
		var a = start+angle*i/count
		var next = center + Vector3(cos(a),0,sin(a))*radius
		line(last,next)
		last = next

func build(rim,angle):
	add_child(camera)
	camera.projection = Camera3D.PROJECTION_ORTHOGONAL
	camera.size = 10.7
	camera.position = Vector3(0,2.15+20.*tan(deg_to_rad(angle)),20)
	camera.look_at(Vector3(0,2.15,0))
	var light = DirectionalLight3D.new()
	add_child(light)
	light.rotation_degrees = Vector3(-54,-30,0)
	light.light_energy = 1.12
	var env = WorldEnvironment.new()
	add_child(env)
	env.environment = Environment.new()
	env.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.environment.ambient_light_color = Color.WHITE
	env.environment.ambient_light_energy = .68
	shape(self,"29394b",Vector3(0,-.18,0),Vector3(16.6,.32,12.6))
	for i in 30:
		shape(self,["d89c65","deaa75","dca46e"][i%3],Vector3(0,-.024,-5.8+.4*i),Vector3(16,.048,.402))
	shape(self,"246572",Vector3(0,.004,-3.15),Vector3(4.6,.008,5))
	for side in [-1,1]:
		line(Vector3(7.6*side,.02,-5.65),Vector3(7.6*side,.02,5.65))
		line(Vector3(-7.6,.02,5.65*side),Vector3(7.6,.02,5.65*side))
		line(Vector3(2.3*side,.02,-5.65),Vector3(2.3*side,.02,-.65))
	line(Vector3(-2.3,.02,-.65),Vector3(2.3,.02,-.65))
	arc(Vector3(0,.02,-.65),1.65,0,TAU,60)
	arc(Vector3(0,.02,-4.25),6.65,-.212,PI+.424,80)
	arc(Vector3(0,.02,-4.25),1.2,0,PI,30)
	shape(self,DARK,Vector3(0,1.58,-6.1),Vector3(.28,3.16,.25))
	shape(self,DARK,Vector3(0,3,-5.65),Vector3(.22,.2,1))
	shape(self,DARK,Vector3(0,3.38,-5.09),Vector3(2.32,1.46,.13))
	shape(self,WHITE,Vector3(0,3.38,-5.01),Vector3(2.2,1.34,.04))
	for i in 2:
		shape(self,["e54b21",WHITE][i],Vector3(0,3.36,-4.97+.02*i),Vector3(.96-.12*i,.68-.12*i,.025))
	shape(self,"ec431a",rim+Vector3(0,0,-.56),Vector3(.18,.07,.4))
	var ring = MeshInstance3D.new()
	ring.mesh = TorusMesh.new()
	ring.mesh.inner_radius = .35
	ring.mesh.outer_radius = .43
	ring.material_override = StandardMaterial3D.new()
	ring.material_override.albedo_color = Color("f34213")
	add_child(ring)
	ring.position = rim
	for i in 12:
		shape(self,WHITE,rim+Vector3(.33*cos(i*PI/6),-.21,.33*sin(i*PI/6)),Vector3(.022,.4,.022))
	var ball = shape(self,"fa6514",Vector3.ZERO,Vector3.ONE*.36,true)
	for i in 3:
		var seam = shape(ball,DARK,Vector3.ZERO,Vector3(1.012,.055,1.012),true)
		seam.rotation[i] = PI/2
	return ball

func chimp(root):
	root.add_child(torso)
	var p = torso
	var fur = "422a2a"
	var skin = "e5a16b"
	shape(p,TEAL,Vector3(0,.83,0),Vector3(.72,.91,.56),true)
	shape(p,DARK,Vector3(0,.51,0),Vector3(.75,.42,.61),true)
	shape(p,fur,Vector3(0,1.45,0),Vector3(.98,.93,.86),true)
	shape(p,skin,Vector3(0,1.35,.33),Vector3(.69,.45,.34),true)
	shape(p,DARK,Vector3(0,1.42,.49),Vector3(.18,.1,.06),true)
	shape(p,TEAL,Vector3(0,1.72,0),Vector3(.91,.16,.78),true)
	shape(p,fur,Vector3(.06,1.85,0),Vector3(.31,.35,.26),true).rotation.z=-.45
	for d in [-1,1]:
		shape(p,fur,Vector3(.46*d,1.47,0),Vector3(.36,.37,.22),true)
		shape(p,skin,Vector3(.47*d,1.47,.09),Vector3(.21,.24,.13),true)
		shape(p,skin,Vector3(.14*d,1.55,.335),Vector3(.39,.38,.2),true)
		shape(p,DARK,Vector3(.14*d,1.56,.433),Vector3(.102,.15,.07),true)
		shape(p,WHITE,Vector3(.13*d,1.59,.46),Vector3.ONE*.036,true)
		legs.append(limb(root,fur,WHITE,.24,Vector3(.32,.22,.49)))
		arms.append(limb(root,fur,skin,.285,Vector3(.26,.28,.26)))
		shape(p,WHITE,Vector3(.095*d,.88,-.275),Vector3(.075,.26,.035))
		shape(p,WHITE,Vector3(.095*d,.88,.275),Vector3(.075,.26,.035))
		shape(p,DARK,Vector3(.14*d,1.68,.41),Vector3(.23,.05,.06),true).rotation.z=d*.19

func limb(root,fur,tip,width,size):
	return [shape(root,fur,Vector3.ZERO,Vector3.ONE,true),
		shape(root,fur,Vector3.ZERO,Vector3.ONE,true),
		shape(root,tip,Vector3.ZERO,size,true),width]

func segment(part,a,b,width):
	var axis = b-a
	part.position = (a+b)*.5
	part.quaternion = Quaternion(Vector3.UP,axis.normalized())
	part.scale = Vector3(width,axis.length()+.13,width)

# Solve the bend in a plane defined by the limb and its preferred bend direction.
func bend(parts,a,b,pole,length):
	var axis = (b-a).normalized()
	var out = pole-axis*pole.dot(axis)
	var joint = (a+b)*.5+out.normalized()*sqrt(maxf(0,length*length-a.distance_squared_to(b)*.25))
	segment(parts[0],a,joint,parts[3])
	segment(parts[1],joint,b,parts[3]*.88)
	parts[2].position = b

var anchor_side := 0.
var anchor_phase := 0.
var travel := Vector3.ZERO
var lean_body := 0.
var twist := 0.
var knee := 0.

func pose(dt,local_motion,stride,lean,dip,air,reach,hand,ball_local,control,follow,fade,drive):
	var speed = local_motion.length()
	var blend = 1.0 if dt==0 else 1-exp(-24*dt)
	var run = minf(speed/5.5,1.)
	travel = travel.lerp(local_motion.normalized(),1.-exp(-20.*dt) if dt>0 else 1.)
	var side = travel.x*run
	lean_body = lerpf(lean_body,lean+.34*side,blend)
	twist = lerpf(twist,.19*sin(stride)*run+.25*lean_body-.13*hand*reach,blend)
	torso.rotation.y = twist
	knee = lerpf(knee,air if drive else 0.,blend)
	torso.rotation.z = lerpf(torso.rotation.z,-lean_body*.28,blend)
	torso.rotation.x = lerpf(torso.rotation.x,-.33*air if fade else .16*run*travel.z+.26*dip-.11*air,blend)
	torso.position.x = lean_body*.09
	torso.position.y = lerpf(torso.position.y,-.165*dip+.044*absf(sin(stride))*run+.018*sin(stride*.42),blend)
	for i in 2:
		var d = i*2-1
		var swing = sin(stride)*run*d
		# Feet sweep back during stance and recover above the court.
		var cycle = fposmod(stride/TAU+.5*i,1.)
		var flight = smoothstep(0.,1.,clampf((cycle-.42)/.58,0,1))
		var sweep = .5-cycle/.42 if cycle<.42 else flight-.5
		var lift = sin(PI*flight)
		var foot = Vector3(d*(.19+.07*dip+.045*absf(side)),.115+.235*lift*run,.075)
		foot += travel*sweep*minf(1.,.52+speed*.09)*smoothstep(0.,1.1,speed)
		var lead = float(hand*d<0)
		var tucked = Vector3(.21*d,.18+.13*lead,-.22+.41*lead)
		tucked += Vector3(.05*d,.29*lead,.21*lead-.18*(1.-lead))*knee
		if fade:
			tucked.z += .28
		foot.x = d*clampf(d*foot.x,.125,.41)
		foot.z = clampf(foot.z,-.32,.45)
		if anchor_side!=0:
			if d==anchor_side:
				foot = Vector3(d*.24,.115,0)
			else:
				foot.y += .19*sin(PI*anchor_phase)
				foot.z += .17*sin(PI*anchor_phase)
		foot = foot.lerp(tucked,air)
		bend(legs[i],torso.transform*Vector3(d*.17,.56,0),foot,Vector3(.28*d,0,1),.295)
		legs[i][2].rotation.x = .43*lift*run+.54*air*(1.-lead)
		legs[i][2].rotation.y = d*.09+side*.25
		var shoulder = torso.transform*Vector3(.31*d,1.1,0)
		var target = shoulder+Vector3(d*(.28+.22*dip),-.56+.18*run,.22-swing*.46)
		var weight = clampf((1.+hand*d)*.5,0,1)
		if control:
			var grip = ball_local+Vector3(.09*d,.16-.22*reach,0)
			grip.y = maxf(grip.y,.57-.17*dip)
			target = target.lerp(grip,maxf(weight,reach))
		if follow>0:
			var extension = Vector3(.21*d,1.97,.46) if d*hand>0 else Vector3(.4*d,1.65,.54)
			if drive and d*hand<0:
				extension = Vector3(.65*d,.93,.26)
			target = target.lerp(extension,follow)
		arms[i][2].rotation.x = -1.25*follow if d*hand>0 else 0.
		var palm = arms[i][2].position.lerp(target,blend)
		palm = shoulder+(palm-shoulder).limit_length(.99)
		bend(arms[i],shoulder,palm,Vector3(.42*d,-.7,-.48),.46)
