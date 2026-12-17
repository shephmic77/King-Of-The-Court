extends RefCounted

# The active player stays on the original practice controller. Catching a pass
# exchanges court positions with a teammate, preserving the chimp's abilities.
enum Phase { ATTACK, PASS, DEFEND, SWING, SHOT, CHECK, BOARD, FINAL }
const HOME=[Vector3(-5.0,0,1.4),Vector3(5.0,0,1.4)]
const FLOOR=Vector3(0,0,-4.25)
const BLUE=Color("47caff")
const RED=Color("ff493c")
var bots=[]
var phase=Phase.ATTACK
var timer=0.
var clock=0.
var receiver=0
var carrier=2
var source=Vector3.ZERO
var destination=Vector3.ZERO
var duration=0.
var screen=-1
var screen_time=0.
var screen_goal=Vector3.ZERO
var score=Vector2i.ZERO
var made=0
var contest=0.
var jump=0.
var reach=0.
var next_red=false
var shot_good=false
var keep_clock=false
var swung=false
var enabled=true

func setup(g):
	for pair in [["team_mode",KEY_T],["team_pass",KEY_TAB],["target_pass",KEY_E],["call_screen",KEY_L],["set_screen",KEY_H],["jump_play",KEY_J]]:
		var key=InputEventKey.new()
		key.physical_keycode=pair[1]
		g.controls.bind(pair[0],key)
	for i in 5:
		var body=Node3D.new()
		body.name=("Teammate" if i<2 else "Opponent")+str(i+1)
		g.add_child(body)
		var art=preload("res://scripts/river_sprite.gd").new()
		body.add_child(art)
		art.modulate=Color("bdeaff") if i<2 else Color("ffacaa")
		var ring=MeshInstance3D.new()
		ring.mesh=TorusMesh.new()
		ring.mesh.inner_radius=.54
		ring.mesh.outer_radius=.62
		ring.position.y=.055
		ring.material_override=StandardMaterial3D.new()
		ring.material_override.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
		ring.material_override.albedo_color=BLUE if i<2 else RED
		ring.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		body.add_child(ring)
		var shadow=g.ground.duplicate()
		body.add_child(shadow)
		shadow.position=Vector3.UP*.029
		bots.append(body)
		body.set_meta("speed",Vector3.ZERO)
		body.set_meta("stride",i*.15)
	reset(g,false)

func reset(g,red):
	phase=Phase.DEFEND if red else Phase.ATTACK
	timer=0.
	clock=0.
	remaining=LIMIT
	keep_clock=false
	clear_needed=false
	paint_time=0.
	pick_delay=0.
	steal_windup=0.
	swipe_cooldown=1.
	pick_ready=false
	block_time=0.
	value=1
	shoots_at=2.18
	lane=1. if (score.x+score.y)%2 else -1.
	screen=-1
	screen_time=0.
	jump=0.
	reach=0.
	carrier=2
	swung=false
	made=g.makes
	contest=0.
	g.framing.players.clear()
	for i in 5:
		var body=bots[i]
		body.visible=enabled
		if enabled:g.framing.players[i]=body
		body.position=HOME[i%2] if i<2 else (Vector3(.75,0,1.45) if i==2 else HOME[i-3]+Vector3(-signf(HOME[i-3].x)*.7,0,-1.65))
		body.set_meta("speed",Vector3.ZERO)
		if red and i!=2:body.position.z+=-1.55 if i<2 else 1.55
		body.get_child(0).show_cel(0,0 if (i<2)!=red else 3,1,false)
		body.reset_physics_interpolation()
	if not enabled:return
	if red:
		bots[2].position=Vector3(0,0,3.45)
		g.player.position=Vector3(0,0,1.55)
		g.state=g.State.FLIGHT
		g.player.rotation.y=0.
		g.ball.position=bots[2].position+Vector3(.55,1.,0.)
	g.feedback="Red ball" if red else "Blue ball"
	g.animate_player(0.)
	g.reset_physics_interpolation()

