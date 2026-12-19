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
	for id in g.illustrated_guard.CELLS.size():
		var atlas=g.illustrated_guard.SHEETS[g.illustrated_guard.atlas_index(id)]
		if not Rect2(Vector2.ZERO,atlas.get_size()).encloses(g.illustrated_guard.CELLS[id]):fail+=1
	var render=DisplayServer.get_name()!="headless"
	var keys=["back","right","forward","left"]
	if render:
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png("res://development/screenshots/vertical.png")
	var plants=0
	var max_drift=0.
	var swings=0
	var max_swing_error=0.
	var hand_samples=0
	var lean_range=Vector2(INF,-INF)
	var roll_range=Vector2(INF,-INF)
	var height_range=Vector2(INF,-INF)
	var max_gap=0.
	for i in 8:
		g.reset()
		var v=Vector3(sin(i*PI/4.),0,cos(i*PI/4.))
		g.player.position=Vector3(0,0,1.)
		for j in 4:
			if i==2*j or i==(2*j+1)%8 or i==(2*j+7)%8:Input.action_press(keys[j])
		var reel=Image.create(12*144,144,false,Image.FORMAT_RGB8)
		var anchors=[Vector3.ZERO,Vector3.ZERO]
		var locks=[false,false]
		var last_root=Vector3.ZERO
		var last_player=Vector3.ZERO
		for j in 35:
			g._physics_process(1./(60.*g.COURT_SPEED))
			var actor=g.illustrated_guard
			if j>=12 and actor.sector==i:
				var rig=actor.get_node("InkBones")
				if rig.get_bone_count()!=15:fail+=1
				var length_axis=rig.jersey.get_shader_parameter("collar")-rig.jersey.get_shader_parameter("hem")
				var counter=rig.jersey.get_shader_parameter("shoulder_axis").angle()-rig.jersey.get_shader_parameter("belt_axis").angle()
				lean_range=Vector2(minf(lean_range.x,length_axis.x),maxf(lean_range.y,length_axis.x))
				roll_range=Vector2(minf(roll_range.x,counter),maxf(roll_range.y,counter))
				height_range=Vector2(minf(height_range.x,length_axis.y),maxf(height_range.y,length_axis.y))
				for side in 2:
					var foot=rig.feet[side]
					if rig.foot_lock[side] and locks[side]:
						plants+=1
						max_drift=maxf(max_drift,foot.distance_to(anchors[side]))
					anchors[side]=foot
					locks[side]=rig.foot_lock[side]
				if i%2==1 and j>12:
					swings+=1
					var travel=g.player.position-last_player
					max_swing_error=maxf(max_swing_error,(rig.global_position-last_root-travel).length())
				if g.ball.position.y>=.86:
					hand_samples+=1
					max_gap=maxf(max_gap,actor.contact.distance_to(actor.leather.position))
			last_root=actor.get_node("InkBones").global_position
			last_player=g.player.position
			if render and j>=11 and j%2==1:
				await RenderingServer.frame_post_draw
				var pt=g.art.camera.unproject_position(g.player.position+Vector3.UP*.97)
				var tile=root.get_texture().get_image().get_region(Rect2i(int(pt.x)-105,int(pt.y)-105,210,210))
				tile.convert(Image.FORMAT_RGB8)
				tile.resize(144,144)
				reel.blit_rect(tile,Rect2i(0,0,144,144),Vector2i(144*((j-11)/2),0))
		if render:reel.save_png("res://development/screenshots/motion%d.png"%i)
		for key in keys:Input.action_release(key)
		if g.illustrated_guard.sector!=i or (g.player.position-Vector3(0,0,1.)).dot(v)<1.:
			print("Failed ",i," got ",g.illustrated_guard.sector)
			fail+=1
		if render:
			await RenderingServer.frame_post_draw
			var img=root.get_texture().get_image()
			img.resize(896,560)
			img.save_png("res://development/screenshots/river%d.png"%i)
	if plants<8 or max_drift>.005 or hand_samples<48 or max_gap>.21:fail+=1
	print("Torso lean ",lean_range," shoulder versus belt ",roll_range," collar height ",height_range)
	if lean_range.y-lean_range.x<.25 or roll_range.y-roll_range.x<.18 or height_range.y-height_range.x<.035:fail+=1
	print("Planted ticks ",plants," max drift ",max_drift," high dribbles ",hand_samples," max gap ",max_gap)
	print("Diagonal swing ticks ",swings," max travel error ",max_swing_error)
	if swings<4 or max_swing_error>.005:fail+=1
	# Continuous turn drill. Record the live viewport without pausing the simulation.
	g.reset()
	g.player.position=Vector3(1.,0.,2.)
	var guard_run=g.illustrated_guard
	var strip=Image.create(12*192,8*192,false,Image.FORMAT_RGB8) if render else null
	var previous=Vector3.ZERO
	var peak=0.
	for tick in 192:
		var direction=[4,5,6,7,0,1,2,3][tick/24]
		if tick%24==0:
			for key in keys:Input.action_release(key)
			for j in 4:
				if direction==2*j or direction==(2*j+1)%8 or direction==(2*j+7)%8:Input.action_press(keys[j])
		g._physics_process(1./(60.*g.COURT_SPEED))
		var relative=guard_run.leather.position-g.player.position
		if absf(relative.x)>1.27 or absf(relative.z)>1.4:fail+=1
		if tick>3:peak=maxf(peak,absf(relative.x-previous.x))
		previous=relative
		if render and tick%2==0:
			await RenderingServer.frame_post_draw
			var pt=g.art.camera.unproject_position(g.player.position+Vector3.UP*.97)
			var tile=root.get_texture().get_image().get_region(Rect2i(int(pt.x)-125,int(pt.y)-125,250,250))
			tile.convert(Image.FORMAT_RGB8)
			tile.resize(192,192)
			strip.blit_rect(tile,Rect2i(0,0,192,192),Vector2i(192*((tick/2)%12),192*(tick/24)))
	for key in keys:Input.action_release(key)
	print("Turn drill peak lateral change ",peak)
	if peak>.45:fail+=1
	if render:
		strip.save_png("res://development/screenshots/turns.png")
		strip.resize(1152,768)
		strip.save_png("res://development/screenshots/turn_preview.png")
	for radius in [.0,.85,1.5,3.55,3.56,4.8,5.05]:
		g.reset()
		g.player.position=g.RIM+Vector3(0,-g.RIM.y,radius)
		g.start_layup("Reverse",true)
		if g.finish.kind!=("Scoop" if radius<=3.55 else "Eurostep"):fail+=1
	g.reset()
	g.player.position.z=g.RIM.z+5.55
	g.velocity=Vector3.FORWARD*4.
	g.choose_shot(Vector3.FORWARD)
	if g.style!="Pull-up":fail+=1
	for side in [-1.,1.]:
		g.reset()
		g.hand=side
		var highs=0
		var lows=0
		for j in 90:
			g._physics_process(1./(60.*g.COURT_SPEED))
			var guard=g.illustrated_guard
			if g.ball.position.y>.85:
				highs+=1
				if guard.leather.position.distance_to(guard.contact)>.21:fail+=1
			if g.ball.position.y<.24:
				lows+=1
				if guard.leather.position.y>.241:fail+=1
		if highs==0 or lows==0:fail+=1
	for count in [1,22]:
		g.reset()
		g.player.position.z=-3.3
		g.controls.armed=true
		Input.action_press("flick_down")
		for j in count:g._physics_process(1./(60.*g.COURT_SPEED))
		if g.trick!="stepback" or g.dunk>=0. or g.state!=g.State.DRIBBLE:
			print("step ",count,g.trick)
			fail+=1
		Input.action_release("flick_down")
		g._physics_process(1./(60.*g.COURT_SPEED))
	for key in keys:
		g.reset()
		Input.action_press(key)
		for j in 160:g._physics_process(1./(60.*g.COURT_SPEED))
		Input.action_release(key)
		var pos=g.player.position
		if absf(pos.x)>8.87 or pos.z>7.52 or pos.z< -5.09:
			print("bounds ",pos)
			fail+=1
	g.reset()
	Input.action_press("shoot")
	var held=0
	for j in 34:
		g._physics_process(1./(60.*g.COURT_SPEED))
		if g.state==g.State.GATHER and g.charge>.12:
			held+=1
			if g.illustrated_guard.contact.distance_to(g.illustrated_guard.leather.position)>.20:fail+=1
		if render and j==30:
			await RenderingServer.frame_post_draw
			var pt=g.art.camera.unproject_position(g.player.position+Vector3.UP*1.15)
			root.get_texture().get_image().get_region(Rect2i(int(pt.x)-180,int(pt.y)-190,360,360)).save_png("res://development/screenshots/beat_shot.png")
	var before=g.illustrated_guard.leather.position
	Input.action_release("shoot")
	g._physics_process(1./(60.*g.COURT_SPEED))
	if held==0 or g.state!=g.State.FLIGHT or before.distance_to(g.illustrated_guard.leather.position)>.25:
		print("Shot handoff ",held," ",g.state," ",before.distance_to(g.illustrated_guard.leather.position))
		fail+=1
	# Clear the synthetic shot edge before starting independent move sequences.
	await process_frame
	await process_frame
	var grabs=0
	for move in ["cross","hesitate","stepback","Eurostep","Scoop","Dunk"]:
		g.reset()
		if move=="Dunk":
			g.player.position.z=-3.2
			g.start_dunk()
		elif move in ["Scoop","Eurostep"]:
			g.player.position.z=.05 if move=="Eurostep" else (.05 if move=="Eurostep" else -1.25)
			g.start_layup(move,true)
		else:g.begin(move)
		for j in 110:
			g._physics_process(1./(60.*g.COURT_SPEED))
			var t=g.dunk-g.approach_time
			if move=="Dunk" and t>=.52 and t<=.6:
				grabs+=1
				if g.illustrated_guard.contact.distance_to(g.RIM+Vector3(-.13,0,.35))>.02:fail+=1
			if render and ((move=="Dunk" and (grabs==1 or j in [12,18,25])) or (move!="Dunk" and j in [5,11,18,27,34])):
				await RenderingServer.frame_post_draw
				var pt=g.art.camera.unproject_position(g.player.position+Vector3.UP*1.15)
				root.get_texture().get_image().get_region(Rect2i(int(pt.x)-180,int(pt.y)-190,360,360)).save_png("res://development/screenshots/beat_"+move+("" if (j==11 or grabs==1) else str(j))+".png")
			if not g.ball.position.is_finite() or g.illustrated_guard.cel not in range(g.illustrated_guard.CELLS.size()):fail+=1
	var links=0
	for hand in [-1.,1.]:
		for move in ["stepback","Eurostep","Scoop","Dunk"]:
			g.reset()
			g.hand=hand
			g.player.position.z=-3.32 if move=="Dunk" else -1.25
			for j in 5:g._physics_process(1./(60.*g.COURT_SPEED))
			g.begin("cross")
			for j in 17:g._physics_process(1./(60.*g.COURT_SPEED))
			if move=="stepback":g.begin(move)
			elif move=="Dunk":g.start_dunk()
			else:g.start_layup(move,true)
			var poses={}
			for j in 54:
				g._physics_process(1./(60.*g.COURT_SPEED))
				var actor=g.illustrated_guard
				poses[actor.cel]=true
				var ball=actor.leather.position
				if not ball.is_finite() or ball.y<.199:fail+=1
				if (g.state==g.State.GATHER and g.charge>.1) or (g.dunk>.1 and g.dunk-g.approach_time<.45):
					if ball.distance_to(actor.contact)>.205:fail+=1
			if poses.size()<5:
				print("Too few poses ",move,poses)
				fail+=1
			links+=1
	print("Chained moves ",links)
	if grabs==0:fail+=1
	print("Eight directions, six actions, failures ",fail)
	quit(1 if fail else 0)
