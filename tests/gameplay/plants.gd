extends "res://tests/gameplay/handles.gd"
func _initialize():
	await process_frame
	g = load("res://scenes/prototype/court.tscn").instantiate()
	root.add_child(g)
	g.set_physics_process(false)
	for rate in [60,120]:
		dt = 1./rate
		for speed in [0.,3.8,5.,7.6,-3.8,-5.,-7.6]:
			g.reset()
			g.player.rotation.y=PI
			g.velocity=Vector3.FORWARD*speed if speed>=0 else Vector3.RIGHT*absf(speed)
			g.animate_player(0.)
			var rig=g.art.skinned
			var previous={}
			var worst=0.
			var slip=0.
			var count=0
			for i in rate:
				g.player.position+=g.velocity*dt
				g.animate_player(dt)
				for side in ["Shoe_L","Shoe_R"]:
					var foot = rig.skeleton.get_bone_global_pose(rig.ids[side])
					var p=g.player.to_global(foot.origin)
					if i>rate*.2 and previous.has(side) and previous[side].y<.113 and p.y<.113:
						var travel=p.distance_to(previous[side])
						worst=maxf(worst,travel)
						slip+=travel
						count+=1
					previous[side]=p
			check(count>0 and worst<.002,"planted foot drift")
			print(rate," ",speed," contacts ",count," peak ",worst," total ",slip)
	print("Foot plant failures ",failures)
	quit(1 if failures else 0)
