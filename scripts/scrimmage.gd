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
var box_score=[Vector2i.ZERO,Vector2i.ZERO,Vector2i.ZERO,Vector2i.ZERO]
var catch_age=10.
var assisted=false
var made=0
var contest=0.
var paint_pressure=0.
var lane_reads=[0.,0.,0.]
var shot_logged=false
var return_cut=-1
var return_time=0.
var help_id=-1
var help_time=0.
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
		art.scale=Vector3.ONE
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
		body.set_meta("steer",Vector3.ZERO)
		body.set_meta("stride",i*.15)
	reset(g,false)

func reset(g,red):
	catch_age=10.
	assisted=false
	phase=Phase.DEFEND if red else Phase.ATTACK
	repeat_boards=0
	if red:play_number+=1
	timer=0.
	clock=0.
	remaining=LIMIT
	keep_clock=false
	clear_needed=false
	rim_hit=false
	contest_jump=[0.,0.]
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
	new_play()
	cut_side=posmod(score.x+score.y,2)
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
		body.set_meta("steer",Vector3.ZERO)
		if red and i!=2:body.position.z+=-1.55 if i<2 else 1.55
		body.get_child(0).show_cel(0,0 if (i<2)!=red else 3,1,false)
		if body.has_meta("visual_angle"):body.remove_meta("visual_angle")
		body.reset_physics_interpolation()
	g.illustrated_guard.scale=Vector3.ONE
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

# Leave a driving lane in front of either ball handler. Keep screens intentional.
func space_off_ball(body,goal,owner,velocity):
	var p=owner.slide(Vector3.UP)
	var lead=p+velocity.slide(Vector3.UP).limit_length(5.)*.32
	var nearest=Geometry3D.get_closest_point_to_segment(goal,p,lead) if p.distance_to(lead)>.02 else p
	var side=signf(body.position.x-p.x)
	if absf(side)<.1:side=1.
	if goal.distance_to(nearest)<3.55:
		var wing=Vector3(side*6.9,0,1.12)
		if wing.distance_to(lead)<3.8:wing=Vector3(side*1.55,0,4.58)
		return wing
	var gap=body.position-lead
	if gap.length()<3.2 and gap.dot(goal-body.position)<0.:
		return body.position+Vector3(side*2.8,0,1.1)
	return goal

func run_bot(i,goal,dt,speed,defend=false):
	var body=bots[i]
	speed*=pace(i)
	var old=body.position
	var current=body.get_meta("speed")
	var desired_velocity=((bounded(goal)-old)*4.).limit_length(speed)
	# Ease into the cut before braking. Keep the simulation responsive to contact.
	var steer=body.get_meta("steer",current).lerp(desired_velocity,1.-exp(-dt*24.))
	if stagger[i]>0. or desired_velocity.length()<.25:steer=desired_velocity
	body.set_meta("steer",steer)
	var v=current.move_toward(steer,dt*20.)
	v=edge_push(old,v,dt)
	body.position=bounded(old+v*dt)
	body.set_meta("speed",v)
	var art=body.get_child(0)
	art.position=Vector3.ZERO
	art.rotation.z=0.
	var speed_now=v.length()
	var stride=fposmod(body.get_meta("stride")+old.distance_to(body.position)/clampf(1.4+.34*speed_now,1.5,3.),1.)
	body.set_meta("stride",stride)
	var running=speed_now>(.35 if body.get_meta("running",false) else .65)
	body.set_meta("running",running)
	var slide=defend and speed_now<(4.03 if body.get_meta("slide",false) else 3.47)
	body.set_meta("slide",slide)
	if slide:
		shuffle(art,stride,i<2)
	elif running:
		var desired=atan2(v.x,v.z)
		var angle=rotate_toward(body.get_meta("visual_angle",desired),desired,dt*12.)
		body.set_meta("visual_angle",angle)
		if i==carrier and phase==Phase.DEFEND and absf(angle_difference(angle,desired))>.35:
			art.drawn_yaw=angle
			art.turn_age=.06
			art.pivot_pose()
			return
		var sector=body.get_meta("heading",-1)
		if sector<0 or absf(angle_difference(sector*PI/4.,angle))>.51:
			sector=posmod(roundi(angle*4./PI),8)
			body.set_meta("heading",sector)
		if i!=carrier or phase!=Phase.DEFEND:
			art.empty_run(sector,stride)
			return
		if sector in [3,5]:
			art.diagonal_drive(sector,stride)
			return
		var first=[145,139,133,127,121,163,157,151][sector]
		var passing=169+sector*2
		var push=185+sector*4
		art.sequence([push+1,first,first+1,first+2,passing,passing+1,first+5,first+4,first+3,push+2],stride)
	else:
		art.pose_frame(271 if (i>=2)==(phase in [Phase.ATTACK,Phase.PASS]) else 288)

func space_players(g):
	for i in 5:
		var node=bots[i]
		for other in [g.player]+bots.slice(0,i):
			var delta=(node.position-other.position).slide(Vector3.UP)
			if delta.length()<1.27:
				if delta.length()<.001:delta=Vector3.RIGHT if i%2 else Vector3.LEFT
				var j=5 if other==g.player else bots.find(other)
				var force_a=mass[i]*(.32 if stagger[i]>0. else 1.)
				if j==5 and stagger[i]>0.:force_a*=.15
				var force_b=mass[j]*(.32 if stagger[j]>0. else 1.)
				if (i==screen and pick_ready) or (i==picker and pick_set>=0. and timer-pick_set<.61):force_a*=2.
				if j==5 and (g.posting or Input.is_action_pressed("set_screen")):force_b*=1.65
				var penetration=(1.27-delta.length())*delta.normalized()
				var share=force_b/(force_a+force_b)
				if j==5 and (g.state==g.State.GATHER or g.dunk>=0. or g.launched or phase==Phase.PASS):share=1.
				node.position=bounded(node.position+penetration*share)
				if share<1.:
					var shifted=bounded(other.position-penetration*(1.-share))
					shifted.y=other.position.y
					other.position=shifted

func choose(g,dir):
	var best=-INF
	var pick=0
	for i in 2:
		var line=bots[i].position-g.player.position
		var weight=dir.normalized().dot(line.normalized())*10.-line.length()*.12
		if phase==Phase.ATTACK and (Input.is_action_just_pressed("team_pass") or Input.is_action_just_pressed("target_pass")):
			var room=4.
			var risk=0.
			for j in range(2,5):
				var foot=bots[j].position
				room=minf(room,foot.distance_to(bots[i].position))
				var lane_point=Geometry3D.get_closest_point_to_segment(foot,g.player.position,bots[i].position)
				risk=maxf(risk,1.-smoothstep(.3,1.35,lane_point.distance_to(foot)))
			weight+=room-risk*3.4
			if i==roll and roll_left>0. and room>1.6:weight+=1.7
		if weight>best:
			best=weight
			pick=i
	return pick