func bounded(v):
	return Vector3(clampf(v.x,-8.6,8.6),0,clampf(v.z,-4.85,7.25))

func run_bot(i,goal,dt,speed,defend=false):
	var body=bots[i]
	var old=body.position
	var v=body.get_meta("speed").move_toward(((bounded(goal)-old)*4.).limit_length(speed),dt*21.)
	body.position=bounded(old+v*dt)
	body.set_meta("speed",v)
	var art=body.get_child(0)
	art.position=Vector3.ZERO
	var speed_now=v.length()
	var stride=fposmod(body.get_meta("stride")+old.distance_to(body.position)/clampf(1.4+.34*speed_now,1.5,3.),1.)
	body.set_meta("stride",stride)
	var running=speed_now>(.35 if body.get_meta("running",false) else .65)
	body.set_meta("running",running)
	if defend and speed_now<3.8:
		shuffle(art,stride,i<2)
	elif running:
		var angle=atan2(v.x,v.z)
		var sector=body.get_meta("heading",-1)
		if sector<0 or absf(angle_difference(sector*PI/4.,angle))>.51:
			sector=posmod(roundi(angle*4./PI),8)
			body.set_meta("heading",sector)
		var first=[145,139,133,127,121,163,157,151][sector]
		var passing=169+sector*2
		var push=185+sector*4
		art.sequence([push+1,first,first+1,first+2,passing,passing+1,first+5,first+4,first+3,push+2],stride)
	else:
		art.show_cel(0,3 if (i>=2)==(phase in [Phase.ATTACK,Phase.PASS]) else 0,1 if defend else 0,false)

func space_players(g):
	for i in 5:
		var node=bots[i]
		for other in [g.player]+bots.slice(0,i):
			var delta=(node.position-other.position).slide(Vector3.UP)
			if delta.length()<1.27:
				if delta.length()<.001:delta=Vector3.RIGHT if i%2 else Vector3.LEFT
				node.position=bounded(other.position+delta.normalized()*1.27)

func choose(g,dir):
	var best=-INF
	var pick=0
	for i in 2:
		var line=bots[i].position-g.player.position
		var weight=dir.normalized().dot(line.normalized())*10.-line.length()*.12
		if weight>best:
			best=weight
			pick=i
	return pick

func exchange(g,i):
	var mate=bots[i]
	var old=g.player.position
	g.player.position=mate.position
	mate.position=bounded(old)
	mate.set_meta("speed",Vector3.ZERO)
	g.velocity=Vector3.ZERO
	g.trick=""
	g.queued=""
	g.posting=false
	g.recovery_time=0.
	g.player.reset_physics_interpolation()
	mate.reset_physics_interpolation()

func check_ball(g,red,message):
	if g.state==g.State.GATHER and not g.launched:
		g.state=g.State.DRIBBLE
	phase=Phase.CHECK
	next_red=red
	timer=0.
	g.feedback=message

