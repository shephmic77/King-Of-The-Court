extends "res://tests/gameplay/handles.gd"

# Keep the replay independent of physical gamepad events during rendering.
func axis(id,value):
	var event = InputEventJoypadMotion.new()
	event.device = 7
	event.axis = id
	event.axis_value = value
	Input.parse_input_event(event)
	Input.flush_buffered_events()

func defense(button,key,hz):
	if hz==60:
		var event = InputEventKey.new()
		event.keycode = key
		event.pressed = true
		g._input(event)
	else:
		var event = InputEventJoypadButton.new()
		event.button_index = button
		event.pressed = true
		g._input(event)

func preview(index):
	g.reset()
	for layer in g.get_children():
		if layer is CanvasLayer: layer.visible=false
	var camera = Camera3D.new()
	root.add_child(camera)
	camera.current = true
	for i in 2:
		var target = g.player.position+Vector3.UP*.97
		camera.position = target+Vector3(1.35 if i==0 else -4.5,.33,4.8 if i==0 else -2.3)
		camera.fov = 34.
		camera.look_at(target)
		await RenderingServer.frame_post_draw
		var frame = root.get_texture().get_image().get_region(Rect2i(320,0,640,800))
		frame.convert(Image.FORMAT_RGB8)
		frame.resize(400,500)
		sheet.blit_rect(frame,Rect2i(0,0,400,500),Vector2i(index*400,i*500))
	g.art.camera.current = true
	camera.queue_free()

func _initialize():
	await process_frame
	g=load("res://scenes/prototype/court.tscn").instantiate()
	g.advanced_pad = true
	root.add_child(g)
	for action in g.controls.AXES:
		var event = InputEventJoypadMotion.new()
		event.device = 7
		event.axis = g.controls.AXES[action][0]
		event.axis_value = g.controls.AXES[action][1]
		InputMap.action_erase_events(action)
		InputMap.action_add_event(action,event)
	g.set_physics_process(false)
	live=DisplayServer.get_name()!="headless"
	sheet = Image.create(1200,1000,false,Image.FORMAT_RGB8)
	for index in 3:
		var key = InputEventKey.new()
		key.keycode = KEY_1+index
		key.pressed = true
		g._input(key)
		check(g.athlete==index,"keyboard selection")
		if live: await preview(index)
		if not index: continue
		for hz in [60,120]:
			dt=1./hz
			for side in [-1,1]:
				g.reset()
				g.player.position=Vector3(side*.42,0,-1.35 if index==1 else -2.41)
				g.player.rotation.y=PI
				g.animate_player(0.)
				tick(2)
				var before=g.makes
				axis(JOY_AXIS_LEFT_Y,-1.)
				axis(JOY_AXIS_TRIGGER_RIGHT,1.)
				g.velocity=Vector3.FORWARD*g.sprint_speed
				axis(JOY_AXIS_RIGHT_Y,1.)
				tick(roundi(.17*hz))
				check(g.dunk>=0 and g.dunk_kind==("Tomahawk" if index==1 else "Power slam"),"signature "+g.dunk_kind)
				axis(JOY_AXIS_RIGHT_Y,0.)
				axis(JOY_AXIS_LEFT_Y,0.)
				axis(JOY_AXIS_TRIGGER_RIGHT,0.)
				tick(hz*2)
				check(g.makes==before+1,"made dunk")
			g.reset()
			g.player.position = Vector3(1.,0,-1.6)
			g.player.rotation.y = PI
			g.animate_player(0.)
			var layups = g.makes
			g.start_layup("Eurostep",true)
			tick(2*hz)
			check(g.makes==layups+1,"Euro make "+str(index))
			for kind in ["Two hands","Right hand","Clutch dunk","Windmill"]:
				g.reset()
				g.player.position = Vector3(.56,0,-2.6)
				g.player.rotation.y = PI
				g.animate_player(0.)
				var score = g.makes
				g.start_dunk(kind)
				tick(2*hz)
				check(g.makes==score+1,kind+" "+str(index))
			if index==2:
				g.reset()
				var before=g.boards
				defense(JOY_BUTTON_DPAD_UP,KEY_J,roundi(1./dt))
				tick(roundi(.19*hz))
				axis(JOY_AXIS_LEFT_X,g.board_side)
				tick(roundi(.21*hz))
				axis(JOY_AXIS_LEFT_X,0.)
				defense(JOY_BUTTON_DPAD_UP,KEY_J,roundi(1./dt))
				tick(hz)
				check(g.boards==before+1 and g.state==g.State.DRIBBLE,"rebound "+str(hz))
				before = g.blocks
				defense(JOY_BUTTON_DPAD_DOWN,KEY_K,roundi(1./dt))
				tick(roundi(.11*hz))
				defense(JOY_BUTTON_DPAD_DOWN,KEY_K,roundi(1./dt))
				tick(hz)
				check(g.blocks==before+1,"rim protection "+str(hz))
				g.reset()
				defense(JOY_BUTTON_DPAD_DOWN,KEY_K,roundi(1./dt))
				tick(hz)
				check(g.blocks==before+1,"no automatic block")
				g.reset()
				defense(JOY_BUTTON_DPAD_UP,KEY_J,roundi(1./dt))
				tick(hz)
				check(g.boards==2 if hz==120 else g.boards==1,"no automatic rebound")
	if live:
		sheet.save_png("res://development/screenshots/roster.png")
		sheet = Image.create(1200,1200,false,Image.FORMAT_RGB8)
		dt = 1./60.
		for row in 4:
			g.select_athlete(1 if row==0 else 2)
			g.reset()
			if row<2:
				g.player.position = Vector3(.22,0,-2.5)
				g.player.rotation.y = PI
				g.animate_player(0.)
				g.start_dunk()
			elif row==2:
				defense(JOY_BUTTON_DPAD_UP,KEY_J,roundi(1./dt))
				tick(11)
				axis(JOY_AXIS_LEFT_X,g.board_side)
				tick(13)
				axis(JOY_AXIS_LEFT_X,0.)
				defense(JOY_BUTTON_DPAD_UP,KEY_J,roundi(1./dt))
			else:
				defense(JOY_BUTTON_DPAD_DOWN,KEY_K,roundi(1./dt))
				tick(7)
				defense(JOY_BUTTON_DPAD_DOWN,KEY_K,roundi(1./dt))
			var counted = g.blocks+g.boards
			for col in 4:
				tick([8,10,8,9][col])
				await snap(col,row)
			if row>=2: check(g.blocks+g.boards==counted+1,"capture drill "+str(row))
	var pad = InputEventJoypadButton.new()
	pad.pressed=true
	pad.button_index=JOY_BUTTON_DPAD_RIGHT
	g._input(pad)
	check(g.athlete==0 and g.makes==0,"cycle and restore chimp")
	if live: sheet.save_png("res://development/screenshots/signatures.png")
	print("Roster failures ",failures)
	quit(1 if failures else 0)