func exchange(g,i):
	for stats in [heat,energy,balance,stagger,mass]:
		var old_stat=stats[i]
		stats[i]=stats[5]
		stats[5]=old_stat
	var mate=bots[i]
	var from_rig=g.illustrated_guard.get_node_or_null("InkBones")
	var to_rig=mate.get_child(0).get_node_or_null("InkBones")
	if from_rig and to_rig:from_rig.exchange_state(to_rig)
	mate.get_child(0).scale=Vector3.ONE
	g.illustrated_guard.scale=Vector3.ONE
	var old=g.player.position
	g.player.position=mate.position
	mate.position=bounded(old)
	# Preserve the incoming runner's momentum when control changes hands.
	var arriving=mate.get_meta("speed")
	var stride=mate.get_meta("stride")
	mate.set_meta("stride",g.illustrated_guard.step)
	g.illustrated_guard.step=stride
	g.illustrated_guard.last=g.player.position
	if g.velocity.length()>.3:mate.set_meta("visual_angle",atan2(g.velocity.x,g.velocity.z))
	elif mate.has_meta("visual_angle"):mate.remove_meta("visual_angle")
	mate.set_meta("speed",g.velocity)
	mate.set_meta("steer",g.velocity)
	g.velocity=arriving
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
	if free:catch_age+=dt
	if g.state==g.State.GATHER or g.dunk>=0.:assisted=catch_age<1.65
	var kick=g.state==g.State.GATHER and g.finish.kind!="" and not g.launched and g.charge<g.finish.plant
	if free:
		paint_pressure=0.
		shot_logged=false
	if not shot_logged and (g.dunk>=0. or (g.state==g.State.GATHER and g.charge>.24 and g.finish.kind!="")):
		remember_drive(g.player.position.x)
		shot_logged=true
	if g.makes>made:
		made=g.makes
		points(g,false)
		return true
	if g.state>=g.State.FLIGHT and g.dunk<0.:
		# During release the ink ball eases out of the palm for 105 ms.
		# Test the rendered center and begin the deflection there too.
		var visible_ball=g.illustrated_guard.leather.position
		if block_time>.205 and block_time<.31 and block_id>=2 and g.age<.075 and coverage(g.player.position.slide(Vector3.UP),bots[block_id].position)>.91 and visible_ball.y<2.96 and visible_ball.slide(Vector3.UP).distance_to(bots[block_id].position)<1.14:
			g.ball.position=visible_ball
			loose(g,false,Vector3(2.,2.,3.),"Blocked!",true)
			return true
		if not rim_hit and g.motion.y<0. and visible_ball.y>=3. and visible_ball.y<3.22:
			if block_id>=2 and bots[block_id].position.distance_to(visible_ball.slide(Vector3.UP))<.65 and block_time>.235 and block_time<.315:
				g.ball.position=visible_ball
				loose(g,false,Vector3(2.,2.,3.),"Late swat!",true)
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
		screen_goal=bounded(bots[2].position+Vector3(-1.22 if screen==0 else 1.22,0,.12))
		g.feedback="Screen coming"
	var pass_now=(free or kick) and (Input.is_action_just_pressed("team_pass") or Input.is_action_just_pressed("target_pass") or (free and Input.is_action_just_pressed("set_screen")))
	if pass_now:
		if kick:
			g.state=g.State.DRIBBLE
			g.finish.kind=""
			g.automatic=false
			g.charge=0.
			paint_pressure=0.
		receiver=choose(g,dir)
		screen=-1
		screen_time=1.6 if Input.is_action_just_pressed("set_screen") else 0.
		source=g.illustrated_guard.leather.position
		release_point=source
		duration=.24+source.distance_to(bots[receiver].position)/19.
		phase=Phase.PASS
		timer=0.
		g.feedback="Kick out" if kick else "Pass"
		g.velocity=Vector3.ZERO
		g.trick=""
		g.queued=""
		return true
	swipe_cooldown=maxf(0.,swipe_cooldown-dt)
	var pressure_gap=bots[2].position.distance_to(g.player.position)
	if free and pressure_gap<1.56 and swipe_cooldown<=0. and pick_delay<=0. and not g.posting:
		steal_windup=.36
		swipe_cooldown=3.9
		g.feedback="Reach!  /  Protect ball"
	if steal_windup>0.:
		steal_windup=maxf(0.,steal_windup-dt)
		if steal_windup==0. and free:
			if not exposed(bots[2].position,g.ball.position) or g.trick!="" or g.posting or g.velocity.length()>1.55:
				missed_reach(2)
				g.feedback="Drive!"
			else:
				red_shot=false
				possession(g,true,2,"Stripped")
				return true
	block_time=maxf(0.,block_time-dt)
	seal_left=maxf(0.,seal_left-dt)
	pick_delay=maxf(0.,pick_delay-dt)
	screen_time-=dt
	if screen_time<=0.:screen=-1
	support(g,dt,free)
	var read=lane_reads[lane_index(g.player.position.x)]
	var drives_in=g.velocity.dot(g.player.position.direction_to(FLOOR))>1.1 or kick
	help_time=maxf(0.,help_time-dt)
	if help_time<=0.:
		help_id=-1
		var beaten=coverage(g.player.position.slide(Vector3.UP),bots[2].position)<.25
		if (free or kick) and g.distance()<4.6+read and (beaten or drives_in and read>.32) and pick_delay<.42:
			var spot=g.player.position.lerp(FLOOR,.42)
			help_id=3 if bots[3].position.distance_to(spot)<bots[4].position.distance_to(spot) else 4
			help_time=.54
			if read>.32:g.feedback="Help coming"
	for i in 3:
		var mark=g.player.position if i==0 else bots[i-1].position
		var goal=mark+(FLOOR-mark).normalized()*1.43
		if i==0:
			goal+=g.velocity*.14
			if drives_in and g.distance()<6.:
				goal+=g.player.position.direction_to(FLOOR)*.48*read
			if screen>=0 and pick_ready and bots[screen].position.distance_to(bots[2].position)<1.48:
				seal=screen+3
				seal_left=.88
				pick_delay=.82
				start_roll(screen)
				g.feedback="Pick and roll"
			if pick_delay>.2:goal=bots[2].position
		if i==0 and g.state>=g.State.FLIGHT:goal=FLOOR+Vector3(.9,0,1.)
		if i!=0:
			goal+=bots[i-1].get_meta("speed")*.14
			if i+2==seal and seal_left>0. and free:
				goal=g.player.position.lerp(FLOOR,.21)+g.velocity*.13
			elif i+2==help_id and help_time>0.:
				goal=g.player.position.lerp(FLOOR,.42).slide(Vector3.UP)
			elif mark.distance_to(FLOOR)>4.:
				goal=goal.lerp(mark.lerp(g.player.position,.27),.42)
		run_bot(2+i,goal,dt,5.28 if i==0 else 4.65,true)
		if i==0 and steal_windup>0.:bots[2].get_child(0).pose_frame(271 if steal_windup>.18 else 272)
		if block_time>0. and block_id==2+i:
			var defender=bots[block_id].get_child(0)
			defender.sequence([108,118,117,113,114,117,119],1.-block_time/.54)
			defender.position.y=.73*sin(PI*block_time/.54)
	space_players(g)
	if free and g.trick=="" and pick_delay<=0.:
		var toward=g.player.position.direction_to(bots[2].position)
		if stagger[2]<=0. and pressure_gap<1.42 and g.velocity.dot(toward)>0.:
			g.velocity-=toward*g.velocity.dot(toward)*(.32 if g.posting else .68)
	if g.state==g.State.GATHER:
		contest=0.
		for i in range(2,5):
			var pressure=coverage(g.player.position.slide(Vector3.UP),bots[i].position)*(.15 if stagger[i]>0. else 1.)
			contest=maxf(contest,pressure)
			var set_feet=bots[i].get_meta("speed").length()<2.6 and balance[i]>.7 and stagger[i]<=0.
			var read_time=.215 if set_feet and mass[i]>=1. else .126
			if pressure>.74 and block_time<=0. and g.charge>g.ideal-read_time and g.charge<g.ideal-read_time+.055 and pick_delay<=0.:
				block_id=i
				block_time=.54
		if g.finish.kind!="":
			paint_pressure=move_toward(paint_pressure,contest,dt*(2.15 if contest>paint_pressure else 5.))
	else:contest=0.
	return false

