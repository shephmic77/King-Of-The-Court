extends Sprite3D

# One entire illustration per frame. The transparent margin under each sole
# is two source pixels. Rows run from rear through profile to front.
const SHEETS=[
	preload("res://assets/characters/ink_stance.png"),
	preload("res://assets/characters/ink_stride.png"),
	preload("res://assets/characters/ink_finish.png"),
	preload("res://assets/characters/ink_left.png")]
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
	Rect2(61,909,214,331),Rect2(351,914,235,325),Rect2(646,939,233,296),Rect2(905,956,339,279)]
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
	if g.dunk>=0. or g.state==g.State.GATHER or (g.launched and p.y>.04):
		var extend=2 if g.dunk>=0. or g.style=="Driving layup" else 1
		show_cel(2,row,extend if h>1.52 or p.y>.25 else 0,mirror)
	elif g.fake>0.:
		show_cel(2,row,0,mirror)
	elif g.trick in ["cross","double","scissor","wrap","inout"] and g.phase>.19 and g.phase<.8:
		show_cel(2,row,3,mirror)
	elif moving:
		var index=int(step*6.)
		if index==1 or index==4:show_cel(0,row,2 if index==1 else 3,mirror)
		else:show_cel(1,row,[0,0,1,2,2,3][index],mirror)
	else:
		show_cel(0,row,1 if h<.56 else 0,mirror)