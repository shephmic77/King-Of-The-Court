extends Node2D
signal bucket
const KIT=preload("res://assets/characters/kit.png")
const CROPS=[
	Rect2(38,22,241,282),Rect2(348,20,244,285),Rect2(700,15,174,294),Rect2(969,16,248,288),
	Rect2(14,352,297,254),Rect2(375,345,185,265),Rect2(693,322,190,301),Rect2(1016,322,155,300),
	Rect2(42,643,227,293),Rect2(338,643,265,293),Rect2(676,634,214,303),Rect2(1026,630,149,309),
	Rect2(59,956,197,287),Rect2(324,963,279,273),Rect2(625,975,320,241),Rect2(1003,962,194,274)]
const HEAD=preload("res://assets/characters/turn.png")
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
var timer=0.
var mix_run=0.
var settle=0.
var flight=0.
var release=Vector2.ZERO
var release_hand=Vector2.ZERO
var duration=0.
var made=false
var queued=""
var shoes=[Vector2.ZERO,Vector2.ZERO]
var left_hand=Vector2.ZERO
var control=false
var hip=Vector2.ZERO
var neck=Vector2.ZERO
var near_hand=Vector2.ZERO
var tilt=0.
var switch_weight=0.
var behind=false
var dribble_side=1.

func _ready():
	texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	reset()

func reset():
	position=Vector2(318,FLOOR)
	action=""
	queued=""
	direction=1.
	speed=0.
	mix_run=0.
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
	timer+=dt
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
	var pace=absf(dx)/maxf(.001,dt)
	mix_run=move_toward(mix_run,clampf(pace/145.,0.,1.) if lift<1. else 0.,dt*9.)
	phase=fposmod(phase+dx/224.,1.)
	bounce=fposmod(bounce+dt*(1.75+minf(pace,460.)*.0018),1.)
	var pulse=sin(PI*clampf(t,0.,1.))
	var down=(smoothstep(.0,plant*.65,t)-smoothstep(plant*.65,plant+.09,t)) if finish_move else 0.
	settle=sin(PI*smoothstep(.88,1.,t)) if finish_move else 0.
	var low=20.*down+11.*settle+13.*float(post)+18.*pulse*float(action in ["Cross","Wrap"])
	var lean= .22+.25*mix_run+.075*sin(timer*3.)+.008*low
	tilt=lerpf(lean,.06,smoothstep(0.,65.,lift))
	var lean_x=direction*(9.+14.*mix_run)
	if action=="Euro":lean_x+=-33.*sin(TAU*clampf(t/.45,0.,1.))
	hip=Vector2(lean_x,-114.+low+5.*cos(phase*TAU*2.)*mix_run+3.*sin(timer*4.)-lift)
	for i in 2:
		var s=i*2.-1.
		var u=fposmod(phase+i*.5,1.)
		var swing=clampf((u-.5)*2.,0.,1.)
		var stride=56.-224.*minf(.5,u)+112.*smoothstep(0.,1.,swing)
		var foot=Vector2(60.*s,0.).lerp(Vector2(stride,-51.*sin(PI*swing)),mix_run)
		var raised=Vector2(61.*s,-lift-(52. if i else 2.)) if not jump else Vector2(38.*s,-lift)
		shoes[i]=foot.lerp(raised,smoothstep(0.,36.,lift))
		# Bend at the hips before the leg would need to stretch.
		var span=shoes[i].x-hip.x-18.*s
		hip.y=maxf(hip.y,shoes[i].y-19.-sqrt(maxf(1.,124.*124.-span*span)))
	neck=hip+Vector2(0,-98.).rotated(tilt*direction)
	dribble_side=move_toward(dribble_side,direction,dt*8.)
	var idle=Vector2(dribble_side*(143.+14.*mix_run),-R-(103.-low)*(1.-pow(2.*bounce-1.,2)))
	near_hand=hip+Vector2(-direction*(109.+24.*sin(phase*TAU)*mix_run),46.-low*.8)
	ball=idle
	behind=false
	control=false
	if action in ["Cross","Wrap"]:
		var sweep=smoothstep(0.,.42,t)-smoothstep(.51,1.,t)
		ball=Vector2(direction*lerpf(144.,-122.,sweep),-R-91.*pow(cos(t*TAU),2))
		behind=action=="Wrap" and sweep>.08
	elif action=="Hesi":ball.y-=43.*pulse
	elif action=="Fake":ball=idle.lerp(neck+Vector2(76,-35),pulse)
	if finish_move:
		var high=Vector2(112,-321)
		if slam:high=Vector2(1030.-position.x,-306)
		if action=="Scoop":high=Vector2(166,-227)
		if action=="Euro":high=Vector2(142,-244)
		var pocket=Vector2(73,-144)
		if action=="Euro":pocket.x+=-85.*sin(PI*minf(1.,t/.31))
		if action=="Scoop":pocket=Vector2(117,-103)
		var extend=smoothstep(.36 if jump else .344,.565 if slam else apex,t)
		ball=pocket.lerp(high,extend)-Vector2.DOWN*lift
		near_hand=near_hand.lerp(ball+Vector2(-23,12),smoothstep(0.,.2,t)*(1.-smoothstep(.36,.57,t)))
		control=true
		if t>=apex and flight==0.:
			release=position+ball
			release_hand=ball+Vector2(-20.,-6. if slam else 22.)+Vector2.DOWN*lift
			duration=.18 if slam else clampf((1030.-release.x)/630.+.34,.39,1.32)
			flight=.00001
			made=false
	if slam and t<=apex:
			# Raise clear of the front iron before carrying the ball across it.
			var over=smoothstep(.54,.62,t)
			ball.x=lerpf(minf(ball.x,938.-position.x),RIM.x-position.x,over)
			ball.y-=49.*sin(PI*smoothstep(.39,.62,t))
	if action!="":ball=start_ball.lerp(ball,smoothstep(0.,.14,t))
	left_hand=ball+Vector2(-direction*9.,-25.)
	if control:
		left_hand=ball+Vector2(-20,lerpf(14.,-6. if slam else 22.,smoothstep(.39,.62,t)))
	elif action in ["Cross","Wrap"]:
		switch_weight=smoothstep(-44.,44.,-ball.x*direction)
		near_hand=near_hand.lerp(ball+Vector2(8,-22),switch_weight)
		left_hand=left_hand.lerp(hip+Vector2(direction*114,17),switch_weight)
	if not control:
		left_hand.y=minf(left_hand.y,-81.+low*.4)
		near_hand.y=minf(near_hand.y,-64.)
	if flight>0.:
		flight+=dt
		if not finish_move:
			left_hand=hip+Vector2(direction*114.,-5.)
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
		if finish_move:
			var follow=smoothstep(.62,.76,t)
			var flick=Vector2(7.,16.) if slam else Vector2(7.,-18.)
			left_hand=(release_hand+flick*follow-Vector2.DOWN*lift).lerp(Vector2(124,-119),smoothstep(.74,1.,t))
		ball=world-position
		if flight>duration+1.04:
			flight=0.
			ball=idle
	queue_redraw()