var release_point=Vector3.ZERO

func shuffle(art,stride,rear):
	var base=283 if rear else 277
	art.pose_frame(base+[0,1,2,3,4,5,4,3,2,1][int(fposmod(stride,1.)*10.)])

func hand(g,body,art):
	var cam=g.art.camera.global_basis
	var palm=art.PALMS[art.cel]*art.pixel_size*art.scale.x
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
			if bots[i].position.distance_to(g.ball.position.slide(Vector3.UP))<.43 and g.ball.position.y<1.86 and stagger[i]<=0.:
				red_shot=false
				possession(g,true,i,"Intercepted")
				return
	g.framing.track(g.art.camera,g.camera_home,g.player.position.lerp(target.position,u),Vector3.ZERO,g.ball.position,true,dt)
	if u>=1.:
		exchange(g,receiver)
		value=2 if outside(g.player.position) else 1
		seal_left=0.
		catch_age=0.
		# The nearest defender at the catch closes out. The original
		# defender tracks the passer's cut instead of crossing the court.
		var d=receiver+3
		if bots[d].position.distance_to(g.player.position)<bots[2].position.distance_to(g.player.position):
			var old=bots[2]
			bots[2]=bots[d]
			bots[d]=old
			for stats in [heat,energy,balance,stagger,mass]:
				var saved=stats[2]
				stats[2]=stats[d]
				stats[d]=saved
		help_time=0.
		help_id=-1
		steal_windup=0.
		block_time=0.
		pick_delay=0.
		return_cut=receiver
		return_time=1.48 if screen_time<=0. and bots[receiver].position.distance_to(FLOOR)>3. else 0.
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
		var catch_stride=g.illustrated_guard.step
		g.animate_player(0.)
		g.illustrated_guard.step=catch_stride
		g.feedback="Catch"

# jump counts down from 0.6. Allow a little more reach either side of
# the apex against jumpers and scoops. Dunks retain the tighter timing.
func can_block_release(shooter,guard):
	if stagger[5]>0.:return false
	var front=coverage(shooter,guard)
	if finish_move=="Dunk":return front>.87 and jump>.215 and jump<.385
	if jump<.185 or jump>.435:return false
	if finish_move=="Layup":
		# On close scoops the separation solver can put a good defender
		# slightly across the baseline or to the side of the release.
		return front>.53 or (guard.distance_to(FLOOR)<.92 and guard.distance_to(shooter)<1.75)
	return front>.69

func can_block_rise(offset):
	var reach_xz=offset.slide(Vector3.UP).length()
	if finish_move=="Dunk":return jump>.245 and jump<.355 and reach_xz<.69 and offset.y<3.23
	return jump>.20 and jump<.405 and reach_xz<.90 and offset.y<3.34

