extends SceneTree
var g
var ring = INF
var low = INF
var floating = 0.
var gap = INF
var frames = 0
var palm_gap = INF
func _initialize():
	await process_frame
	g = load("res://scenes/prototype/court.tscn").instantiate()
	root.add_child(g)
	g.set_physics_process(false)
	for rate in [60.,120.]:
		for action in ["inout","scissor","double","stutter","run","cross","stepback","hesitate","wrap","shot","finish","dunk"]:
			g.reset()
			if action=="shot":
				Input.action_press("shoot")
			elif action=="run":
				Input.action_press("forward")
				Input.action_press("sprint")
			elif action in ["finish","dunk"]:
				g.player.position = Vector3(0,0,-2.92)
				g.player.rotation.y = PI
				if action=="finish":
					g.start_layup("Eurostep",true)
				else:
					g.start_dunk()
			else:
				g.begin(action)
			for i in int(rate*1.2):
				if i==int(rate*.5):
					Input.action_release("shoot")
				g._physics_process(1./rate)
				sample()
			Input.action_release("forward")
			Input.action_release("sprint")
	print("Dunk clearance ",ring-.22)
	print(frames," samples, sole min ",low,", max grounded gap ",floating,", ball-shoe center min ",gap,", ball-palm target min ",palm_gap)
	quit(1 if ring<.22 or low<-.001 or floating>.048 or gap<.26 or palm_gap<.19 else 0)

func sample():
	frames+=1
	var rig = g.art.skinned
	if g.dunk>=0 and g.state==g.State.DRIBBLE:
		var offset = g.ball.position-g.RIM
		ring = minf(ring,Vector2(Vector2(offset.x,offset.z).length()-.39,offset.y).length())
	var nearest = INF
	var ball = g.player.to_local(g.ball.position)
	for suffix in ["_L","_R"]:
		var foot = rig.skeleton.get_bone_global_pose(rig.ids["Shoe"+suffix])
		foot.basis = foot.basis*rig.rest["Shoe"+suffix].basis.inverse()
		for z in [-.083,.245]:
			var floor_y = (foot*Vector3(0,-.109,z)).y
			low = minf(low,floor_y+g.player.position.y)
			nearest = minf(nearest,floor_y)
		if g.state==g.State.DRIBBLE:
			gap = minf(gap,ball.distance_to(foot*Vector3(0,-.04,.081)))
	if g.player.position.y<.001:
		floating = maxf(floating,nearest)
	if g.state<=g.State.GATHER:
		for arm in g.art.arms:
			palm_gap = minf(palm_gap,arm[2].position.distance_to(ball))
