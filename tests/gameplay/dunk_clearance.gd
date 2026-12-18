extends SceneTree

func _initialize():
	await process_frame
	var g=load("res://scenes/prototype/river.tscn").instantiate()
	root.add_child(g)
	g.set_physics_process(false)
	g.match_play.enabled=false
	for action in InputMap.get_actions():
		for event in InputMap.action_get_events(action):
			if event is InputEventJoypadMotion or event is InputEventJoypadButton:
				InputMap.action_erase_event(action,event)
		Input.action_release(action)
	var errors=0
	var minimum=INF
	var worst=0.
	var samples=0
	for hz in [30,60,120]:
		for angle in [-1.45,-.8,0.,.8,1.45]:
			g.reset()
			g.player.position=Vector3(0,0,g.RIM.z)+Vector3(sin(angle),0,cos(angle))*1.15
			var actor=g.illustrated_guard
			for tick in 6:g._physics_process(1./hz)
			g.start_dunk()
			var grabbed=false
			var crossed=false
			var last=actor.leather.position
			for tick in 2*hz:
				g._physics_process(1./hz)
				if g.dunk<0.:break
				var t=g.dunk-g.approach_time
				var b=actor.leather.position
				if t>.18 and t<.70:
					samples+=1
					for sub in 5:
						var q=last.lerp(b,(sub+1.)/5.)-g.RIM
						var clearance=Vector2(Vector2(q.x,q.z).length()-.39,q.y).length()-.22
						minimum=minf(minimum,clearance)
						if clearance<0.:
							print("Overlap ",hz," ",angle," ",t," ",clearance)
							errors+=1
					if t<.45:worst=maxf(worst,b.distance_to(actor.contact))
					if t>.52 and t<.6 and actor.contact.distance_to(g.RIM+Vector3(-.13,0,.35))<.02:grabbed=true
					if last.y>=g.RIM.y and b.y<g.RIM.y and b.distance_to(g.RIM)<.18:crossed=true
				last=b
			if not grabbed or not crossed:
				print("Missing grip or crossing ",hz," ",angle)
				errors+=1
	print("Dunk samples ",samples," minimum rim gap ",minimum," max carry distance ",worst," errors ",errors)
	quit(1 if errors or worst>.205 else 0)
