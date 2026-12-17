extends "res://tests/gameplay/handles.gd"

var inspected = 0
func pose_ok():
	var cam = g.art.camera
	for point in [g.player.position,g.ball.position,g.RIM,g.RIM+Vector3(0,1.2,-.85)]:
		var screen = cam.unproject_position(point)
		check(screen.x>12 and screen.x<1268 and screen.y>8 and screen.y<747,"Outside view "+str(point)+" "+str(screen))
	inspected+=1

func _initialize():
	await process_frame
	g = load("res://scenes/prototype/court.tscn").instantiate()
	g.advanced_pad = true
	root.add_child(g)
	g.set_physics_process(false)
	for x in [-9.15,0.,9.15]:
		for z in [-5.2,0.,3.45,7.65]:
			g.reset()
			g.player.position=Vector3(x,0,z)
			g.animate_player(0.)
			pose_ok()
			for i in 60:
				tick(1)
				pose_ok()
	for rate in [60,120]:
		dt=1./rate
		for start_z in [-.8,1.7]:
			g.reset()
			g.player.position=Vector3(0,0,start_z)
			g.player.rotation.y=PI
			g.animate_player(0.)
			axis(JOY_AXIS_LEFT_Y,-1.)
			axis(JOY_AXIS_TRIGGER_RIGHT,1.)
			tick(roundi(.26/dt))
			axis(JOY_AXIS_RIGHT_Y,-1.)
			tick(roundi(.17/dt))
			check((g.dunk>=0.)==(start_z<0.),"sprinting RS zone "+str(g.distance()))
			axis(JOY_AXIS_RIGHT_Y,0.)
			axis(JOY_AXIS_LEFT_Y,0.)
			axis(JOY_AXIS_TRIGGER_RIGHT,0.)
			var made = g.makes
			for i in roundi(1.85/dt):
				tick(1)
				pose_ok()
			check(g.makes==made+1,"sprinting finish")
	print(inspected," framing samples, ",failures," failures")
	quit(1 if failures else 0)
