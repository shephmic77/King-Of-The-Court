extends Sprite3D

# One entire illustration per frame. The transparent margin under each sole
# is two source pixels. Rows run from rear through profile to front.
const SHEETS=[
	preload("res://assets/characters/ink_stance.png"),
	preload("res://assets/characters/ink_stride.png"),
	preload("res://assets/characters/ink_finish.png"),
	preload("res://assets/characters/ink_left.png"),
	preload("res://assets/characters/ink_beat.png"),
	preload("res://assets/characters/ink_flow.png"),
	preload("res://assets/characters/ink_lift.png"),
	preload("res://assets/characters/ink_east.png"),
	preload("res://assets/characters/ink_west.png"),
	preload("res://assets/characters/ink_passage.png"),
	preload("res://assets/characters/ink_push.png"),
	preload("res://assets/characters/ink_brake.png"),
	preload("res://assets/characters/ink_cut.png"),
	preload("res://assets/characters/ink_team.png"),
	preload("res://assets/characters/ink_run.png"),
	preload("res://assets/characters/ink_shot.png")]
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
	Rect2(15,933,289,293),Rect2(302,983,359,239),Rect2(670,938,214,284),Rect2(907,966,350,256),
	Rect2(12,6,224,246),
	Rect2(270,31,233,220),
	Rect2(499,57,263,195),
	Rect2(772,15,209,237),
	Rect2(1018,9,211,244),
	Rect2(20,255,224,246),
	Rect2(255,277,236,224),
	Rect2(494,302,274,199),
	Rect2(768,256,214,245),
	Rect2(1023,255,218,246),
	Rect2(28,506,203,239),
	Rect2(272,511,226,234),
	Rect2(496,542,253,203),
	Rect2(753,502,244,231),
	Rect2(1004,528,243,217),
	Rect2(30,751,190,237),
	Rect2(254,764,263,224),
	Rect2(546,752,184,233),
	Rect2(761,750,236,234),
	Rect2(1036,752,169,239),
	Rect2(47,1010,175,240),
	Rect2(274,1006,178,241),
	Rect2(515,983,168,260),
	Rect2(755,984,181,258),
	Rect2(1003,1016,222,235),
	Rect2(12,13,275,285),
	Rect2(334,32,270,267),
	Rect2(658,23,240,275),
	Rect2(968,30,250,269),
	Rect2(13,338,261,276),
	Rect2(324,331,246,283),
	Rect2(644,310,240,305),
	Rect2(968,298,230,311),
	Rect2(30,621,247,312),
	Rect2(337,617,262,315),
	Rect2(664,623,244,299),
	Rect2(988,632,245,301),
	Rect2(28,945,269,288),
	Rect2(334,964,273,272),
	Rect2(636,973,286,264),
	Rect2(950,974,282,263),
	Rect2(39,13,204,236),
	Rect2(288,15,217,232),
	Rect2(560,15,201,224),
	Rect2(808,19,208,228),
	Rect2(1068,20,206,220),
	Rect2(1326,12,185,236),
	Rect2(18,272,225,235),
	Rect2(301,274,205,232),
	Rect2(561,267,199,233),
	Rect2(810,274,203,231),
	Rect2(1070,274,201,222),
	Rect2(1325,265,197,239),
	Rect2(13,525,221,234),
	Rect2(270,526,226,228),
	Rect2(517,520,225,237),
	Rect2(753,528,251,229),
	Rect2(1025,527,230,233),
	Rect2(1281,519,240,242),
	Rect2(21,782,220,230),
	Rect2(284,782,223,229),
	Rect2(532,778,216,229),
	Rect2(779,789,235,223),
	Rect2(1053,783,220,228),
	Rect2(1310,778,211,233),
	Rect2(46,10,227,246),
	Rect2(308,11,201,244),
	Rect2(554,8,197,235),
	Rect2(792,11,212,245),
	Rect2(1058,10,201,243),
	Rect2(1301,8,202,236),
	Rect2(19,270,245,242),
	Rect2(285,268,223,241),
	Rect2(541,266,210,226),
	Rect2(777,273,234,242),
	Rect2(1045,271,214,235),
	Rect2(1292,260,214,235),
	Rect2(15,523,257,233),
	Rect2(285,522,225,229),
	Rect2(539,519,219,225),
	Rect2(775,522,246,232),
	Rect2(1038,523,228,227),
	Rect2(1298,515,215,232),
	Rect2(14,773,247,241),
	Rect2(286,772,213,231),
	Rect2(539,768,218,245),
	Rect2(774,777,239,237),
	Rect2(1039,774,225,239),
	Rect2(1301,768,206,246),
	Rect2(36,13,274,299),
	Rect2(338,15,276,295),
	Rect2(643,17,287,295),
	Rect2(951,22,284,287),
	Rect2(28,330,274,290),
	Rect2(345,331,269,288),
	Rect2(664,330,266,289),
	Rect2(975,325,259,295),
	Rect2(49,636,253,295),
	Rect2(361,637,240,294),
	Rect2(642,636,252,296),
	Rect2(943,636,265,295),
	Rect2(18,952,294,293),
	Rect2(327,950,283,295),
	Rect2(632,952,276,293),
	Rect2(939,951,277,294),
	Rect2(9,18,207,207),
	Rect2(234,12,196,208),
	Rect2(454,16,200,208),
	Rect2(679,19,199,202),
	Rect2(8,241,196,199),
	Rect2(233,240,189,195),
	Rect2(450,242,194,200),
	Rect2(678,247,196,193),
	Rect2(13,460,211,199),
	Rect2(240,457,186,203),
	Rect2(452,461,199,199),
	Rect2(680,462,197,199),
	Rect2(13,683,200,204),
	Rect2(246,679,183,198),
	Rect2(459,683,194,198),
	Rect2(690,684,189,198),
	Rect2(13,898,180,207),
	Rect2(244,896,168,204),
	Rect2(460,897,176,208),
	Rect2(685,897,170,206),
	Rect2(9,1123,166,206),
	Rect2(235,1115,159,206),
	Rect2(460,1124,157,201),
	Rect2(680,1123,164,201),
	Rect2(8,1347,199,193),
	Rect2(242,1343,171,197),
	Rect2(449,1343,198,200),
	Rect2(684,1344,180,199),
	Rect2(14,1566,199,199),
	Rect2(242,1566,181,195),
	Rect2(458,1568,195,198),
	Rect2(686,1570,187,196),
	Rect2(14,10,232,245),
	Rect2(270,16,225,238),
	Rect2(518,38,263,216),
	Rect2(785,59,256,195),
	Rect2(1048,54,211,199),
	Rect2(1281,23,253,231),
	Rect2(10,261,224,247),
	Rect2(254,270,241,239),
	Rect2(495,291,270,216),
	Rect2(769,319,259,189),
	Rect2(1031,302,246,206),
	Rect2(1270,274,259,235),
	Rect2(15,518,236,238),
	Rect2(258,527,225,230),
	Rect2(494,546,275,210),
	Rect2(776,568,245,192),
	Rect2(1018,548,258,208),
	Rect2(1282,524,250,231),
	Rect2(12,773,232,243),
	Rect2(251,780,246,236),
	Rect2(501,798,261,218),
	Rect2(770,805,241,211),
	Rect2(1005,800,266,215),
	Rect2(1263,783,271,228),
	Rect2(3,40,287,201),
	Rect2(270,25,222,217),
	Rect2(515,14,214,229),
	Rect2(759,45,237,197),
	Rect2(1012,81,247,162),
	Rect2(1254,64,281,173),
	Rect2(2,281,281,208),
	Rect2(292,266,211,222),
	Rect2(520,259,230,230),
	Rect2(759,290,252,195),
	Rect2(1014,324,250,167),
	Rect2(1276,311,259,169),
	Rect2(7,524,231,224),
	Rect2(281,516,201,227),
	Rect2(511,512,209,233),
	Rect2(752,543,255,201),
	Rect2(1019,566,243,186),
	Rect2(1266,554,259,185),
	Rect2(24,784,239,223),
	Rect2(288,778,203,230),
	Rect2(500,773,251,233),
	Rect2(755,810,257,197),
	Rect2(1020,834,240,175),
	Rect2(1271,815,264,186),
	Rect2(12,12,223,245),
	Rect2(270,11,209,246),
	Rect2(518,10,244,249),
	Rect2(771,4,272,255),
	Rect2(1034,6,259,254),
	Rect2(1296,11,228,247),
	Rect2(12,272,234,233),
	Rect2(274,273,230,232),
	Rect2(525,271,239,234),
	Rect2(781,272,231,234),
	Rect2(1036,273,232,232),
	Rect2(1293,283,234,222),
	Rect2(2,526,250,218),
	Rect2(259,526,253,216),
	Rect2(512,526,253,218),
	Rect2(768,529,252,213),
	Rect2(1018,530,263,211),
	Rect2(1283,530,250,213),
	Rect2(3,776,255,233),
	Rect2(265,777,247,231),
	Rect2(510,775,254,232),
	Rect2(770,776,251,231),
	Rect2(1024,776,261,230),
	Rect2(1290,779,242,228),
	Rect2(61,9,157,245),
	Rect2(324,11,156,242),
	Rect2(578,11,161,242),
	Rect2(828,8,172,244),
	Rect2(1094,13,155,239),
	Rect2(1336,13,171,236),
	Rect2(24,271,207,237),
	Rect2(312,272,171,232),
	Rect2(557,270,194,235),
	Rect2(802,270,209,236),
	Rect2(1087,271,166,238),
	Rect2(1333,271,181,236),
	Rect2(27,525,210,234),
	Rect2(288,527,175,229),
	Rect2(542,525,187,234),
	Rect2(790,526,223,233),
	Rect2(1064,530,162,230),
	Rect2(1314,530,189,231),
	Rect2(43,776,173,240),
	Rect2(301,778,169,238),
	Rect2(558,775,166,234),
	Rect2(810,776,167,240),
	Rect2(1068,781,165,235),
	Rect2(1326,779,171,232),
	Rect2(53,43,165,203),
	Rect2(311,41,153,205),
	Rect2(570,34,146,211),
	Rect2(828,11,135,233),
	Rect2(1087,3,144,232),
	Rect2(1312,46,186,200),
	Rect2(43,301,172,201),
	Rect2(307,296,158,206),
	Rect2(562,286,156,216),
	Rect2(811,264,167,237),
	Rect2(1071,254,167,240),
	Rect2(1303,301,198,202),
	Rect2(51,557,170,201),
	Rect2(313,551,156,207),
	Rect2(574,543,158,215),
	Rect2(812,522,163,233),
	Rect2(1063,512,157,229),
	Rect2(1303,556,200,202),
	Rect2(51,814,171,200),
	Rect2(312,809,152,204),
	Rect2(573,801,142,212),
	Rect2(832,775,130,233),
	Rect2(1066,765,151,226),
	Rect2(1298,815,213,199)]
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

