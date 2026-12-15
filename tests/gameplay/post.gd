extends SceneTree
var g
var fails = 0
var checks = 0
var render = false
var sheet = Image.create(1200,320,false,Image.FORMAT_RGB8)

func _initialize():
	await process_frame
	g = load("res://scenes/prototype/court.tscn").instantiate()
	root.add_child(g)
	render = DisplayServer.get_name()!="headless"
	if await run()!=true:
		fails+=1
	if render:
		sheet.save_png("res://development/screenshots/post.png")
	print("Post play: ",checks," checks, ",fails," failures")
	quit(1 if fails else 0)

func snap(i):
	if not render:
		return
	await RenderingServer.frame_post_draw
	var img = root.get_texture().get_image()
	img.convert(Image.FORMAT_RGB8)
	var pt = g.art.camera.unproject_position(g.player.position+Vector3.UP*1.15)
	sheet.blit_rect(img,Rect2(int(pt.x)-150,clampi(int(pt.y)-160,0,480),300,320),Vector2i(i*300,0))

func check(ok,msg):
	checks+=1
	if not ok:
		fails+=1
		push_error(msg)

func ticks(n):
	for i in n:
		await physics_frame

func press(action,n=2):
	Input.action_press(action)
	await ticks(n)
	Input.action_release(action)
	await ticks(2)

func start(x,z):
	g.reset()
	g.player.position = Vector3(x,0,z)
	await press("post")
	await ticks(15)
	check(g.posting and g.player.basis.z.dot((g.player.position-Vector3(0,0,-4.25)).normalized())>.85,"back faces hoop")

func finish(style):
	var before = g.makes
	await press("shoot",39)
	check(g.style==style,style+" got "+g.style)
	await ticks(105)
	check(g.makes==before+1,style+" score")

func run():
	check(InputMap.action_get_events("hold_post").any(func(e):return e is InputEventJoypadMotion and e.axis==JOY_AXIS_TRIGGER_LEFT),"LT")
	check(InputMap.action_get_events("post").any(func(e):return e is InputEventKey and e.physical_keycode==KEY_P),"keyboard")
	await start(0,0)
	var d = g.distance()
	await press("forward",30)
	check(g.distance()<d-.6 and g.posting,"backdown")
	await snap(0)
	await press("hesitate")
	await ticks(25)
	check(g.posting and g.post_action=="","shimmy")
	await press("shoot")
	check(g.post_fake>0 and g.posting,"pump")
	await finish("Up and under")
	for side in [-1,1]:
		await start(side*1.4,-1.9)
		await press("left" if side<0 else "right",5)
		check(g.post_side==side,"side")
		var score = g.makes
		Input.action_press("shoot")
		await ticks(33)
		if side==1:
			await snap(1)
		await ticks(6)
		Input.action_release("shoot")
		await ticks(105)
		check(g.style=="Jump hook" and g.makes==score+1,"hook "+str(side))
	await start(0,1)
	await finish("Turnaround")
	await start(0,-2)
	Input.action_press("back")
	await finish("Fadeaway")
	Input.action_release("back")
	await start(0,-1.6)
	await press("cross")
	await ticks(7)
	await snap(2)
	check(g.art.legs[1][2].global_position.distance_to(g.pivot_anchor+Vector3.UP*.115)<.02,"planted pivot foot")
	Input.action_press("shoot")
	await ticks(54)
	Input.action_release("shoot")
	await ticks(110)
	check(g.style=="Turnaround" and g.state!=g.State.DRIBBLE,"pivot shot")
	await start(0,-1.8)
	d = g.distance()
	await press("wrap")
	await ticks(14)
	await snap(3)
	await ticks(15)
	check(not g.posting and g.distance()<d-.5,"drop step")
	await start(0,-2.3)
	var made = g.makes
	await press("wrap")
	await press("dunk")
	await ticks(135)
	check(g.makes==made+1 and g.style=="Driving layup" and g.dunk<0,"drop step layup")
	await start(0,-2)
	await press("post")
	check(not g.posting,"toggle out")
	await press("post")
	await press("reset")
	check(not g.posting and g.post_action=="" and g.post_fake==0,"reset")
	return true
