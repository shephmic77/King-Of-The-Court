extends SceneTree

func _initialize():
	await process_frame
	var g=load("res://scenes/prototype/river.tscn").instantiate()
	root.add_child(g)
	root.title="Run It Back - Change of pace"
	g.set_physics_process(false)
	for action in InputMap.get_actions():
		for event in InputMap.action_get_events(action):
			if event is InputEventJoypadMotion or event is InputEventJoypadButton or event is InputEventKey:
				InputMap.action_erase_event(action,event)
		Input.action_release(action)
	var keys=["back","right","forward","left"]
	var live="--live" in OS.get_cmdline_user_args()
	var render=DisplayServer.get_name()!="headless" and not live
	var reel=Image.create(1920,2880,false,Image.FORMAT_RGB8) if render else null
	var fail=0
	for loop in (5 if live else 1):
		g.reset()
		g.player.position=Vector3(-1.,0.,3.)
		var actor=g.illustrated_guard
		var last_ball=Vector3.ZERO
		var last_vel=Vector3.ZERO
		var jitter=0.
		var jumps=0
		var seen={}
		var worst=0.
		for tick in 300:
			var direction=[4,3,2,5,6,7,0,1,4,5,2,3][tick/25]
			if tick%25==0:
				for key in keys:Input.action_release(key)
				for j in 4:
					if direction==2*j or direction==(2*j+1)%8 or direction==(2*j+7)%8:Input.action_press(keys[j])
			if tick in [36,105,192,260]:g.begin("cross")
			if tick in [70,225]:g.begin("hesitate")
			if tick==143:g.begin("stepback")
			g._physics_process(1./60.)
			var b=actor.leather.position-g.player.position
			var v=b-last_ball
			if tick>3:
				jitter+=(v-last_vel).length_squared()
				worst=maxf(worst,v.length())
				if v.length()>.4:
					jumps+=1
					print(tick," ",actor.cel," ",g.trick," ",actor.turn_age," ",b," ",v)
			if not b.is_finite() or actor.leather.position.y<.199:fail+=1
			seen[actor.cel]=true
			last_ball=b
			last_vel=v
			if live:await physics_frame
			elif render and tick%2==0:
				await RenderingServer.frame_post_draw
				var pt=g.art.camera.unproject_position(g.player.position+Vector3.UP*.97)
				var tile=root.get_texture().get_image().get_region(Rect2i(int(pt.x)-130,int(pt.y)-130,260,260))
				tile.convert(Image.FORMAT_RGB8)
				tile.resize(192,192)
				reel.blit_rect(tile,Rect2i(0,0,192,192),Vector2i(192*((tick/2)%10),192*(tick/20)))
		for key in keys:Input.action_release(key)
		print("Poses ",seen.size(),"  ball jumps ",jumps,"  peak ",worst,"  RMS velocity change ",sqrt(jitter/296.))
		if jumps>0 or seen.size()<60:fail+=1
	if render:reel.save_png("res://development/screenshots/cuts.png")
	quit(1 if fail else 0)