func attack(g,dir,dt):
	var free=g.state==g.State.DRIBBLE and not g.launched and g.dunk<0.
	if g.makes>made:
		made=g.makes
		points(g,false)
		return true
	if g.state>=g.State.FLIGHT and g.dunk<0.:
		if block_time>.12 and block_id>=2 and g.age<.16 and bots[block_id].position.distance_to(g.player.position.slide(Vector3.UP))<1.68 and g.ball.position.y<3.15:
			loose(g,false,Vector3(2.,2.,3.),"Blocked!",true)
			return true
		if g.age>.18 and g.motion.y<0. and g.ball.position.y<2.79:
			if g.board_jump>=0.:
				jump=clampf(.68-g.board_jump,0.,.6)
				g.board_jump=-1.
				g.tracking_board=false
			loose(g,false,g.motion,"Rebound!")
			return true
	if free and Input.is_action_just_pressed("call_screen"):
		screen=choose(g,dir)
		pick_ready=false
		screen_time=3.6
		screen_goal=g.player.position+(FLOOR-g.player.position).normalized()*1.5
		g.feedback="Screen coming"
	var pass_now=free and (Input.is_action_just_pressed("team_pass") or Input.is_action_just_pressed("target_pass") or Input.is_action_just_pressed("set_screen"))
	if pass_now:
		receiver=choose(g,dir)
		screen=-1
		screen_time=1.6 if Input.is_action_just_pressed("set_screen") else 0.
		source=g.illustrated_guard.leather.position
		release_point=source
		duration=.24+source.distance_to(bots[receiver].position)/19.
		phase=Phase.PASS
		timer=0.
		g.feedback="Pass"
		g.velocity=Vector3.ZERO
		g.trick=""
		g.queued=""
		return true
	swipe_cooldown=maxf(0.,swipe_cooldown-dt)
	var pressure_gap=bots[2].position.distance_to(g.player.position)
	if free and pressure_gap<1.56 and swipe_cooldown<=0. and pick_delay<=0. and not g.posting:
		steal_windup=.36
		swipe_cooldown=2.7
		g.feedback="Reach!  /  Protect ball"
	if steal_windup>0.:
		steal_windup=maxf(0.,steal_windup-dt)
		if steal_windup==0. and free and pressure_gap<1.55 and g.trick=="" and not g.posting and g.ball.position.y<1.1 and g.velocity.length()<2.:
			red_shot=false
			possession(g,true,2,"Stripped")
			return true
	block_time=maxf(0.,block_time-dt)
	pick_delay=maxf(0.,pick_delay-dt)
	screen_time-=dt
	if screen_time<=0.:screen=-1
	for i in 2:
		var goal=HOME[i]+Vector3(.48*sin(clock*1.4+i),0,1.28*cos(clock*1.1+i*PI))
		if absf(g.player.position.x-goal.x)<2.:goal=Vector3(0,0,3.9)
		if i==screen:
			goal=screen_goal
			if bots[i].position.distance_to(goal)<.27:
				pick_ready=true
				bots[i].set_meta("speed",Vector3.ZERO)
				g.feedback="Screen set"
		elif pick_delay>0. and i==receiver:goal=FLOOR+Vector3(1.,0,1.2)
		run_bot(i,goal,dt,4.25)
	for i in 3:
		var mark=g.player.position if i==0 else bots[i-1].position
		var goal=mark+(FLOOR-mark).normalized()*1.43
		if i==0:
			goal+=g.velocity*.14
			if screen>=0 and pick_ready and bots[screen].position.distance_to(bots[2].position)<1.48:
				pick_delay=.82
				receiver=screen
				screen=-1
				pick_ready=false
				g.feedback="Pick and roll"
			if pick_delay>.2:goal=bots[2].position
		if i==0 and g.state>=g.State.FLIGHT:goal=FLOOR+Vector3(.9,0,1.)
		if i!=0 and mark.distance_to(g.player.position)>3. and g.distance()<3.6:
			goal=goal.lerp(g.player.position.lerp(FLOOR,.4),.54)
		run_bot(2+i,goal,dt,5.28 if i==0 else 4.65,true)
		if i==0 and steal_windup>0.:bots[2].get_child(0).pose_frame(271 if steal_windup>.18 else 272)
		if block_time>0. and block_id==2+i:
			var defender=bots[block_id].get_child(0)
			defender.sequence([108,118,117,113,114,117,119],1.-block_time/.54)
			defender.position.y=.73*sin(PI*block_time/.54)
	space_players(g)
	if free and g.trick=="" and pick_delay<=0.:
		var toward=g.player.position.direction_to(bots[2].position)
		if pressure_gap<1.42 and g.velocity.dot(toward)>0.:
			g.velocity-=toward*g.velocity.dot(toward)*(.32 if g.posting else .68)
	if g.state==g.State.GATHER:
		contest=0.
		for i in range(2,5):
			var gap=bots[i].position-g.player.position
			var pressure=(1.-smoothstep(1.1,2.35,gap.length()))*maxf(0.,gap.normalized().dot((FLOOR-g.player.position).normalized()))
			contest=maxf(contest,pressure)
			if pressure>.68 and block_time<=0. and g.charge>.38 and g.charge<.43 and pick_delay<=0.:
				block_id=i
				block_time=.54
	else:contest=0.
	return false

