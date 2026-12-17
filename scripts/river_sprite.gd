extends Sprite3D

# One entire illustration per frame. The transparent margin under each sole
# is two source pixels. Rows run from rear through profile to front.
const SHEETS=[
	preload("res://assets/characters/ink_stance.png"),
	preload("res://assets/characters/ink_stride.png"),
	preload("res://assets/characters/ink_finish.png"),
	preload("res://assets/characters/ink_left.png"),
	preload("res://assets/characters/ink_beat.png")]
const CELLS=[
	Rect2(12,17,293,283),Rect2(362,34,241,267),Rect2(694,10,206,291),Rect2(1010,12,219,289),
	Rect2(18,326,277,278),Rect2(369,348,230,261),Rect2(681,319,230,290),Rect2(1000,326,240,278),
	Rect2(29,633,282,285),Rect2(354,652,230,268),Rect2(646,629,267,287),Rect2(978,632,271,282),
	Rect2(22,951,295,288),Rect2(342,963,258,279),Rect2(659,947,258,294),Rect2(979,951,270,291),
	Rect2(23,11,264,300),Rect2(340,18,261,298),Rect2(663,8,256,296),Rect2(990,9,245,305),
	Rect2(40,322,249,290),Rect2(368,331,257,283),Rect2(678,320,262,273),Rect2(989,321,265,289),
	Rect2(24,625,285,289),Rect2(336,629,278,292),Rect2(668,623,268,294),Rect2(957,628,297,286),
	Rect2(26,937,287,301),Rect2(329,939,293,300),Rect2(649,935,289,297),Rect2(976,937,277,302),
	Rect2(66,61,199,246),Rect2(409,7,134,299),Rect2(671,3,196,303),Rect2(980,93,244,215),
	Rect2(62,373,190,232),Rect2(408,317,125,282),Rect2(665,314,211,287),Rect2(976,405,254,202),
	Rect2(76,673,178,235),Rect2(397,611,139,289),Rect2(665,603,205,306),Rect2(985,704,243,206),
	Rect2(50,986,210,256),Rect2(396,914,142,312),Rect2(651,909,226,330),Rect2(956,1006,286,232),
	Rect2(13,20,307,292),Rect2(352,12,223,293),Rect2(659,12,221,297),Rect2(914,22,320,266),
	Rect2(12,333,303,274),Rect2(353,326,248,275),Rect2(646,321,243,278),Rect2(908,333,337,266),
	Rect2(10,630,297,276),Rect2(343,629,258,265),Rect2(642,625,247,276),Rect2(900,634,346,269),
	Rect2(61,909,214,331),Rect2(351,914,235,325),Rect2(646,939,233,296),Rect2(905,956,339,279),
	Rect2(8,17,285,284),Rect2(329,74,336,225),Rect2(682,21,210,280),Rect2(927,34,324,267),
	Rect2(15,319,288,287),Rect2(299,371,366,232),Rect2(688,326,191,278),Rect2(929,346,325,260),
	Rect2(9,625,263,282),Rect2(290,670,386,237),Rect2(688,634,206,273),Rect2(923,650,330,258),
	Rect2(15,933,289,293),Rect2(302,983,359,239),Rect2(670,938,214,284),Rect2(907,966,350,256)]
const VIEWS=[3,3,2,1,0,1,2,3]
var sector=-1
var step=0.
var last=Vector3.ZERO
var cel=-1

func _ready():
	centered=false
	region_enabled=true
	billboard=BaseMaterial3D.BILLBOARD_ENABLED
	alpha_cut=SpriteBase3D.ALPHA_CUT_DISCARD
	alpha_scissor_threshold=.46
	texture_filter=BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	shaded=false

