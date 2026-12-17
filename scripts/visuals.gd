extends Node3D
const DARK = "201e2b"
const WHITE = "fff4dc"
const TRIM = "eedfc8"
var camera = Camera3D.new()
var torso = Node3D.new()
var arms = []
var legs = []

func shape(parent, color, pos, size, round_shape=false):
	var m = MeshInstance3D.new()
	m.mesh = SphereMesh.new() if round_shape else BoxMesh.new()
	if round_shape:
		m.mesh.radial_segments = 18
		m.mesh.rings = 10
	var mat = StandardMaterial3D.new()
	mat.albedo_color = Color(color)
	m.material_override = mat
	parent.add_child(m)
	m.position = pos
	m.scale = size
	return m

func rod(parent,color,a,b,width):
	var m = shape(parent,color,(a+b)*.5,Vector3(width,a.distance_to(b),width))
	m.quaternion = Quaternion(Vector3.UP,(b-a).normalized())
	return m

var paint: ShaderMaterial
var cascade = preload("res://scripts/cascade.gd").new()

func surroundings():
	preload("res://scripts/riverside.gd").new().build(self)
	var court = shape(self,"705365",Vector3(0,-.055,3.25),Vector3(44,.11,22))
	court.material_override = ShaderMaterial.new()
	paint = court.material_override
	court.material_override.shader = preload("res://assets/courts/asphalt.gdshader")
	var rng = RandomNumberGenerator.new()
	rng.seed = 20
	for d in [-1,1]:
		for i in 2:
			var origin = Vector3(d*10.46,0,-4.65+3.45*i)
			for rail in 2:
				shape(self,"804529",origin+Vector3(.265*d,.735+.19*rail,0),Vector3(.075,.16,2.9))
			for brace in [-1,1]:
				shape(self,"453029",origin+Vector3(.24*d,.57,brace*1.06),Vector3(.094,.85,.12))
			for end in [-1,1]:
				shape(self,"46312a",origin+Vector3(0,.2,end*1.05),Vector3(.42,.4,.17))
				shape(self,"955731",origin+Vector3(.14*end,.455,0),Vector3(.26,.11,2.9))
		for i in 115:
			var x = rng.randf_range(-8.,8.)
			var z = d*rng.randf_range(5.56,6.7)+(2.45 if d>0 else 0.)
			if i%2:
				x = d*rng.randf_range(9.26,10.95)
				z = rng.randf_range(-6.,8.)
			var leaf = shape(self,["d67724","b84219","a89635","e4ae49"][i%4],Vector3(x,.013,z),Vector3(.045,.009,rng.randf_range(.07,.16)))
			leaf.rotation.y = rng.randf_range(0,PI)
			leaf.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

func crown(pos):
	var pts = [Vector3(-.23,.11,0),Vector3(-.19,-.1,0),Vector3(.19,-.1,0),Vector3(.23,.11,0),Vector3(.095,.01,0),Vector3(0,.17,0),Vector3(-.095,.01,0),Vector3(-.23,.11,0)]
	for i in 7:
		rod(self,"782f1d",pos+pts[i],pos+pts[i+1],.036)

var net = Node3D.new()
var net_time := 1.
var leaves = []
var locator = MeshInstance3D.new()

func atmosphere(dt,clock,player,pace):
	cascade.advance(clock)
	net_time = minf(1.,net_time+dt)
	var wave = sin(net_time*19.)*exp(-net_time*5.)*(1.-net_time)
	net.scale = Vector3(1.-.15*wave,1.+.65*wave,1.-.15*wave)
	net.rotation.z = wave*.24
	locator.position = Vector3(player.x,.022,player.z)
	locator.scale = Vector3.ONE*(1.+.06*pace)
	for i in leaves.size():
		var leaf = leaves[i]
		var t = clock*(.62+.06*(i%4))+i*2.19
		var h = fposmod(4.7-t,4.7)
		leaf.position = Vector3(-7.7+fposmod(i*6.1,15.4)+.52*sin(t*1.4),h,-5.93+.51*cos(t))
		leaf.rotation = Vector3(t*2.6,t*.95,t*1.78)
		leaf.visible = h>.02 and h<4.5

