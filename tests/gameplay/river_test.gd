extends SceneTree
func _initialize():
	await process_frame
	var g=load("res://scenes/prototype/river.tscn").instantiate()
	root.add_child(g)
	g.set_physics_process(false)
	var fail=0
	for id in 64:
		var atlas=g.illustrated_guard.SHEETS[id/16]
		if not Rect2(Vector2.ZERO,atlas.get_size()).encloses(g.illustrated_guard.CELLS[id]):fail+=1
	var render=DisplayServer.get_name()!="headless"
	var keys=["back","right","forward","left"]
	if render:
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png("res://development/screenshots/vertical.png")
	for i in 8:
		g.reset()
		var v=Vector3(sin(i*PI/4.),0,cos(i*PI/4.))
		g.player.position=Vector3(0,0,1.)
		for j in 4:
			if i==2*j or i==(2*j+1)%8 or i==(2*j+7)%8:Input.action_press(keys[j])
		for j in 35:g._physics_process(1./60.)
		for key in keys:Input.action_release(key)
		if g.illustrated_guard.sector!=i or (g.player.position-Vector3(0,0,1.)).dot(v)<1.:
			print("Failed ",i," got ",g.illustrated_guard.sector)
			fail+=1
		if render:
			await RenderingServer.frame_post_draw
			var img=root.get_texture().get_image()
			img.resize(896,560)
			img.save_png("res://development/screenshots/river%d.png"%i)
	for move in ["cross","hesitate","wrap","Eurostep","Scoop","Dunk"]:
		g.reset()
		if move=="Dunk":
			g.player.position.z=-3.2
			g.start_dunk()
		elif move in ["Scoop","Eurostep"]:
			g.player.position.z=-1.25
			g.start_layup(move,true)
		else:g.begin(move)
		for j in 110:
			g._physics_process(1./60.)
			if not g.ball.position.is_finite() or g.illustrated_guard.cel not in range(64):fail+=1
	print("Eight directions, six actions, failures ",fail)
	quit(1 if fail else 0)