var release_point=Vector3.ZERO

func shuffle(art,stride,rear):
	var base=283 if rear else 277
	art.pose_frame(base+[0,1,2,3,4,5,4,3,2,1][int(fposmod(stride,1.)*10.)])

func hand(g,body,art):
	var cam=g.art.camera.global_basis
	var palm=art.PALMS[art.cel]*art.pixel_size
	return body.position+cam.x*palm.x+cam.y*palm.y+cam.z*.13

func pass_step(g,dt):
	var u=clampf(timer/duration,0.,1.)
	var target=bots[receiver]
	var catcher=target.get_child(0)
	# Keep the weak side moving and close out toward the catch.
	for i in 3:
		var mark=g.player.position if i==0 else bots[i-1].position
		var cushion=1.69-.4*u if i==receiver+1 else 1.69
		run_bot(i+2,mark+(FLOOR-mark).normalized()*cushion,dt,3.7,true)
	var other=1-receiver
	run_bot(other,screen_goal if screen==other else HOME[other],dt,3.2)
	space_players(g)
	var passer=g.illustrated_guard
	passer.position=Vector3.ZERO
	var right=target.position.x>g.player.position.x
	passer.sequence([265,266,267,268,269,270] if right else [105,108,118,117,118,119],u)
	catcher.sequence([271,272,273,274,275,276],smoothstep(.65,1.,u))
	var end=hand(g,target,catcher)
	if u<.5:
		g.ball.position=release_point.lerp(hand(g,g.player,passer),1.-exp(-40.*dt))
		release_point=g.ball.position
	else:
		var flight=minf(1.,(u-.5)/.41)
		g.ball.position=release_point.lerp(end,flight)+Vector3.UP*.46*sin(PI*flight)
	if u>.55 and u<.86:
		for i in range(2,5):
			if bots[i].position.distance_to(g.ball.position.slide(Vector3.UP))<.64 and g.ball.position.y<2.12:
				red_shot=false
				possession(g,true,i,"Intercepted")
				return
	g.framing.track(g.art.camera,g.camera_home,g.player.position.lerp(target.position,u),Vector3.ZERO,g.ball.position,true,dt)
	if u>=1.:
		exchange(g,receiver)
		phase=Phase.ATTACK
		g.player.rotation.y=atan2(-g.player.position.x,FLOOR.z-g.player.position.z)
		g.recovery_start=g.player.to_local(end)
		g.recovery_duration=.18
		g.recovery_time=.18
		g.bounce=0.
		if screen_time>0.:
			screen=receiver
			pick_ready=true
			screen_goal=bots[receiver].position
		g.animate_player(0.)
		g.feedback="Catch"

