extends SceneTree
var game
var fails = 0
var checks = 0

func _initialize():
	await process_frame
	game = load("res://scenes/prototype/court.tscn").instantiate()
	game.advanced_pad = true
	root.add_child(game)
	if await run()!=true:
		fails+=1
	print("Controller: ",checks," checks, ",fails," failures")
	quit(1 if fails else 0)

func check(valid,label):
	checks+=1
	if not valid:
		fails+=1
		push_error(label)

func ticks(n):
	for i in n:
		await physics_frame

func axis(id,value):
	var e = InputEventJoypadMotion.new()
	e.device = 3
	e.axis = id
	e.axis_value = value
	Input.parse_input_event(e)

func button(id,down):
	var e = InputEventJoypadButton.new()
	e.device = 3
	e.button_index = id
	e.pressed = down
	Input.parse_input_event(e)

func tap(id):
	button(id,true)
	await ticks(2)
	button(id,false)
	await ticks(2)

func run():
	axis(JOY_AXIS_LEFT_X,.12)
	await ticks(4)
	check(game.velocity.length()==0,"stick drift")
	axis(JOY_AXIS_LEFT_X,.55)
	await ticks(12)
	check(game.velocity.x>1 and game.velocity.x<3.5,"analog speed")
	check(game.controls.using_pad and "Sprint" in game.info.text,"prompts")
	axis(JOY_AXIS_LEFT_X,1.)
	axis(JOY_AXIS_TRIGGER_RIGHT,1.)
	await ticks(14)
	check(game.velocity.x>7,"sprint")
	axis(JOY_AXIS_TRIGGER_RIGHT,0.)
	button(JOY_BUTTON_LEFT_STICK,true)
	await ticks(14)
	check(game.player.basis.z.z<-.5 and game.velocity.x>3,"face up")
	axis(JOY_AXIS_LEFT_X,0.)
	button(JOY_BUTTON_LEFT_STICK,false)
	await tap(JOY_BUTTON_BACK)
	axis(JOY_AXIS_TRIGGER_LEFT,1.)
	await ticks(14)
	check(game.posting,"post hold")
	await tap(JOY_BUTTON_LEFT_SHOULDER)
	axis(JOY_AXIS_TRIGGER_LEFT,0.)
	await ticks(27)
	check(not game.posting,"release during shimmy")
	axis(JOY_AXIS_TRIGGER_LEFT,1.)
	await ticks(5)
	axis(JOY_AXIS_TRIGGER_LEFT,0.)
	await ticks(5)
	check(not game.posting and game.player.basis.z.z<0,"release to face up")
	await tap(JOY_BUTTON_BACK)
	check(game.player.position==game.START,"reset")
	for pair in [[JOY_BUTTON_A,"cross"],[JOY_BUTTON_B,"wrap"],[JOY_BUTTON_LEFT_SHOULDER,"hesitate"],[JOY_BUTTON_RIGHT_SHOULDER,"stepback"]]:
		await tap(pair[0])
		check(game.trick==pair[1],pair[1])
		await ticks(32)
	check(game.distance()>8.5,"retreat")
	await tap(JOY_BUTTON_BACK)
	axis(JOY_AXIS_RIGHT_X,1.)
	await ticks(4)
	check(game.trick=="cross","stick cross")
	await ticks(30)
	check(game.trick=="","single flick")
	axis(JOY_AXIS_RIGHT_X,0.)
	await ticks(3)
	axis(JOY_AXIS_RIGHT_X,.72)
	axis(JOY_AXIS_RIGHT_Y,.72)
	await ticks(4)
	check(game.trick=="wrap","stick wrap")
	axis(JOY_AXIS_RIGHT_X,0.)
	axis(JOY_AXIS_RIGHT_Y,0.)
	await ticks(3)
	axis(JOY_AXIS_RIGHT_Y,-1.)
	await ticks(3)
	check(game.queued=="hesitate","queued hesi")
	axis(JOY_AXIS_RIGHT_Y,0.)
	await tap(JOY_BUTTON_BACK)
	await tap(JOY_BUTTON_START)
	check(game.paused,"pause")
	await tap(JOY_BUTTON_START)
	check(not game.paused,"resume")
	await tap(JOY_BUTTON_X)
	check(game.fake>0 and game.attempts==0,"pump fake")
	button(JOY_BUTTON_X,true)
	await ticks(39)
	button(JOY_BUTTON_X,false)
	await ticks(110)
	check(game.makes==1,"timed jumper")
	await tap(JOY_BUTTON_BACK)
	axis(JOY_AXIS_LEFT_Y,-1.)
	axis(JOY_AXIS_TRIGGER_RIGHT,1.)
	await ticks(40)
	await tap(JOY_BUTTON_X)
	check(game.dunk<0 and game.style=="Driving layup","sprinting shoot stays a layup")
	await ticks(110)
	check(game.makes==2 and game.attempts==2,"sprinting layup scores")
	axis(JOY_AXIS_TRIGGER_RIGHT,0.)
	axis(JOY_AXIS_LEFT_Y,0.)
	await tap(JOY_BUTTON_BACK)
	axis(JOY_AXIS_RIGHT_Y,1.)
	await ticks(4)
	axis(JOY_AXIS_RIGHT_Y,0.)
	await ticks(3)
	check(game.trick=="stepback" and game.attempts==2,"down flick")
	await tap(JOY_BUTTON_BACK)
	axis(JOY_AXIS_RIGHT_Y,1.)
	await ticks(47)
	check(game.state==game.State.GATHER and game.trick=="","stick gather")
	axis(JOY_AXIS_RIGHT_Y,0.)
	await ticks(105)
	check(game.makes==3 and game.attempts==3,"stick shot")
	await tap(JOY_BUTTON_BACK)
	axis(JOY_AXIS_TRIGGER_RIGHT,1.)
	button(JOY_BUTTON_X,true)
	await ticks(15)
	check(game.dunk<0 and game.state==game.State.GATHER,"out of range normal shot")
	button(JOY_BUTTON_X,false)
	axis(JOY_AXIS_TRIGGER_RIGHT,0.)
	await tap(JOY_BUTTON_BACK)
	game.player.position = Vector3(0,0,-3.1)
	axis(JOY_AXIS_TRIGGER_LEFT,1.)
	await ticks(4)
	axis(JOY_AXIS_TRIGGER_RIGHT,1.)
	await tap(JOY_BUTTON_X)
	check(game.dunk<0 and game.finish.kind=="Under rim","standing dunk becomes protected finish")
	return true
