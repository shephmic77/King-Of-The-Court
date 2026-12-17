extends RefCounted

var enabled := false
var mates := {}
var receiver := -1
var screen_index := -1
var screen_goal := Vector3.ZERO
var screen_time := 0.
var screener := -1
var screen_after := false
var flight := 0.
var duration := 0.
var source := Vector3.ZERO
var release_point := Vector3.ZERO
var end_point := Vector3.ZERO
var control := -1
var spots := {}
var elapsed := 0.

func actor(g,index):
	var node = Node3D.new()
	var art = preload("res://scripts/visuals.gd").new()
	node.add_child(art)
	node.set_meta("art",art)
	node.set_meta("stride",0.)
	node.set_meta("velocity",Vector3.ZERO)
	for spare in [art.camera,art.cascade,art.net,art.locator]:
		spare.free()
	art.paint = ShaderMaterial.new()
	art.aerial_guard = index==1
	art.center_build = index==2
	art.skinned = preload("res://scripts/chimp_rig.gd").new()
	art.skinned.athlete = index
	node.add_child(art.skinned)
	node.add_child(art.torso)
	for i in 2:
		for chain in [art.legs,art.arms]:
			var tip = Node3D.new()
			node.add_child(tip)
			chain.append([null,null,tip])
	g.add_child(node)
	var contact = g.ground.duplicate()
	node.add_child(contact)
	contact.position = Vector3(0,.025,0)
	return node

func animate(node,dt,velocity,look_position,screen=false,catching=false,defending=false,local_ball=null):
	var art = node.get_meta("art")
	var delta = look_position-node.position
	var speed = velocity.length()
	if delta.length_squared()>.01:
		node.rotation.y = lerp_angle(node.rotation.y,atan2(delta.x,delta.z),1.-exp(-13.*dt) if dt>0 else 1.)
	var motion = node.basis.inverse()*velocity
	var side = absf(motion.normalized().x)
	var stride = node.get_meta("stride")+dt*speed*TAU*art.stance_fraction(speed,side)/art.step_length(speed,side)
	node.set_meta("stride",stride)
	node.set_meta("velocity",velocity)
	art.defending = defending
	art.two_hands = screen or catching
	art.power_plant = screen
	var hand_target = Vector3(0,1.18,.61) if catching else Vector3(0,1.,.47)
	if local_ball!=null: hand_target = local_ball
	art.pose(dt,motion,stride,0.,.76 if screen else (.55 if defending else .25),0.,1. if art.two_hands else 0.,1.,hand_target,art.two_hands or local_ball!=null,0.,false,false)

func toggle(g):
	enabled = not enabled
	reset(g)
	g.feedback = "Team drill" if enabled else "Solo practice"

func reset(g):
	for node in mates.values():
		node.visible = false
		node.queue_free()
	mates.clear()
	spots.clear()
	receiver = -1
	screen_index = -1
	screener = -1
	screen_after = false
	elapsed = 0.
	control = g.athlete
	if not enabled: return
	for i in 3:
		if i==control: continue
		var sign_x = -1. if mates.is_empty() else 1.
		var point = Vector3(sign_x*[5.9,5.2,3.25][i],0.,[1.5,-.55,-2.1][i])
		if point.distance_to(g.player.position)<2.: point.z+=2.6
		spots[i] = point
		mates[i] = actor(g,i)
		mates[i].position = point
		animate(mates[i],0.,Vector3.ZERO,g.player.position)
		mates[i].reset_physics_interpolation()

func switch(g,index):
	if not mates.has(index): return
	var from = g.athlete
	var previous = g.player.transform
	var incoming = mates[index]
	var transform = incoming.transform
	var stride = incoming.get_meta("stride")
	var clock = g.clock
	var camera = g.art.camera.transform
	var center = g.framing.center
	var span = g.framing.span
	var fov = g.art.camera.fov
	incoming.visible = false
	incoming.queue_free()
	mates.erase(index)
	spots.erase(index)
	mates[from] = actor(g,from)
	mates[from].transform = previous
	mates[from].position.y = 0.
	spots[from] = mates[from].position
	animate(mates[from],0.,Vector3.ZERO,transform.origin)
	mates[from].reset_physics_interpolation()
	control = index
	receiver = -1
	if screener==index:
		screener = -1
		screen_index = -1
	g.select_athlete(index)
	g.clock = clock
	g.player.transform = transform
	g.stride = stride
	g.animate_player(0.)
	g.art.camera.transform = camera
	g.art.camera.fov = fov
	g.framing.center = center
	g.framing.span = span
	g.reset_physics_interpolation()