func defend(g,dir,dt):
	if Input.is_action_just_pressed("team_pass") or Input.is_action_just_pressed("target_pass"):
		exchange(g,choose(g,dir))
	var box=Input.is_action_pressed("set_screen")
	var low=Input.is_action_pressed("hold_post")
	g.move(dir*(.5 if box else (.78 if low else 1.)),Input.is_action_pressed("sprint") and not low,dt)
	g.player.position=bounded(g.player.position)
	if delay_left>0. and trail==5:g.velocity*=.82
	var handler=bots[carrier]
	var gap=handler.position-g.player.position
	reach=maxf(0.,reach-dt)
	jump=maxf(0.,jump-dt)
	if Input.is_action_just_pressed("jump_play") and jump<=0.:jump=.6
	if phase in [Phase.SWING,Phase.DEFEND] and Input.is_action_just_pressed("shoot") and reach<=0.:
		reach=.94
		if phase==Phase.DEFEND and gap.length()<1.52 and exposed(g.player.position,g.ball.position) and jump<=0. and stagger[5]<=0.:
			red_shot=true
			possession(g,false,-1,"Steal")
			return
		if phase==Phase.DEFEND:
			missed_reach(5)
			g.velocity=Vector3.ZERO
		g.feedback="Reach missed"
	if clear_needed:
		timer=0.
		if remaining<8.:lane=-1. if g.player.position.x>0. else 1.
	elif phase==Phase.DEFEND and timer<=dt+.0001:
		read_floor(g)
	pick_step(g,dt)
	for i in range(2,5):
		var goal=red_target(g,i)
		if phase==Phase.DEFEND and i!=carrier and (i!=picker or pick_set>=0. and timer-pick_set>.61):
			goal=space_off_ball(bots[i],goal,handler.position,handler.get_meta("speed"))
		run_bot(i,goal,dt,5.15 if i==carrier else 4.46)
	guard_red(g,dt)
	if phase==Phase.ATTACK:return
	space_players(g)
	var art=handler.get_child(0)
	if phase==Phase.DEFEND:
		var load=smoothstep(shoots_at-windup,shoots_at,timer) if not clear_needed else 0.
		var distance=handler.position.distance_to(FLOOR)
		if load>0. and load<.09:
			finish_move="Jumper"
			if drive and distance<3.75:
				var lane_pressure=maxf(coverage(handler.position,g.player.position),maxf(coverage(handler.position,bots[0].position),coverage(handler.position,bots[1].position)))
				var downhill=handler.get_meta("speed").dot(handler.position.direction_to(FLOOR))
				var has_lift=mass[carrier]>1.1 or downhill>1.65
				finish_move="Dunk" if has_lift and distance<2.68 and energy[carrier]>.32 and (lane_pressure<.63 or mass[carrier]>1.1 and lane_pressure<.88) else "Layup"
			g.feedback=finish_move
		var cycle=fposmod(clock*2.1,1.)
		if timer<.48 and move_kind=="Cross":cycle=fposmod(.5+timer/.48,1.)
		var bounce=4.*cycle*(1.-cycle)
		if timer<.48 and move_kind!="" and not clear_needed:
			var u=timer/.48
			if move_kind=="Cross":art.sequence([87,86,88,80,83,81,82],u)
			elif move_kind=="Stepback":art.sequence([105,106,107,108,87,86],u)
			else:art.sequence([87,86,88,88,86,87],u)
		elif handler.get_meta("speed").length()<.72:art.sequence([87,86,88,80,84,88,86,87],cycle)
		var side=.76*play_side
		if move_kind=="Cross":
			side*=2.*smoothstep(.08,.41,timer)-1.
		var height=.76 if drive else .86
		if move_kind=="Hesitation":height+=.17*sin(PI*clampf(timer/.44,0.,1.))
		g.ball.position=handler.position+Vector3(side,.2+height*bounce,.36)
		if passes>0 and timer<.14 and load<=0.:
			g.ball.position=catch_origin.lerp(g.ball.position,smoothstep(0.,.14,timer))
		if load>0.:
			finish_pose(g,handler,art,load)
		var option=-1
		if not clear_needed and passes<3 and timer>.47 and timer<shoots_at-windup and remaining>3.1 and distance>2.:
			var crowded=openness(g,carrier)<1.85
			var collapse=crowded and distance<4.55 and drive and coverage(handler.position,g.player.position)>.4
			if collapse or (distance>3. and passes==0 and timer>.72) or (not drive and openness(g,carrier)<2.75) or (timer>.81 and crowded and distance>4.55):
				option=outlet(g)
				if collapse and option>=0 and openness(g,option)<2.65:option=-1
				if option>=0 and passes>0 and openness(g,option)<openness(g,carrier)+.4 and bots[option].position.distance_to(FLOOR)>3.:option=-1
		# Alternate the high pick with a wing entry against the smaller defender.
		if passes==0 and not clear_needed and play_number%3==1 and timer>.33 and timer<.46 and distance>5. and remaining>6.:
			option=outlet(g)
		if second_chance and not clear_needed and timer>.17 and remaining>2.4:
			option=outlet(g)
			if option<0 and safety!=carrier and safety>=2 and openness(g,safety)>2.:option=safety
			if option<0 and repeat_boards>=2 and remaining>3.8:
				move_kind="Stepback"
				drive=false
				shoots_at=minf(remaining*g.COURT_SPEED-.06,2.55)
			second_chance=false
		if picker>=0:
			# Give the pick time to develop, then read the rolling big or skip to the corner.
			if pick_set<0. or timer-pick_set<.62:option=-1
			elif timer<shoots_at-windup and remaining>2. and distance>2.4:
				var open=outlet(g)
				if open>=0 and openness(g,open)>1.72 and (open==picker or outside(bots[open].position) or openness(g,carrier)<1.6):option=open
		if option>=0:
			second_chance=false
			picker=-1
			swung=true
			passes+=1
			source=g.ball.position
			receiver=option
			lane=signf(bots[receiver].position.x+.01)
			phase=Phase.SWING
			timer=0.
		elif timer>=shoots_at and not clear_needed:
			value=2 if outside(handler.position) else 1
			gap=handler.position-g.player.position
			if can_block_release(handler.position,g.player.position):
				loose(g,true,Vector3(-lane*3.,1.7,3.),"Swat!",true)
				return
			var pressure=coverage(handler.position,g.player.position)*(.15 if stagger[5]>0. else (1. if low or jump>.08 else .65))
			for i in 2:
				var covered_by=coverage(handler.position,bots[i].position)*(.15 if stagger[i]>0. else 1.)
				pressure=maxf(pressure,covered_by)
				if covered_by>.94 and contest_jump[i]>.23 and contest_jump[i]<.315 and bots[i].position.distance_to(handler.position)<1.32 and balance[i]>.72 and stagger[i]<=0.:
					loose(g,true,Vector3(-lane*3.,1.7,3.),"Team block!",true)
					boost(i,.25)
					return
			source=g.ball.position
			var range_cost=handler.position.distance_to(FLOOR)*.048
			var motion_cost=handler.get_meta("speed").length()*.057
			var timing=absf(timer-shoots_at)+.08*absf(sin(clock*3.))
			var quality=1.18-range_cost-motion_cost-timing-pressure*.94+heat[carrier]*.13
			if finish_move=="Layup":quality+=.28
			if finish_move=="Dunk":quality+=.57
			shot_good=quality>.54
			assisted=passes>0 and timer-windup<2.35
			flight_time=.17 if finish_move=="Dunk" else (.54 if finish_move=="Layup" else .88)
			destination=g.RIM if shot_good else g.RIM+Vector3(.39 if quality>.05 else .92,0,0)
			phase=Phase.SHOT
			timer=0.
			g.feedback=("Contested " if pressure>.34 else "Open ")+finish_move
	elif phase==Phase.SWING:
		var send=minf(1.,timer/.18)
		var u=clampf((timer-.12)/.36,0.,1.)
		var catcher=bots[receiver].get_child(0)
		if timer<.24:
			art.sequence([265,266,267,268,269,270] if bots[receiver].position.x>handler.position.x else [105,108,118,117,118,119],send)
		if u<=0.:source=source.lerp(hand(g,handler,art),1.-exp(-28.*dt))
		if u>.36:catcher.sequence([271,272,273,274,275,276],smoothstep(.36,1.,u))
		g.ball.position=source.lerp(hand(g,bots[receiver],catcher),u)+Vector3.UP*.52*sin(PI*u)
		if u>.15 and u<.91 and g.ball.position.slide(Vector3.UP).distance_to(g.player.position)<.57 and (reach>.7 or jump>.24 and jump<.36) and g.ball.position.y<2.3:
			red_shot=true
			possession(g,false,-1,"Intercepted")
			return
		if u>.16 and u<.85:
			for i in 2:
				if bots[i].position.distance_to(g.ball.position.slide(Vector3.UP))<.43 and g.ball.position.y<1.86 and stagger[i]<=0.:
					red_shot=true
					possession(g,false,i,"Lane steal")
					return
		if u>=1.:
			catch_origin=g.ball.position
			carrier=receiver
			phase=Phase.DEFEND
			timer=0.
	elif phase==Phase.SHOT:
		if timer<.48 and finish_move=="Jumper":
			art.jump_pose(handler.position.x,move_kind=="Stepback",1.+minf(.3,timer*.82))
			art.position.y=.32*(1.-smoothstep(0.,.46,timer))
		elif timer<.48:
			if finish_move=="Dunk":art.rim_pose(.52+timer)
			else:art.layup_descent(handler.position.x>0.,timer/.42)
			var lift=1.04 if finish_move=="Dunk" else (.64 if finish_move=="Layup" else .32)
			art.position.y=lift*(1.-smoothstep(0.,.46,timer))
			if finish_move=="Dunk":art.position+=rim_adjust*(1.-smoothstep(.09,.45,timer))
		var u=minf(1.,timer/flight_time)
		var arc=0. if finish_move=="Dunk" else (.78 if finish_move=="Layup" else 1.65)
		g.ball.position=source.lerp(destination,u)+Vector3.UP*arc*sin(PI*u)
		var to_ball=g.ball.position-g.player.position
		if stagger[5]<=0.:
			if u<.44 and can_block_rise(to_ball):
				loose(g,true,Vector3(2.,2.,3.),"Swat!",true)
				return
			if jump>.26 and jump<.34 and u>.8 and timer<=flight_time and to_ball.y<3.23 and to_ball.slide(Vector3.UP).length()<.69:
				loose(g,true,Vector3(-lane*3.,2.,3.),"Late swat!",true)
				boost(5,.24)
				return
		if timer>flight_time:g.ball.position.y-=minf(2.8,(timer-flight_time)*6.)
		if timer>flight_time and not shot_good:
			rim_hit=destination.distance_to(g.RIM)<.6
			loose(g,true,Vector3(lane*2.7,3.2 if rim_hit else -3.,3.6),"Rebound!")
			return
		if timer>flight_time+.28:
			g.art.net_time=0.
			points(g,true)
	g.animate_player(dt)
	g.illustrated_guard.position=Vector3.ZERO
	if g.velocity.length()<3.8:shuffle(g.illustrated_guard,g.illustrated_guard.step,gap.z<0)
	else:g.illustrated_guard.empty_run(g.illustrated_guard.sector,g.illustrated_guard.step)
	if reach>.69:g.illustrated_guard.show_cel(4,1 if gap.x>0 else 2,1,false)
	if jump>0.:
		g.illustrated_guard.sequence([108,118,117,113,114,115,117,118,119],1.-jump/.6)
		g.illustrated_guard.position.y=.72*sin(PI*jump/.6)