func defend(g,dir,dt):
	if Input.is_action_just_pressed("team_pass") or Input.is_action_just_pressed("target_pass"):
		exchange(g,choose(g,dir))
	var box=Input.is_action_pressed("set_screen")
	var low=Input.is_action_pressed("hold_post")
	g.move(dir*(.5 if box else (.78 if low else 1.)),Input.is_action_pressed("sprint") and not low,dt)
	g.player.position=bounded(g.player.position)
	if swung and carrier!=2 and timer<1.1 and bots[2].get_meta("speed").length()<1. and g.player.position.distance_to(bots[2].position)<1.32:
		g.player.position=bounded(bots[2].position+g.player.position.direction_to(bots[2].position)*-1.32)
		g.feedback="Screen / Switch"
	var handler=bots[carrier]
	var gap=handler.position-g.player.position
	reach=maxf(0.,reach-dt)
	jump=maxf(0.,jump-dt)
	if Input.is_action_just_pressed("jump_play") and jump<=0.:jump=.6
	if phase in [Phase.SWING,Phase.DEFEND] and Input.is_action_just_pressed("shoot") and reach<=0.:
		reach=.61
		if phase==Phase.DEFEND and gap.length()<(1.66 if low else 1.36) and g.ball.position.y<1.14:
			red_shot=true
			possession(g,false,-1,"Steal")
			return
		if phase==Phase.DEFEND and gap.length()<1.6 and g.ball.position.y>1.45:
			check_ball(g,true,"Reach-in foul / Red ball")
			return
		g.feedback="Reach missed"
	if clear_needed:
		timer=0.
		if remaining<8.:lane=-1. if g.player.position.x>0. else 1.
	elif phase==Phase.DEFEND and timer<.4:
		shoots_at=1.54 if gap.length()>3.4 else 2.18
	for i in range(2,5):
		var goal=Vector3((1. if i==4 else -1.)*4.8,0,.6+sin(clock*1.8+i))
		if i==2:goal=Vector3(0,0,2.8)
		if i==carrier:
			goal=Vector3(lane*1.65,0,-2.76)
			if clear_needed:goal=Vector3(lane*6.,0,5.)
			elif swung and outside(handler.position) and openness(g,carrier)>2.35:
				goal=handler.position
			elif timer>shoots_at-.45:goal=handler.position
			elif gap.length()<2.:goal.x+=2.1*signf(gap.x+.01)
		elif i!=2 and not swung:goal.z=2.65
		elif i==2 and swung and timer<1.1:
			goal=handler.position.lerp(FLOOR,.32)
		if phase!=Phase.DEFEND:goal=bots[i].position
		if i==carrier and phase==Phase.DEFEND and gap.length()<1.44 and low and not clear_needed:
			goal=handler.position+Vector3(lane*2.,0,0.)
		run_bot(i,goal,dt,4.8 if i==carrier else 4.1)
	for i in 2:
		var mark=bots[i+3].position
		if carrier==i+3 and gap.length()<2.:mark=bots[2].position
		run_bot(i,mark+(FLOOR-mark).normalized()*1.45,dt,3.6,true)
	space_players(g)
	var art=handler.get_child(0)
	if phase==Phase.DEFEND:
		var load=smoothstep(shoots_at-.44,shoots_at,timer)
		var cycle=fposmod(clock*2.1,1.)
		var bounce=4.*cycle*(1.-cycle)
		art.sequence([87,86,88,80,84,88,86,87],cycle)
		var palm=art.PALMS[art.cel]*art.pixel_size
		var cam=g.art.camera.global_basis
		var top=handler.position+cam.x*palm.x+cam.y*(palm.y-.14)+cam.z*.13
		g.ball.position=(handler.position+Vector3(-.76,.2,.4)).lerp(top,bounce)
		if load>0.:
			art.sequence([108,118,117,113,114],load)
			g.ball.position=g.ball.position.lerp(hand(g,handler,art),smoothstep(0.,.26,load))
		if not swung and timer>.89 and gap.length()<3.45 and remaining>3.2:
			swung=true
			source=g.ball.position
			receiver=3 if openness(g,3)>openness(g,4) else 4
			if receiver==carrier:receiver=2
			lane=signf(bots[receiver].position.x+.01)
			phase=Phase.SWING
			timer=0.
		elif timer>=shoots_at:
			value=2 if outside(handler.position) else 1
			var front=gap.normalized().dot((handler.position-FLOOR).normalized())>.25
			if front and gap.length()<2.05 and jump>.1 and jump<.49:
				loose(g,true,Vector3(-lane*3.,1.7,3.),"Swat!",true)
				return
			var close=handler.position.distance_to(g.player.position)<2.05
			var covered=close and front and (low or jump>.08 or gap.length()<1.42)
			source=g.ball.position
			shot_good=not covered and (openness(g,carrier)>1.36 or handler.position.distance_to(FLOOR)<2.2)
			destination=g.RIM if shot_good else g.RIM+Vector3(.58,0,0)
			phase=Phase.SHOT
			timer=0.
			g.feedback="Contested" if covered else "Open shot"
	elif phase==Phase.SWING:
		var u=minf(1.,timer/.38)
		var catcher=bots[receiver].get_child(0)
		catcher.sequence([271,272,273,274,275,276],u)
		g.ball.position=source.lerp(hand(g,bots[receiver],catcher),u)+Vector3.UP*.52*sin(PI*u)
		if u>.15 and u<.91 and g.ball.position.slide(Vector3.UP).distance_to(g.player.position)<.98 and (low or reach>.18 or jump>0.):
			red_shot=true
			possession(g,false,-1,"Intercepted")
			return
		if u>=1.:
			carrier=receiver
			phase=Phase.DEFEND
			timer=0.
	elif phase==Phase.SHOT:
		if timer<.48:art.sequence([114,115,117,118,119,108],timer/.48)
		var u=minf(1.,timer/.88)
		g.ball.position=source.lerp(destination,u)+Vector3.UP*1.65*sin(PI*u)
		var to_ball=g.ball.position-g.player.position
		if jump>.08 and jump<.49 and to_ball.slide(Vector3.UP).length()<1.05 and to_ball.y<3.29:
			if u<.44:
				loose(g,true,Vector3(2.,2.,3.),"Swat!",true)
				return
			if u>.55 and timer<=.88 and g.ball.position.y>=g.RIM.y:
				points(g,true)
				if phase!=Phase.FINAL:g.feedback="Goaltending / Red +"+str(value)
				return
		if timer>.88:g.ball.position.y-=minf(2.8,(timer-.88)*6.)
		if timer>.88 and not shot_good:
			loose(g,true,Vector3(lane*2.7,3.2,3.6),"Rebound!")
			return
		if timer>1.16:
			g.art.net_time=0.
			points(g,true)
	g.animate_player(dt)
	g.illustrated_guard.position=Vector3.ZERO
	if g.velocity.length()<3.8:shuffle(g.illustrated_guard,g.illustrated_guard.step,gap.z<0)
	if reach>.36:g.illustrated_guard.show_cel(4,1 if gap.x>0 else 2,1,false)
	if jump>0.:
		g.illustrated_guard.sequence([108,118,117,113,114,115,117,118,119],1.-jump/.6)
		g.illustrated_guard.position.y=.72*sin(PI*jump/.6)

