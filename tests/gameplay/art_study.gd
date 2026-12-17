extends "res://tests/gameplay/handles.gd"
const DIR="res://development/screenshots/"
func _initialize():
	await process_frame
	g=load("res://scenes/prototype/court.tscn").instantiate()
	root.add_child(g)
	g.set_physics_process(false)
	g.reset()
	# Still illustration test. The sprite already contains a ball.
	var sprite = Sprite3D.new()
	sprite.texture=load("res://assets/characters/poses.png")
	sprite.hframes=3
	sprite.vframes=3
	sprite.frame=3
	sprite.pixel_size=1.91/(sprite.texture.get_width()/3.)
	sprite.billboard=BaseMaterial3D.BILLBOARD_ENABLED
	g.add_child(sprite)
	sprite.position=g.player.position+Vector3.UP*.87
	g.player.visible=false
	g.ball.visible=false
	g.shadow.visible=false
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(DIR+"sprite_court.png")
	sprite.queue_free()
	g.player.visible=true
	g.ball.visible=true
	for c in g.get_children():
		if c is CanvasLayer:c.visible=false
	g.art.visible=false
	g.ball.reparent(g)
	g.ground.visible=false
	g.shadow.visible=false
	RenderingServer.set_default_clear_color(Color("78665d"))
	var cam=Camera3D.new()
	root.add_child(cam)
	cam.projection=Camera3D.PROJECTION_PERSPECTIVE
	cam.current=true
	root.transparent_bg=true
	cam.environment=Environment.new()
	cam.environment.background_mode=Environment.BG_COLOR
	cam.environment.background_color=Color.TRANSPARENT
	var bake
	for edition in ["classic","hybrid","drawn"]:
		sheet=Image.create(1200,1200,false,Image.FORMAT_RGBA8)
		g.art.skinned.free()
		var rig=load("res://scripts/chimp_rig.gd").new()
		rig.cutout=edition=="drawn"
		rig.illustrated=edition=="hybrid"
		g.art.skinned=rig
		g.player.add_child(rig)
		for i in 9:
			g.reset()
			g.player.position=Vector3(0,0,3.)
			g.player.rotation.y=PI
			g.ball.visible=i>=3
			g.animate_player(0.)
			tick(10)
			if i<3:
				g.art.pose(0.,Vector3.ZERO,0.,0.,.12,0.,0.,1.,Vector3.ZERO,false,0.,false,false)
			elif i==3:
				g.bounce = 0.
				g.animate_player(0.)
			match i:
				4:
					g.begin("cross")
					tick(8)
				5,7:
					Input.action_press("forward")
					Input.action_press("sprint")
					tick(23)
					Input.action_release("sprint")
					Input.action_release("forward")
				6:
					g.choose_shot(Vector3.ZERO)
					g.state=g.State.GATHER
					g.automatic=true
					g.gather_from=g.player.to_local(g.ball.position)
					tick(34)
				8:
					g.player.position=Vector3(.3,0,-1.52)
					g.animate_player(0.)
					g.start_layup("Long stride",true)
					tick(33)
			var yaw=[0.,-PI/2,PI,-.53,-.23,-1.22,-.93,PI,-2.38][i]
			cam.fov=29. if i in [3,5,6,8] else 25.
			var target=g.player.position+Vector3.UP*(1.12 if i in [6,8] else .91)
			cam.position=target+g.player.basis*Vector3(sin(yaw)*5.,.69,cos(yaw)*5.)
			cam.look_at(target)
			await process_frame
			await RenderingServer.frame_post_draw
			var img=root.get_texture().get_image().get_region(Rect2i(240,0,800,800))
			img.convert(Image.FORMAT_RGBA8)
			img.resize(400,400,Image.INTERPOLATE_LANCZOS)
			if edition=="classic" and i==3: bake=ImageTexture.create_from_image(img)
			sheet.blit_rect(img,Rect2i(0,0,400,400),Vector2i(i%3*400,i/3*400))
		sheet.save_png(DIR+edition+".png")
	root.transparent_bg=false
	cam.queue_free()
	g.art.visible=true
	g.art.camera.current=true
	g.reset()
	g.player.visible=false
	g.ball.visible=false
	g.shadow.visible=false
	for c in g.get_children():
		if c is CanvasLayer:c.visible=true
	var baked=Sprite3D.new()
	baked.texture=bake
	baked.pixel_size=2.6/400.
	baked.billboard=BaseMaterial3D.BILLBOARD_ENABLED
	g.add_child(baked)
	baked.position=g.player.position+Vector3.UP*.91
	await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(DIR+"baked_court.png")
	print("Saved three nine-pose sheets")
	quit()