func step(g,dir,dt):
	timer+=dt
	clock+=dt
	if phase not in [Phase.CHECK,Phase.FINAL]:condition(g,dt)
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
	g.hud.final_stats=box_score if enabled and phase==Phase.FINAL else []
	g.art.paint.set_shader_parameter("clear_arc",enabled and clear_needed)
	if not enabled:return
	g.hud.form=heat[5]
	g.hud.energy=energy[5]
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
const LIMIT=14.
var rim_hit=false
var remaining=LIMIT
var clear_needed=false
var value=1
var red_shot=false
var loose_velocity=Vector3.ZERO
var steal_windup=0.
var swipe_cooldown=0.
var pick_delay=0.
var pick_ready=false
var block_id=-1
var block_time=0.
var shoots_at=2.18
var lane=1.

func outside(p):
	return p.slide(Vector3.UP).distance_to(FLOOR)>ARC+.042

func points(g,red):
	if value==2:record_stat(0,red)
	if assisted:record_stat(1,red)
	boost(carrier if red else 5,.34)
	if red:score.y+=value
	else:score.x+=value
	var team="Red" if red else "Blue"
	check_ball(g,not red,team+" +"+str(value))
	if maxi(score.x,score.y)>=11:
		phase=Phase.FINAL
		g.feedback=team+" wins!   R / View to restart"

func possession(g,red,id,message):
	if phase==Phase.BOARD and rim_hit:record_stat(2,red)
	catch_age=10.
	value=1
	assisted=false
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
	if changed:remaining=LIMIT
	elif rim_hit:remaining=10.
	keep_clock=false
	timer=0.
	new_play()
	if red and changed:play_number+=1
	second_chance=red and not changed and phase==Phase.DEFEND
	repeat_boards=repeat_boards+1 if second_chance else 0
	swung=false
	jump=0.
	reach=0.
	block_time=0.
	screen=-1
	pick_delay=0.
	contest=0.
	clear_needed=changed and rim_hit and not outside(bots[id].position if red else g.player.position)
	rim_hit=false
	boost(id if id>=0 else 5,.18)
	g.feedback=message+(" / Clear" if clear_needed else "")
	g.animate_player(0.)
	g.player.reset_physics_interpolation()

func loose(g,red,v,message,blocked=false):
	if blocked:record_stat(3,not red)
	keep_clock=blocked or not rim_hit
	boost(carrier if red else 5,-.22)
	safety=-1
	if red:
		for i in range(2,5):
			if i!=carrier and (safety<0 or bots[i].position.distance_to(FLOOR)>bots[safety].position.distance_to(FLOOR)):safety=i
	# One primary rebounder per side. Others protect an outlet or box out.
	var landing=bounded((g.ball.position+v*.38).slide(Vector3.UP))
	for side in 2:
		var best=INF
		for i in range(0,2) if side==0 else range(2,5):
			var cost=bots[i].position.distance_to(landing)-mass[i]*.65
			if cost<best:
				best=cost
				crash[side]=i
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
	for axis in [0,2]:
		var wall=9.38 if axis==0 else (7.87 if b.z>0. else 5.42)
		if absf(b[axis])>wall:
			b[axis]=signf(b[axis])*wall
			loose_velocity[axis]=-signf(b[axis])*maxf(1.8,absf(loose_velocity[axis])*.78)
	g.ball.position=b
	if b.y<.2:
		g.ball.position.y=.2
		loose_velocity.y=absf(loose_velocity.y)*.52
		loose_velocity*=.76
	var floor_ball=b.slide(Vector3.UP)
	var aim=bounded(floor_ball+loose_velocity.slide(Vector3.UP)*.22)
	for i in 5:
		var goal=aim
		if i not in crash and timer<1.32:
			var side=signf(bots[i].position.x-aim.x+.001)
			var opponent=bots[crash[1 if i<2 else 0]].position
			if bots[i].position.distance_to(aim)>2.85:
				goal=Vector3(side*6.95,0,.83)
			elif opponent.distance_to(aim)>1.75:
				goal=aim+aim.direction_to(opponent)*1.72
			else:goal=aim+Vector3(side*1.85,0,1.)
		if box and i>=2 and (bots[i].position-g.player.position).dot(aim-g.player.position)<0. and bots[i].position.distance_to(g.player.position)<1.8:
			goal=bots[i].position
		run_bot(i,goal,dt,4.9)
	space_players(g)
	g.animate_player(dt)
	g.illustrated_guard.position=Vector3.ZERO
	if g.velocity.length()>.4:g.illustrated_guard.empty_run(g.illustrated_guard.sector,g.illustrated_guard.step)
	else:shuffle(g.illustrated_guard,0.,true)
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
	elif timer>3.:loose_velocity+=floor_ball.direction_to(Vector3.ZERO)*dt*6.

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
	remaining=maxf(0.,remaining-dt)
	if remaining<=0.:
		check_ball(g,not red,"Shot clock")
		return true
	return false

