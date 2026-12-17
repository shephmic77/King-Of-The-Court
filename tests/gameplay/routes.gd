extends "res://tests/gameplay/handles.gd"

const GESTURES = {
	"cross":Vector2.RIGHT, "hesitate":Vector2.UP, "stepback":Vector2.DOWN,
	"wrap":Vector2(-.78,.78), "inout":Vector2(-.78,-.78),
	"scissor":Vector2(.78,-.78), "double":Vector2.LEFT, "stutter":Vector2.UP
}
var plays = 0
var closest = INF
var worst_step = 0.

func tick(count):
	for i in count:
		var last = g.ball.position
		var controlled = g.state<=g.State.GATHER
		g._physics_process(dt)
		if controlled and g.state<=g.State.GATHER:
			var ball = g.player.to_local(g.ball.position)
			var rig = g.art.skinned
			var chest = rig.skeleton.get_bone_global_pose(rig.ids["Chest"]).origin
			var head = rig.skeleton.get_bone_global_pose(rig.ids["Head"]).origin
			var pelvis = rig.skeleton.get_bone_global_pose(rig.ids["Pelvis"]).origin
			var near = Geometry3D.get_closest_point_to_segment(ball,pelvis,head)
			if near.distance_to(ball)<minf(closest,.36):
				print("Torso clearance ",plays," ",g.trick," ",g.finish.kind," ",g.charge," ",ball," ",near)
			closest = minf(closest,minf(near.distance_to(ball),chest.distance_to(ball)))
			worst_step = maxf(worst_step,last.distance_to(g.ball.position)/dt)

func enter(pos):
	for id in [JOY_AXIS_RIGHT_X,JOY_AXIS_RIGHT_Y,JOY_AXIS_LEFT_X,JOY_AXIS_LEFT_Y,JOY_AXIS_TRIGGER_RIGHT]:
		axis(id,0.)
	g.reset()
	g.player.position = pos
	g.player.rotation.y = atan2(-pos.x,g.RIM.z-pos.z)
	g.animate_player(0)
	tick(2)

func handle_input(kind):
	var stick = GESTURES[kind]
	gesture(stick.x,stick.y)
	if kind in ["double","stutter"]:
		tick(int(.055/dt))
		gesture(stick.x,stick.y)

func finish_shot(expected):
	axis(JOY_AXIS_RIGHT_Y,1.)
	tick(roundi(.18/dt))
	check(g.dunk<0 and g.state==g.State.GATHER and g.finish.kind==expected,expected+" got "+g.finish.kind+" / "+g.style)
	for i in roundi(.8/dt):
		if g.charge>=g.ideal-.5*dt: break
		tick(1)
	axis(JOY_AXIS_RIGHT_Y,0.)
	var before = g.makes
	tick(roundi(1.65/dt))
	if g.makes==before: print("failed: ",plays," ",g.style," ",g.feedback," ",g.player.position)
	check(g.makes==before+1,"clean release "+expected)
	plays+=1

func _initialize():
	await process_frame
	g = load("res://scenes/prototype/court.tscn").instantiate()
	g.advanced_pad = true
	root.add_child(g)
	g.set_physics_process(false)
	for rate in [60,120]:
		dt = 1./rate
		for kind in GESTURES:
			enter(Vector3(0,0,2))
			handle_input(kind)
			check(g.trick==kind,"stick "+kind)
			tick(roundi(.06/dt))
			var next = "wrap" if kind=="cross" else "cross"
			handle_input(next)
			for i in rate:
				if g.trick==next: break
				tick(1)
			check(g.trick==next,"chain "+kind)
			finish_shot("")
		for kind in ["cross","hesitate","inout","scissor","double","stutter"]:
			enter(Vector3(0,0,-1.96))
			handle_input(kind)
			tick(roundi(.09/dt))
			finish_shot(g.COUNTERS.get(kind,"Eurostep" if kind=="cross" else "Wrong foot"))
		# Each case starts with live movement. No direct calls to the finish planner.
		for play in [
			["Under rim",0.,-4.25,0.,0.,true],
			["Scoop",0.,-2.75,0.,0.,true],
			["Reverse",2.38,-3.91,0.,0.,true],
			["Off balance",-.98,-1.96,1.,0.,true],
			["High arc",1.72,-1.08,0.,-1.,false],
			["Inside hand",1.5,-1.96,0.,-1.,false],
			["Left extension",0.,-1.11,0.,-1.,false],
			["Long stride",.86,-.78,0.,-1.,true],
			["Long stride",0.,-.66,0.,-1.,true]
		]:
			enter(Vector3(play[1],0,play[2]))
			axis(JOY_AXIS_LEFT_X,play[3])
			axis(JOY_AXIS_LEFT_Y,play[4])
			axis(JOY_AXIS_TRIGGER_RIGHT,1. if play[5] else 0.)
			tick(roundi(.09/dt))
			finish_shot(play[0])
	check(closest>.36,"controlled ball crossed torso proxy")
	print("Core clearance ",closest," peak ball speed ",worst_step)
	print(plays," controller sequences, ",failures," failures")
	quit(1 if failures else 0)
