extends RefCounted
# One live opponent. The practice controller resumes ownership on release.
var opponent: Node3D
var active := false
var live_shot := false
var elapsed := 0.
var drive_side := 1.
var reach_lock := 0.
var pace := Vector3.ZERO
var pressure := 0.
var base_factor := -1.
var steals := 0
var allowed := 0
var jump_buffer := false
var prior_height := 0.

func toggle(g):
	active = false
	live_shot = false
	pace = Vector3.ZERO
	base_factor = -1.
	if is_instance_valid(opponent):
		opponent.queue_free()
		opponent = null
	if not g.team.enabled: return
	opponent = g.team.actor(g,1)
	opponent.position = Vector3(0,0,.7)
	for mesh in opponent.find_children("*","MeshInstance3D",true,false):
		for i in mesh.mesh.get_surface_count():
			var source = mesh.mesh.surface_get_material(i)
			var mat = mesh.get_surface_override_material(i)
			if source and source.resource_name in ["Mesh charcoal","Graphite twill"] and mat is ShaderMaterial:
				var away = mat.duplicate()
				away.set_shader_parameter("pigment",Color("b3373d"))
				mesh.set_surface_override_material(i,away)

func start(g):
	if not is_instance_valid(opponent) or g.paused: return
	g.reset()
	active = true
	live_shot = false
	jump_buffer = false
	drive_side *= -1.
	elapsed = 0.
	reach_lock = 0.
	base_factor = -1.
	pace = Vector3.ZERO
	g.team.receiver = -1
	opponent.position = Vector3(1.3*drive_side,0,2.)
	opponent.rotation.y = PI
	g.player.position = Vector3(.45*drive_side,0,.25)
	g.player.rotation.y = 0.
	g.ball.position = opponent.to_global(Vector3(.68,1,.46))
	g.state = g.State.FLIGHT
	g.blocking = true
	g.feedback = "Defense   /   Close the lane"
	g.reset_physics_interpolation()

func ground(v:Vector3)->Vector3:
	return Vector3(v.x,0,v.z)

func separate(body:Node3D,anchor:Vector3,radius:float,strength:float):
	var gap = ground(body.position-anchor)
	if gap.length()>=radius: return
	var normal = gap.normalized() if gap.length_squared()>.0001 else Vector3.BACK
	body.position += normal*(radius-gap.length())*strength

func contain(g,body):
	body.position.x = clampf(body.position.x,-g.SIDELINE,g.SIDELINE)
	body.position.z = clampf(body.position.z,-5.2,g.DEEP_LIMIT)

func recover(g):
	steals += 1
	active = false
	g.blocking = false
	g.state = g.State.DRIBBLE
	g.hand = g.preferred_hand
	g.recovery_start = g.player.to_local(g.ball.position)
	g.recovery_duration = .22
	g.recovery_time = .22
	g.bounce = 0.
	g.feedback = "Steal   /   "+str(steals)
	g.controls.reset_stick()

func switch_guard(g,dir):
	var targeted = Input.is_action_just_pressed("target_pass")
	if not targeted and not Input.is_action_just_pressed("team_pass"): return
	var best = -INF
	var index = -1
	for i in g.team.mates:
		var mate = g.team.mates[i]
		var score = -mate.position.distance_to(opponent.position)
		if targeted: score += 25.*dir.dot((mate.position-g.player.position).normalized())
		if score>best:
			index = i
			best = score
	if index>=0:
		g.team.switch(g,index)
		active = true
		g.state = g.State.FLIGHT
		g.blocking = true