func openness(g,i):
	var d=g.player.position.distance_to(bots[i].position)
	for j in 2:d=minf(d,bots[j].position.distance_to(bots[i].position))
	return d

# Slots 0..4 belong to court bots. Slot 5 follows control through exchange().
var heat=[0.,0.,0.,0.,0.,0.]
var energy=[1.,1.,1.,1.,1.,1.]
var balance=[1.,1.,1.,1.,1.,1.]
var stagger=[0.,0.,0.,0.,0.,0.]
var mass=[.92,1.19,1.,.92,1.19,1.]
var contest_jump=[0.,0.]
var last_trick=""
var steal_wait=0.

func fresh_game():
	play_number=-1
	score=Vector2i.ZERO
	box_score.fill(Vector2i.ZERO)
	lane_reads.fill(0.)
	heat.fill(0.)
	energy.fill(1.)
	balance.fill(1.)
	stagger.fill(0.)

func record_stat(row,red):
	box_score[row]+=Vector2i(0,1) if red else Vector2i(1,0)

func boost(i,delta):
	heat[i]=clampf(heat[i]+delta,-1.,1.)

func pace(i):
	return (.18 if stagger[i]>0. else 1.)*(.73+.27*smoothstep(0.,.46,energy[i]))

func destabilize(i,cost):
	if stagger[i]>0.:return
	balance[i]-=cost
	if balance[i]<=0.:
		stagger[i]=.53
		balance[i]=.54
		boost(i,-.14)

func condition(g,dt):
	steal_wait=maxf(0.,steal_wait-dt)
	for i in 6:
		var sprint=Input.is_action_pressed("sprint") and g.velocity.length()>3. if i==5 else bots[i].get_meta("speed").length()>3.7
		energy[i]=clampf(energy[i]+dt*(-.27 if sprint else .23),0.,1.)
		heat[i]=move_toward(heat[i],0.,dt*.012)
		balance[i]=minf(1.,balance[i]+dt*.21)
		stagger[i]=maxf(0.,stagger[i]-dt)
		if i<5:
			var ring=bots[i].get_child(1)
			var tint=Color("ffae2a") if heat[i]>0. else Color("88b0ff")
			ring.material_override.albedo_color=(BLUE if i<2 else RED).lerp(tint,absf(heat[i])*.76)
	if phase==Phase.DEFEND and move_kind=="Cross" and timer>.14 and timer<=.14+dt:
		for i in 2:
			if bots[i].position.distance_to(bots[carrier].position)<2.4 and bots[i].get_meta("speed").x*play_side<-.65:
				destabilize(i,1.05)
	if phase==Phase.DEFEND and g.velocity.length()>3. and g.velocity.dot(bots[carrier].get_meta("speed"))< -8. and g.player.position.distance_to(bots[carrier].position)<2.:
		destabilize(5,dt*3.8)
	if phase==Phase.ATTACK and g.trick!="" and last_trick!=g.trick:
		for i in range(2,5):
			if bots[i].position.distance_to(g.player.position)<2.25:
				var speed=bots[i].get_meta("speed")
				var committed=speed.dot(g.velocity)<0. or steal_windup>0.
				destabilize(i,.88 if committed else .59)
				if stagger[i]>0.:
					boost(5,.22)
					g.feedback="Ankle breaker!"
	last_trick=g.trick

func coverage(shooter,guard):
	var gap=(guard-shooter).slide(Vector3.UP)
	var angle=gap.normalized().dot(shooter.direction_to(FLOOR))
	return (1.-smoothstep(1.3,2.75,gap.length()))*smoothstep(-.14,.74,angle)

func guard_red(g,dt):
	var target=receiver if phase==Phase.SWING else carrier
	var handler=bots[target]
	# Keep a one-to-one assignment. A switch must save more than a short step.
	var best=INF
	var pair=marks
	for a in range(2,5):
		for b in range(2,5):
			if a==b:continue
			var human=9-a-b
			var cost=g.player.position.distance_to(bots[human].position)
			if human==target and coverage(handler.position,g.player.position)<.28 and g.player.position.distance_to(handler.position)>2.:cost+=3.
			for i in 2:
				var opponent=a if i==0 else b
				var spot=bots[opponent].position
				cost+=bots[i].position.distance_to(spot.lerp(FLOOR,.13))
				if opponent!=marks[i]:cost+=1.1
				if opponent==target and stagger[i]>0.:cost+=2.
			if cost<best:
				best=cost
				pair=[a,b]
	marks=pair
	for i in 2:
		var mark=marks[i]
		var spot=bots[mark].position
		var goal=spot+spot.direction_to(FLOOR)*1.39
		if mark==target:goal+=handler.get_meta("speed")*.19
		else:goal=goal.lerp(spot.lerp(handler.position,.22),.35)
		if mark!=target and target not in marks and coverage(handler.position,g.player.position)<.22 and handler.position.distance_to(FLOOR)<4. and spot.distance_to(FLOOR)<4.5:
			goal=handler.position.lerp(FLOOR,.44)
		if mark==picker and pick_set>=0. and timer-pick_set<.75 and pick_contact and coverage(handler.position,g.player.position)<.45:
			# Show at the exit, then recover to the rolling screener.
			goal=handler.position.lerp(FLOOR,.25)+handler.get_meta("speed")*.14
		if i==trail and delay_left>0.:goal=bots[i].position
		run_bot(i,goal,dt,5.28 if mark==target else 4.65,true)
		contest_jump[i]=maxf(0.,contest_jump[i]-dt)
		if phase!=Phase.DEFEND or clear_needed:continue
		var pressure=coverage(handler.position,bots[i].position)
		if pressure>.7 and timer>.48 and timer<shoots_at-.5 and steal_wait<=0. and stagger[i]<=0.:
			steal_wait=3.9
			if exposed(bots[i].position,g.ball.position) and handler.get_meta("speed").length()<1.55:
				red_shot=true
				possession(g,false,i,"Team steal")
				return
			missed_reach(i)
		if pressure>.54 and timer>=shoots_at-.26 and timer<shoots_at-.07 and contest_jump[i]<=0. and stagger[i]<=0.:
			contest_jump[i]=.54
		if contest_jump[i]>0.:
			var art=bots[i].get_child(0)
			art.sequence([108,118,117,113,114,117,119],1.-contest_jump[i]/.54)
			art.position.y=.73*sin(PI*contest_jump[i]/.54)