const HEIGHTS=[1.93,1.8,1.56,1.88,1.93,1.93,1.8,1.56,1.88,1.93,1.9,1.82,1.62,1.86,1.74,1.89,1.74,1.88,1.83,1.96,2.01,2.13,2.34,2.35,1.99,1.92,1.81,1.88,1.82,1.94,2.01,2.19,2.26,2.33,2.37,2.31,2.27,2.05,1.85,1.79,1.8]
func atlas_index(id):
	if id>=313:return 15
	if id>=289:return 14
	if id>=265:return 13
	if id>=241:return 12
	if id>=217:return 11
	if id>=185:return 10
	if id>=169:return 9
	if id>=145:return 8
	if id>=121:return 7
	if id>=105:return 6
	if id>=80:return 5
	return id/16

func pose_frame(id):
	cel=id
	texture=SHEETS[atlas_index(id)]
	var rect=CELLS[id]
	region_rect=rect
	offset=Vector2(-rect.size.x*.5,-2)
	if id>=313:
		pixel_size=[1.74,1.8,1.91,2.12,2.24,1.76][(id-313)%6]/(rect.size.y-4.)
	elif id>=289:
		pixel_size=1.87/(rect.size.y-4.)
	elif id>=265:
		pixel_size=(1.76 if id>=277 else 1.85)/(rect.size.y-4.)
	elif id>=217:
		pixel_size=1.78/(rect.size.y-4.)
	elif id>=185:
		pixel_size=1.84/(rect.size.y-4.)
	elif id>=121:
		pixel_size=1.87/(rect.size.y-4.)
	else:pixel_size=HEIGHTS[id-80]/(rect.size.y-4.)

