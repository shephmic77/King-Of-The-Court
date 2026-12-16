extends Node3D
# Local-space targets shared by preview and gameplay. Bone matrices map
# the authored A-pose to the joint chain, without changing ball physics.
var skeleton: Skeleton3D
var ids := {}
var rest := {}
const MODELS = ["res://assets/characters/chimpanzee/number20.glb","res://assets/characters/leopard.glb","res://assets/characters/gorilla.glb"]
var athlete := 0
var tail_time := 0.
var tail_sway := 0.
func _ready():
	scale = Vector3.ONE*[1.,1.045,1.095][athlete]
	var model = load(MODELS[athlete]).instantiate()
	add_child(model)
	skeleton = model.find_children("*","Skeleton3D",true,false)[0]
	for i in skeleton.get_bone_count():
		var key = String(skeleton.get_bone_name(i))
		ids[key] = i
		rest[key] = skeleton.get_bone_global_rest(i)
	if DisplayServer.get_name()=="headless":
		return
	# Scale the ink with the model so it remains thin in the game camera.
	var ink = ShaderMaterial.new()
	ink.shader = Shader.new()
	ink.shader.code = """
shader_type spatial;
render_mode unshaded,cull_front;
void vertex(){ VERTEX+=NORMAL*.0042; }
void fragment(){ ALBEDO=vec3(.017,.01,.018); }
"""
	for m in model.find_children("*","MeshInstance3D",true,false):
		m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
		for surface in m.mesh.get_surface_count():
			var source = m.get_active_material(surface)
			if source is StandardMaterial3D:
				var mat = source.duplicate()
				if athlete==1 and source.resource_name=="Coat":
					mat.vertex_color_use_as_albedo = true
				var face = source.resource_name.begins_with("Chimp") or source.resource_name in ["Face","Mark","Amber","Silver"]
				mat.diffuse_mode = BaseMaterial3D.DIFFUSE_BURLEY if face or source.resource_name in ["Espresso fur","Guard hair","Mesh charcoal","Graphite twill"] else BaseMaterial3D.DIFFUSE_TOON
				mat.specular_mode = BaseMaterial3D.SPECULAR_DISABLED
				mat.roughness = .83
				mat.rim_enabled = true
				mat.rim = .075 if face else (.18 if source.albedo_color.v<.48 else .08)
				mat.rim_tint = .38
				# Keep facial details crisp without double outlines around lids and teeth.
				if not face and source.resource_name not in ["Guard hair","Sable"]:
					mat.next_pass = ink
				m.set_surface_override_material(surface,mat)

func place(key,pos,rotation):
	skeleton.set_bone_global_pose(ids[key],Transform3D(rotation*rest[key].basis,pos))

func aim(key,next,a,b):
	var bind = rest[next].origin-rest[key].origin
	var axis = b-a
	var basis = Basis(Quaternion(bind.normalized(),axis.normalized()))
	place(key,a,basis)
	return basis

func solve(upper,lower,end,start,goal,pole):
	var a = rest[upper].origin.distance_to(rest[lower].origin)
	var b = rest[lower].origin.distance_to(rest[end].origin)
	var delta = goal-start
	var axis = delta.normalized()
	var length = clampf(delta.length(),absf(a-b)+.005,a+b-.001)
	var along = (a*a-b*b+length*length)/(2*length)
	var bend = pole.slide(axis)
	# Retain the previous bend plane when the pole nearly aligns with the limb.
	if bend.length()<.34:
		var prior = skeleton.get_bone_global_pose(ids[lower]).origin-start
		var fallback = prior.slide(axis).normalized()
		bend = fallback.lerp(bend.normalized(),smoothstep(.025,.34,bend.length()))
	var joint = start+axis*along+bend.normalized()*sqrt(maxf(0,a*a-along*along))
	var endpoint = start+axis*length
	aim(upper,lower,start,joint)
	var rotation = aim(lower,end,joint,endpoint)
	return Transform3D(rotation,endpoint)

var plants := [Vector3.ZERO,Vector3.ZERO]
var planted := [false,false]
var recovery := [0.,0.]
var toe_off := [Vector3.ZERO,Vector3.ZERO]
var frame_time := 0.