func step(g,dir,dt):
	timer+=dt
	clock+=dt
	if rules(g,dt/g.COURT_SPEED):return true
	match phase:
		Phase.FINAL:return true
		Phase.BOARD:board(g,dir,dt)
		Phase.ATTACK:return attack(g,dir,dt)
		Phase.PASS:pass_step(g,dt)
		Phase.CHECK:
			g.ball.position.y=maxf(.20,g.ball.position.y-dt*4.)
			if g.dunk>=0.:
				g.update_dunk(dt)
				g.animate_player(dt)
				g.illustrated_guard.position=Vector3.ZERO
			elif g.launched:
				g.shot_step(dt)
				g.animate_player(dt)
			else:g.art.atmosphere(dt,g.clock,g.player.position,0.)
			if timer>.68:
				g.reset()
				reset(g,next_red)
		_:defend(g,dir,dt)
	return true

func display(g):
	g.hud.match_score=score if enabled else Vector2i(-1,-1)
	if not enabled:return
	var red=phase in [Phase.DEFEND,Phase.SWING,Phase.SHOT]
	g.hud.match_status=("GAME OVER" if phase==Phase.FINAL else ("REBOUND" if phase==Phase.BOARD else ("CLEAR" if clear_needed else ("RED" if red else "BLUE"))+"   /   "+str(ceili(remaining))+"s"))
	g.hud.red_ball=red or (phase==Phase.CHECK and not next_red)
	if phase==Phase.FINAL:
		g.illustrated_guard.leather.position=g.ball.position
		g.info.text="First to 11     /     R or View to restart"
		return
	if phase!=Phase.ATTACK:
		var ball=g.illustrated_guard.leather
		ball.position=g.ball.position
		ball.basis=g.art.camera.global_basis.scaled(Vector3.ONE*.4)
		g.shadow.position=Vector3(g.ball.position.x,.04,g.ball.position.z)
	if phase==Phase.BOARD:
		g.info.text="Y  Rebound     B  Box out     A  Switch" if g.controls.using_pad else "J  Rebound     H  Box out     Tab  Switch"
		return
	if g.controls.using_pad:
		g.info.text="LS Move    RT Sprint    LT Guard    A / RB Switch    X Steal    Y Block    B Box out    RS click Solo" if red else "LS Move    RT Sprint    RS Dribble    A / RB Pass    LB Pick    B Pass + pick    X Shoot    Y Dunk    RS click Solo"
	else:
		g.info.text="WASD Move   Shift Sprint   Tab Switch   Space Steal   J Block   H Box out   T Solo   R Reset" if red else "WASD Move   Shift Sprint   Tab / E Pass   L Pick   H Pass + pick   Space Shoot   F Layup   G Dunk   T Solo   R Reset"

