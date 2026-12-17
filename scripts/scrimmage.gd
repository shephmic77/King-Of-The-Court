extends RefCounted

# The active player stays on the original practice controller. Catching a pass
# exchanges court positions with a teammate, preserving the chimp's abilities.
enum Phase { ATTACK, PASS, DEFEND, SWING, SHOT, CHECK }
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
var checked=false
var next_red=false
var shot_good=false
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
	screen=-1
	screen_time=0.
	jump=0.
	reach=0.
	carrier=2
	swung=false
	checked=false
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
	phase=Phase.CHECK
	next_red=red
	timer=0.
	g.feedback=message

func attack(g,dir,dt):
	var free=g.state==g.State.DRIBBLE and not g.launched and g.dunk<0.
	if g.makes>made:
		made=g.makes
		score.x+=1
		check_ball(g,true,"Blue scores")
		return true
	if g.state>=g.State.FLIGHT and g.dunk<0.:
		checked=true
		if g.age>2. or (g.state==g.State.LOOSE and g.age>1.4):
			check_ball(g,true,"Red rebound")
			return true
	elif checked and free:
		checked=false
		g.feedback="Offensive rebound"
	if free and Input.is_action_just_pressed("call_screen"):
		screen=choose(g,dir)
		screen_time=2.8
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
	screen_time-=dt
	if screen_time<=0.:screen=-1
	for i in 2:
		var goal=HOME[i]+Vector3(.48*sin(clock*1.4+i),0,1.28*cos(clock*1.1+i*PI))
		if absf(g.player.position.x-goal.x)<2.:goal=Vector3(0,0,3.9)
		if i==screen:goal=screen_goal
		run_bot(i,goal,dt,4.25)
	for i in 3:
		var mark=g.player.position if i==0 else bots[i-1].position
		var goal=mark+(FLOOR-mark).normalized()*1.69
		if i==0:
			goal.x+=.79*cos(clock*1.6)
			if screen>=0 and bots[screen].position.distance_to(bots[2].position)<1.26:
				goal=bots[2].position
		if i==0 and g.state>=g.State.FLIGHT:goal=FLOOR+Vector3(.9,0,1.)
		run_bot(2+i,goal,dt,4.18 if i==0 else 3.7,true)
	space_players(g)
	if g.state==g.State.GATHER:
		contest=0.
		for i in range(2,5):
			var gap=bots[i].position-g.player.position
			var pressure=(1.-smoothstep(1.1,2.35,gap.length()))*maxf(0.,gap.normalized().dot((FLOOR-g.player.position).normalized()))
			contest=maxf(contest,pressure)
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
	var handler=bots[carrier]
	var gap=handler.position-g.player.position
	reach=maxf(0.,reach-dt)
	jump=maxf(0.,jump-dt)
	if Input.is_action_just_pressed("jump_play") and jump<=0.:jump=.6
	if phase==Phase.DEFEND and Input.is_action_just_pressed("shoot") and reach<=0.:
		reach=.61
		if gap.length()<(1.66 if low else 1.36) and g.ball.position.y<1.14:
			check_ball(g,false,"Steal  /  Blue ball")
			return
		g.feedback="Reach missed"
	for i in range(2,5):
		var goal=Vector3((1. if i==4 else -1.)*4.8,0,.6+sin(clock*1.8+i))
		if i==2:goal=Vector3(0,0,2.8)
		if i==carrier:goal=Vector3(1.25*sin(clock*2.1),0,-2.35)
		if phase!=Phase.DEFEND:goal=bots[i].position
		run_bot(i,goal,dt,3.2)
	for i in 2:
		var mark=bots[i+3].position
		if carrier==i+3 and gap.length()<2.:mark=bots[2].position
		run_bot(i,mark+(FLOOR-mark).normalized()*1.45,dt,3.6,true)
	space_players(g)
	var art=handler.get_child(0)
	if phase==Phase.DEFEND:
		var load=smoothstep(1.74,2.18,timer)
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
		if not swung and timer>1.18:
			swung=true
			source=g.ball.position
			receiver=3 if bots[3].position.distance_to(g.player.position)>bots[4].position.distance_to(g.player.position) else 4
			phase=Phase.SWING
			timer=0.
		elif timer>=2.18:
			var close=handler.position.distance_to(g.player.position)<2.05
			var covered=close and (low or jump>.08 or box)
			source=g.ball.position
			shot_good=not covered
			destination=g.RIM if shot_good else g.RIM+Vector3(.58,0,0)
			phase=Phase.SHOT
			timer=0.
			g.feedback="Contested" if covered else "Open shot"
	elif phase==Phase.SWING:
		var u=minf(1.,timer/.38)
		var catcher=bots[receiver].get_child(0)
		catcher.sequence([271,272,273,274,275,276],u)
		g.ball.position=source.lerp(hand(g,bots[receiver],catcher),u)+Vector3.UP*.52*sin(PI*u)
		if u>=1.:
			carrier=receiver
			phase=Phase.DEFEND
			timer=0.
	elif phase==Phase.SHOT:
		if timer<.48:art.sequence([114,115,117,118,119,108],timer/.48)
		var u=minf(1.,timer/.88)
		g.ball.position=source.lerp(destination,u)+Vector3.UP*1.65*sin(PI*u)
		if timer>.88:g.ball.position.y-=minf(2.8,(timer-.88)*6.)
		if timer>1.28:
			if shot_good:
				score.y+=1
				g.art.net_time=0.
			check_ball(g,false,"Red scores" if shot_good else "Stop  /  Blue ball")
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
	match phase:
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
	g.hud.red_ball=red or (phase==Phase.CHECK and not next_red)
	if phase!=Phase.ATTACK:
		var ball=g.illustrated_guard.leather
		ball.position=g.ball.position
		ball.basis=g.art.camera.global_basis.scaled(Vector3.ONE*.4)
		g.shadow.position=Vector3(g.ball.position.x,.04,g.ball.position.z)
	if g.controls.using_pad:
		g.info.text="LS Move    RT Sprint    LT Guard    A / RB Switch    X Steal    Y Block    B Box out    RS click Solo" if red else "LS Move    RT Sprint    RS Dribble    A / RB Pass    LB Call screen    X Shoot    Y Dunk    RS click Solo"
	else:
		g.info.text="WASD Move   Shift Sprint   Tab Switch   Space Steal   J Block   H Box out   T Solo   R Reset" if red else "WASD Move   Shift Sprint   Tab / E Pass   L Screen   Space Shoot   F Layup   G Dunk   T Solo   R Reset"
