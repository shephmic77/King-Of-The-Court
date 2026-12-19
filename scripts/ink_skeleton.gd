extends Skeleton3D
# Project court anchors onto the plane of the feet. Bones use camera-space metres.
const KIT=preload("res://assets/characters/kit.png")
const HEAD=preload("res://assets/characters/turn.png")
const CUT=preload("res://scripts/chimp_cutout.gd").CROPS
var pieces=[]
var joint=[]
var parent_ids=[]
var last=Vector3.ZERO
var planted=[Vector3.ZERO,Vector3.ZERO]
var feet=[Vector3.ZERO,Vector3.ZERO]
var launch=[Vector3.ZERO,Vector3.ZERO]
var beat=0.
var yaw=0.
var lean=0.
var crouch=0.
var age=0.
var hands=[Vector2.ZERO,Vector2.ZERO]
var view=0
var control=1
var follow=0.
var drive=0.
var handle_weight=0.
var forced_step=[false,false]
var old_speed=Vector3.ZERO
var foot_lock=[false,false]
var ready_pose=false
var camera_basis:Basis
var pivot:Vector3
var eye:Vector3


var switched=false
var brace=0.
var reach_up=0.
var plant_load=0.
var weight_shift=0.
var twist=0.
var look=0.
var compression=0.
var shoulder_roll=0.
var jersey=ShaderMaterial.new()
var torso_view=0

# Control is handed off by swapping actor positions in Scrimmage. Keep
# the motion with the athlete, including its world-space support points.
func exchange_state(other):
	for property in ["last","planted","feet","launch","beat","yaw","lean","crouch","age","hands","view","control","follow","drive","old_speed","foot_lock","ready_pose","brace","reach_up","plant_load","weight_shift","twist","look","compression","shoulder_roll","torso_view","handle_weight","forced_step"]:
		var value=get(property)
		set(property,other.get(property))
		other.set(property,value)
	switched=true
	other.switched=true

func bone(label,parent):
	var id=add_bone(label)
	if parent>=0:set_bone_parent(id,parent)
	parent_ids.append(parent)
	joint.append(Transform3D.IDENTITY)
	var sprite=Sprite3D.new()
	sprite.region_enabled=true
	sprite.pixel_size=1.
	sprite.shaded=false
	sprite.alpha_cut=SpriteBase3D.ALPHA_CUT_DISCARD
	sprite.alpha_scissor_threshold=.43
	sprite.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	sprite.texture_filter=BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	add_child(sprite)
	pieces.append(sprite)

func _ready():
	bone("Hips",-1)
	bone("Chest",0)
	bone("Head",1)
	for side in ["Left","Right"]:
		var n=pieces.size()
		bone(side+"Thigh",0)
		bone(side+"Calf",n)
		bone(side+"Foot",n+1)
		bone(side+"UpperArm",1)
		bone(side+"Forearm",n+3)
		bone(side+"Hand",n+4)
	# A curved panel runs from the belt through the rib cage to the collar.
	# Keep the chest joint as the arm parent, without a rigid shirt card.
	pieces[1].visible=false
	var cloth=MeshInstance3D.new()
	cloth.mesh=QuadMesh.new()
	cloth.mesh.subdivide_width=6
	cloth.mesh.subdivide_depth=14
	cloth.extra_cull_margin=3.
	cloth.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	jersey.shader=preload("res://scripts/ink_jersey.gdshader")
	jersey.set_shader_parameter("uniform_art",KIT)
	cloth.material_override=jersey
	add_child(cloth)

