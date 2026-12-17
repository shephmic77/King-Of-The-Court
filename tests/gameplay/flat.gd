extends SceneTree
func _initialize():
	await process_frame
	var g=load("res://scenes/prototype/guard.tscn").instantiate()
	root.add_child(g)
	g.set_physics_process(false)
	var a=g.actor
	for m in ["Cross","Wrap","Hesi","Fake","Stepback","Shot","Euro","Scoop","Dunk"]:
		a.reset()
		if m in ["Euro","Scoop","Dunk"]:a.position.x={"Euro":571.,"Scoop":752.,"Dunk":808.}[m]
		a.begin(m)
		for i in 146:
			a.advance(1./60.,0.,false,false)
			if a.cel<0 or a.cel>=24 or a.lift<0. or a.ball.y> -28.:quit(1);return
			if DisplayServer.get_name()!="headless" and i==int(a.TIMES[m]*34):
				await RenderingServer.frame_post_draw
				root.get_texture().get_image().save_png("res://development/screenshots/flat_"+m+".png")
	a.reset()
	if DisplayServer.get_name()!="headless":
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png("res://development/screenshots/flat.png")
	print("2D baskets ",g.points)
	quit(0 if g.points==4 else 1)
