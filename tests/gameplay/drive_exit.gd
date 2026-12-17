extends "res://tests/gameplay/handles.gd"

func _initialize():
	await process_frame
	g = load("res://scenes/prototype/court.tscn").instantiate()
	root.add_child(g)
	g.set_physics_process(false)
	var count = 0
	for index in 3:
		g.select_athlete(index)
		for rate in [60,120]:
			dt = 1./rate
			for move in g.MOVE_TIMES:
				g.reset()
				var initial_hand = g.hand
				Input.action_press("sprint")
				Input.action_press("forward")
				g.begin(move)
				var elapsed = 0.
				while g.trick!="" and elapsed<1.:
					tick(1)
					elapsed += dt
					check(g.velocity.is_finite() and g.ball.position.is_finite(),"finite "+move)
				var duration = g.handle_duration(move)
				if move=="stepback":
					check(elapsed>=duration-.001,"preserve retreat")
				else:
					check(elapsed<duration,"exit "+str([move,index,rate,elapsed]))
				check(g.hand==(-initial_hand if move in ["cross","wrap","scissor"] else initial_hand),"receive "+move)
				Input.action_release("forward")
				Input.action_release("sprint")
				count += 1
			g.reset()
			g.begin("cross")
			g.queued = "wrap"
			tick(ceili(g.receive_phase()*g.handle_duration("cross")/dt)+1)
			check(g.trick=="wrap" and g.queued=="","link on receiving hand")
	print(count," drive exits, failures ",failures)
	quit(1 if failures else 0)
