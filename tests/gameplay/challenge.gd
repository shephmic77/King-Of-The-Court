extends SceneTree

var errors=0
func check(ok,label):
	if not ok:
		print("FAILED ",label)
		errors+=1

func _initialize():
	await process_frame
	change_scene_to_file("res://scenes/prototype/river.tscn")
	await scene_changed
	var g=current_scene
	g.set_physics_process(false)
	for action in InputMap.get_actions():
		for event in InputMap.action_get_events(action):
			if event is InputEventJoypadButton or event is InputEventJoypadMotion:InputMap.action_erase_event(action,event)
		Input.action_release(action)
	var m=g.match_play
	m.enabled=true
	m.fresh_game()
	m.reset(g,false)
	g.player.position=Vector3(0,0,-1.25)
	m.bots[2].position=Vector3(0,0,-2.65)
	m.remember_drive(0.)
	g.velocity=Vector3.FORWARD*3.
	m.attack(g,Vector3.FORWARD,.016)
	check(m.help_id>=3,"helper rotates on repeated drive")
	# Commit both weak-side defenders to the paint to leave a clean outlet.
	m.bots[3].position=Vector3(-.68,0,-3.7)
	m.bots[4].position=Vector3(.68,0,-3.7)
	g.start_layup("Scoop",true)
	Input.action_press("team_pass")
	g._physics_process(1./60.)
	Input.action_release("team_pass")
	check(m.phase==m.Phase.PASS and g.finish.kind=="","pass during gather")
	await process_frame
	await process_frame
	for tick in 65:
		if m.phase!=m.Phase.PASS:break
		g._physics_process(1./60.)
	check(m.phase==m.Phase.ATTACK and m.catch_age<.1,"catch")
	check(m.help_id<0 and m.remaining<14.,"preserve clock")
	g.reset()
	m.reset(g,false)
	g.player.position=Vector3(0,0,4.)
	m.receiver=0
	m.phase=m.Phase.PASS
	m.duration=.5
	m.timer=.5
	m.pass_step(g,1./60.)
	var passer=m.bots[0]
	var before=passer.position.distance_to(m.FLOOR)
	for i in 18:m.support(g,1./60.,true)
	check(m.return_cut==0 and passer.position.distance_to(m.FLOOR)<before-.4,"give and go")
	for pressure in [0.,1.]:
		g.reset()
		m.reset(g,false)
		g.player.position=Vector3(0.,0.,-1.)
		g.start_layup("Scoop",true)
		g.charge=g.ideal
		m.contest=pressure
		m.paint_pressure=pressure
		g.release()
		check((g.feedback=="Smothered")==bool(pressure),"pressure affects auto layups")
	m.reset(g,true)
	m.bots[2].position=Vector3(0,0,4.1)
	g.player.position=Vector3(0,0,-3.)
	m.read_floor(g)
	check(not m.drive and m.move_kind=="","open two")
	m.score=Vector2i(9,8)
	m.value=2
	m.assisted=true
	m.points(g,false)
	g.display()
	check(m.phase==m.Phase.FINAL and m.box_score[0].x==1 and m.box_score[1].x==1,"match stats")
	if DisplayServer.get_name()!="headless":
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png("res://development/screenshots/recap.png")
	m.fresh_game()
	m.reset(g,false)
	g.display()
	check(m.score==Vector2i.ZERO and m.lane_reads[1]==0. and m.box_score[0].x==0 and g.hud.final_stats.is_empty(),"rematch")
	print("Challenge errors ",errors)
	quit(1 if errors else 0)