func build(rim,angle):
	add_child(camera)
	camera.projection = Camera3D.PROJECTION_PERSPECTIVE
	camera.size = 10.7
	camera.position = Vector3(0,2.15+16.*tan(deg_to_rad(angle)),16)
	camera.look_at(Vector3(0,2.15,0))
	get_viewport().msaa_3d = Viewport.MSAA_4X
	var light = DirectionalLight3D.new()
	add_child(light)
	light.light_energy = 1.04
	var env = WorldEnvironment.new()
	add_child(env)
	env.environment = Environment.new()
	env.environment.background_mode = Environment.BG_SKY
	var panorama = ShaderMaterial.new()
	panorama.shader = preload("res://scripts/valley.gdshader")
	env.environment.sky = Sky.new()
	env.environment.sky.sky_material = panorama
	env.environment.reflected_light_source = Environment.REFLECTION_SOURCE_DISABLED
	env.environment.background_color = Color("b6d8e9")
	env.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.environment.ambient_light_color = Color.WHITE
	env.environment.ambient_light_energy = .68
	light.shadow_enabled = true
	light.shadow_opacity = .62
	light.directional_shadow_max_distance = 29
	light.shadow_blur = 1.25
	light.light_color = Color("ffe5c3")
	light.rotation_degrees = Vector3(-47,139,0)
	light.light_energy = 1.04
	env.environment.ambient_light_color = Color("e5e5ff")
	env.environment.ambient_light_energy = .72
	var edge_light = DirectionalLight3D.new()
	add_child(edge_light)
	edge_light.rotation_degrees = Vector3(-24,-34,0)
	edge_light.light_color = Color("ffca83")
	edge_light.light_energy = .54
	surroundings()
	for i in 14:
		var leaf = shape(self,["ec932e","c04817","e1b338"][i%3],Vector3.ZERO,Vector3(.075,.012,.126))
		leaf.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		leaves.append(leaf)
	add_child(locator)
	locator.mesh = TorusMesh.new()
	locator.mesh.inner_radius = .565
	locator.mesh.outer_radius = .609
	locator.mesh.rings = 56
	locator.material_override = StandardMaterial3D.new()
	locator.material_override.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	locator.material_override.albedo_color = Color("ffb344")
	locator.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	shape(self,"54251c",Vector3(0,1.34,-6.22),Vector3(.26,2.68,.26))
	shape(self,"873a2e",Vector3(0,.84,-6.22),Vector3(.46,1.68,.44))
	rod(self,"823624",Vector3(0,2.59,-6.22),Vector3(0,3.31,-5.1),.24)
	shape(self,"4b2823",Vector3(0,3.38,-5.09),Vector3(2.32,1.46,.13))
	var panel = shape(self,"e5c6a3",Vector3(0,3.38,-5.01),Vector3(2.22,1.36,.04))
	var enamel = ShaderMaterial.new()
	enamel.shader = Shader.new()
	enamel.shader.code = """
shader_type spatial;
render_mode unshaded;
varying vec2 board_uv;
void vertex(){board_uv=VERTEX.xy+.5;}
float fleck(vec2 cell){
	vec3 s=fract(cell.xyx*vec3(.1031,.11369,.13787));
	s+=dot(s,s.yzx+19.19);
	return fract((s.x+s.y)*s.z);
}
void fragment(){
	vec2 p=abs(board_uv-.5);
	float edge=max(p.x,p.y);
	vec2 v=board_uv;
	float cut=v.x+.42*v.y;
	vec3 coat=mix(vec3(.94,.716,.46),vec3(1.,.857,.58),step(.51,cut));
	if(cut>.67 && cut<.76)coat=vec3(1.,.923,.72);
	if(edge>.425)coat=vec3(.99,.39,.08);
	if(edge>.466 || abs(edge-.422)<.011)coat=vec3(.086,.042,.051);
	ALBEDO=coat;
}
"""
	panel.material_override = enamel
	shape(self,"421e1e",Vector3(0,2.659,-5.035),Vector3(2.36,.093,.20))
	for y in [.16,.27,1.39,1.5]:
		shape(self,"b85a34",Vector3(0,y,-5.99),Vector3(.43,.023,.013))
	for x in [-.155,.155]:
		shape(self,"ac5040",Vector3(x,.84,-5.991),Vector3(.016,1.13,.012))
	var stamp = Label3D.new()
	stamp.text = "R\nI\nB"
	stamp.font_size = 78
	stamp.pixel_size = .00245
	stamp.outline_size = 0
	stamp.modulate = Color("ffcc8a")
	stamp.position = Vector3(0,.84,-5.975)
	add_child(stamp)
	for d in [-1,1]:
		for y in [2.81,3.95]:
			shape(self,"58372b",Vector3(d*1.02,y,-4.978),Vector3.ONE*.058,true)
		rod(self,"572522",Vector3(d*.11,2.51,-6.2),Vector3(d*.88,3.22,-5.18),.082)
		shape(self,"60241f",Vector3(0,.85+d*.64,-6.22),Vector3(.475,.07,.46))
	crown(Vector3(.74,3.78,-4.97))
	for i in 2:
		shape(self,["5b3227","e5c6a3"][i],Vector3(0,3.36,-4.97+.02*i),Vector3(.96-.12*i,.68-.12*i,.025))
	shape(self,"ec431a",rim+Vector3(0,0,-.56),Vector3(.18,.07,.4))
	var ring = MeshInstance3D.new()
	ring.mesh = PlaneMesh.new()
	ring.mesh.size = Vector2(.97,.97)
	ring.material_override = ShaderMaterial.new()
	ring.material_override.shader = preload("res://scripts/ink_rim.gdshader")
	add_child(ring)
	ring.position = rim
	add_child(net)
	net.position = rim
	for i in 12:
		for d in [-1,1]:
			var last = rim+Vector3(.37*cos(i*PI/6),0,.37*sin(i*PI/6))
			for j in 3:
				var a = (i+d*(j+1)*.5)*PI/6
				var radius = .37-.045*(j+1)
				var next = rim+Vector3(radius*cos(a),-.165*(j+1),radius*sin(a))
				rod(net,WHITE,last-rim,next-rim,.029).material_override.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
				last = next
	var ball = shape(self,"ee671d",Vector3.ZERO,Vector3.ONE*.36,true)
	ball.mesh.radial_segments = 36
	ball.mesh.rings = 20
	var leather = ShaderMaterial.new()
	leather.shader = Shader.new()
	leather.shader.code = """
shader_type spatial;
render_mode unshaded;
varying vec3 p;
void vertex(){ p=normalize(VERTEX); }
void fragment(){
	vec3 v=normalize(p);
	float line=min(abs(v.z),min(abs(v.x),abs(abs(v.x)-.47-.38*v.y*v.y)));
	float aa=clamp(fwidth(line)*.43,.008,.055);
	float seam=smoothstep(.052-aa,.052+aa,line);
	float key=dot(NORMAL,normalize(vec3(-.46,.72,.54)));
	vec3 leather=mix(vec3(.60,.155,.035),vec3(.955,.313,.035),smoothstep(.06,.12,key));
	leather=mix(leather,vec3(1.,.518,.072),smoothstep(.59,.65,key));
	if(key>.943)leather=vec3(1.,.793,.336);
	ALBEDO=mix(vec3(.054,.02,.025),leather,seam);
}
"""
	var edge = ShaderMaterial.new()
	edge.shader = preload("res://scripts/contour.gdshader")
	edge.set_shader_parameter("weight",.94)
	leather.next_pass = edge
	ball.material_override = leather
	ink_props()
	return ball

