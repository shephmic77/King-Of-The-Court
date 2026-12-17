extends SceneTree
var g
var fail=0
func check(ok,label):
	if not ok:
		fail+=1
		print("FAILED ",label)
func advance(n):
	for i in n:g._physics_process(1./60.)
func tap(action):
	Input.action_press(action)
	advance(1)
	Input.action_release(action)
	await process_frame
	await process_frame
func capture(label):
	if DisplayServer.get_name()=="headless":return
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("res://development/screenshots/three_"+label+".png")
func _initialize():
	await process_frame
	change_scene_to_file("res://scenes/prototype/river.tscn")
	await scene_changed
	g=current_scene
	g.set_physics_process(false)
	physics_interpolation=false
	var m=g.match_play
	check(m.enabled and m.bots.size()==5,"starting roster")
	if not m.enabled:
		m.enabled=true
		m.reset(g,false)
	advance(45)
	check(absf(g.clock-45.*.85/60.)<.001,"85 percent court speed")
	await capture("attack")
	for body in m.bots:
		check(body.visible and body.get_child(0).texture!=null,"visible chimp")
	await tap("call_screen")
	check(m.screen>=0,"call screen")
	advance(30)
	Input.action_press("right")
	await tap("target_pass")
	Input.action_release("right")
	check(m.phase==m.Phase.PASS,"pass")
	advance(10)
	await capture("pass")
	advance(55)
	check(m.phase==m.Phase.ATTACK and g.player.position.x>1.,"catch")
	g.player.position=Vector3(0,0,-3.25)
	g.start_dunk()
	advance(105)
	check(m.score.x==1,"score")
	advance(45)
	check(m.phase==m.Phase.DEFEND,"change ends")
	await capture("defense")
	await tap("team_pass")
	advance(35)
	# Isolate an open shot. A live switch can now lead to a stop or another board.
	m.swung=true
	m.timer=m.shoots_at
	g.player.position=Vector3(-6,0,4)
	m.bots[0].position=Vector3(6,0,4)
	m.bots[1].position=Vector3(-4,0,4)
	m.bots[m.carrier].position=Vector3(0,0,-1)
	m.bots[m.carrier].set_meta("speed",Vector3.ZERO)
	advance(1)
	check(m.phase==m.Phase.SHOT and m.shot_good,"uncontested short shot")
	advance(140)
	check(m.phase==m.Phase.ATTACK and m.score.y==1,"return possession")
	g.reset()
	m.reset(g,true)
	g.player.position=m.bots[2].position+Vector3.FORWARD*1.29
	g.ball.position=m.bots[2].position+Vector3(.6,1.35,0.)
	await tap("shoot")
	check(m.phase==m.Phase.DEFEND and m.pace(5)<.25,"failed steal recovery")
	advance(72)
	g.reset()
	m.reset(g,true)
	g.player.position=m.bots[2].position+Vector3.FORWARD*1.29
	g.ball.position=m.bots[2].position+Vector3(0.,.6,-.56)
	await tap("shoot")
	check(m.phase==m.Phase.ATTACK and not m.clear_needed,"steal without clear")
	advance(52)
	check(m.phase==m.Phase.ATTACK,"steal recovery")
	await tap("team_mode")
	check(not m.enabled and not m.bots[0].visible,"solo")
	await tap("team_mode")
	check(m.enabled and m.bots[0].visible,"return")
	print("Scrimmage failures ",fail)
	quit(1 if fail else 0)
