extends SceneTree

func _initialize():
	await process_frame
	var g=load("res://scenes/prototype/court.tscn").instantiate()
	root.add_child(g)
	g.set_physics_process(false)
	var sheet=Image.create(1440,1350,false,Image.FORMAT_RGB8)
	for index in 3:
		g.select_athlete(index)
		g.reset()
		g.player.position=Vector3(-2.2,0,2.5)
		g.player.rotation.y=PI
		g.animate_player(0.)
		var times=[]
		for i in 72:
			if i==24: g.begin("cross")
			var start=Time.get_ticks_usec()
			g._physics_process(1./60.)
			await RenderingServer.frame_post_draw
			if i>10: times.append(Time.get_ticks_usec()-start)
			if i in [18,34]:
				var image=root.get_texture().get_image()
				image.convert(Image.FORMAT_RGB8)
				image.resize(720,450,Image.INTERPOLATE_LANCZOS)
				sheet.blit_rect(image,Rect2i(0,0,720,450),Vector2i(0 if i==18 else 720,index*450))
		times.sort()
		print(index," median us ",times[30]," p95 ",times[57]," calls ",RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME)," triangles ",RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME))
	sheet.save_png("res://development/screenshots/lookdev.png")
	quit()