func sequence(ids,phase):
	pose_frame(ids[clampi(int(phase*ids.size()),0,ids.size()-1)])

var last_run_ball=Vector3.ZERO
var running_last=false
var transfer_time=0.
var run_dt=0.
var plant_shift=Vector3.ZERO
var hop=0.
var finish_side=1.
var following_layup=false
var pickup_origin=Vector3.ZERO
var gathering=false
# Rows follow the actual facing of each drawing, in clockwise court order.
const CUT_ROW=[235,259,247,223,217,229,241,253]
var foot_cel=-1
var foot_plant=Vector3.ZERO
var prior_sector=-1
var run_time=0.
var exiting_move=false
var prior_move=""
var turn_age=1.
var move_side=1.
var free_dribble=false
var last_visible=Vector3.ZERO
var visible_velocity=Vector3.ZERO

func cut_pose(col):
	pose_frame(CUT_ROW[sector]+col)

func handle_pose(g):
	var u=g.phase
	if g.trick in ["double","stutter"]:u=fposmod(u*2.,1.)
	var rear=sector in [3,4,5]
	if g.trick=="hesitate":
		# Head up, hang, dip past the outside knee, then extend into the drive.
		if rear:
			sequence([222,218,217,217,218,219,220,221,222],u)
		else:
			var base=CUT_ROW[sector]
			var order=[5,3,1,0,0,1,2,3,4,5] if sector==0 else [0,1,2,2,2,1,3,4,5,0]
			pose_frame(base+order[int(minf(.999,u)*order.size())])
	elif g.trick=="stepback":
		if u<.14:cut_pose(1)
		elif u>.88:cut_pose(1 if u>.94 else 3)
		else:sequence([90,91,92,94,93,94,92,94,90],(u-.14)/.74)
		hop=.14*sin(PI*clampf((u-.34)/.32,0.,1.))
	else:
		# Read the incoming hand once. A moving ball crossing the body should not
		# flip the entire drawing back and forth near the middle of the bounce.
		var left=move_side<0.
		if g.trick=="double" and g.phase>=.5:left=not left
		var start=229 if left else 223
		var end=223 if left else 229
		if rear:
			sequence([start+1,start+2,start+3,start+4,94,92,end+3,end+2,end+1,end+5],u)
		else:
			var source=253 if left else 259
			var dest=259 if left else 253
			sequence([source+1,source+2,source+3,source+4,238,239,dest+4,dest+3,dest+5,dest],u)