func ink_props():
	var border=ShaderMaterial.new()
	border.shader=preload("res://scripts/contour.gdshader")
	border.set_shader_parameter("weight",.58)
	var paints={}
	for prop in find_children("*","MeshInstance3D",true,false):
		if prop==locator or prop.get_parent()==net or not prop.material_override is StandardMaterial3D:continue
		if prop.mesh is BoxMesh and prop.scale.y<.025:continue
		var color=prop.material_override.albedo_color
		if not paints.has(color):
			var mat=ShaderMaterial.new()
			mat.shader=preload("res://scripts/comic_prop.gdshader")
			mat.set_shader_parameter("pigment",color)
			mat.next_pass=border
			paints[color]=mat
		prop.material_override=paints[color]

var skinned
func chimp(root, use_blender):
	if use_blender and ResourceLoader.exists("res://assets/characters/chimpanzee/number20.glb"):
		skinned = load("res://scripts/chimp_rig.gd").new()
		root.add_child(skinned)
		root.add_child(torso)
		for i in 2:
			for points in [legs,arms]:
				var target = Node3D.new()
				root.add_child(target)
				points.append([null,null,target])
		return
	prototype(root)

func prototype(root):
	root.add_child(torso)
	var p = torso
	var fur = "422a2a"
	var skin = "e5a16b"
	shape(p,"00c5ae",Vector3(0,.83,0),Vector3(.72,.91,.56),true)
	shape(p,DARK,Vector3(0,.51,0),Vector3(.75,.42,.61),true)
	shape(p,fur,Vector3(0,1.45,0),Vector3(.98,.93,.86),true)
	shape(p,skin,Vector3(0,1.35,.33),Vector3(.69,.45,.34),true)
	shape(p,DARK,Vector3(0,1.42,.49),Vector3(.18,.1,.06),true)
	shape(p,"00c5ae",Vector3(0,1.72,0),Vector3(.91,.16,.78),true)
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
	if skinned:
		parts[2].position = b
		return
	var axis = (b-a).normalized()
	var out = pole-axis*pole.dot(axis)
	var joint = (a+b)*.5+out.normalized()*sqrt(maxf(0,length*length-a.distance_squared_to(b)*.25))
	segment(parts[0],a,joint,parts[3])
	segment(parts[1],joint,b,parts[3]*.88)
	parts[2].position = b