func show_cel(sheet,row,column,mirror):
	# Never reflect lettering. Use the matching left-facing drawings.
	if mirror:
		if sheet==2:
			column=[2,0,1,3][column]
			row=3
		else:
			row=maxi(0,row-1)
			column=[0,0,1,3][column] if sheet==0 else [2,3,1,2][column]
		sheet=3
	cel=sheet*16+row*4+column
	var rect=CELLS[cel]
	texture=SHEETS[sheet]
	region_rect=rect
	flip_h=false
	offset=Vector2(-rect.size.x*.5,-2)
	# Keep the player's size stable across sheets with different crops.
	var height=1.94
	if sheet==0 and column==1:height=1.81
	if sheet==2:height=[1.91,2.36,2.44,1.71][column]
	if sheet==3 and row==3:height=[2.36,2.44,1.91,1.71][column]
	if sheet==4:height=[2.07,1.53,1.72,1.76][column]
	pixel_size=height/(rect.size.y-4.)

func sync(g,dt):
	var p=g.player.position
	var delta=Vector2(p.x-last.x,p.z-last.z).length()
	last=p
	if dt==0. or delta>1.:step=0.
	else:step=fposmod(step+delta/2.65,1.)
	var yaw=g.player.rotation.y
	if sector<0 or absf(angle_difference(sector*PI/4.,yaw))>.47:
		sector=posmod(roundi(yaw*4./PI),8)
	var row=VIEWS[sector]
	var mirror=sector in [5,6,7]
	var h=g.ball.position.y-p.y
	var moving=delta>.001 and dt>0.
	if sector==0 or sector==4:mirror=g.hand<0.
	var angle=[3,3,1,1,0,2,2,3][sector]
	var t=g.dunk-g.approach_time
	if g.dunk>=0.:
		if t<.15:show_cel(4,angle,2,false)
		elif t<.29:show_cel(2,row,0,mirror)
		elif t<.74:show_cel(2,0,2,false)
		else:show_cel(4,angle,3,false)
	elif g.state==g.State.GATHER:
		var euro=g.finish.kind in ["Eurostep","Split Euro"]
		if euro and g.charge<.32:
			var off=(g.charge<.19)==(g.finish.kind=="Eurostep")
			show_cel(4,1 if off else 2,1,false)
		elif g.charge<.21:show_cel(4,angle,2,false)
		elif h<1.49 and p.y<.21:show_cel(2,row,0,mirror)
		else:show_cel(2,row,2 if g.finish.kind!="" else 1,mirror)
	elif g.launched and p.y>.04:show_cel(2,row,2 if g.finish.kind!="" else 1,mirror)
	elif g.fake>0.:show_cel(4,angle,0,false)
	elif g.trick=="hesitate" and g.phase<.56:show_cel(4,angle,0,false)
	elif g.trick in ["cross","double","scissor","inout","stepback","hesitate","stutter"]:
		var beat=fposmod(g.phase*2.,1.) if g.trick in ["double","stutter"] else g.phase
		if beat<.22:show_cel(4,angle,2,false)
		elif beat<.49:show_cel(4,1 if g.ball.position.x>=p.x else 2,1,false)
		elif beat<.72:show_cel(2,row,3,mirror)
		else:show_cel(4,angle,3,false)
	elif g.landing_time>.09:show_cel(4,angle,3,false)
	elif moving:
		var index=int(step*6.)
		if index==1 or index==4:show_cel(0,row,2 if index==1 else 3,mirror)
		else:show_cel(1,row,[0,0,1,2,2,3][index],mirror)
	else:show_cel(0,row,1 if h<.56 else 0,mirror)