func drape(hips,ribs,neck,hip_angle,shoulder_angle,profile,color):
	var atlas=CUT[[0,1,2,3,3,3,2,0][torso_view]]
	var size=KIT.get_size()
	jersey.set_shader_parameter("region",Vector4(atlas.position.x/size.x,atlas.position.y/size.y,atlas.size.x/size.x,atlas.size.y/size.y))
	jersey.set_shader_parameter("mirror",torso_view==6)
	jersey.set_shader_parameter("tint",Vector3(color.r,color.g,color.b))
	jersey.set_shader_parameter("hem",hips-Vector2(0,.053))
	jersey.set_shader_parameter("ribs",ribs)
	jersey.set_shader_parameter("collar",neck+Vector2(0,.069))
	jersey.set_shader_parameter("belt_axis",Vector2.from_angle(hip_angle)*(.648-.105*profile))
	jersey.set_shader_parameter("shoulder_axis",Vector2.from_angle(shoulder_angle)*(.785-.194*profile))

func place(i,region,at:Vector2,angle,w,h,depth,mirror=false):
	var frame=Transform3D(Basis(Vector3.BACK,angle),Vector3(at.x,at.y,depth))
	var par=parent_ids[i]
	var local=joint[par].inverse()*frame if par>=0 else frame
	set_bone_pose_position(i,local.origin)
	set_bone_pose_rotation(i,local.basis.get_rotation_quaternion())
	joint[i]=frame
	var piece=pieces[i]
	piece.texture=HEAD if i==2 else KIT
	var rect=Rect2((region%4)*443.5,int(region/4)*443.5,443.5,443.5) if i==2 else CUT[region]
	piece.region_rect=rect
	piece.flip_h=mirror
	piece.scale=Vector3(w/rect.size.x,h/rect.size.y,1.)

func link(i,region,a,b,w,extra,z,flip):
	var line=b-a
	place(i,region,(a+b)*.5,atan2(line.x,-line.y),w,maxf(w*.96,line.length()+extra),z,flip)

func project(world):
	var ray=world-eye
	var distance=camera_basis.z.dot(ray)
	var flat=eye+ray*(camera_basis.z.dot(pivot-eye)/minf(-.01,distance))
	return Vector2(camera_basis.x.dot(flat-pivot),camera_basis.y.dot(flat-pivot))

func solve(knee_from,end,length_hint,bend):
	var delta=end-knee_from
	var mid=knee_from+delta*.5
	var lift=sqrt(maxf(.0001,length_hint*length_hint-.25*delta.length_squared()))
	return mid+Vector2(-delta.y,delta.x).normalized()*lift*bend

