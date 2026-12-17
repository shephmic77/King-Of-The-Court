extends Node3D
# Flat, independently drawn pieces. The skeleton supplies control points only.
# A Sprite3D is a single 2D image in the court depth buffer, so a live ball,
# another player or the rim can move in front of a piece without a duplicate.
const KIT=preload("res://assets/characters/kit.png")
const CROPS=[
	Rect2(38,22,241,282),Rect2(348,20,244,285),Rect2(700,15,174,294),Rect2(969,16,248,288),
	Rect2(14,352,297,254),Rect2(375,345,185,265),Rect2(693,322,190,301),Rect2(1016,322,155,300),
	Rect2(42,643,227,293),Rect2(338,643,265,293),Rect2(676,634,214,303),Rect2(1026,630,149,309),
	Rect2(59,956,197,287),Rect2(324,963,279,273),Rect2(625,975,320,241),Rect2(1003,962,194,274)]
var parts={}
var rig
var view:Basis
var sector=-1
var eye:Vector3
var plane:float

# Project both ends onto one plane before measuring. A foreshortened arm
# must still terminate at the projected wrist, even near a sideline.
func flatten(point:Vector3):
	var ray=point-eye
	return eye+ray*plane/maxf(.01,-ray.dot(view.z))
func _ready():
	rig=get_parent()
	for name_ in ["neck","top","shorts","thighL","thighR","calfL","calfR","shoeL","shoeR","upperL","upperR","lowerL","lowerR","palmL","palmR"]:
		var piece=Sprite3D.new()
		piece.name=name_
		piece.texture=KIT
		piece.region_enabled=true
		piece.pixel_size=1.
		piece.shaded=false
		piece.alpha_cut=SpriteBase3D.ALPHA_CUT_DISCARD
		piece.alpha_scissor_threshold=.44
		piece.texture_filter=BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
		piece.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		piece.physics_interpolation_mode=Node.PHYSICS_INTERPOLATION_MODE_OFF
		add_child(piece)
		parts[name_]=piece

func anchor(key):
	return rig.to_global(rig.skeleton.get_bone_global_pose(rig.ids[key]).origin)

func project(v:Vector3)->Vector2:
	return Vector2(view.x.dot(v),-view.y.dot(v))

func card(key,index,center,width,height,rotation,mirror,depth):
	var part=parts[key]
	var rect=CROPS[index]
	part.region_rect=rect
	part.flip_h=mirror
	var pushed:Vector3
	var ratio=1.-depth/maxf(.01,(eye-center).dot(view.z))
	pushed=eye+(center-eye)*ratio
	part.global_transform=Transform3D(view*Basis(Vector3.BACK,rotation)*Basis.from_scale(Vector3(ratio*width/rect.size.x,ratio*height/rect.size.y,1.)),pushed)

func link(key,index,a,b,width,overlap,mirror,depth,tilt=0.):
	var middle=(a+b)*.5
	plane=(eye-middle).dot(view.z)
	a=flatten(a)
	b=flatten(b)
	var line=project(b-a)
	var angle=atan2(line.x,line.y) if line.length()>.025 else 0.
	card(key,index,(a+b)*.5,width,maxf(line.length()+overlap,width*.91),angle+tilt,mirror,depth)

func _process(_dt):
	var camera=get_viewport().get_camera_3d()
	if not camera:return
	view=camera.global_basis.orthonormalized()
	eye=camera.global_position
	var torso=rig.global_basis*rig.skeleton.get_bone_global_pose(rig.ids.Chest).basis
	var angle=atan2(torso.z.dot(view.x),torso.z.dot(view.z))
	if sector<0 or absf(angle_difference(sector*PI/4.,angle))>.145*PI:
		sector=posmod(roundi(angle*4/PI),8)
	var profile=absf(sin(angle))
	var hips=anchor("Pelvis")
	var neck=anchor("Head")
	var mid=(hips+neck)*.5
	var crown=neck+torso*Vector3(0,.175,.055)
	link("neck",10,neck-torso.y*.108,crown,.277,.087,false,-.035)
	parts.neck.modulate=Color(.67,.58,.56)
	var top=[0,1,2,3,3,3,2,0][sector]
	var chest_line=project(neck-hips)
	var tilt=-atan2(chest_line.x,-chest_line.y)
	card("top",top,mid,.64-.14*profile,maxf(.55,chest_line.length()+.112),tilt,sector==6,.032)
	var shorts=5 if sector==2 or sector==6 else 4
	card("shorts",shorts,hips+Vector3.DOWN*.098,.68-.16*profile,.424,tilt*.25,sector==6,.014)
	for side in ["L","R"]:
		var d=1. if side=="L" else -1.
		var outward=d*torso.x.dot(view.x)
		var near=d*torso.x.dot(view.z)
		var thigh=anchor("Thigh_"+side)
		var knee=anchor("Shin_"+side)
		var ankle=anchor("Shoe_"+side)
		var shoulder=anchor("Arm_"+side)
		var elbow=anchor("Forearm_"+side)
		var wrist=anchor("Hand_"+side)
		var toes=rig.global_basis*rig.skeleton.get_bone_global_pose(rig.ids["Shoe_"+side]).basis.z
		var shoe_angle=atan2(toes.dot(view.x),toes.dot(view.z))
		var shoe_index=[12,13,14,14,15,14,14,13][posmod(roundi(shoe_angle*4/PI),8)]
		var shoe_width=.245+.164*absf(sin(shoe_angle))
		link("thigh"+side,10,thigh,knee,.296,.213,outward<0,-.08)
		var pitch=clampf(toes.y,-.8,.8)*signf(sin(shoe_angle))
		# Position the drawn sole against the projected contact patch.
		var sole=ankle+toes*.06-Vector3.UP*.111
		var lift=maxf(0.,ankle.y-.111)
		pitch*=smoothstep(.012,.12,lift)
		sole.y=maxf(.005,lift)
		var half_height=.126
		var extent=half_height*cos(pitch)+.43*shoe_width*absf(sin(pitch))
		var shoe_center=sole+view.y*extent
		var cuff=shoe_center+view.y*.043-view.x*toes.dot(view.x)*.058
		link("calf"+side,11,knee,cuff,.222,.124,outward<0,-.042)
		# Keep the boot in front of its own shin through a high knee.
		var boot_depth=maxf(.04,view.z.dot((knee+cuff)*.5-shoe_center)+.012)
		card("shoe"+side,shoe_index,shoe_center,shoe_width,half_height*2.,pitch,shoe_angle<0,boot_depth)
		var edge=.085 if near>-.18 else -.095
		link("upper"+side,6,shoulder,elbow,.304,.243,outward>0,edge,.046*signf(outward))
		link("lower"+side,7,elbow,wrist,.243,.203,outward>0,edge*.56)
		var destination=rig.to_global(rig.palm_centers[1 if side=="L" else 0])
		var direction=destination-wrist
		if direction.length_squared()<.0001: direction=wrist-elbow
		var tip=wrist+direction.normalized()*.175
		var palm=project(tip-wrist)
		card("palm"+side,8 if rig.hand_curve[1 if side=="L" else 0]>.02 else 9,wrist.lerp(tip,.53),.218,.254,atan2(palm.x,palm.y),outward>0,.052)
