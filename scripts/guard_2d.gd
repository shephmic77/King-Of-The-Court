extends Node2D
signal bucket
const CELS=preload("res://assets/characters/guard_cels.svg")
var cel=0
const RIM=Vector2(1030,216)
const FLOOR=669.
const R=29.
const TIMES={"Cross":.47,"Wrap":.57,"Hesi":.61,"Stepback":.51,"Fake":.43,"Shot":.97,"Euro":1.09,"Scoop":.92,"Dunk":.96}
const AIR=["Shot","Euro","Scoop","Dunk"]
var action=""
var elapsed=0.
var direction=1.
var speed=0.
var phase=0.
var bounce=0.
var post=false
var show_shadow=true
var ball=Vector2(146,-124)
var start_ball=ball
var start_x=0.
var lift=0.
var flight=0.
var release=Vector2.ZERO
var duration=0.
var made=false
var queued=""
var behind=false

func _ready():
	texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	reset()

func reset():
	position=Vector2(318,FLOOR)
	action=""
	queued=""
	direction=1.
	speed=0.
	flight=0.
	bounce=0.
	phase=0.
	advance(0.,0.,false,false)

func finish(dunk=false):
	if dunk and position.x>=790.:begin("Dunk")
	elif position.x>553.:begin("Euro" if position.x<730. else "Scoop")
	elif not dunk:begin("Shot")

func begin(move):
	if flight>0.:return
	if action!="":
		if not action in AIR and elapsed>.07:queued=move
		return
	start_ball=ball
	start_x=position.x
	action=move
	elapsed=0.
	queued=""
	if move in AIR:direction=1.

