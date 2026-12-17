extends SceneTree
func _initialize():
	await process_frame
	var g=load("res://scenes/prototype/river.tscn").instantiate()
	root.add_child(g)
	root.title="Run It Back - Running drill"
	g.set_physics_process(false)
	var keys=["back","right","forward","left"]
	for loop in 18:
		g.reset()
		g.player.position=Vector3(1.,0.,2.)
		for tick in 192:
			var direction=[4,5,6,7,0,1,2,3][tick/24]
			if tick%24==0:
				for key in keys:Input.action_release(key)
				for j in 4:
					if direction==2*j or direction==(2*j+1)%8 or direction==(2*j+7)%8:Input.action_press(keys[j])
			g._physics_process(1./60.)
			await physics_frame
	for key in keys:Input.action_release(key)
	quit()
