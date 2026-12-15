extends SceneTree
var game
func _initialize():
	await process_frame
	game = load("res://scenes/prototype/court.tscn").instantiate()
	root.add_child(game)
	var ok = await play()
	print("Input sequence passed = ",ok)
	quit(0 if ok==true else 1)

func play():
	Input.action_press("forward")
	Input.action_press("sprint")
	for i in 22:
		await physics_frame
	if game.velocity.length() < 7:
		return false
	Input.action_release("forward")
	Input.action_release("sprint")
	Input.action_press("shoot")
	for i in 39:
		await physics_frame
	if not game.meter.visible:
		return false
	Input.action_release("shoot")
	for i in 110:
		await physics_frame
	if game.makes!=1 or game.attempts!=1:
		return false
	Input.action_press("reset")
	await physics_frame
	await physics_frame
	Input.action_release("reset")
	return game.player.position==game.START and game.state==0