var anchor_side := 0.
var anchor_phase := 0.
var gather := -1.
var stop_weight := 0.
var two_hands := false
var finger_flex := [0.,0.]
var driving_weight := 0.
var attack_pose := false
var wrong_foot := false
var shooting := false
var sweep := 0.
var travel := Vector3.ZERO
var shoulder_load := 0.
var scoop := 0.
var shot_side := 1.
var defending := false
var power_plant := false
var soaring := false
var foot_history := [Vector3.ZERO, Vector3.ZERO]
var shot_blend := 0.
var lean_body := 0.
var twist := 0.
var knee := 0.

# Each loop starts at ipsilateral heel strike. Hand keys describe outward
# reach, elevation and forward reach from the shoulder. Chest keys describe
# forward pitch, counter-rotation and roll over a full right-left stride.
const SKIP_HAND = [
	Vector3(.32,-.49,-.21), Vector3(.44,-.35,.11),
	Vector3(.28,-.13,.51), Vector3(.14,-.09,.63),
	Vector3(.24,-.22,.48), Vector3(.42,-.38,.31),
	Vector3(.51,-.42,.06), Vector3(.42,-.51,-.14)]
const BOUND_HAND = [
	Vector3(.16,-.37,-.43), Vector3(.24,-.5,.01),
	Vector3(.08,-.17,.59), Vector3(-.04,.12,.66),
	Vector3(.03,.07,.6), Vector3(.18,-.32,.34),
	Vector3(.19,-.47,-.09), Vector3(.16,-.41,-.38)]
const POWER_HAND = [
	Vector3(.34,-.44,-.03), Vector3(.39,-.43,.13),
	Vector3(.29,-.27,.46), Vector3(.18,-.12,.53),
	Vector3(.2,-.14,.52), Vector3(.29,-.21,.45),
	Vector3(.37,-.36,.26), Vector3(.38,-.47,.08)]
const SKIP_CHEST = [
	Vector3(.22,-.18,.09), Vector3(.29,-.04,.12),
	Vector3(.24,.18,.03), Vector3(.14,.25,-.05),
	Vector3(.17,.17,-.07), Vector3(.23,.06,-.11),
	Vector3(.19,-.11,-.06), Vector3(.16,-.22,.04)]
