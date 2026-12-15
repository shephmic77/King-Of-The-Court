extends SceneTree
func _initialize():
	await process_frame
	var g = load("res://scenes/prototype/court.tscn").instantiate()
	root.add_child(g)
	g.set_physics_process(false)
	var fails = 0
	var count = 0
	for mode in ["shot","post","automatic"]:
		for radius in [0.,.28,.64,.94,1.2]:
			for i in (1 if radius==0 else 12):
				var pos = Vector3(0,0,-4.25)+Vector3(sin(i*PI/6),0,cos(i*PI/6))*radius
				if pos.z< -5.2:
					continue
				g.reset()
				g.player.position = pos
				g.player.rotation.y = i*PI/6
				if mode=="shot":
					g.choose_shot(Vector3.ZERO)
				elif mode=="post":
					g.gather_post(Vector3.ZERO,false)
				else:
					g.start_layup("Scoop",true)
				var before = g.makes
				for tick in 39:
					g.shot_step(1./60)
					g.charge+=1./60
				g.release()
				var hit = false
				for step in 290:
					var vy = g.motion.y
					g.advance_ball(1./240)
					if absf(g.motion.y-vy+g.gravity/240.)>.01:
						hit = true
					if g.makes>before:
						break
				if hit or g.makes!=before+1:
					fails+=1
				count+=1
	print("Under rim: ",count," attempts, ",fails," failed clean finishes")
	quit(1 if fails else 0)
