extends "res://tests/gameplay/handles.gd"

func setup(depth):
	for id in [JOY_AXIS_RIGHT_Y,JOY_AXIS_LEFT_Y,JOY_AXIS_TRIGGER_RIGHT]:
		axis(id,0.)
	g.reset()
	g.player.position=Vector3(0,0,g.RIM.z+depth)
	g.player.rotation.y=PI
	g.animate_player(0.)
	tick(2)

func _initialize():
	await process_frame
	g=load("res://scenes/prototype/court.tscn").instantiate()
	g.advanced_pad = true
	root.add_child(g)
	g.set_physics_process(false)
	for hz in [60,120]:
		dt=1./hz
		for index in [1,2,0]:
			g.select_athlete(index)
			var limit=[1.5,4.25,2.65][index]
			for offset in [-.03,.03]:
				setup(limit+offset)
				axis(JOY_AXIS_TRIGGER_RIGHT,1.)
				axis(JOY_AXIS_LEFT_Y,-1.)
				g.velocity=Vector3.FORWARD*g.sprint_speed
				axis(JOY_AXIS_RIGHT_Y,1.)
				tick(roundi(.17*hz))
				check((g.dunk>=0.)==(offset<0),"sprint boundary "+str([index,hz,offset]))
				if offset<0:
					var made=g.makes
					tick(2*hz)
					check(g.makes==made+1,"dunk score")
			for depth in [3.52,3.58,4.14,4.8]:
				setup(depth)
				axis(JOY_AXIS_LEFT_Y,-1.)
				g.velocity=Vector3.FORWARD*g.run_speed
				axis(JOY_AXIS_RIGHT_Y,1.)
				tick(roundi(.17*hz))
				check((g.finish.kind!="")==(index==0 or depth<3.55),"layup boundary "+str([index,hz,depth]))
				setup(depth)
				axis(JOY_AXIS_RIGHT_Y,-1.)
				tick(roundi(.17*hz))
				check((g.finish.kind!="")==(index==0 or depth<3.55),"directional boundary "+str([index,hz,depth]))
	print("Finish range failures ",failures)
	quit(1 if failures else 0)
