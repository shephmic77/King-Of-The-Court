extends Control

const GOLD = Color("ffad39")
const INK = Color("191821f4")
const PAPER = Color("fff2d8")
const MINT = Color("54f3bf")
var heading := FontVariation.new()
var number := FontVariation.new()
var match_score=Vector2i(-1,-1)
var form=0.
var energy=1.
var match_status=""
var red_ball=false
var solo=false
var athlete := 0
var pad := false
var team_mode := false
var score := 0
var tries := 0
var feedback := ""
var hold := 0.
var last_time := 0.
var streak := 0
var pending := false

func _ready():
	mouse_filter = MOUSE_FILTER_IGNORE
	size = Vector2(1280,800)
	for font in [heading,number]:
		font.base_font = ThemeDB.fallback_font
		font.variation_embolden = 1.3
		font.variation_transform = Transform2D(Vector2(.92,0),Vector2(-.19,1),Vector2.ZERO)
	heading.spacing_glyph = 1

func update_score(made,attempts,message,clock):
	if made>score:
		streak += 1
		pending = false
	if attempts>tries:
		if pending: streak = 0
		pending = true
	if message.begins_with("Miss") or (clock<last_time and pending):
		streak = 0
		pending = false
	hold = maxf(0.,hold-maxf(0.,clock-last_time))
	if message!=feedback:
		hold = 1.15
	last_time = clock
	score = made
	tries = attempts
	feedback = message
	queue_redraw()

func panel(x,y,w,h,c,slant=10.):
	draw_colored_polygon(PackedVector2Array([Vector2(x+slant,y),Vector2(x+w,y),Vector2(x+w-slant,y+h),Vector2(x,y+h)]),c)

func _draw():
	# Left crest and nameplate.
	panel(20,23,240,54,Color("0f101647"))
	panel(20,18,238,54,INK)
	panel(20,18,60,54,GOLD)
	var crest = PackedVector2Array([Vector2(36,37),Vector2(44,42),Vector2(51,32),Vector2(55,42),Vector2(66,36),Vector2(59,52),Vector2(37,52),Vector2(36,37)])
	draw_polyline(crest,INK,3.4,true)
	draw_line(Vector2(37,57),Vector2(58,57),INK,2.6,true)
	draw_string(heading,Vector2(87,44),"RUN IT BACK",0,-1,22,PAPER)
	draw_string(heading,Vector2(86,62),["20   /   THE CHIMP","15   /   SNOW LEOPARD","36   /   GORILLA"][athlete],0,-1,12,GOLD)
	panel(272,18,296 if athlete==2 else (190 if solo else 164),32,INK,6.)
	var hint = "D-PAD  ◀ ▶   PLAYER" if pad else "1   2   3    /    PLAYER"
	if athlete==2: hint = "◀ ▶  PLAYER    ↑  BOARDS    ↓  BLOCK" if pad else "1 2 3   PLAYER    J  BOARDS    K  BLOCK"
	if solo:hint="SOLO   /   RS CLICK OR T   3v3"
	if match_score.x>=0:
		hint="3v3   /   "+match_status
		panel(467,18,207,32,INK,6.)
		var tone=Color("ff8046") if form>=0. else Color("69caff")
		draw_string(heading,Vector2(478,39),("HEAT " if form>=0. else "COLD ")+str(roundi(absf(form)*100.)),0,-1,12,tone)
		draw_string(heading,Vector2(562,39),"SP",0,-1,12,PAPER)
		draw_rect(Rect2(585,29,75,8),Color("564949"))
		draw_rect(Rect2(585,29,75*energy,8),MINT)
	if team_mode: hint = "↓ DEFEND   /   RS SOLO"
	draw_string(heading,Vector2(285,39),hint,0,-1,12,PAPER)
	# Made/attempted, with a live hot streak.
	panel(1050,18,210,54,INK)
	panel(1050,18,6+10,54,GOLD)
	if match_score.x>=0:
		draw_string(heading,Vector2(1075,39),"BLUE        RED",0,-1,14,PAPER)
		draw_string(number,Vector2(1087,64),str(match_score.x),0,-1,23,Color("47caff"))
		draw_string(number,Vector2(1160,64),str(match_score.y),0,-1,23,Color("ff6659"))
	else:
		draw_string(heading,Vector2(1074,40),"TEAM DRILL" if team_mode else "PRACTICE",0,-1,13,GOLD)
		draw_string(heading,Vector2(1071,59),"FIELD GOALS",0,-1,11,PAPER)
		draw_string(number,Vector2(1166,56),"%d / %d" % [score,tries],HORIZONTAL_ALIGNMENT_CENTER,78,23 if tries<100 else 17,PAPER)
		if streak>=2:
			panel(1118,74,132,26,GOLD)
			draw_string(heading,Vector2(1130,92),"%d IN A ROW" % streak,HORIZONTAL_ALIGNMENT_CENTER,106,13,INK)
	if feedback in ["Solo practice","Ready",""] or (hold<=0 and not feedback.begins_with("Paused")): return
	var success = feedback.contains("Basket") or feedback.contains("Dunk!") or feedback.contains("Clean")
	var color = MINT if success else GOLD
	var message = feedback.to_upper()
	var width = heading.get_string_size(message,0,-1,16).x+42.
	var x = 20.
	var y = 79.+10.*smoothstep(.95,1.15,hold)
	panel(x,y,width,36,INK)
	panel(x,y,16,36,color)
	draw_string(heading,Vector2(x+22,y+24),message,0,-1,16,color)