# Palm centres in the original drawings, relative to the planted foot line.
# X is measured from the middle of the cel and Y from its bottom.
const PALMS=[
	Vector2(-111,112),Vector2(-95,57),Vector2(-80,133),Vector2(-82,162),
	Vector2(120,90),Vector2(90,58),Vector2(91,156),Vector2(98,161),
	Vector2(113,97),Vector2(94,61),Vector2(105,156),Vector2(110,171),
	Vector2(119,92),Vector2(102,66),Vector2(102,151),Vector2(106,160),
	Vector2(-99,125),Vector2(-99,94),Vector2(-94,121),Vector2(-97,147),
	Vector2(98,145),Vector2(93,106),Vector2(105,139),Vector2(101,141),
	Vector2(110,108),Vector2(92,120),Vector2(95,128),Vector2(113,126),
	Vector2(108,113),Vector2(96,127),Vector2(99,131),Vector2(111,131),
	Vector2(49,184),Vector2(1,272),Vector2(75,283),Vector2(94,34),
	Vector2(65,145),Vector2(30,256),Vector2(84,267),Vector2(100,34),
	Vector2(66,138),Vector2(32,264),Vector2(74,284),Vector2(91,25),
	Vector2(61,153),Vector2(33,281),Vector2(80,303),Vector2(110,22),
	Vector2(-121,95),Vector2(-85,167),Vector2(-92,169),Vector2(-130,105),
	Vector2(-113,87),Vector2(-87,161),Vector2(-90,168),Vector2(-137,110),
	Vector2(-117,88),Vector2(-86,157),Vector2(-89,172),Vector2(-135,108),
	Vector2(-52,290),Vector2(-93,289),Vector2(-55,166),Vector2(-137,62),
	Vector2(-106,170),Vector2(134,36),Vector2(0,78),Vector2(-135,88),
	Vector2(112,183),Vector2(143,34),Vector2(73,137),Vector2(134,85),
	Vector2(-99,186),Vector2(-153,31),Vector2(-72,139),Vector2(-144,87),
	Vector2(108,192),Vector2(142,38),Vector2(0,94),Vector2(137,75)]
var leather:MeshInstance3D
var release_offset=Vector3.ZERO
var contact=Vector3.ZERO

var was_gather=false
func align_ball(g):
	var cam=g.art.camera.global_basis
	var p=g.player.position
	var original=g.ball.position
	var palm=cam.x*PALMS[cel].x*pixel_size+cam.y*PALMS[cel].y*pixel_size
	var t=g.dunk-g.approach_time
	position=Vector3.ZERO
	if g.dunk>=0. and t>.29 and t<.74:
		# Move the entire airborne drawing onto the front lip, then let go.
		var lip=g.RIM+Vector3(.13,0,.35)
		var hold=smoothstep(.29,.516,t)*(1.-smoothstep(.61,.74,t))
		global_position=p.lerp(lip-palm,hold)
	contact=global_position+palm
	var target=original
	if was_gather and g.state==g.State.FLIGHT:release_offset=leather.position-original
	was_gather=g.state==g.State.GATHER
	if g.dunk>=0.:
		if t<.435:
			target=original.lerp(contact+cam.z*.14,smoothstep(.0,.12,g.dunk)*(1.-smoothstep(.32,.435,t)))
	elif g.state==g.State.GATHER:
		var grip=contact+cam.z*.14+cam.y*(.09 if g.charge>.42 else .015)
		target=original.lerp(grip,smoothstep(.0,.105,g.charge))
	elif g.state==g.State.DRIBBLE:
		var strength=smoothstep(.33,.85,original.y)
		# Bounce on the visible side of the planted feet, including on a camera-away drive.
		var bounce=original
		bounce.z=maxf(bounce.z,p.z+.34)
		bounce.x=lerpf(bounce.x,contact.x,.65 if g.trick=="" else .14)
		target=bounce.lerp(contact-cam.y*.145+cam.z*.11,strength)
	elif g.age<.105:
		target+=release_offset*(1.-smoothstep(0.,.105,g.age))
	if g.state==g.State.GATHER:release_offset=target-original
	elif g.state==g.State.DRIBBLE:release_offset=Vector3.ZERO
	target.y=maxf(g.RADIUS,target.y)
	if g.state<=g.State.GATHER and g.dunk<0.:
		target.x=clampf(target.x,-9.39,9.39)
		target.z=clampf(target.z,-5.43,7.89)
	leather.position=target
	leather.basis=cam.scaled(Vector3.ONE*.40)
	leather.material_override.set_shader_parameter("spin",atan2(g.ball.basis.y.z,g.ball.basis.y.y))
	g.shadow.position=Vector3(target.x,.04,target.z)
