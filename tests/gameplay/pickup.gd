extends SceneTree
func _initialize():
	await process_frame
	var g=load("res://scenes/prototype/river.tscn").instantiate()
	root.add_child(g)
	g.set_physics_process(false)
	g.match_play.enabled=false
	for action in InputMap.get_actions():
		for event in InputMap.action_get_events(action):
			if event is InputEventJoypadMotion or event is InputEventJoypadButton:InputMap.action_erase_event(action,event)
		Input.action_release(action)
	var errors=0
	for key in ["left","right"]:
		for move in ["Pull-up","Eurostep","Scoop"]:
			g.reset()
			g.player.position=Vector3(1.35 if key=="left" else -1.35,0,4. if move=="Pull-up" else (1.46 if move=="Eurostep" else .1))
			Input.action_press(key)
			Input.action_press("forward")
			var a=g.illustrated_guard
			for i in 30:g._physics_process(1./60.)
			Input.action_release(key)
			Input.action_release("forward")
			if move=="Pull-up":Input.action_press("shoot")
			else:g.start_layup(move,true)
			var seen={}
			var prior=a.leather.position-g.player.position
			var peak=0.
			var peak_at=0
			for tick in 54:
				g._physics_process(1./60.)
				if g.state!=g.State.GATHER:break
				if a.cel>=593 and a.cel<617:seen[a.cel]=true
				var offset=a.leather.position-g.player.position
				var d=(offset-prior).slide(g.art.camera.global_basis.z).length()
				if d>peak:
					peak=d
					peak_at=tick
				prior=offset
				if g.charge>.12 and a.contact.distance_to(a.leather.position)>.201:errors+=1
			Input.action_release("shoot")
			if seen.size()<(5 if move=="Pull-up" else 11) or peak>.35:errors+=1
			if not seen.has(599 if key=="left" else 593):errors+=1
			print(key," ",move," ",seen.keys()," peak ",peak," tick ",peak_at)
			await process_frame
	print("Pickup errors ",errors)
	quit(1 if errors else 0)
