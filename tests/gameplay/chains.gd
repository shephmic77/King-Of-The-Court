extends SceneTree
var g
var failures = 0
func _initialize():
	await process_frame
	g = load("res://scenes/prototype/court.tscn").instantiate()
	root.add_child(g)
	if await run()!=true:
		failures+=1
	print("Chain failures: ",failures)
	quit(1 if failures else 0)

func ticks(n):
	for i in n:
		await physics_frame

func run():
	for action in ["cross","hesitate"]:
		g.reset()
		g.player.position = Vector3(0,0,.15)
		g.player.rotation.y = PI
		Input.action_press("forward")
		Input.action_press(action)
		await ticks(2)
		Input.action_release(action)
		await ticks(29)
		Input.action_press("dunk")
		await ticks(5)
		Input.action_release("dunk")
		Input.action_release("forward")
		print(action," into ",g.finish.kind)
		if g.finish.kind!=("Eurostep" if action=="cross" else "Wrong foot"):
			failures+=1
		await ticks(110)
	g.reset()
	g.state = g.State.LOOSE
	g.age = 2.
	g.ball.position = g.player.position+Vector3.UP*.86
	g.motion = Vector3.DOWN
	Input.action_press("shoot")
	await ticks(6)
	if g.state!=g.State.GATHER or g.hand!=1:
		failures+=1
	Input.action_release("shoot")
	return true