func exposed(guard,ball):
	return ball.y>.27 and ball.y<.83 and guard.distance_to(ball.slide(Vector3.UP))<1.18

func missed_reach(i):
	stagger[i]=.71
	balance[i]=.26
	boost(i,-.12)
	if i<5:bots[i].set_meta("speed",Vector3.ZERO)

# Slow only the outward component. The soft return leaves tangential motion intact.
func edge_push(p,v,dt):
	for axis in [0,2]:
		var edge=8.6 if axis==0 else (7.25 if p.z>=0. else 4.85)
		var side=signf(p[axis])
		var amount=smoothstep(edge-.58,edge,absf(p[axis]))
		if amount>0.:
			var outward=v[axis]*side
			outward-=maxf(0.,outward)*minf(1.,dt*58.*amount)
			v[axis]=side*minf(outward,7.6-amount*10.2)
	return v


# Each catch starts a fresh read. Retain the chosen side through the gather.
var passes=0
var play_side=1.
var finish_move="Jumper"
var move_kind=""
var drive=false
var windup=.59
var flight_time=.88
var roll=-1
var roll_left=0.
var action_clock=0.
var next_pick=1.67
var cut_side=0

func lane_index(x):
	return 0 if x< -1.35 else (2 if x>1.35 else 1)

func remember_drive(x):
	for i in 3:lane_reads[i]*=.54
	var index=lane_index(x)
	lane_reads[index]=minf(1.,lane_reads[index]+.5)

# The screener owns a fixed spot, so the defender can duck under or switch.
var marks=[3,4]
var play_number=-1
var catch_origin=Vector3.ZERO
var repeat_boards=0
var second_chance=false
var crash=[0,2]
var safety=-1
var picker=-1
var pick_spot=Vector3.ZERO
var pick_set=-1.
var pick_contact=false
var pop_out=false
var trail=-1
var delay_left=0.
var seal=-1
var seal_left=0.

func closest_guard(g,p):
	var best=5
	var gap=p.distance_to(g.player.position)
	for i in 2:
		var d=p.distance_to(bots[i].position)
		if d<gap:
			best=i
			gap=d
	return best

func advantage(g,i):
	var guard=closest_guard(g,bots[i].position)
	var power=mass[i]-mass[guard]
	var tired=energy[i]-energy[guard]
	return power+(maxf(0.,-power)*1.8 if bots[i].position.distance_to(FLOOR)>4. else 0.)+.18*tired+(.55 if stagger[guard]>0. else 0.)

func pick_step(g,dt):
	delay_left=maxf(0.,delay_left-dt)
	if picker<0 or phase!=Phase.DEFEND:return
	var big=bots[picker]
	if pick_set<0. and big.position.distance_to(pick_spot)<.48:
		pick_set=timer
		big.set_meta("speed",Vector3.ZERO)
		g.feedback="High screen"
	if pick_set<0. and timer>1.48:
		picker=-1
		return
	if pick_set<0. or timer-pick_set>.65:return
	var guard=g.player if trail==5 else bots[trail]
	if not pick_contact and guard.position.distance_to(big.position)<1.5 and big.get_meta("speed").length()<1.:
		pick_contact=true
		delay_left=.3
		g.feedback="Screen / Switch"
	if timer-pick_set>.36:
		pop_out=openness(g,carrier)>2.4 and bots[carrier].position.distance_to(FLOOR)>5.

func new_play():
	marks=[3,4]
	second_chance=false
	picker=-1
	pick_set=-1.
	pick_contact=false
	pop_out=false
	delay_left=0.
	seal_left=0.
	paint_pressure=0.
	shot_logged=false
	return_time=0.
	return_cut=-1
	help_id=-1
	help_time=0.
	passes=0
	action_clock=0.
	next_pick=1.67
	roll=-1
	roll_left=0.
	move_kind=""
	drive=false
	finish_move="Jumper"
	flight_time=.88
	windup=.59
	shoots_at=2.18

func support(g,dt,free):
	action_clock+=dt
	return_time=maxf(0.,return_time-dt)
	roll_left=maxf(0.,roll_left-dt)
	if screen<0 and return_time<=0. and roll_left<=0. and free and action_clock>=next_pick and g.distance()>4.4:
		screen=choose(g,Vector3.ZERO)
		screen_goal=bounded(bots[2].position+Vector3(-1.22 if screen==0 else 1.22,0,.12))
		screen_time=2.45
		pick_ready=false
		next_pick=action_clock+5.3
	if screen>=0 and pick_ready and (screen_time<.68 or screen_goal.distance_to(g.player.position)>2.8):
		start_roll(screen)
	var cutter=posmod(int(action_clock/3.3)+cut_side,2)
	for i in 2:
		var side=-1. if i==0 else 1.
		var goal=Vector3(side*6.55,0,.78-clampf(g.player.position.z*.35,-1.,1.))
		if i==screen:
			goal=screen_goal
			if bots[i].position.distance_to(goal)<.33:
				if not pick_ready:g.feedback="Screen set"
				pick_ready=true
				bots[i].set_meta("speed",Vector3.ZERO)
		elif i==roll and roll_left>0.:
			goal=FLOOR+Vector3(side*1.22,0,1.27)
		elif i==return_cut and return_time>0. and g.distance()>3.:
			goal=FLOOR+Vector3(-signf(g.player.position.x+.001)*1.14,0,1.06)
		elif return_time<=0. and roll_left<=0. and screen<0 and i==cutter and fposmod(action_clock,3.3)<1.55 and g.distance()>3.45:
			goal=FLOOR+Vector3(side*1.1,0,1.53)
		elif absf(g.player.position.x-goal.x)<2.45:
			goal=Vector3(side*1.35,0,4.25)
		if i!=screen and goal.distance_to(FLOOR)<2.5 and bots[i+3].position.distance_to(FLOOR)<2.4 and g.distance()<5.:
			goal=Vector3(side*6.94,0,1.1)
		if i!=screen:goal=space_off_ball(bots[i],goal,g.player.position,g.velocity)
		run_bot(i,goal,dt,4.85)

