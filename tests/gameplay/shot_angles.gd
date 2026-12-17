extends SceneTree

func _initialize():
	await process_frame
	var g=load("res://scenes/prototype/river.tscn").instantiate()
	root.add_child(g)
	g.set_physics_process(false)
	physics_interpolation=false
	var actor=g.illustrated_guard
	var render=DisplayServer.get_name()!="headless"
	var strip=Image.create(1440,1040,false,Image.FORMAT_RGBA8)
	var errors=0
	for row in 4:
		g.reset()
		g.player.position.x=[-4.,0.,4.,0.][row]
		for j in 24:g._physics_process(1./60.)
		Input.action_press("shoot")
		if row==3:Input.action_press("back")
		var seen={}
		for j in 56:
			g._physics_process(1./60.)
			if g.state!=g.State.GATHER:break
			if actor.cel>=313:
				seen[actor.cel]=true
				var bank=465 if actor.cel>=465 else (369 if actor.cel>=369 else 313)
				if int((actor.cel-bank)/(6. if bank==313 else 8.))!=[1,0,2,3][row]:errors+=1
			if g.charge>.12 and actor.contact.distance_to(actor.leather.position)>.201:errors+=1
			if render and j in [4,13,24,36,44,54]:
				await RenderingServer.frame_post_draw
				var pt=g.art.camera.unproject_position(g.player.position+Vector3.UP*1.15)
				var frame=root.get_texture().get_image()
				strip.blit_rect(frame,Rect2i(int(pt.x)-90,int(pt.y)-150,180,260),Vector2i([4,13,24,36,44,54].find(j)*180,row*260))
		if seen.size()<12:errors+=1
		Input.action_release("shoot")
		Input.action_release("back")
		for tick in 44:
			g._physics_process(1./60.)
			if actor.cel>=369:seen[actor.cel]=true
			if render and tick in [5,35]:
				await RenderingServer.frame_post_draw
				var pt=g.art.camera.unproject_position(g.player.position+Vector3.UP*1.15)
				var frame=root.get_texture().get_image()
				strip.blit_rect(frame,Rect2i(int(pt.x)-90,int(pt.y)-150,180,260),Vector2i(1080 if tick==5 else 1260,row*260))
		print(row," ",g.style," ",seen.keys())
		if seen.size()<15:errors+=1
		await process_frame
	if render:strip.save_png("res://development/screenshots/shot_angles.png")
	print("Shooting errors ",errors)
	quit(1 if errors else 0)