var shot_x=0.
var fade=false

func empty_run(direction,stride):
	var base=[307,295,295,295,289,301,301,301][posmod(direction,8)]
	sequence([base,base+1,base+2,base+3,base+4,base+5],stride)

func jump_pose(x,lean,u):
	var start=313 if absf(x)<1.65 else (319 if x<0. else 325)
	if lean and start==313:start=331
	var key=[.15,.39,.68,.92,1.1].bsearch(u)
	pose_frame(start+key)
	if lean and start!=331:
		rotation.z=signf(x)*-.14*smoothstep(.22,.93,u)*(1.-smoothstep(1.,1.2,u))

func sync(g,dt):
	rotation.z=0.
	var p=g.player.position
	run_dt=dt
	var travel=p-last
	plant_shift=Vector3.ZERO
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
	if dt<=0. or delta>1. or g.state!=g.State.DRIBBLE or g.dunk>=0.:
		turn_age=1.
		run_time=0.
		prior_move=""
	else:
		turn_age+=dt
		run_time=run_time+dt if moving else 0.
		if prior_move!="" and g.trick=="":
			exiting_move=true
			turn_age=0.
		elif prior_sector!=sector and run_time>.19 and turn_age>.105:
			exiting_move=false
			turn_age=0.
		if g.trick!="" and prior_move!=g.trick:
			move_side=last_visible.x if absf(last_visible.x)>.18 else g.ball.position.x-p.x
		prior_move=g.trick
	prior_sector=sector

	var angle=[3,3,1,1,0,2,2,3][sector]
	var t=g.dunk-g.approach_time
	hop=0.
	var collecting=g.dunk>=0. or g.state==g.State.GATHER
	if collecting and not gathering:
		pickup_origin=leather.position-p
		shot_x=p.x
		fade=g.style.contains("Fade")
	gathering=collecting
	if g.state<=g.State.GATHER:following_layup=g.state==g.State.GATHER and g.finish.kind!=""
	if g.dunk>=0.:
		if t<0.:sequence([105,106,107],g.dunk/maxf(.01,g.approach_time))
		elif t<.16:sequence([105,108,119],t/.16)
		elif t<.34:sequence([118,117,113],(t-.16)/.18)
		elif t<.52:sequence([114,115],(t-.34)/.18)
		elif t<.65:pose_frame(116)
		else:sequence([115,117,118,119,120],(t-.65)/.34)
	elif g.state==g.State.GATHER and g.finish.kind!="":
		var f=g.finish
		var u=f.clock/f.plant
		finish_side=f.hand
		if u<1.:
			if f.hand<0.:sequence([98,99,98,99,109],u)
			elif f.kind=="Eurostep":sequence([105,96,97,107,106,108],u)
			elif f.kind=="Split Euro":sequence([106,107,95,96,97,108],u)
			else:sequence([95,105,106,107,108],u)
		else:
			var up=(f.clock-f.plant)/maxf(.1,g.ideal-f.plant)
			if f.hand<0.:sequence([109,110,111,112,102],up)
			elif f.kind=="Scoop":sequence([105,118,117,113],up)
			else:sequence([118,117,113,114],up)
	elif g.launched and following_layup and g.state>=g.State.FLIGHT:
		if finish_side<0.:sequence([102,103,104],g.age/.27)
		else:sequence([114,115,116,117,118],g.age/.32)
	elif g.state==g.State.GATHER:
		jump_pose(shot_x,fade,minf(1.,g.charge/maxf(.1,g.ideal)))
	elif g.launched and p.y>.04:jump_pose(shot_x,fade,1.)
	elif not following_layup and g.landing_time>.04:jump_pose(shot_x,fade,1.2)
	elif following_layup and g.landing_time>.04:
		sequence([119,120,108],1.-g.landing_time/.23)
	elif g.fake>0.:show_cel(4,angle,[1,2,2,1,0][clampi(int((.24-g.fake)*21.),0,4)],false)
	elif g.trick in ["cross","double","scissor","inout","stepback","hesitate","stutter"]:
		handle_pose(g)
	elif exiting_move and turn_age<.10 and moving and g.state==g.State.DRIBBLE and not g.posting:
		# Carry the receiving wrist through the push-off instead of braking twice.
		var right=last_visible.x>0.
		if sector in [3,4,5]:
			pose_frame((223 if right else 229)+(1 if turn_age<.045 else 5))
		else:
			var row_start=259 if right else 253
			pose_frame(row_start+(5 if turn_age<.05 else 0))
	elif not exiting_move and turn_age<.14 and moving and g.state==g.State.DRIBBLE and not g.posting:
		var order=[1,2,3,4,5] if sector in [0,3,4,5] else [1,3,4,5,0]
		cut_pose(order[mini(4,int(turn_age/.028))])
	elif g.landing_time>.09:show_cel(4,angle,3,false)
	elif sector==4 and g.state==g.State.DRIBBLE and not moving and not g.posting:
		var cycle=fposmod(g.bounce/PI+.5,1.)
		if g.hand>0.:sequence([87,86,88,80,84,88,86,87],cycle)
		else:sequence([82,81,83,85,89,83,81,82],cycle)
	elif moving and g.state==g.State.DRIBBLE and not g.posting:
		var first=[145,139,133,127,121,163,157,151][sector]
		var phase=fposmod(g.bounce/PI+.5,2.)
		# Contact, lift and passing stride for each half of a running cycle.
		var beat=int(phase)
		var u=fposmod(phase,1.)
		var passing=169+sector*2+beat
		var push=185+sector*4+beat*2
		var frames=[push+1,first,first+1,first+2,passing,169+sector*2+1-beat,first+5,first+4,first+3,185+sector*4+(1-beat)*2]
		# Hold the planted shoe longer than a passing pose.
		var boundaries=[.125,.21,.29,.37,.5,.63,.71,.79,.875]
		pose_frame(frames[boundaries.bsearch(u)])
		# Cancel root motion during the short contact interval around each floor bounce.
		var signed_phase=u-.06 if u<.56 else u-1.06
		var stride_length=clampf(.75+delta/maxf(.001,dt)*.20,1.,2.25)
		plant_shift=-travel.normalized()*stride_length*signed_phase*(1.-smoothstep(.09,.3,absf(signed_phase)))
	elif moving and g.state>=g.State.FLIGHT:
		empty_run(sector,step)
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
	Vector2(108,192),Vector2(142,38),Vector2(0,94),Vector2(137,75),
	Vector2(-85,118),
	Vector2(87.5,69),
	Vector2(99.5,31),
	Vector2(81.5,88),
	Vector2(-74.5,117),
	Vector2(83,117),
	Vector2(-91,63),
	Vector2(-100,35),
	Vector2(-82,99),
	Vector2(80,119),
	Vector2(-75.5,95),
	Vector2(-90,112),
	Vector2(-88.5,69),
	Vector2(-86,106),
	Vector2(-88.5,85),
	Vector2(-70,119),
	Vector2(-89.5,109),
	Vector2(-65,108),
	Vector2(33,117),
	Vector2(60.5,139),
	Vector2(44.5,196),
	Vector2(63,210),
	Vector2(56,232),
	Vector2(59.5,236),
	Vector2(80,159),
	Vector2(-108.5,136),
	Vector2(-104,123),
	Vector2(-93,123),
	Vector2(-95,122),
	Vector2(96.5,198),
	Vector2(94,239),
	Vector2(86,276),
	Vector2(83,283),
	Vector2(-91.5,282),
	Vector2(-98,288),
	Vector2(-91,276),
	Vector2(-93.5,276),
	Vector2(-99.5,219),
	Vector2(-102.5,174),
	Vector2(-104,125),
	Vector2(-110,109),
	Vector2(67,72),
	Vector2(73.5,88),
	Vector2(69.5,117),
	Vector2(66,67),
	Vector2(70,83),
	Vector2(62.5,136),
	Vector2(79.5,80),
	Vector2(71.5,92),
	Vector2(69.5,136),
	Vector2(64.5,69),
	Vector2(70.5,108),
	Vector2(70.5,142),
	Vector2(77.5,97),
	Vector2(82,99),
	Vector2(80.5,140),
	Vector2(87.5,78),
	Vector2(85,120),
	Vector2(89,153),
	Vector2(76,75),
	Vector2(77.5,90),
	Vector2(77,125),
	Vector2(77.5,62),
	Vector2(78,105),
	Vector2(65.5,129),
	Vector2(-71.5,89),
	Vector2(-63.5,102),
	Vector2(-58.5,143),
	Vector2(-67,67),
	Vector2(-63.5,140),
	Vector2(-60,153),
	Vector2(-79.5,78),
	Vector2(-73.5,98),
	Vector2(-69,134),
	Vector2(-74,78),
	Vector2(-72,126),
	Vector2(-67,154),
	Vector2(-89.5,97),
	Vector2(-77.5,117),
	Vector2(-78.5,149),
	Vector2(-85,95),
	Vector2(-83,123),
	Vector2(-74.5,163),
	Vector2(-82.5,96),
	Vector2(-69.5,121),
	Vector2(-74,161),
	Vector2(-76.5,88),
	Vector2(-79.5,136),
	Vector2(-68,162),
	Vector2(-111,144),
	Vector2(-115,151),
	Vector2(95.5,147),
	Vector2(97,143),
	Vector2(89,174),
	Vector2(82.5,173),
	Vector2(87,180),
	Vector2(86.5,181),
	Vector2(82.5,183),
	Vector2(81,179),
	Vector2(-80,180),
	Vector2(-88.5,172),
	Vector2(-106,171),
	Vector2(-95.5,171),
	Vector2(-94,161),
	Vector2(-94.5,160),
	Vector2(-64.5,77),
	Vector2(-62,73),
	Vector2(-61,71),
	Vector2(-65.5,76),
	Vector2(81,115),
	Vector2(78.5,113),
	Vector2(79,115),
	Vector2(80,112),
	Vector2(76.5,115),
	Vector2(75,122),
	Vector2(79.5,118),
	Vector2(77.5,118),
	Vector2(81,133),
	Vector2(73.5,128),
	Vector2(79,125),
	Vector2(76.5,127),
	Vector2(62,116),
	Vector2(57,123),
	Vector2(59,116),
	Vector2(64,117),
	Vector2(-51,87),
	Vector2(-48.5,93),
	Vector2(-46.5,82),
	Vector2(-53,91),
	Vector2(-61.5,111),
	Vector2(-67.5,119),
	Vector2(-70,114),
	Vector2(-73,125),
	Vector2(-70.5,113),
	Vector2(-70.5,109),
	Vector2(-76.5,120),
	Vector2(-76.5,113),
	Vector2(-82,150),
	Vector2(-89.5,100),
	Vector2(96.5,38),
	Vector2(88,32),
	Vector2(-73.5,98),
	Vector2(97.5,43),
	Vector2(-77,154),
	Vector2(87.5,125),
	Vector2(96,40),
	Vector2(89.5,28),
	Vector2(90,49),
	Vector2(93.5,72),
	Vector2(87,160),
	Vector2(-75.5,125),
	Vector2(-97.5,37),
	Vector2(-84.5,34),
	Vector2(-99,57),
	Vector2(-88,66),
	Vector2(76,120),
	Vector2(86,85),
	Vector2(92.5,42),
	Vector2(83.5,34),
	Vector2(101,53),
	Vector2(92.5,43),
	Vector2(-107.5,131),
	Vector2(-77,136),
	Vector2(-74,132),
	Vector2(-77.5,53),
	Vector2(-81.5,25),
	Vector2(-104.5,94),
	Vector2(101.5,142),
	Vector2(70.5,146),
	Vector2(75,142),
	Vector2(86,49),
	Vector2(86,25),
	Vector2(89.5,100),
	Vector2(-75.5,134),
	Vector2(-65.5,143),
	Vector2(-69.5,135),
	Vector2(-86.5,42),
	Vector2(-75.5,30),
	Vector2(-91.5,87),
	Vector2(80.5,138),
	Vector2(64.5,154),
	Vector2(88.5,142),
	Vector2(89.5,45),
	Vector2(77,23),
	Vector2(94,99),
	Vector2(12.5,53),
	Vector2(83.5,151),
	Vector2(93,167),
	Vector2(101,199),
	Vector2(96.5,179),
	Vector2(90,78),
	Vector2(0,83),
	Vector2(1,130),
	Vector2(1.5,153),
	Vector2(-1.5,110),
	Vector2(-3,101),
	Vector2(-15,62),
	Vector2(-95,99),
	Vector2(-92.5,111),
	Vector2(-86.5,115),
	Vector2(-90.5,116),
	Vector2(-92.5,97),
	Vector2(-92,89),
	Vector2(-96.5,107),
	Vector2(-89.5,117),
	Vector2(-80.5,118),
	Vector2(-87.5,127),
	Vector2(-91.5,114),
	Vector2(-86,104),
	Vector2.ZERO,
	Vector2.ZERO,
	Vector2.ZERO,
	Vector2.ZERO,
	Vector2.ZERO,
	Vector2.ZERO,
	Vector2.ZERO,
	Vector2.ZERO,
	Vector2.ZERO,
	Vector2.ZERO,
	Vector2.ZERO,
	Vector2.ZERO,
	Vector2.ZERO,
	Vector2.ZERO,
	Vector2.ZERO,
	Vector2.ZERO,
	Vector2.ZERO,
	Vector2.ZERO,
	Vector2.ZERO,
	Vector2.ZERO,
	Vector2.ZERO,
	Vector2.ZERO,
	Vector2.ZERO,
	Vector2.ZERO,
	Vector2(0.5,50),
	Vector2(56.5,134),
	Vector2(41,178),
	Vector2(40.5,216),
	Vector2(51,215),
	Vector2(77,59),
	Vector2(3,41),
	Vector2(61,132),
	Vector2(44,188),
	Vector2(68.5,222),
	Vector2(60.5,225),
	Vector2(78,63),
	Vector2(0,42),
	Vector2(-62,133),
	Vector2(-48,188),
	Vector2(-67.5,219),
	Vector2(-57.5,213),
	Vector2(-83,70),
	Vector2(-0.5,44),
	Vector2(49,144),
	Vector2(30,190),
	Vector2(28,214),
	Vector2(54.5,205),
	Vector2(-82.5,67)]
