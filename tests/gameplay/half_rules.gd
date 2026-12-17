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
	m=g.match_play
	start()
	verify(not m.outside(Vector3(7.85,0,-4.25)) and m.outside(Vector3(0,0,3.7)),"painted arc")
	for i in 60:g._physics_process(1./60.)
	verify(absf(m.remaining-11.)<.001,"real seconds")
	m.remaining=.01
	g._physics_process(.02)
	verify(m.phase==m.Phase.CHECK and m.next_red,"clock")
	start()
	g.player.position=Vector3(0,0,-1.)
	m.paint_time=2.99
	g._physics_process(.02)
	verify(m.phase==m.Phase.CHECK and m.next_red,"paint")
	start()
	g.player.position.x=8.86
	g._physics_process(.02)
	verify(m.phase==m.Phase.CHECK,"sideline")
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
	m.timer=.85
	m.jump=.3
	g.player.position=m.FLOOR
	g._physics_process(.02)
	verify(m.phase==m.Phase.CHECK and m.score.y==1,"goaltending")
	for red in [true,false]:
		start(red)
		g.ball.position=g.player.position+Vector3.UP*2.5
		m.loose(g,red,Vector3.DOWN,"Miss")
		m.timer=.25
		m.jump=.31
		g._physics_process(.02)
		verify(m.phase==m.Phase.ATTACK and m.clear_needed==red,"board and clear")
	start()
	m.screen=0
	m.screen_goal=m.bots[2].position
	m.bots[0].position=m.screen_goal
	m.screen_time=1.
	g._physics_process(.02)
	verify(m.pick_delay>0.,"pick contact")
	start()
	for i in 240:g._physics_process(1./60.)
	verify(m.phase==m.Phase.DEFEND,"unguarded dribble stripped")
	start()
	m.score.x=9
	g.player.position.z=4.
	g._physics_process(.02)
	g.makes+=1
	g._physics_process(.02)
	verify(m.phase==m.Phase.FINAL and m.score.x==11,"game winner")
	print("Half court failures ",errors)
	quit(errors)
