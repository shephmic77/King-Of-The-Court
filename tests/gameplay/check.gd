extends SceneTree
var game
var failures = 0
var checks = 0
func check(ok,label):
	checks += 1
	if not ok:
		failures += 1
		push_error(label)

func _initialize():
	await process_frame
	game = load("res://scenes/prototype/court.tscn").instantiate()
	root.add_child(game)
	if run()!=true:
		failures += 1
	print(checks," checks, ",failures," failures")
	quit(1 if failures else 0)

func run():
	for action in ["left","right","forward","back","shoot","sprint","pause","reset"]:
		check(InputMap.has_action(action),action)
	check(InputMap.action_get_events("sprint")[0].physical_keycode==KEY_SHIFT,"shift key")
	for i in 180:
		game.move(Vector3.RIGHT,true,1./60)
	check(game.player.position.x==float(Vector3(7.15,0,0).x),"boundary")
	for i in 30:
		game.move(Vector3.LEFT,false,1./60)
	check(game.velocity.x<0,"reverse")
	for i in 20:
		game.move(Vector3.ZERO,false,1./60)
	check(game.velocity.length()==0,"brake")
	game.reset()
	var h = game.ball.position.y
	game.animate_player(.25)
	check(game.ball.position.y<h,"dribble")
	for pos in [game.START, Vector3(6,0,4),Vector3(-4,0,-1),Vector3(0,0,-3),Vector3(0,0,-4.25),Vector3(7,0,-5)]:
		game.reset()
		game.player.position = pos
		game.move(Vector3.LEFT,false,.02)
		var before = game.makes
		game.charge = game.ideal
		game.release()
		for i in 650:
			if game.state>=2:
				game.advance_ball(1./240)
		check(game.makes==before+1,"one goal at "+str(pos))
	game.reset()
	var total = game.makes
	game.release()
	for i in 600:
		game.advance_ball(1./240)
	check(game.makes==total,"early miss")
	game.ball.position = game.player.position+Vector3.UP*.6
	game.motion = Vector3.DOWN
	game.advance_ball(.004)
	check(game.state==0,"recovery")
	game.release()
	game.reset()
	check(game.state==0 and game.player.position==game.START and not game.eligible,"reset mid flight")
	game.ball.position = Vector3(0,.19,0)
	game.motion = Vector3.DOWN*4
	game.advance_ball(.004)
	check(game.motion.y>0,"floor")
	game.ball.position = Vector3(0,3.5,-4.76)
	game.motion = Vector3.FORWARD*5
	game.advance_ball(.004)
	check(game.motion.z>0,"board")
	game.ball.position = game.RIM+Vector3(.39,.23,0)
	game.motion = Vector3.DOWN*5
	game.advance_ball(.004)
	check(game.motion.y>0,"rim")
	game.eligible = true
	game.ball.position = game.RIM-Vector3.UP*.01
	game.motion = Vector3.UP*5
	game.advance_ball(.004)
	check(game.makes==total,"upward crossing")
	return true
