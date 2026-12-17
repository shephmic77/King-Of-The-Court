extends Sprite3D
# Head angles clockwise across the atlas. Never reflect a view.
var sector := -1
func _ready():
	texture = preload("res://assets/characters/turn.png")
	hframes = 4
	vframes = 2
	pixel_size = (.575 if get_parent().cutout else .53) / (texture.get_height()*.5)
	texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	alpha_cut = SpriteBase3D.ALPHA_CUT_DISCARD
	alpha_scissor_threshold = .48
	cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	shaded = false
	modulate = Color(.96,.925,.91)
func _process(_dt):
	var camera = get_viewport().get_camera_3d()
	if not camera: return
	var rig = get_parent()
	var head = rig.skeleton.get_bone_global_pose(rig.ids.Head)
	var look = rig.global_basis.orthonormalized()*head.basis*rig.rest.Head.basis.inverse()
	var forward = look.z
	var view = camera.global_basis
	var angle = atan2(forward.dot(view.x),forward.dot(view.z))
	# Deadband around each boundary avoids chatter as the head bobs.
	if sector<0 or absf(angle_difference(sector*PI/4.,angle))>PI*.145:
		sector=posmod(roundi(angle*4./PI),8)
		frame=sector
	var roll=clampf(-look.y.dot(view.x),-.35,.35)
	global_basis=view*Basis(Vector3.BACK,roll)
	global_position=rig.to_global(head.origin)+look*Vector3(0,.157 if rig.cutout else .202,.061)+view.z*.113