const BOUND_CHEST = [
	Vector3(.12,-.27,.035), Vector3(.19,-.09,.06),
	Vector3(.13,.18,.03), Vector3(.06,.31,-.02),
	Vector3(.12,.27,-.035), Vector3(.19,.09,-.06),
	Vector3(.13,-.18,-.03), Vector3(.06,-.31,.02)]
const POWER_CHEST = [
	Vector3(.24,-.09,.08), Vector3(.31,-.07,.15),
	Vector3(.28,.04,.11), Vector3(.21,.1,.01),
	Vector3(.24,.09,-.08), Vector3(.31,.07,-.15),
	Vector3(.28,-.04,-.11), Vector3(.21,-.1,-.01)]

func cycle_pose(keys: Array, phase: float) -> Vector3:
	var cursor = fposmod(phase,1.)*keys.size()
	var index = floori(cursor)
	var count = keys.size()
	return keys[index].cubic_interpolate(keys[(index+1)%count],keys[(index+count-1)%count],keys[(index+2)%count],cursor-index)

# Keep stance travel within the leg chain's reach at running speed.
var aerial_guard := false
var center_build := false
func step_length(speed,lateral):
	if aerial_guard: return lerpf(.55+.19*smoothstep(.1,6.4,speed),.38,lateral)
	if center_build: return lerpf(.49+.13*smoothstep(.1,5.2,speed),.31,lateral)
	return lerpf(lerpf(.51,.69,smoothstep(.1,5.5,speed)),.333,lateral)

func stance_fraction(speed,lateral):
	return lerpf(lerpf(.44,.241,smoothstep(1.8,7.6,speed)),lerpf(.266,.155,smoothstep(3.,7.6,speed)),lateral)

# Editable AnimationLibrary value tracks, sampled against the simulation clock.
# Angles in degrees around local XYZ. Guard hand offsets in centimetres.
# Ball contact and feet remain constrained by the rig after posing.
const PERFORMANCE = [
	preload("res://assets/characters/chimp_poses.tres"),
	preload("res://assets/characters/leopard_poses.tres"),
	preload("res://assets/characters/gorilla_poses.tres")
]
var chest_angles := Vector3.ZERO
var guard_offset := Vector3.ZERO

func sample_performance(blend:float):
	var game = get_parent()
	var clip:Animation
	var cursor := 0.
	var mirror := 1.
	if game and game.has_method("choose_shot"):
		var library:AnimationLibrary = PERFORMANCE[game.athlete]
		mirror = game.hand
		if game.dunk>=0.:
			clip = library.get_animation(&"dunk")
			cursor = maxf(0.,game.dunk-game.approach_time)
		elif game.athlete==0 and game.board_jump>=0.:
			clip = library.get_animation(&"contest")
			cursor = game.board_jump
			mirror = game.board_side
		elif game.athlete==0 and game.team!=null and game.team.enabled and game.team.receiver>=0:
			clip = library.get_animation(&"pass")
			cursor = game.team.flight
		elif game.athlete==0 and game.defense!=null and game.defense.active and game.defense.reach_lock>0.:
			clip = library.get_animation(&"reach")
			cursor = .68-game.defense.reach_lock
		elif game.athlete==0 and game.posting:
			clip = library.get_animation(&"backdown")
			cursor = fposmod(game.bounce/PI,1.)
		elif game.athlete==0 and game.trick in ["wrap","hesitate"]:
			clip = library.get_animation(game.trick)
			cursor = game.phase
		elif game.athlete==0 and game.finish.kind!="" and (game.launched or game.state==game.State.GATHER):
			clip = library.get_animation(&"euro" if game.finish.kind in ["Eurostep","Split Euro"] else &"scoop")
			cursor = clampf(game.charge/game.ideal*.76 if not game.launched else .76+.24*(1.-game.jump/.46),0.,1.)
		elif game.trick=="cross":
			clip = library.get_animation(&"cross")
			cursor = game.phase
		elif shooting or (game.jump>0. and not attack_pose and not game.post_shot):
			clip = library.get_animation(&"shot")
			cursor = minf(.65,.65*game.charge/game.ideal) if shooting else .65+.35*(1.-game.jump/.46)
	var angles:Vector3 = clip.value_track_interpolate(0,cursor) if clip else Vector3.ZERO
	var offset:Vector3 = clip.value_track_interpolate(1,cursor) if clip else Vector3.ZERO
	chest_angles = chest_angles.lerp(angles*Vector3(1,mirror,mirror)*(PI/180.),blend)
	guard_offset = guard_offset.lerp(offset*.01,blend)