# One basket, first to 11. Both teams use the painted arc in asphalt.gdshader.
const ARC=7.85
const LIMIT=12.
var remaining=LIMIT
var clear_needed=false
var value=1
var red_shot=false
var loose_velocity=Vector3.ZERO
var steal_windup=0.
var swipe_cooldown=0.
var pick_delay=0.
var pick_ready=false
var paint_time=0.
var block_id=-1
var block_time=0.
var shoots_at=2.18
var lane=1.

func outside(p):
	return p.slide(Vector3.UP).distance_to(FLOOR)>ARC+.042

func points(g,red):
	if red:score.y+=value
	else:score.x+=value
	var team="Red" if red else "Blue"
	check_ball(g,not red,team+" +"+str(value))
	if maxi(score.x,score.y)>=11:
		phase=Phase.FINAL
		g.feedback=team+" wins!   R / View to restart"

func possession(g,red,id,message):
	var changed=red!=red_shot
	steal_windup=0.
	swipe_cooldown=1.25
	var spot=g.player.position.slide(Vector3.UP)
	var catch_pos=g.ball.position
	var saved_clock=g.clock
	g.reset()
	g.clock=saved_clock
	g.player.position=spot
	if not red and id>=0:exchange(g,id)
	if red:
		carrier=id
		g.state=g.State.FLIGHT
		g.player.rotation.y=0.
	else:
		g.recovery_start=g.player.to_local(catch_pos)
		g.recovery_time=.18
		g.recovery_duration=.18
	g.ball.position=catch_pos
	phase=Phase.DEFEND if red else Phase.ATTACK
	if changed or not keep_clock:remaining=LIMIT
	keep_clock=false
	timer=0.
	swung=false
	jump=0.
	reach=0.
	block_time=0.
	paint_time=0.
	screen=-1
	pick_delay=0.
	contest=0.
	clear_needed=changed and not outside(bots[id].position if red else g.player.position)
	g.feedback=message+(" / Clear" if clear_needed else "")
	g.animate_player(0.)
	g.player.reset_physics_interpolation()

func loose(g,red,v,message,blocked=false):
	keep_clock=blocked
	phase=Phase.BOARD
	red_shot=red
	loose_velocity=v
	g.eligible=false
	g.launched=false
	g.state=g.State.FLIGHT
	g.player.position.y=0.
	g.feedback=message
	timer=0.