func start_roll(i):
	roll=i
	roll_left=1.68
	screen=-1
	pick_ready=false
	next_pick=action_clock+4.6

func read_floor(g):
	var p=bots[carrier].position
	var distance=p.distance_to(FLOOR)
	play_side=1. if p.x>=0. else -1.
	if absf(p.x)<.6:play_side=1. if g.player.position.x<=p.x else -1.
	var room=openness(g,carrier)
	picker=-1
	trail=closest_guard(g,p)
	if passes==0 and remaining>7. and distance>6. and room<3.2 and play_number%3!=1:
		picker=3 if carrier==2 else 2
		for i in range(2,5):
			if i!=carrier and (mass[i]-mass[picker])*(1. if play_number%3==0 else -1.)>0.:picker=i
		play_side=signf(bots[picker].position.x+.01)
		pick_spot=bounded(p+p.direction_to(FLOOR)*1.78+Vector3.RIGHT*play_side*1.13)
		pick_set=-1.
		pop_out=false
		pick_contact=false
	finish_move="Jumper"
	drive=distance<5.7 or room<2.65 or passes==0 or (passes==1 and distance<9.1 and mass[carrier]>=1.)
	move_kind="Cross" if room<2.55 else "Hesitation"
	if passes>=2 and room<2.25 and distance>5.8 and remaining>4.:move_kind="Stepback"
	if move_kind=="Stepback":drive=false
	# Take the open two immediately if the defense camps under the rim.
	if room>3.25 and distance>ARC-.48 and distance<9.15:
		drive=false
		move_kind="" if outside(p) else "Stepback"
	if second_chance and repeat_boards>=2 and remaining>3.8:
		drive=false
		move_kind="Stepback"
	elif second_chance and remaining>2.4 and room<2.2:
		drive=false
		move_kind="Hesitation"
	elif second_chance:second_chance=false
	if advantage(g,carrier)>.15 and distance<6.8:
		drive=true
		move_kind="Cross"
	if distance<2.8:move_kind=""
	windup=.62 if drive else .59
	var travel=clampf((distance-1.55)/4.35,.13,1.88) if drive else .53
	shoots_at=minf(maxf(.12,remaining*g.COURT_SPEED-.06),travel+windup+(1.45 if picker>=0 else (.32 if move_kind!="" else 0.)))

func outlet(g):
	var p=bots[carrier].position
	var best=-INF
	var choice=-1
	for i in range(2,5):
		if i==carrier:continue
		var to=bots[i].position
		if p.distance_to(to)<2.:continue
		var risk=0.
		for defender in [g.player,bots[0],bots[1]]:
			var foot=defender.position.slide(Vector3.UP)
			var nearest=Geometry3D.get_closest_point_to_segment(foot,p,to)
			risk=maxf(risk,1.-smoothstep(.3,1.35,nearest.distance_to(foot)))
		var space=openness(g,i)
		var scoring_threat=1.35 if to.distance_to(FLOOR)<3. else (1.65 if outside(to) and space>2.9 else 0.)
		var rating=minf(space,4.)-risk*3.4+scoring_threat+advantage(g,i)*3.
		if i==picker and not pop_out and space>1.48:rating+=1.7
		if risk>.93 and remaining>2.:continue
		if rating>best:
			best=rating
			choice=i
	return choice if best>1.22 else -1

func red_target(g,i):
	var p=bots[i].position
	if phase!=Phase.DEFEND:return p
	if second_chance and not clear_needed:
		if i==carrier:return p
		return Vector3((1. if i==safety else -1.)*6.94,0,.85)
	if picker>=0 and not clear_needed:
		var elapsed=timer-pick_set
		if i==picker:
			if pick_set<0. or elapsed<.61:return pick_spot
			if pop_out:return Vector3(play_side*6.7,0,1.)
			return FLOOR+Vector3(-play_side*1.85,0,.96)
		if i!=carrier:return Vector3(-play_side*6.86,0,.86)
		if pick_set<0.:return pick_spot+Vector3(-play_side*1.28,0,1.88)
		if elapsed<.68:return pick_spot+Vector3(play_side*2.14,0,.86)
		if elapsed<1.21:return pick_spot+Vector3(play_side*2.34,0,-1.52)
	if i!=carrier:
		if passes==0 and play_number%3==1 and timer<.55:
			return Vector3(5.2,0,-1.6) if i==4 else Vector3(-6.85,0,1.)
		var cutter=2+posmod(carrier-2+1,3)
		if i==cutter and timer>.36 and bots[carrier].position.distance_to(FLOOR)>4.:
			return FLOOR+Vector3(-play_side*1.32,0,1.4)
		if i==2 and swung and timer<.85:return bots[carrier].position.lerp(FLOOR,.33)
		return Vector3((-1. if i==3 else 1.)*6.45,0,1.32)
	if clear_needed:return Vector3(lane*6.,0,5.)
	if timer>=shoots_at-windup:
		if drive and p.distance_to(FLOOR)<3.:return FLOOR+Vector3(play_side*.65,0,.91)
		return p
	if move_kind=="Cross" and timer<.45:
		return p+Vector3(play_side*(-1. if timer<.14 else 1.)*1.34,0,-.52)
	if repeat_boards>=2 and passes==0 and move_kind=="Stepback" and timer<1.74:return Vector3(lane*5.6,0,3.3)
	if move_kind=="Stepback" and timer<.48:
		return FLOOR+FLOOR.direction_to(p)*clampf(p.distance_to(FLOOR)+.95,ARC+.36,ARC+.68)
	if move_kind=="Hesitation" and timer<.23:return p
	if drive:
		var attack_lane=clampf((p.distance_to(FLOOR)-2.)*.6,.58,3.45)
		return FLOOR+Vector3(play_side*attack_lane,0,1.)
	return p

var rim_adjust=Vector3.ZERO

func finish_pose(g,handler,art,u):
	match finish_move:
		"Dunk":
			art.rim_pose(.52*u)
			art.position.y=1.04*smoothstep(.28,.97,u)
		"Layup":
			art.scoop_pose(handler.position.x>0.,u/.55,(u-.55)/.45,false)
			art.position.y=.64*smoothstep(.39,.97,u)
		_:
			art.jump_pose(handler.position.x,move_kind=="Stepback",u)
			art.position.y=.32*smoothstep(.42,1.,u)
	var grip=hand(g,handler,art)+Vector3.UP*art.position.y
	if finish_move=="Dunk":
		var rim=g.RIM+Vector3.UP*.26
		var reach=(rim-grip)*smoothstep(.66,1.,u)
		rim_adjust=reach
		art.global_position+=reach
		grip+=reach
	g.ball.position=g.ball.position.lerp(grip,smoothstep(0.,.25,u))
