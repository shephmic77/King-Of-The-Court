extends "res://tests/gameplay/selection.gd"

func _initialize():
	await process_frame
	g = load("res://scenes/prototype/court.tscn").instantiate()
	g.advanced_pad = true
	root.add_child(g)
	g.set_physics_process(false)
	live = DisplayServer.get_name()!="headless"
	for rate in [60,120]:
		dt = 1./rate
		for side in [-1.,1.]:
			for row in 6:
				var depth = [4.03,2.8,1.32,.32,1.2,1.3][row]
				reset_at(Vector3(side*.31,0,g.RIM.z+depth))
				var made = g.makes
				axis(JOY_AXIS_TRIGGER_RIGHT,float(row!=4))
				axis(JOY_AXIS_LEFT_Y,-1.)
				g.velocity = Vector3.FORWARD*(5. if row==4 else 7.6)
				axis(JOY_AXIS_RIGHT_Y,1.)
				tick(2)
				var capture = live and side<0 and rate==60 and row<4
				if capture: await snap(0,row)
				if row==5:
					axis(JOY_AXIS_RIGHT_Y,0.)
					tick(2)
					check(g.trick=="stepback" and g.dunk<0,"quick flick")
					axis(JOY_AXIS_LEFT_Y,0.)
					continue
				tick(roundi(.17/dt)-2)
				axis(JOY_AXIS_RIGHT_Y,0.)
				axis(JOY_AXIS_LEFT_Y,0.)
				var slam = row in [2,3]
				check((g.dunk>=0)==slam,"dunk zone "+str(row))
				if not slam: check(g.state==g.State.GATHER,"layup "+str(row))
				if row==0: check(g.finish.kind in ["Eurostep","Split Euro","Scoop","Delayed scoop"],"dark "+g.finish.kind)
				for col in range(1,4):
					tick(roundi(.16/dt))
					if capture: await snap(col,row)
				tick(roundi(1.3/dt))
				check(g.makes==made+1,"score "+str(row))
	if live: sheet.save_png("res://development/screenshots/zones.png")
	print("Zone failures ",failures)
	quit(1 if failures else 0)