func board(g,dir,dt):
	if keep_clock:
		remaining=maxf(0.,remaining-dt/g.COURT_SPEED)
		if remaining<=0.:
			check_ball(g,not red_shot,"Shot clock")
			return
	var box=Input.is_action_pressed("set_screen")
	if Input.is_action_just_pressed("team_pass"):exchange(g,choose(g,dir))
	jump=maxf(0.,jump-dt)
	if jump<=0. and Input.is_action_just_pressed("jump_play"):jump=.6
	g.move(dir*(.48 if box else 1.),Input.is_action_pressed("sprint"),dt)
	g.player.position=bounded(g.player.position)
	loose_velocity.y-=14.*dt
	g.ball.position+=loose_velocity*dt
	var b=g.ball.position
	if absf(b.x)>9.6 or b.z>8.1 or b.z< -5.65:
		check_ball(g,red_shot if keep_clock else not red_shot,"Out of bounds")
		return
	if b.y<.2:
		g.ball.position.y=.2
		loose_velocity.y=absf(loose_velocity.y)*.52
		loose_velocity*=.76
	var floor_ball=b.slide(Vector3.UP)
	var aim=bounded(floor_ball+loose_velocity.slide(Vector3.UP)*.22)
	for i in 5:
		var goal=aim
		if i in [1,4]:goal+=Vector3(1.1 if i==4 else -1.1,0,.38)
		if box and i>=2 and (bots[i].position-g.player.position).dot(aim-g.player.position)<0. and bots[i].position.distance_to(g.player.position)<1.8:
			goal=bots[i].position
		run_bot(i,goal,dt,4.9 if i>=2 else 4.35)
	space_players(g)
	g.animate_player(dt)
	g.illustrated_guard.position=Vector3.ZERO
	var best=-INF
	var winner=-2
	for i in range(-1,5):
		var body=g.player if i<0 else bots[i]
		var d=body.position.distance_to(floor_ball)
		var lift=sin(PI*jump/.6) if i<0 else (sin(PI*clampf((timer-.12)/.6,0.,1.)) if d<1.9 else 0.)
		if lift>0.:
			var art=g.illustrated_guard if i<0 else body.get_child(0)
			art.sequence([108,118,117,113,114],lift)
			art.position.y=.8*lift
		if timer<.13 or loose_velocity.y>.6 or b.y>1.38+1.54*lift or d>1.04+.39*lift:continue
		var priority=lift*.66-d+(.36 if i<0 and box else 0.)
		if priority>best:
			best=priority
			winner=i
	if winner!=-2:
		possession(g,winner>=2,winner,"Red board" if winner>=2 else "Blue board")
	elif timer>5.:check_ball(g,not red_shot,"Loose ball")

func rules(g,dt):
	var red=phase in [Phase.DEFEND,Phase.SWING]
	if phase not in [Phase.ATTACK,Phase.PASS,Phase.DEFEND,Phase.SWING]:return false
	var p=bots[carrier].position if red else g.player.position
	if phase in [Phase.ATTACK,Phase.DEFEND] and outside(p) and clear_needed:
		clear_needed=false
		g.feedback="Cleared"
	if not red and phase==Phase.ATTACK:
		if clear_needed and (g.state!=g.State.DRIBBLE or g.dunk>=0.):
			check_ball(g,true,"Did not clear")
			return true
		if g.state>=g.State.FLIGHT or g.dunk>=0. or g.makes>made:return false
		if g.state==g.State.DRIBBLE:
			value=2 if outside(p) else 1
			if absf(p.x)>=8.855 or p.z>=7.505 or p.z<=-5.075:
				check_ball(g,true,"Out of bounds")
				return true
	remaining=maxf(0.,remaining-dt)
	paint_time=paint_time+dt if absf(p.x)<3.2 and p.z<1.1 and phase in [Phase.ATTACK,Phase.DEFEND] else 0.
	if remaining<=0. or paint_time>=3.:
		check_ball(g,not red,"Shot clock" if remaining<=0. else "Three seconds")
		return true
	return false

func openness(g,i):
	var d=g.player.position.distance_to(bots[i].position)
	for j in 2:d=minf(d,bots[j].position.distance_to(bots[i].position))
	return d
