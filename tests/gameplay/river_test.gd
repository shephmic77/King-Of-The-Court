extends SceneTree
func _initialize():
	await process_frame
	var g=load("res://scenes/prototype/river.tscn").instantiate()
	root.add_child(g)
	g.set_physics_process(false)
	for action in InputMap.get_actions():
		for event in InputMap.action_get_events(action):
			if event is InputEventJoypadMotion or event is InputEventJoypadButton:InputMap.action_erase_event(action,event)
		Input.action_release(action)
	var fail=0
	for id in 80:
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
	for count in [1,22]:
		g.reset()
		g.player.position.z=-3.3
		g.controls.armed=true
		Input.action_press("flick_down")
		for j in count:g._physics_process(1./60.)
		if g.trick!="stepback" or g.dunk>=0. or g.state!=g.State.DRIBBLE:
			print("step ",count,g.trick)
			fail+=1
		Input.action_release("flick_down")
		g._physics_process(1./60.)
	for key in keys:
		g.reset()
		Input.action_press(key)
		for j in 160:g._physics_process(1./60.)
		Input.action_release(key)
		var pos=g.player.position
		if absf(pos.x)>8.87 or pos.z>7.52 or pos.z< -5.09:
			print("bounds ",pos)
			fail+=1
	g.reset()
	Input.action_press("shoot")
	var held=0
	for j in 34:
		g._physics_process(1./60.)
		if g.state==g.State.GATHER and g.charge>.12:
			held+=1
			if g.illustrated_guard.contact.distance_to(g.illustrated_guard.leather.position)>.20:fail+=1
		if render and j==30:
			await RenderingServer.frame_post_draw
			var pt=g.art.camera.unproject_position(g.player.position+Vector3.UP*1.15)
			root.get_texture().get_image().get_region(Rect2i(int(pt.x)-180,int(pt.y)-190,360,360)).save_png("res://development/screenshots/beat_shot.png")
	var before=g.illustrated_guard.leather.position
	Input.action_release("shoot")
	g._physics_process(1./60.)
	if held==0 or g.state!=g.State.FLIGHT or before.distance_to(g.illustrated_guard.leather.position)>.25:
		print("Shot handoff ",held," ",g.state," ",before.distance_to(g.illustrated_guard.leather.position))
		fail+=1
	var grabs=0
	for move in ["cross","hesitate","stepback","Eurostep","Scoop","Dunk"]:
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
			var t=g.dunk-g.approach_time
			if move=="Dunk" and t>=.52 and t<=.6:
				grabs+=1
				if g.illustrated_guard.contact.distance_to(g.RIM+Vector3(.13,0,.35))>.02:fail+=1
			if render and ((move=="Dunk" and grabs==1) or (move!="Dunk" and j==11)):
				await RenderingServer.frame_post_draw
				var pt=g.art.camera.unproject_position(g.player.position+Vector3.UP*1.15)
				root.get_texture().get_image().get_region(Rect2i(int(pt.x)-180,int(pt.y)-190,360,360)).save_png("res://development/screenshots/beat_"+move+".png")
			if not g.ball.position.is_finite() or g.illustrated_guard.cel not in range(80):fail+=1
	if grabs==0:fail+=1
	print("Eight directions, six actions, failures ",fail)
	quit(1 if fail else 0)
