extends SceneTree
var g
var failures = 0
func _initialize():
	await process_frame
	g = load("res://scenes/prototype/court.tscn").instantiate()
	root.add_child(g)
	g.set_physics_process(false)
	if run()!=true:
		failures+=1
	print("Difficulty failures: ",failures)
	quit(1 if failures else 0)

func sweep(distance,speed):
	var before = g.makes
	for frame in range(30,49):
		g.reset()
		g.player.position.z = g.RIM.z+distance
		g.velocity = Vector3.RIGHT*speed
		g.choose_shot(g.velocity.normalized())
		g.state = g.State.GATHER
		var width = g.timing_window()
		for i in frame:
			g.shot_step(1./60)
			g.charge+=1./60
		if g.timing_window()!=width:
			failures+=1
		var made = g.makes
		g.release()
		for i in 480:
			g.advance_ball(1./240)
			if g.state!=g.State.FLIGHT:
				break
		if frame==39 and g.makes!=made+1:
			failures+=1
	print("Range ",distance," speed ",speed," green +/- ms ",round(g.timing_window()*1000)," makes ",g.makes-before,"/19")
	return g.makes-before

func run():
	var mid = sweep(4.,0.)
	var deep = sweep(9.,0.)
	var moving = sweep(4.,5.)
	var sprint = sweep(9.,7.6)
	return mid>deep and mid>moving and deep>sprint and moving>sprint