func pose(dt,local_motion,stride,lean,dip,air,reach,hand,ball_local,control,follow,fade,drive):
	var speed = local_motion.length()
	var blend = 1.0 if dt==0 else 1-exp(-(27. if aerial_guard else (19. if center_build else 24.))*dt)
	sample_performance(blend)
	driving_weight = lerpf(driving_weight,1. if control and not shooting and not drive else 0.,blend)
	var run = minf(speed/6.5,1.)
	travel = travel.lerp(local_motion.normalized(),1.-exp(-20.*dt) if dt>0 else 1.)
	var lateral = absf(local_motion.normalized().x)
	var side = travel.x*run
	shot_blend = lerpf(shot_blend,float(shooting),blend)
	lean_body = lerpf(lean_body,lean+.34*side,blend)
	# Lead a change of hand with the shoulder and let the hips trail it.
	var load = clampf(ball_local.x,-.85,.85) if control and not shooting else 0.
	shoulder_load = lerpf(shoulder_load,load,1.-exp(-14.*dt) if dt>0. else 1.)
	var phase = stride/TAU
	var gait_weight = run*(1.-air)*(1.-shot_blend)
	var burst = smoothstep(4.8,7.6,speed)*(1.-air) if not center_build and not aerial_guard and not defending and not attack_pose and not shooting else 0.
	var chest_pose = cycle_pose(BOUND_CHEST if aerial_guard else (POWER_CHEST if center_build else SKIP_CHEST),phase)*gait_weight
	var hand_keys = BOUND_HAND if aerial_guard else (POWER_HAND if center_build else SKIP_HAND)
	twist = lerpf(twist,chest_angles.y+chest_pose.y+.26*lean_body-.19*hand*reach+.48*sweep+.18*shoulder_load,blend)
	var plant_load = sin(PI*clampf(gather,0.,1.))
	# Open the scoring shoulder on the rise, or square both shoulders over the base.
	if aerial_guard:
		torso.rotation.y = twist+.18*hand*plant_load-.29*hand*knee+.13*shot_blend
	elif center_build:
		torso.rotation.y = twist*.72+.12*hand*plant_load
	else:
		torso.rotation.y = twist
	knee = lerpf(knee,air if drive else 0.,blend)
	torso.rotation.z = lerpf(torso.rotation.z,-lean_body*.28+chest_pose.z+chest_angles.z,blend)
	# Load the hips in live possession, releasing the crouch as the feet accelerate.
	var set_weight = (1.-smoothstep(.05,.76,run))*(1.-air)*(1.-reach) if control and not shooting and not drive else 0.
	dip += set_weight*(.44 if center_build else (.3 if aerial_guard else .34))
	torso.rotation.x = lerpf(torso.rotation.x,-.33*air if fade else chest_angles.x+.05+.185*burst+set_weight*(.17 if center_build else .12)+.095*driving_weight+chest_pose.x*travel.z+.21*dip-.11*air,blend)
	torso.position.x = lean_body*(.148 if aerial_guard else (.101 if center_build else .135))
	var low_stance = clampf(driving_weight*(1.-run)*(1.-absf(lean_body)),0.,1.)
	torso.position.y = lerpf(torso.position.y,-.165*dip-.055*low_stance+.043*pow(sin(stride),2)*run+.012*sin(stride*.42)*run,blend)
	for i in 2:
		var d = i*2-1
		var pump = cycle_pose(hand_keys,phase+.5*i)
		# Feet sweep back during stance and recover above the court.
		var cycle = fposmod(stride/TAU+.5*i,1.)
		var stance = stance_fraction(speed,lateral)
		var flight = smoothstep(0.,1.,clampf((cycle-stance)/(1.-stance),0,1))
		var sweep = .5-cycle/stance if cycle<stance else flight-.5
		# The toe leaves as stance ends. A low flight phase lets the rear leg
		# recover without dragging its sole back across the floor.
		var swing_time = clampf((cycle-stance)/(1.-stance),0.,1.)
		var lift = .24*sin(PI*swing_time)+.76*pow(sin(PI*swing_time),3)
		var foot = Vector3(d*(.19+.07*dip+.045*absf(side)),.115+.235*lift*run,.075)
		foot += travel*sweep*step_length(speed,lateral)*smoothstep(0.,1.1,speed)
		if center_build:
			foot.x += .052*d*(1.-.54*run)
			foot.y -= .083*lift*run
			foot.x += .05*d*lift*run
		elif aerial_guard:
			foot.y += .115*lift*run
			foot.z -= .11*sin(TAU*swing_time)*lift*run*travel.z
		foot.y += .07*lift*burst*smoothstep(.4,.85,lift)
		var lead = float(hand*d>0 if not wrong_foot else hand*d<0)
		var tucked = Vector3(.21*d,.18+.13*lead,-.22+.41*lead)
		if attack_pose:
			tucked += Vector3(.045*d,.105*lead,.095*lead-.105*(1.-lead))
		tucked += Vector3(.05*d,.29*lead,.21*lead-.18*(1.-lead))*knee
		if power_plant:
			tucked = Vector3(.27*d,.245+.06*air,-.19-.12*air)
		elif soaring:
			tucked += Vector3(.035*d,.091*lead,.105*lead-.13*(1.-lead))
			if shooting: tucked.z += .16
		if fade:
			tucked.z += .28
		foot.x = d*clampf(d*foot.x+.067*lateral,.105,.51)
		foot.z = clampf(foot.z,-.48,.57)
		foot.z += .097*d*shot_side*shot_blend-.082*low_stance*d*hand
		if gather>=0.:
			var beat = gather*TAU+(PI if wrong_foot else 0.)
			var running_foot = foot
			foot.z = .075+.327*sin(beat)*d
			foot.x = d*(.215+.13*absf(sin(beat)))
			foot.y = .115+.24*maxf(0.,cos(beat)*d)*sin(PI*gather)
			foot = running_foot.lerp(foot,smoothstep(0.,.23,gather))
			foot = foot.lerp(Vector3(.285*d,.115,.075+.055*d),stop_weight)
		if aerial_guard and gather>=0.:
			foot.z += .094*d*plant_load
		if power_plant and gather>=0.:
			foot = foot.lerp(Vector3(.29*d,.115,.065),smoothstep(.0,.38,gather))
		if anchor_side!=0:
			if d==anchor_side:
				foot = Vector3(d*.24,.115,0)
			else:
				foot.y += .19*sin(PI*anchor_phase)
				foot.z += .17*sin(PI*anchor_phase)
		foot = foot.lerp(tucked,smoothstep(0.,1.,air))
		# Damp sudden changes between sprint, pivot and gather targets.
		if dt>0. and foot_history[i]!=Vector3.ZERO:
			var previous = foot_history[i]
			var delta = foot-previous
			var step = delta.limit_length((11.8 if gather<0. else 8.6)*dt)
			foot = previous+step
			if air<.01 and foot.y<.116:
				foot.y = .115
		foot_history[i] = foot
		bend(legs[i],torso.transform*Vector3(d*.154,.766,0),foot,Vector3(.28*d,0,1),.369)
		legs[i][2].rotation.x = .43*smoothstep(.115,.35,foot.y)*run+.54*air*(1.-lead)
		legs[i][2].rotation.y = lerp_angle(legs[i][2].rotation.y,d*.09+side*.25+lean_body*.08,blend)
		var shoulder = torso.transform*Vector3(.332*d,1.222,0)
		var rest_arm = Vector3(d*(.28+.22*dip),-.742,.21)
		var target = shoulder+rest_arm.lerp(Vector3(pump.x*d,pump.y,pump.z),gait_weight)
		# The free arm shields the drive, then opens for balance in the air.
		if control and not shooting:
			target += Vector3(d*.09*absf(lean_body),.16*dip,.04*run)
			var shield = smoothstep(.15,.73,-d*shoulder_load)*(1.-reach)
			target += Vector3(.06*d,.18,.12)*shield*(1.-.68*run)
		if center_build:
			target += Vector3(.092*d,.105,.084)
		elif aerial_guard:
			target += Vector3(.045*d,.04*run,0.)
		if defending and not control:
			target = target.lerp(Vector3(.87*d,1.17+.12*run,.33),1.-follow)
			if not aerial_guard and not center_build and d>0.:
				target += guard_offset*(1.-follow)
		if not control and not defending and two_hands and follow==0.:
			target = Vector3(.22*d,1.22,.86)+guard_offset*Vector3(d,1.,1.)
		if soaring and control and hand*d<0:
			target = target.lerp(Vector3(.92*d,1.26,-.13),air*.86)
		if attack_pose:
			target = target.lerp(Vector3(.84*d,1.02,.07),knee)
		target += guard_offset*Vector3(d,1,1)
		var weight = clampf((1.+hand*d)*.5,0,1)
		var contact = maxf(weight,reach)*smoothstep(.39,.91,ball_local.y) if control else 0.
		var curl = lerpf(.08,-.24,weight) if control else .16
		curl = lerpf(curl,.42 if shooting or two_hands else .31,contact)
		finger_flex[i] = lerpf(finger_flex[i],lerpf(curl,-.32,follow*weight),blend)
		if control:
			var grip = ball_local+Vector3(.102*d,.184,-.035).lerp(Vector3(.21*d,-.027,-.035),reach)
			if two_hands:
				grip = ball_local+Vector3(.184*d,-.048,-.065)
			elif shooting:
				grip = ball_local+(Vector3(.038*d,-.135,-.042) if d==shot_side else Vector3(.164*d,.006,0))
			elif drive and ball_local.y>1.36:
				grip = ball_local+Vector3(.061*d,-.18,-.06)
			if scoop>0.:
				grip = grip.lerp(ball_local+Vector3(.05*d,-.192,-.072),scoop*weight)
			grip.y = maxf(grip.y,.57-.17*dip)
			target = target.lerp(grip,maxf(weight,reach))
		if follow>0:
			var extension = Vector3(.21*d,1.97,.46) if d*hand>0 else Vector3(.4*d,1.65,.54)
			if aerial_guard and not drive:
				extension = Vector3(.16*d,2.16,.35) if weight>.5 else Vector3(.64*d,1.41,.25)
			if center_build and not drive:
				extension = Vector3(.3*d,2.13,.46) if weight>.5 else Vector3(.42*d,1.95,.49)
			if two_hands:
				extension = Vector3(.235*d,1.97,.5)
			elif drive and d*hand<0:
				extension = Vector3(.65*d,.93,.26)
			target = target.lerp(extension,follow)
		arms[i][2].rotation.x = lerpf(arms[i][2].rotation.x,(-1.25*follow-.53*weight if control else -1.35*follow*weight),blend)
		arms[i][2].rotation.z = lerpf(arms[i][2].rotation.z,(-.42+1.38*scoop)*d*weight,blend)
		var tracking = 0.
		if control:
			tracking = maxf(weight,reach)*smoothstep(.42,.84,ball_local.y)
		var prev = arms[i][2].position
		var palm = prev.lerp(target,lerpf(blend,1.,tracking))
		if dt>0.:
			palm = prev+(palm-prev).limit_length(13.*dt)
		if control:
			var gap = palm-ball_local
			if gap.length_squared()<.21*.21:
				palm = ball_local+.21*(gap.normalized() if gap.length()>.001 else Vector3.UP)
		palm = shoulder+(palm-shoulder).limit_length(1.055)
		if control and palm.distance_to(ball_local)<.203:
			# Re-seat an overextended palm on the near hemisphere of the ball.
			var radial = (palm-ball_local).normalized()
			var inside = (shoulder-ball_local).normalized()
			palm = ball_local+.208*(radial+inside*.48).normalized()
		bend(arms[i],shoulder,palm,Vector3(.42*d,-.7,-.48),.51)
	if skinned:
		skinned.frame_time = dt
		skinned.drive(self)
