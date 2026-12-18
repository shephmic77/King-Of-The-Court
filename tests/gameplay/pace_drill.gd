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
	var reverse="--reverse" in OS.get_cmdline_user_args()
	var render=DisplayServer.get_name()!="headless" and not live
	var reel=Image.create(1920,2880,false,Image.FORMAT_RGB8) if render else null
	var frames=[]
	var strip=Image.create(15*228,352,false,Image.FORMAT_RGB8) if render else null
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
			if reverse:direction=[2,6,2,4,0,4,3,7,3,5,1,5][tick/25]
			if tick%25==0:
				for key in keys:Input.action_release(key)
				for j in 4:
					if direction==2*j or direction==(2*j+1)%8 or direction==(2*j+7)%8:Input.action_press(keys[j])
			if not reverse:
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
			elif render:
				await RenderingServer.frame_post_draw
				var pt=g.art.camera.unproject_position(g.player.position+Vector3.UP*.97)
				var viewport=root.get_texture().get_image()
				viewport.convert(Image.FORMAT_RGB8)
				var rect=Rect2i(int(pt.x)-114,int(pt.y)-176,228,352)
				strip.blit_rect(viewport,rect,Vector2i((tick%15)*228,0))
				if tick%15==14:frames.append(Marshalls.raw_to_base64(strip.save_jpg_to_buffer(.92)))
				if tick%2:continue
				var tile=viewport.get_region(Rect2i(int(pt.x)-130,int(pt.y)-130,260,260))
				tile.convert(Image.FORMAT_RGB8)
				tile.resize(192,192)
				reel.blit_rect(tile,Rect2i(0,0,192,192),Vector2i(192*((tick/2)%10),192*(tick/20)))
		for key in keys:Input.action_release(key)
		print("Poses ",seen.size(),"  ball jumps ",jumps,"  peak ",worst,"  RMS velocity change ",sqrt(jitter/296.))
		if jumps>0 or seen.size()<60 or sqrt(jitter/296.)>.085:fail+=1
	if render:
		reel.save_png("res://development/screenshots/reverse.png" if reverse else "res://development/screenshots/cuts.png")
		var html=preload("res://tests/gameplay/motion_review.gd").HTML
		html=html.replace("135","300").replace("134","299").replace("Actions start at frame 31","Direction changes every 25 frames")
		html=html.replace("main,footer","main{max-width:320px;margin:auto}main,footer")
		if reverse:html=html.replace("@labels",'["Full reversals and diagonal cuts"]')
		var file=FileAccess.open("res://development/screenshots/reverse.html" if reverse else "res://development/screenshots/pace.html",FileAccess.WRITE)
		file.store_string(html.replace("@data",JSON.stringify([frames])).replace("@labels",'["Crossovers · hesitations · stepback"]'))
	quit(1 if fail else 0)
