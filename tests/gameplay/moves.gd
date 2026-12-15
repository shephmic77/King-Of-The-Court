extends SceneTree
var game
var failures = 0
var rendering = false
var sheet = Image.create(1200,640,false,Image.FORMAT_RGB8)
func _initialize():
	await process_frame
	game = load("res://scenes/prototype/court.tscn").instantiate()
	root.add_child(game)
	game.set_physics_process(false)
	# This pose capture drives the simulation directly. Ignore live device events.
	for action in InputMap.get_actions():
		if not action.begins_with("ui_"):
			InputMap.action_erase_events(action)
			Input.action_release(action)
	rendering = DisplayServer.get_name()!="headless"
	if await exercise()!=true:
		failures += 1
	if rendering:
		sheet.save_png("res://development/screenshots/moves.png")
	print("Move failures: ",failures)
	quit(1 if failures else 0)

func check(ok,label):
	if not ok:
		failures += 1
		push_error(label)

func snap(i):
	if not rendering:
		return
	await RenderingServer.frame_post_draw
	var img = root.get_texture().get_image()
	img.convert(Image.FORMAT_RGB8)
	var pt = game.art.camera.unproject_position(game.player.position+Vector3.UP*1.15)
	var src = Rect2(clampi(int(pt.x)-150,0,980),clampi(int(pt.y)-160,0,480),300,320)
	sheet.blit_rect(img,src,Vector2i(i%4*300,i/4*320))

func exercise():
	for action in ["cross","wrap","hesitate","dunk"]:
		check(InputMap.has_action(action),action)
	game.reset()
	for i in 60:
		game._physics_process(1./60)
	await snap(0)
	game.begin("cross")
	game.queued = "wrap"
	for i in 52:
		game._physics_process(1./60)
		if i==9:
			await snap(1)
		if i==21:
			check(game.hand==-1 and game.trick=="wrap","chain")
			await snap(2)
		if i==35:
			await snap(3)
	check(game.hand==1 and game.trick=="","wrap completion")
	game.begin("hesitate")
	for i in 32:
		game._physics_process(1./60)
	check(game.hand==1 and game.trick=="","hesitation")
	for x in [0.,.6,-.6]:
		game.reset()
		game.player.position = Vector3(x,0,-2.96)
		game.player.rotation.y = PI
		game.animate_player(0)
		var n = game.makes
		game.start_dunk()
		check(game.dunk>=0,"dunk started inside semicircle")
		for i in 65:
			game._physics_process(1./60)
			if x==.6 and i in [6,20,29,36]:
				await snap(4+[6,20,29,36].find(i))
		check(game.makes==n+1 and game.dunk<0 and game.player.position.y==0,"dunk "+str(x))
	game.start_dunk()
	game.reset()
	check(game.dunk<0 and game.trick=="" and not game.eligible,"cancel")
	return true