func stamp(idx,c,size,angle=0.,flip=false,tint=Color.WHITE):
	draw_set_transform(c,angle,Vector2(-1 if flip else 1,1))
	draw_texture_rect_region(KIT,Rect2(-size*.5,size),CROPS[idx],tint)

func link(idx,a,b,width,extra,mirror,color):
	var d=b-a
	stamp(idx,(a+b)*.5,Vector2(width,d.length()+extra),d.angle()-PI*.5,mirror,color)

func leg(i):
	var s=i*2.-1.
	var shade=Color.WHITE if not i else Color("d4bab0")
	var a=hip+Vector2(s*18,0)
	var b=shoes[i]-Vector2(direction*6.,20)
	var v=b-a
	var knee=(a+b)*.5+v.orthogonal().normalized()*lerpf(s*.72,direction,mix_run)*sqrt(maxf(0.,62.*62.-v.length_squared()*.25))
	link(10,a,knee,48,28,i==0,shade)
	link(11,knee,b,37,24,i==0,shade)
	var tip=.33*direction*smoothstep(0.,45.,-shoes[i].y)
	stamp(13 if not i else 14,shoes[i]-Vector2(0,20),Vector2(58,42),tip,direction<0,shade)

func arm(far):
	var s=direction if far else -direction
	var shoulder=neck+Vector2(35.*s,21.)
	var target=left_hand if far else near_hand
	var ray=target-shoulder
	var unit=ray.normalized()
	var palm=shoulder+ray.limit_length(158.)
	var wrist=palm-unit*14.
	var reach=wrist-shoulder
	# Two links, a single hinge and a fixed bend side for each arm.
	var span=sqrt(maxf(0.,72.*72.-reach.length_squared()*.25))
	var elbow=(shoulder+wrist)*.5-unit.orthogonal()*s*span*.78
	if far and not control:
		elbow.x=lerpf(elbow.x,shoulder.x+direction*25.,.38)
	if not far and control:
		# Guide hand approaches from below the pocket.
		var gather=smoothstep(0.,.15,elapsed)*(1.-smoothstep(.36,.58,elapsed/TIMES[action]))
		elbow=elbow.lerp((shoulder+wrist)*.5+Vector2(-10,41),gather)
	if far and control:
		# Keep the shooting elbow under the ball and outside the jaw.
		elbow.x=maxf(elbow.x,neck.x+60.)
		elbow.y=maxf(elbow.y,minf(shoulder.y+32.,wrist.y+56.))
	var shade=Color("e9d4c7") if far else Color.WHITE
	link(6,shoulder,elbow,49,33,s>0,shade)
	link(7,elbow,wrist,39,28,s>0,shade)
	var angle=(palm-elbow).angle()-PI*.5
	stamp(8 if far or control else 9,palm,Vector2(34,39),angle,s>0,shade)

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
	for foot in shoes:
		if foot.y>=-.01:draw_circle(Vector2(foot.x,0),32,Color("210f1dd0"))

func draw_player():
	if behind:leather()
	leg(1)
	leg(0)
	stamp(4,hip+Vector2(0,16),Vector2(115,68),tilt*.17*direction,direction<0)
	link(10,neck+Vector2.DOWN*23,neck+Vector2.UP*18,43,17,false,Color.WHITE)
	stamp(1,(neck+hip)*.5,Vector2(102,119),tilt*direction,false)
	var dim=HEAD.get_size()/Vector2(4,2)
	var size=dim*(103./dim.y)
	var face=1 if direction>0 else 7
	draw_set_transform(neck+Vector2(direction*15.,-25.),direction*(tilt-.2)*.28)
	draw_texture_rect_region(HEAD,Rect2(-size*.5,size),Rect2(Vector2(face%4,face/4)*dim,dim))
	if not behind:leather()
	arm(true)
	arm(false)