var leather:MeshInstance3D
var release_offset=Vector3.ZERO
var contact=Vector3.ZERO

var was_gather=false
func align_ball(g):
	var cam=g.art.camera.global_basis
	var p=g.player.position
	var original=g.ball.position
	var palm=(cam.x*PALMS[cel].x+cam.y*PALMS[cel].y)*pixel_size*scale.x
	var t=g.dunk-g.approach_time
	global_position=p+Vector3.UP*hop+plant_shift
	# Hold a planted whole drawing until the next stride, without delaying controls.
	if cel>=217 and cel<265 and g.state==g.State.DRIBBLE and run_dt>0. and (cel-217)%6 in [1,2,3,4]:
		if foot_cel!=cel:foot_plant=p
		foot_cel=cel
		global_position=p+(foot_plant-p).limit_length(.13)
	else:foot_cel=-1
	if g.dunk>=0. and t>.29 and t<.74:
		# Move the entire airborne drawing onto the front lip, then let go.
		var lip=g.RIM+Vector3(-.13,0,.35)
		var hold=smoothstep(.29,.516,t)*(1.-smoothstep(.61,.74,t))
		global_position=p.lerp(lip-palm,hold)
	contact=global_position+palm
	var target=original
	var elapsed=g.dunk if g.dunk>=0. else g.charge
	var pickup=p+pickup_origin
	if gathering and elapsed<.12 and pickup_origin.x*(contact.x-p.x)<-.06:
		# Bring a wrong-side catch through two hands before the final plant.
		if elapsed<.05:pose_frame(98 if pickup_origin.x>0. else 95)
		else:show_cel(4,0,2,false)
		contact=global_position+(cam.x*PALMS[cel].x+cam.y*PALMS[cel].y)*pixel_size*scale.x
	if was_gather and g.state==g.State.FLIGHT:release_offset=leather.position-original
	was_gather=g.state==g.State.GATHER
	if g.dunk>=0.:
		if t<.54:
			var carry=contact+cam.y*.12+cam.z*.12
			target=pickup.lerp(carry,smoothstep(0.,.08,g.dunk)).lerp(original,smoothstep(.45,.54,t))
	elif g.state==g.State.GATHER:
		var grip=contact+cam.z*.14+cam.y*(.09 if g.charge>.42 else .015)
		target=pickup.lerp(grip,smoothstep(.0,.08,g.charge))
		if cel>=313 and run_dt>0.:
			var eased=leather.position.lerp(target,1.-exp(-43.*run_dt))
			target=contact+(eased-contact).limit_length(.19)
	elif g.state==g.State.DRIBBLE:
		var strength=smoothstep(.33,.85,original.y)
		if cel in [82,87]:strength=0.
		if cel>=121 and cel<217:
			strength=smoothstep(.27,.77,original.y)
			if cel>=185:strength=0.
		if cel==64 and g.hand<0.:contact=global_position+(cam.x*104.+cam.y*170.)*pixel_size*scale.x
		if g.trick=="cross":
			strength*=1.-smoothstep(.2,.42,g.phase)*(1.-smoothstep(.58,.80,g.phase))
		if cel in [90,91,92,93,94] and original.x>p.x:
			# The braking stride is asymmetric, especially the trailing wrist.
			var right=[Vector2(75,94),Vector2(82,94),Vector2(99,66),Vector2(89,108),Vector2(91,83)][cel-90]
			contact=global_position+(cam.x*right.x+cam.y*right.y)*pixel_size*scale.x
		# Bounce on the visible side of the planted feet, including on a camera-away drive.
		var bounce=original
		bounce.z=maxf(bounce.z,p.z+.34)
		bounce.x=lerpf(bounce.x,contact.x,.87 if g.trick=="" else .14)
		if cel>=121 and cel<217:
			var lane=1. if sector in [1,2,3,4] else -1.
			bounce.x=p.x+lane*(1.04 if sector in [2,6] else .85)
			bounce.z=p.z+.49
		target=bounce.lerp(contact-cam.y*.145+cam.z*.11,strength)
	elif g.age<.105:
		target+=release_offset*(1.-smoothstep(0.,.105,g.age))
	# Keep a turn from teleporting the dribble between the two silhouettes.
	if cel>=121 and cel<217 and running_last and run_dt>0.:
		var gap=target.x-p.x-last_run_ball.x
		if absf(gap)>.65 and transfer_time<=0.:transfer_time=.12
		if transfer_time>0.:
			var u=1.-transfer_time/.12
			var low=Vector3(target.x,.20,p.z+.51)
			target=target.lerp(low,sin(PI*u))
			transfer_time=maxf(0.,transfer_time-run_dt)
		target.x=p.x+move_toward(last_run_ball.x,target.x-p.x,run_dt*14.)
	running_last=cel>=121 and cel<217 and run_dt>0.
	if not running_last:transfer_time=0.
	last_run_ball=target-p
	# Filter in the moving player's coordinate system. A change of pose can
	# move the annotated wrist a metre without the ball travelling that far.
	var handling=g.state==g.State.DRIBBLE and g.dunk<0. and not g.posting and run_dt>0.
	if handling and free_dribble and cel>=121 and cel<217 and g.trick=="" and turn_age>=.235:
		# Interpolate in wrist space across release and catch while preserving floor contact.
		if original.y>.24:
			var rate=clampf(60.*run_dt,0.,2.)
			var goal=target-p
			target=p+last_visible+(goal-last_visible).limit_length(.36*rate)
			if original.y>=.85:
				target=contact+(target-contact).limit_length(.20)
	if handling and free_dribble and (g.trick!="" or turn_age<.235):
		var influence=1. if g.trick!="" else 1.-smoothstep(.14,.235,turn_age)
		var raw=target
		var goal=target-p
		var error=goal-last_visible
		var rate=clampf(60.*run_dt,0.,2.)
		var next=visible_velocity.lerp(error*.72,1.-pow(.24,rate))
		var speed=.25 if g.trick!="" or turn_age<.19 else .21
		var change=next.limit_length(speed)*rate
		if change.dot(error)>error.length_squared():change=error
		target=raw.lerp(p+last_visible+change,influence)
		target=p+last_visible+(target-p-last_visible).limit_length(.30*rate)
		visible_velocity=change/maxf(rate,.001)
	else:visible_velocity=Vector3.ZERO
	free_dribble=handling

	if g.state==g.State.GATHER:release_offset=target-original
	elif g.state==g.State.DRIBBLE:release_offset=Vector3.ZERO
	target.y=maxf(.20,target.y)
	if g.state<=g.State.GATHER and g.dunk<0.:
		target.x=clampf(target.x,-9.39,9.39)
		target.z=clampf(target.z,-5.43,7.89)
	last_visible=target-p
	leather.position=target
	leather.basis=cam.scaled(Vector3.ONE*.40)
	leather.material_override.set_shader_parameter("spin",atan2(g.ball.basis.y.z,g.ball.basis.y.y))
	g.shadow.position=Vector3(target.x,.04,target.z)