func animate(g,body,old,i,dt):
	var m=g.match_play
	var solo=m==null or not m.enabled
	var blue=i==5
	var attack=solo or m.phase==m.Phase.ATTACK
	var red=not solo and m.phase==m.Phase.DEFEND and i==m.carrier
	var has_ball=(blue and attack and (g.state<=g.State.GATHER or g.dunk>=0.)) or red
	var shot=has_ball and ((g.state==g.State.GATHER or g.dunk>=0.) if blue else (not m.clear_needed and m.timer>m.shoots_at-m.windup))
	var guarding=not solo and ((i in [0,1,5] and m.phase in [m.Phase.DEFEND,m.Phase.SWING]) or (i in [2,3,4] and m.phase in [m.Phase.ATTACK,m.Phase.PASS]))
	var p=body.position.slide(Vector3.UP)
	var snap=not ready_pose or last.distance_to(p)>1.25
	var rate=1. if snap else 1.-exp(-dt*16.)
	var v=g.velocity if blue else body.get_meta("speed")
	v=v.slide(Vector3.UP)
	var speed=v.length()
	var motion=smoothstep(.12,3.9,speed)
	var distance=p.distance_to(last) if not snap else 0.
	age+=dt
	beat=fposmod(beat+distance/clampf(1.65+speed*.23,1.75,3.12),1.)
	var facing=body.rotation.y if blue else (PI if i<2 else 0.)
	if speed>.48:facing=atan2(v.x,v.z)
	if guarding or shot or (not has_ball and speed<.48):
		var point=g.ball.position if not shot else g.RIM
		if point.slide(Vector3.UP).distance_to(p)>.28:facing=atan2(point.x-p.x,point.z-p.z)
	yaw=facing if snap else rotate_toward(yaw,facing,dt*12.5)
	if snap or absf(angle_difference(view*PI/4.,yaw))>.51:view=posmod(roundi(yaw*4./PI),8)
	var brake=clampf((old_speed-v).length()*1.7,0.,1.)
	drive=lerpf(drive,motion,rate)
	lean=lerpf(lean,clampf(v.x*.042+(v.x-old_speed.x)*.12,-.29,.29),rate)
	var dip=.085*drive+.065*brake+(.105 if guarding else 0.)
	if has_ball and blue and g.trick!="":dip+=.115*sin(PI*clampf(g.phase,0.,1.))
	crouch=lerpf(crouch,dip,rate)
	var air=maxf(0.,body.position.y)
	if not blue:air=maxf(air,old.position.y)
	elif not attack:air=maxf(air,old.position.y)
	elif g.dunk<0.:air+=old.hop
	pivot=p+Vector3.UP*air
	camera_basis=g.art.camera.global_basis.orthonormalized()
	eye=g.art.camera.global_position
	global_transform=Transform3D(camera_basis,pivot)
	var set_pick=not solo and ((attack and m.screen==i and m.pick_ready) or (m.phase==m.Phase.DEFEND and m.picker==i and m.pick_set>=0. and m.timer-m.pick_set<.61))
	brace=lerpf(brace,float(set_pick),rate)
	var load=0.
	if shot:
		if blue:load=g.charge/maxf(.01,g.ideal) if g.dunk<0. else (g.dunk-g.approach_time)/.54
		else:load=1.-(m.shoots_at-m.timer)/m.windup
	plant_load=lerpf(plant_load,sin(PI*clampf(load*1.6,0.,1.)),rate)
	var ball=project(g.illustrated_guard.leather.position)
	if absf(ball.x)>.13:control=int(ball.x>0.)
	# A push starts at the loaded hip. The opposite shoulder follows, then
	# the eyes lead the exit. Drive compression from the live ball, not a cel.
	var support=-sin(beat*TAU+.17)*drive
	var swing=sin(beat*TAU-.56)*drive
	var profile=absf(sin(yaw))
	var live_handle=has_ball and not shot
	handle_weight=lerpf(handle_weight,float(live_handle),rate)
	var low=1.-smoothstep(.24,1.04,g.illustrated_guard.leather.position.y)
	var pocket=clampf(ball.x/.78,-1.,1.) if live_handle else 0.
	var load_side=clampf((v.x-old_speed.x)*1.35,-.46,.46)
	var cut=sin(TAU*g.phase) if blue and live_handle and g.trick!="" else 0.
	weight_shift=lerpf(weight_shift,.073*support-.081*pocket+.10*cut-.1*load_side,rate)
	compression=lerpf(compression,(.088*low if live_handle else 0.)+.09*plant_load+.06*brace,rate)
	var hip_roll=.105*support-.058*pocket
	twist=lerpf(twist,.23*swing+.24*pocket-.32*cut+.28*load_side,rate)
	shoulder_roll=lerpf(shoulder_roll,-.135*swing-.13*pocket*(.45+low)+.14*cut-.29*lean,rate)
	var chest_angle=yaw+twist
	if snap or absf(angle_difference(torso_view*PI/4.,chest_angle))>.60:
		torso_view=posmod(roundi(chest_angle*4./PI),8)
	var bounce=-.042*sin(TAU*beat*2.)*drive+.017*sin(age*3.6)-.53*compression
	var hips=Vector2(weight_shift,.89-crouch+bounce)
	var bow=lean*1.36+.132*pocket+.086*cut+.052*swing+.074*drive*sin(yaw)
	# Bend through the spine without stretching the chest on a hard lean.
	bow=.42*tanh(bow/.42)
	var span=.616-.045*drive-.032*float(guarding)-.72*compression+.072*follow
	var extension=sqrt(maxf(.405*.405,span*span-.7*bow*bow))
	var neck=hips+Vector2(bow,extension)
	var ribs=hips+Vector2(.18*bow-.068*pocket+.054*twist,extension*.49)
	var tilt=-atan2(bow,extension)
	var crown=Vector2(.123*sin(yaw)+.078*bow,.14-.037*drive-.024*compression)
	look=lerpf(look,tilt*.37-shoulder_roll*.28+.056*cut,1.-exp(-dt*12.))
	place(0,5 if view in [2,6] else 4,hips-Vector2(0,.068),hip_roll,.728-.135*profile,.457,.0,view==6)
	place(1,0,ribs,tilt,.7,.705,.022)
	drape(hips,ribs,neck,hip_roll,shoulder_roll,absf(sin(chest_angle)),old.modulate)
	place(2,view,neck+crown,look,.644,.644,.106)
	var release=not solo and m.phase in [m.Phase.PASS,m.Phase.SWING]
	var pass_from=release and ((blue and m.phase==m.Phase.PASS) or (not blue and m.phase==m.Phase.SWING and i==m.carrier))
	var receive=release and i==m.receiver
	var contest=air>.04 and not has_ball and (guarding or (not solo and m.phase==m.Phase.BOARD))
	reach_up=lerpf(reach_up,float(contest),rate)
	follow=lerpf(follow,smoothstep(.52,.95,load) if shot else 0.,1.-exp(-dt*(19. if shot else 7.)))
	for side in 2:
		var d=side*2.-1.
		var n=3+side*6
		var phase=fposmod(beat+side*.5,1.)
		var foot_base=p+Vector3.RIGHT*d*(.24+.1*float(guarding)+.095*brace-profile*.09)
		if phase>=.43 or speed<.32 or snap:forced_step[side]=false
		var lock=phase<.43 and speed>.32 and air<.05 and not forced_step[side]
		if snap:
			feet[side]=foot_base
			launch[side]=foot_base
			foot_lock[side]=false
		if lock and not foot_lock[side]:planted[side]=feet[side]
		if lock and planted[side].distance_to(foot_base)>.6:
			forced_step[side]=true
			lock=false
		if lock:
			feet[side]=planted[side]
		else:
			if foot_lock[side]:launch[side]=feet[side]
			var step_progress=clampf((phase-.43)/.57,0.,1.)
			var lead=v.normalized()*drive*clampf(.34+speed*.025,.34,.53)
			lead.z*=.74
			var next=launch[side].lerp(foot_base+lead,smoothstep(0.,1.,step_progress))
			if speed<.32 or air>.05 or forced_step[side]:next=foot_base+lead*.54
			feet[side]=feet[side].move_toward(next,dt*maxf(3.,speed*3.6))
			if feet[side].distance_to(foot_base)>.72:feet[side]=foot_base+(feet[side]-foot_base).limit_length(.72)
		foot_lock[side]=lock
		var lift=(.128+.074*profile)*drive*sin(PI*clampf((phase-.43)/.57,0.,1.))
		var sole=project(feet[side]+Vector3.UP*air)+Vector2(0,1)*(lift+air*.13*side)
		var ankle=sole+Vector2(0,1)*.14
		var thigh=hips+Vector2(d*(.17-profile*.06),-.065).rotated(hip_roll)
		var knee=solve(thigh,ankle,.394,lerpf(d*.8,sin(yaw),profile*.85))
		knee.y=maxf(knee.y,ankle.y+.073)
		knee.x+=.055*d*(1.-profile)
		var depth=-.056+.012*d
		link(n,10,thigh,knee,.342,.197,depth,d<0.)
		link(n+1,11,knee,ankle,.24,.144,depth+.012,d<0.)
		place(n+2,[12,13,14,14,15,14,14,13][view],sole+Vector2(.055*sin(yaw),.124),-.33*lift*sin(yaw),.338+.153*profile,.284,depth+.025,sin(yaw)<-.1)
		var shoulder=neck+Vector2(d*(.272-.105*absf(sin(chest_angle))),-.105).rotated(shoulder_roll)
		shoulder.x-=bow*.19
		var pump=sin(TAU*phase+.33)*drive
		var palm=shoulder+Vector2(d*(.26+.14*float(guarding))+.32*pump,-.63+.224*drive*cos(TAU*phase))
		# The free hand protects space across the body instead of pumping through the ball.
		var shield=shoulder+Vector2(d*(.38+.11*low)+.12*pump,-.39+.127*pump-.095*low)
		palm=palm.lerp(shield,handle_weight)
		palm=palm.lerp(neck+Vector2(d*.09,-.49),brace)
		if has_ball and (side==control or shot and ball.y<1.56 and absf(ball.x)<.42):
			palm=ball+Vector2(.106*d if shot else .018*d,-.13 if shot else .174)
			if not shot:palm.y=lerpf(maxf(.55,palm.y),palm.y,smoothstep(.36,.77,g.illustrated_guard.leather.position.y))
		elif receive or pass_from:
			palm=shoulder+(ball-shoulder).limit_length(.68)+Vector2(.1*d,0.)
		else:
			var raise_hand=maxf(reach_up,follow if side==control else follow*.32)
			palm=palm.lerp(shoulder+Vector2(.15*d,.858),raise_hand)
		var on_ball=has_ball and side==control
		if blue and on_ball and g.dunk>=0. and g.dunk-g.approach_time>=.47:
			var hook=project(g.RIM+Vector3(-.13,0,.35))
			palm=hook.lerp(shoulder+Vector2(.27*d,-.53),smoothstep(.61,.85,g.dunk-g.approach_time))
		if on_ball:shoulder+=(palm-shoulder-(palm-shoulder).limit_length(.95)).limit_length(.14)
		var delta=(palm-shoulder).limit_length(1.06 if on_ball else .982)
		palm=shoulder+delta
		var contact_weight=0.
		if on_ball:
			contact_weight=1. if shot else smoothstep(.33,.8,g.illustrated_guard.leather.position.y)
		var hand_blend=lerpf(1.-exp(-dt*26.),1.,contact_weight)
		hands[side]=palm if snap else hands[side].lerp(palm,hand_blend)
		var wrist=hands[side]-delta.normalized()*.088
		var elbow=solve(shoulder,wrist,.422,d*.59)
		if delta.y<.05:elbow.y=minf(elbow.y,shoulder.y-.115)
		var near=sin(chest_angle)*d<.36
		var z=.047 if near else -.105
		if has_ball and side==control:z=.085
		link(n+3,6,shoulder,elbow,.356,.268,z,d>0.)
		link(n+4,7,elbow,wrist,.288,.216,z+.011,d>0.)
		place(n+5,8 if has_ball else 9,hands[side],atan2(delta.x,-delta.y),.281,.303,z+.026,d>0.)
	if blue and has_ball and g.dunk<0.:
		var gap=hands[control]-ball
		old.contact=g.illustrated_guard.leather.position+camera_basis.x*gap.x+camera_basis.y*gap.y
	for k in pieces.size():
		var piece=pieces[k]
		var pose=get_bone_global_pose(k)
		# Move the lower leg toward the lens without shifting its projection.
		var offset=pose.origin
		var size=piece.scale
		if k in [4,5,10,11]:
			var local_eye=camera_basis.transposed()*(eye-pivot)
			var ratio=1.-maxf(.0,.20-offset.y)/maxf(1.,local_eye.z)*2.
			offset=local_eye.lerp(offset,ratio)
			size*=ratio
		piece.transform=Transform3D(pose.basis.scaled_local(size),offset)
		piece.modulate=old.modulate
	if snap or switched:reset_physics_interpolation()
	switched=false
	ready_pose=true
	old_speed=v
	last=p
