extends SceneTree
var g
var m
var errors=0
func verify(ok,label):
	if not ok:
		print("FAIL ",label)
		errors+=1

func start(red=false):
	g.reset()
	m.reset(g,red)

func _initialize():
	await process_frame
	change_scene_to_file("res://scenes/prototype/river.tscn")
	await scene_changed
	g=current_scene
	g.set_physics_process(false)
	physics_interpolation=false
	m=g.match_play
	start()
	verify(not m.outside(Vector3(7.85,0,-4.25)) and m.outside(Vector3(0,0,3.7)),"painted arc")
	for i in 60:g._physics_process(1./60.)
	verify(absf(m.remaining-13.)<.001,"real seconds")
	m.remaining=.01
	g._physics_process(.02)
	verify(m.phase==m.Phase.CHECK and m.next_red,"clock")
	start()
	g.player.position=Vector3(0,0,-1.)
	m.swipe_cooldown=10.
	for i in 200:g._physics_process(1./60.)
	verify(m.phase==m.Phase.ATTACK,"paint allowed")
	start()
	g.player.position.x=8.86
	g._physics_process(.02)
	verify(m.phase==m.Phase.ATTACK and g.player.position.x<8.86,"sideline")
	var push=m.edge_push(Vector3(8.6,0,0),Vector3(6.,0,3.),.016)
	verify(push.x<0. and push.z==3.,"preserves lateral movement")
	start()
	m.clear_needed=true
	g.state=g.State.GATHER
	g._physics_process(.02)
	verify(m.phase==m.Phase.CHECK,"uncleared shot")
	start()
	m.clear_needed=true
	g.player.position.z=4.
	g._physics_process(.02)
	verify(not m.clear_needed and m.value==2,"clear")
	start(true)
	m.swung=true
	m.timer=2.18
	m.jump=.33
	g.player.position=m.bots[2].position+Vector3.FORWARD*1.55
	g._physics_process(.02)
	verify(m.phase==m.Phase.BOARD and g.feedback=="Swat!","timed block")
	start(true)
	m.phase=m.Phase.SHOT
	m.source=g.RIM
	m.destination=g.RIM
	m.timer=.862
	m.jump=.3
	g.player.position=m.FLOOR
	g._physics_process(.02)
	verify(m.phase==m.Phase.BOARD and m.score.y==0,"late block")
	for red in [true,false]:
		start(red)
		g.ball.position=g.player.position+Vector3.UP*2.5
		m.rim_hit=true
		m.loose(g,red,Vector3.DOWN,"Miss")
		m.timer=.25
		m.jump=.31
		g._physics_process(.02)
		verify(m.phase==m.Phase.ATTACK and m.clear_needed==red,"board and clear")
		verify(m.remaining==(14. if red else 10.),"rebound clock")
		if red and DisplayServer.get_name()!="headless":
			await process_frame
			await RenderingServer.frame_post_draw
			root.get_texture().get_image().save_png("res://development/screenshots/three_clear.png")
	start(true)
	g.ball.position=g.player.position+Vector3.UP
	m.loose(g,true,Vector3.DOWN,"Airball")
	m.timer=.25
	g._physics_process(.02)
	verify(m.phase==m.Phase.ATTACK and not m.clear_needed,"airball no clear")
	start()
	g.ball.position=Vector3(9.5,1.,0.)
	m.loose(g,false,Vector3.RIGHT*4.,"Miss")
	g._physics_process(.02)
	verify(m.phase==m.Phase.BOARD and m.loose_velocity.x<0.,"wall bounce")
	start()
	m.screen=0
	m.screen_goal=m.bots[2].position
	m.bots[0].position=m.screen_goal
	m.screen_time=1.
	g._physics_process(.02)
	verify(m.pick_delay>0.,"pick contact")
	start()
	m.steal_windup=.01
	m.bots[2].position=g.player.position+Vector3.FORWARD*1.35
	g.ball.position=g.player.position+Vector3(.7,1.2,0.)
	g._physics_process(.02)
	verify(m.phase==m.Phase.ATTACK and m.pace(2)<.25,"bot whiff")
	start(true)
	m.swung=true
	m.timer=2.18
	m.jump=.5
	g.player.position=m.bots[2].position+Vector3.FORWARD*1.45
	g._physics_process(.02)
	verify(m.phase==m.Phase.SHOT and not m.shot_good,"early jump contests only")
	start(true)
	m.swung=true
	m.timer=2.18
	g.player.position=Vector3(6,0,1)
	m.bots[0].position=m.bots[2].position+Vector3.FORWARD*1.4
	g._physics_process(.02)
	verify(m.phase==m.Phase.SHOT and not m.shot_good,"ally contests shot")
	start()
	m.heat[5]=.6
	m.energy[5]=.2
	m.exchange(g,0)
	verify(m.heat[0]==.6 and m.energy[0]==.2,"individual form")
	m.fresh_game()
	start()
	m.score.x=9
	g.player.position.z=4.
	g._physics_process(.02)
	g.makes+=1
	g._physics_process(.02)
	verify(m.phase==m.Phase.FINAL and m.score.x==11,"game winner")
	print("Half court failures ",errors)
	quit(errors)