func choose(g,dir,targeted):
	var best = -INF
	var result = -1
	for i in mates:
		var line = mates[i].position-g.player.position
		var score = -line.length()*.1
		if targeted and dir.length()>.25: score += 4.*dir.normalized().dot(line.normalized())
		if score>best:
			best = score
			result = i
	return result

func start_pass(g,index):
	receiver = index
	flight = 0.
	source = g.ball.position
	var delta = mates[index].position-g.player.position
	var extension = minf(.65,delta.length()*.28)*delta.normalized()
	release_point = g.player.position+Vector3.UP*1.22+extension
	end_point = mates[index].position+Vector3.UP*1.18-extension
	duration = clampf(release_point.distance_to(end_point)/[18.,16.,15.][g.athlete],.17,.72)
	g.velocity = Vector3.ZERO
	g.trick = ""
	g.queued = ""
	g.feedback = "Pass"

func advance_pass(g,dt):
	flight += dt
	var delta = end_point-g.player.position
	g.player.rotation.y = lerp_angle(g.player.rotation.y,atan2(delta.x,delta.z),1.-exp(-23.*dt))
	var t = clampf((flight-.14)/duration,0.,1.)
	if flight<.14:
		g.ball.position = g.player.to_global(g.collect_ball(g.player.to_local(source),g.player.to_local(release_point),flight/.14))
	else:
		g.ball.position = release_point.lerp(end_point,t)+Vector3.UP*(duration*.94*4.*t*(1.-t))
	g.ball.rotate_x(dt*9.)
	var focus = g.player.position.lerp(mates[receiver].position,smoothstep(0.,.95,t))
	g.framing.track(g.art.camera,g.camera_home,focus,Vector3.ZERO,g.ball.position,true,dt)
	g.art.atmosphere(dt,g.clock,g.player.position,0.)
	g.art.two_hands = true
	g.art.pose(dt,Vector3.ZERO,g.stride,0.,.35,0.,1.,g.hand,g.player.to_local(g.ball.position) if flight<.14 else Vector3(0.,1.24,.84),t<.4,0.,false,false)
	if t>=1.:
		var passer = g.athlete
		switch(g,receiver)
		g.ball.position = end_point
		g.recovery_start = g.player.to_local(end_point)
		g.recovery_duration = .21
		g.recovery_time = .21
		g.feedback = "Catch"
		if screen_after:
			screener = passer
			screen_goal = mates[passer].position
			screen_time = 1.7
			screen_after = false

func step(g,dir,dt):
	if control!=g.athlete: reset(g)
	elapsed += dt
	var defending = g.defense.active
	var free = not defending and receiver<0 and g.state==g.State.DRIBBLE and g.dunk<0. and g.board_jump<0. and not g.launched
	if free and Input.is_action_just_pressed("call_screen"):
		screener = 2 if mates.has(2) else choose(g,dir,false)
		var toward = (g.RIM-g.player.position).slide(Vector3.UP).normalized()
		var flank = -1. if mates[screener].position.x<g.player.position.x else 1.
		screen_goal = g.player.position+toward*1.45+Vector3.RIGHT*flank*.72
		screen_time = 3.35
		g.feedback = "Screen coming"
	if free and (Input.is_action_just_pressed("team_pass") or Input.is_action_just_pressed("target_pass") or Input.is_action_just_pressed("set_screen")):
		screen_after = Input.is_action_just_pressed("set_screen")
		start_pass(g,choose(g,dir,not Input.is_action_just_pressed("team_pass")))
	screen_time -= dt
	if screen_time<=0. or defending: screener = -1
	screen_index = -1
	for i in mates:
		var node = mates[i]
		var goal = spots[i]+Vector3(.63*sin(elapsed*1.22+i),0.,.8*sin(elapsed*1.53+i))
		if i==screener: goal = screen_goal
		var gap = node.position-g.player.position
		if gap.length()<1.65 and i!=screener:
			goal = node.position+gap.normalized()*1.6
		for other in mates:
			if other==i: continue
			var separation = node.position-mates[other].position
			if separation.length()<1.38 and i!=screener: goal += separation.normalized()*2.
		goal = goal.clamp(Vector3(-g.SIDELINE,0,-5.),Vector3(g.SIDELINE,0,g.DEEP_LIMIT))
		if i==screener and goal.distance_to(node.position)<.18: screen_index = i
		var speed = [5.5,6.3,4.9][i] if i==screener else 3.4
		var velocity = node.get_meta("velocity").move_toward(((goal-node.position)*5.).limit_length(speed),dt*31.)
		if i==receiver or i==screen_index: velocity = Vector3.ZERO
		node.position += velocity*dt
		var look = g.player.position if i!=screen_index else g.RIM
		animate(node,dt,velocity,look,i==screen_index and i!=receiver,i==receiver,defending)
	if receiver>=0 and not defending:
		advance_pass(g,dt)
		return true
	return false