func advance(dt,drive,sprint,back):
	post=back and action==""
	var old=position.x
	elapsed+=dt
	var t=elapsed/TIMES.get(action,1.)
	if action!="" and t>=1.:
		action=""
		if queued!="":begin(queued)
		t=0.
	var finish_move=action in AIR
	var slam=action=="Dunk"
	var jump=action=="Shot"
	var plant=.29 if jump else .39
	var apex=.62
	var air=clampf((t-plant)/(1.-plant),0.,1.)
	lift=(1.-pow(2.*air-1.,2))* (199. if slam else (78. if jump else 123.)) if finish_move else 0.
	var wanted=drive*(139. if post else (460. if sprint else 270.))
	if finish_move or action=="Fake":wanted=0.
	if action=="Hesi":wanted*=.1+1.23*smoothstep(.47,.7,t)
	speed=move_toward(speed,wanted,dt*2110.)
	if finish_move:
		speed=0.
		if not jump:
			var target=898. if slam else 864.
			var step=.34*smoothstep(0.,.17,t)+.36*smoothstep(.19,plant,t)+.3*air
			if action!="Euro":step=.67*smoothstep(0.,plant,t)+.33*air
			position.x=lerpf(start_x,maxf(start_x,target),step)
	elif action=="Stepback":
		position.x=start_x-128.*smoothstep(.06,.8,t)
	else:position.x+=speed*dt
	position.x=clampf(position.x,175.,902.)
	var dx=position.x-old
	if absf(speed)>35. and not post:direction=signf(speed)
	phase=fposmod(phase+absf(dx)/324.,1.)
	bounce=fposmod(bounce+dt*1.68,1.)

	var moving=absf(dx)>.01
	if moving and cel<8 and action=="":phase=bounce
	var stride=int(phase*8.)%8
	if moving:bounce=phase
	var cycle=bounce
	var beat=int(cycle*8.)%8
	cel=8+stride if moving else beat
	var height=99.*pow(cos(PI*(cycle-.046)),2)
	var idle=Vector2(direction*139.,-31.-height)
	# Sync the palm catch to its illustrated key on either side of the bounce.
	idle.y=maxf(idle.y,[-130.,-112.,-84.,-65.,-71.,-96.,-124.,-137.][beat])
	ball=idle
	if moving:ball.x+=direction*(.5-fposmod(phase*8.,1.))*24.
	behind=false
	if action in ["Cross","Wrap"]:
		var sweep=smoothstep(.0,.46,t)-smoothstep(.54,1.,t)
		cel=[0,2,21,22,23,23,22,21,2,0][clampi(int(t*10),0,9)]
		ball=Vector2(direction*lerpf(139.,-80.,sweep),-31.-(95.-26.*sweep)*pow(cos(t*TAU),2))
		behind=action=="Wrap" and sweep>.15
	elif action in ["Hesi","Fake"]:
		cel=16 if t>.21 and t<.78 else 0
		ball=Vector2(direction*139.,-128.-49.*sin(t*PI))
	if finish_move:
		cel=2
		if t>.14:cel=0
		if t>.23:cel=16
		if t>.36:cel=17
		if t>.46:cel=18 if jump or slam else 20
		if t>.54 and (jump or slam):cel=19
		if t>.79:cel=17
		if t>.89:cel=16
		if t>.95:cel=2
		var target=Vector2(138,-320) if jump else Vector2(175,-226)
		if slam:target=Vector2(1030.-position.x,-314)
		ball=Vector2(139,-130).lerp(target,smoothstep(.16,.56,t))-Vector2.DOWN*lift
		if t>=apex and flight==0.:
			release=position+ball
			duration=.18 if slam else clampf((1030.-release.x)/630.+.34,.39,1.32)
			flight=.00001
			made=false
	if action!="":ball=start_ball.lerp(ball,smoothstep(0.,.14,t))
	if flight>0.:
		flight+=dt
		var u=flight/duration
		var world=release.lerp(RIM,u)
		world.y-=4.*(0. if duration<.2 else 95.)*u*(1.-u)
		if u>=1.:
			if not made:
				made=true
				bucket.emit()
			var drop=flight-duration
			world=RIM+Vector2(0,110.*drop+1280.*drop*drop)
			if drop>.50:
				var p=clampf((drop-.50)/.54,0.,1.)
				world=Vector2(RIM.x,FLOOR-R).lerp(position+idle,smoothstep(0.,1.,p))
				world.y-=109.*4.*p*(1.-p)
		ball=world-position
		if flight>duration+1.04:
			flight=0.
			ball=idle
	queue_redraw()
func leather():
	draw_set_transform(ball,bounce*PI if flight==0. else flight*5.)
	var ink=Color("221417")
	draw_circle(Vector2.ZERO,R+2,ink,true,-1,true)
	draw_circle(Vector2.ZERO,R,Color("a53414"),true,-1,true)
	draw_circle(Vector2(-3,-4),R-5,Color("eb601c"),true,-1,true)
	draw_arc(Vector2.ZERO,23,3.65,4.83,20,Color("ff9e46"),3,true)
	for d in [-1.,1.]:
		draw_arc(Vector2(42*d,0),31,(PI if d>0 else 0.)-.72,(PI if d>0 else 0.)+.72,20,ink,2.7,true)
	draw_line(Vector2(0,-R),Vector2(0,R),ink,2.6,true)
	draw_line(Vector2(-R,0),Vector2(R,0),ink,2.6,true)

func _draw():
	if show_shadow:shadow()
	draw_player()

func shadow():
	draw_set_transform(Vector2.ZERO,0,Vector2(1,.13))
	draw_circle(Vector2.ZERO,111.-lift*.23,Color("28182680"))

func draw_player():
	if behind:leather()
	var plant_offset=0.
	if cel>=8 and cel<16:plant_offset=direction*(.5-fposmod(phase*8.,1.))*24.
	draw_set_transform(Vector2(plant_offset,-lift),0,Vector2(direction,1))
	draw_texture_rect_region(CELS,Rect2(-185,-374,400,380),Rect2(cel%4*400,cel/4*380,400,380))
	if not behind:leather()
