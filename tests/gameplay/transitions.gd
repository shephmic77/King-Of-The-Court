extends "res://tests/gameplay/selection.gd"

func _initialize():
	await process_frame
	g = load("res://scenes/prototype/court.tscn").instantiate()
	root.add_child(g)
	g.set_physics_process(false)
	var rig = g.art.skinned
	live = DisplayServer.get_name()!="headless"
	var contacts = 0
	var drift = 0.
	var peak = 0.
	for rate in [60,120]:
		dt = 1./rate
		for move in ["cross","wrap","scissor","hesitate","inout","stutter","double","stepback"]:
			for kind in ["Eurostep","Scoop","Dunk","Split Euro"]:
				var lane_start = -3.91 if move=="stepback" else -3.45
				reset_at(Vector3(.1,0,lane_start if kind=="Dunk" else -2.25))
				g.begin(move)
				tick(roundi(.135/dt))
				var row = ["Eurostep","Scoop","Dunk","Split Euro"].find(kind)
				var show = live and rate==60 and move==["cross","wrap","scissor","inout"][row]
				if kind=="Dunk": check(g.in_dunk_zone(),"dunk setup "+move)
				if show: await snap(0,row)
				var prior = {}
				var before = g.makes
				if kind=="Dunk": g.start_dunk()
				else: g.start_layup(kind,true)
				for frame in roundi(.56/dt):
					var prev_ball = g.ball.position
					tick(1)
					if frame<.095/dt:
						peak = maxf(peak,prev_ball.distance_to(g.ball.position)/dt)
					for shoe in ["Shoe_L","Shoe_R"]:
						var pt = g.player.to_global(rig.skeleton.get_bone_global_pose(rig.ids[shoe]).origin)
						if pt.y<.113 and prior.has(shoe) and prior[shoe].y<.113:
							contacts+=1
							drift = maxf(drift,prior[shoe].distance_to(pt))
						prior[shoe] = pt
					if show and frame in [7,16,29]: await snap([7,16,29].find(frame)+1,row)
				tick(rate*2)
				check(g.makes==before+1,move+" to "+kind)
				total+=1
	check(contacts>100 and drift<.002,"plant slip "+str(drift))
	if live: sheet.save_png("res://development/screenshots/transitions.png")
	print(total," transitions, ",contacts," contacts, peak drift ",drift,", pickup speed ",peak,", failures ",failures)
	quit(1 if failures else 0)