func ankle_target(art,i,hip):
	var shoe = art.legs[i][2]
	var target = shoe.position/scale.x-Vector3(0,0,.075)
	# Blender outsole bottom is 109 mm below the ankle. Protect the
	# toe through pitch changes, particularly as gathers override the gait.
	var pitch = shoe.rotation.x
	var clearance = maxf(.109*cos(pitch)+.245*sin(pitch),.107*cos(pitch)+.253*sin(pitch))
	target.y = maxf(.111+maxf(0.,target.y-.115),clearance+.002)
	var contact = global_position.y<.001 and target.y<.113
	# Taper the long ends of the proxy stride to the shorter rig.
	var span = Vector2(target.x-hip.x,target.z-hip.z)
	if span.length()>.28:
		var extra = span.length()-.28
		span = span.normalized()*(.28+.11*(1.-exp(-extra/.11)))
		target.x = hip.x+span.x
		target.z = hip.z+span.y
	# Cache the reachable position, not the longer proxy stride.
	if frame_time<=0. or global_position.y>.001:
		recovery[i] = 0.
		planted[i] = false
	if contact and recovery[i]<=0.:
		target.y = .111
		var fixed = to_local(plants[i])
		var reach = Vector2(fixed.x-hip.x,fixed.z-hip.z).length()
		if planted[i] and reach<.44 and absf(fixed.x)>.094 and fixed.x*target.x>0. and fixed.distance_to(target)<.36:
			target = fixed
		elif planted[i]:
			# A planted ankle must unload before it can move to another contact.
			recovery[i] = .074
			toe_off[i] = fixed
		else:
			plants[i] = to_global(target)
	if recovery[i]>0.:
		var u = minf(1.,1.-(recovery[i]-frame_time)/.074)
		var from = hip+(toe_off[i]-hip).slide(Vector3.UP).limit_length(.425)
		from.y = .111
		target = from.lerp(target,smoothstep(0.,1.,u))
		target.y += .042*sin(PI*u)
		recovery[i] = maxf(0.,recovery[i]-frame_time)
		contact = target.y<.113
		if contact:
			plants[i] = to_global(target)
			recovery[i] = 0.
	planted[i] = contact
	return target

var gaze := 0.
var chin := 0.

func drive(art):
	var angles = art.torso.rotation
	var hips = Basis.from_euler(angles*Vector3(.28,.27,.33))
	var chest = Basis.from_euler(angles)
	var pelvis = Vector3(art.torso.position.x*.52,.77+art.torso.position.y,0)
	var feet = []
	for i in 2:
		var offset = hips*Vector3((2*i-1)*.124,.003,0)
		var foot = ankle_target(art,i,pelvis+offset)
		feet.append(foot)
		var gap = Vector2(foot.x-pelvis.x-offset.x,foot.z-offset.z)
		pelvis.y = minf(pelvis.y,foot.y+sqrt(.659*.659-gap.length_squared())-offset.y)
	place("Pelvis",pelvis,hips)
	if athlete==1:
		tail_time += frame_time
		tail_sway = lerpf(tail_sway,clampf(art.lean_body,-1.,1.),1.-exp(-7.*frame_time))
		var root_pos = pelvis+hips*Vector3(0,-.043,-.14)
		for j in 13:
			var u = j/12.
			var yaw = .56*sin(tail_time*2.8-u*2.6)+.46-tail_sway*.64
			var pitch = -.47+1.94*smoothstep(.31,1.,u)+.15*sin(tail_time*3.2-u*3.)
			var ray = Vector3(sin(yaw)*cos(pitch),sin(pitch),-cos(yaw)*cos(pitch))
			place("Tail"+str(j),root_pos,Basis(Quaternion(Vector3.FORWARD,ray)))
			root_pos += ray*.073
	var spine = pelvis+hips*Vector3(0,.2,0)
	place("Chest",spine,chest)
	var look = angles*Vector3(.35,.42,.53)
	look.y += gaze
	look.x -= chin
	place("Head",spine+chest*Vector3(0,.404 if athlete==2 else .377,.082 if athlete==2 else .066),Basis.from_euler(look))
	for i in 2:
		var d = 2*i-1
		var suffix = "_L" if i else "_R"
		var shoe = art.legs[i][2]
		var leg = solve("Thigh"+suffix,"Shin"+suffix,"Shoe"+suffix,pelvis+hips*Vector3(d*.124,.003,0),feet[i],Vector3(.31*d,0,1))
		place("Shoe"+suffix,leg.origin,shoe.basis.orthonormalized())
		art.paint.set_shader_parameter("left_shoe" if i else "right_shoe",to_global(leg.origin))
		var shoulder = spine+chest*Vector3((.309 if athlete==2 else .249)*d,.32,.012)
		var palm = art.arms[i][2]
		var palm_target = palm.position/scale.x
		var dir = (palm_target-shoulder).normalized()
		var goal = palm_target-dir*.108
		var pole = Vector3(.54*d,-.65,-.65)
		var high = smoothstep(1.21,1.84,palm_target.y)
		var support = maxf(art.shot_blend,high)
		var shot_pole = Vector3(.18*d,-1.,.76) if d==art.shot_side else Vector3(.67*d,-1.,.31)
		pole = pole.lerp(shot_pole,support)
		goal = goal.lerp(palm_target-Vector3(.025*d,.111,.025),high)
		var arm = solve("Arm"+suffix,"Forearm"+suffix,"Hand"+suffix,shoulder,goal,pole)
		var wrist = arm.basis*Basis(Vector3.RIGHT,palm.rotation.x*.47)*Basis(Vector3.BACK,palm.rotation.z*.54)
		place("Hand"+suffix,arm.origin,wrist)
		for j in 4:
			var key = "Digit"+str(j)+suffix
			var root = arm.origin+wrist*(rest[key].origin-rest["Hand"+suffix].origin)
			var curl = -d*art.finger_flex[i]*(.81+.14*j)
			var fan = (1.5-j)*.062*clampf(.65-art.finger_flex[i],0.,1.)
			place(key,root,wrist*Basis(Vector3.BACK,curl)*Basis(Vector3.RIGHT,fan))
