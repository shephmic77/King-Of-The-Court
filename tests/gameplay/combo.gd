extends SceneTree
func _initialize():
	await process_frame
	var game = load("res://scenes/prototype/court.tscn").instantiate()
	root.add_child(game)
	var ok = await play(game)
	print("Combo and sprint layup passed = ",ok)
	quit(0 if ok==true else 1)

func tap(action):
	var key = InputEventKey.new()
	key.physical_keycode = InputMap.action_get_events(action)[0].physical_keycode
	key.pressed = true
	Input.parse_input_event(key)
	await physics_frame
	await physics_frame
	key = key.duplicate()
	key.pressed = false
	Input.parse_input_event(key)
	await physics_frame

func play(g):
	await tap("cross")
	if g.trick!="cross":
		return false
	await tap("wrap")
	for i in 53:
		await physics_frame
	if g.hand!=1 or g.trick!="":
		return false
	await tap("hesitate")
	if g.trick!="hesitate":
		return false
	await tap("reset")
	Input.action_press("forward")
	Input.action_press("sprint")
	for i in 40:
		await physics_frame
	await tap("dunk")
	if g.dunk>=0 or g.style!="Driving layup":
		return false
	for i in 15:
		await physics_frame
	Input.action_release("forward")
	Input.action_release("sprint")
	for i in 105:
		await physics_frame
	return g.makes==1 and g.attempts==1 and g.dunk<0
