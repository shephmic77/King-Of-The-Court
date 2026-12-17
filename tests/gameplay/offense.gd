extends SceneTree
func _initialize():
	await process_frame
	change_scene_to_file("res://scenes/prototype/river.tscn")
	await scene_changed
	var g=current_scene
	g.set_physics_process(false)
	physics_interpolation=false
	var m=g.match_play
	var plays={}
	m.swipe_cooldown=20.
	for tick in 310:
		g._physics_process(1./60.)

		if m.screen>=0:plays["screen"]=true
		if m.roll_left>0.:plays["roll"]=true
		if m.bots[0].position.distance_to(m.FLOOR)<3.:plays["cut"]=true
	for n in 12:
		g.reset()
		m.fresh_game()
		m.reset(g,true)
		g.player.position=Vector3((n%5-2)*2.5,0,1.55)
		if n>=5:m.bots[2].position=Vector3((n%3-1)*2.,0,-2.9+(n-5)*.6)
		for tick in 1050:
			g._physics_process(1./60.)
			if m.phase==m.Phase.SHOT or m.phase==m.Phase.BOARD or m.phase==m.Phase.CHECK or m.phase==m.Phase.ATTACK:
				print(n," passes ",m.passes," ",m.move_kind," ",m.finish_move," ",g.feedback," ",m.bots[m.carrier].position)
				if m.phase==m.Phase.SHOT:
					plays[m.finish_move]=true
					if n==5 and DisplayServer.get_name()!="headless":
						await process_frame
						await RenderingServer.frame_post_draw
						root.get_texture().get_image().save_png("res://development/screenshots/three_dunk.png")
				if m.passes>0:plays["pass"]=true
				break
	print(plays)
	for action in ["cut","screen","roll","pass","Dunk","Layup","Jumper"]:
		if not plays.has(action):
			print("FAIL ",action)
			quit(1)
			return
	quit(0)