func guard(g,dir,dt):
	switch_guard(g,dir)
	elapsed += dt
	reach_lock = maxf(0.,reach_lock-dt)
	var low = Input.is_action_pressed("hold_post")
	var box = Input.is_action_pressed("set_screen")
	var speed = .47 if box else (.82 if low else 1.)
	if reach_lock>.36: speed *= .46
	g.move(dir*speed,Input.is_action_pressed("sprint") and not low and not box,dt)
	var lane = Vector3(drive_side*(1.28-2.1*smoothstep(.32,1.19,elapsed)+1.2*smoothstep(1.4,2.3,elapsed)),0,2.-3.36*smoothstep(0.,2.52,elapsed))
	var before = opponent.position
	pace = pace.move_toward(((lane-before)*6.).limit_length(3.4),dt*19.)
	opponent.position += pace*dt
	var radius = [.81,.88,1.04][g.athlete]
	var resistance = [.29,.43,.68][g.athlete]
	if low: resistance += .19
	if box: resistance = .96
	separate(opponent,g.player.position,radius,resistance)
	separate(g.player,opponent.position,radius,1.)
	contain(g,opponent)
	contain(g,g.player)
	var delta = opponent.position-g.player.position
	var load = smoothstep(2.19,2.68,elapsed)
	var cycle = fposmod(elapsed*2.13,1.)
	var pocket = Vector3(.61,.18+3.3*cycle*(1.-cycle),.43).lerp(Vector3(.23,1.9,.39),load)
	g.team.animate(opponent,dt,(opponent.position-before)/dt,g.RIM,false,false,false,pocket)
	g.ball.position = opponent.to_global(pocket)
	g.animate_player(dt)
	g.player.rotation.y = lerp_angle(g.player.rotation.y,atan2(delta.x,delta.z),1.-exp(-dt*27.))
	if elapsed>=2.35 and Input.is_action_just_pressed("jump_play"):
		jump_buffer = true
	if Input.is_action_just_pressed("shoot") and reach_lock<=0.:
		reach_lock = .68
		var ball_gap = ground(g.player.position-g.ball.position).length()
		if load<.36 and ball_gap<[.95,.96,1.19][g.athlete] and g.ball.position.y<.84:
			recover(g)
			return
		g.feedback = "Reach missed"
	if elapsed>=2.68:
		var covered = delta.length()<1.64 and delta.z>.24
		var target = g.RIM+Vector3(.32*drive_side if covered else 0.,0,0)
		var flight = .87
		g.motion = (target-g.ball.position)/flight+Vector3.UP*g.gravity*flight*.5
		g.eligible = false
		g.age = 0.
		g.board_side = signf(delta.x) if absf(delta.x)>.01 else drive_side
		g.feedback = "Contest   /   Jump now" if covered else "Open shot"
		prior_height = g.ball.position.y
		active = false
		live_shot = true
		if jump_buffer:
			g.board_jump = 0.
			g.velocity = g.velocity.limit_length(1.6)

func step(g,dir,dt):
	if not is_instance_valid(opponent): return false
	if active:
		guard(g,dir,dt)
		return true
	if live_shot and g.state<g.State.FLIGHT:
		live_shot = false
		g.tracking_board = false
		g.blocking = false
	if live_shot:
		if g.motion.y<=0 and g.board_jump<0.:
			g.blocking = false
			g.tracking_board = true
		if prior_height>g.RIM.y and g.ball.position.y<=g.RIM.y and ground(g.ball.position-g.RIM).length()<.2:
			allowed += 1
			g.feedback = "Opponent scores   /   "+str(allowed)
		prior_height = g.ball.position.y
	var before = opponent.position
	var goal = ground(g.player.position)
	var axis = ground(g.RIM-goal).normalized()
	var attack = g.state<=g.State.GATHER and g.dunk<0.
	var cushion = .98 if attack else 1.65
	var dest = goal+axis*cushion if attack else ground(g.RIM)+Vector3(1.5*drive_side,0,1.4)
	var boxing = live_shot and Input.is_action_pressed("set_screen")
	if live_shot: dest = ground(g.ball.position)
	pace = pace.move_toward(((dest-before)*4.5).limit_length(4.58),dt*19.)
	opponent.position += pace*dt
	if g.team.mates.has(g.team.screen_index):
		var screen = g.team.mates[g.team.screen_index]
		separate(opponent,screen.position,1.14,1.)
	var free = g.state==g.State.DRIBBLE and g.dunk<0. and g.team.receiver<0 and not g.launched
	var radius = [.8,.88,.99][g.athlete]
	if free:
		var power = .87 if g.posting and g.athlete==2 else .37
		separate(opponent,goal,radius,power)
		separate(g.player,opponent.position,radius,1.)
		contain(g,g.player)
	else:
		separate(opponent,goal,1.3 if boxing else radius,1.)
	contain(g,opponent)
	var offset = opponent.position-goal
	pressure = (1.-smoothstep(.98,2.13,offset.length()))*smoothstep(.15,.72,axis.dot(offset.normalized()))
	if g.state==g.State.GATHER:
		if base_factor<0.: base_factor = g.shot_factor
		g.shot_factor = base_factor*(1.-pressure*.43)
		if pressure>.62: g.feedback = "Contested"
	else:
		base_factor = -1.
	g.team.animate(opponent,dt,(opponent.position-before)/dt,g.player.position,boxing,attack and pressure>.5,true)
	return false
