extends SceneTree
var g
var dt = 1./60
var failures = 0
var live = false
var sheet = Image.create(1200,1200,false,Image.FORMAT_RGB8)

func tick(count):
	for i in count:
		g._physics_process(dt)

func axis(id,value):
	var event = InputEventJoypadMotion.new()
	event.axis = id
	event.axis_value = value
	Input.parse_input_event(event)
	Input.flush_buffered_events()

func gesture(x,y):
	axis(JOY_AXIS_RIGHT_X,x)
	tick(1)
	axis(JOY_AXIS_RIGHT_Y,y)
	tick(3)
	axis(JOY_AXIS_RIGHT_X,0.)
	axis(JOY_AXIS_RIGHT_Y,0.)
	tick(2)

func check(ok,label):
	if not ok:
		failures+=1
		push_error(label)

func snap(col,row):
	await RenderingServer.frame_post_draw
	var img = root.get_texture().get_image()
	img.convert(Image.FORMAT_RGB8)
	var pt = g.art.camera.unproject_position(g.player.position+Vector3.UP*1.15)
	sheet.blit_rect(img,Rect2i(clampi(int(pt.x)-150,0,980),clampi(int(pt.y)-150,0,500),300,300),Vector2i(col*300,row*300))

func _initialize():
	await process_frame
	g = load("res://scenes/prototype/court.tscn").instantiate()
	g.advanced_pad = true
	root.add_child(g)
	g.set_physics_process(false)
	live = DisplayServer.get_name()!="headless"
	for rate in [60,120]:
		dt = 1./rate
		var row = 0
		for item in [["inout",-.78,-.78],["scissor",.78,-.78],["stutter",0.,-1.],["double",1.,0.]]:
			g.reset()
			g.player.position = Vector3(0,0,-2.1)
			g.player.rotation.y = PI
			tick(3)
			gesture(item[1],item[2])
			if row>=2:
				tick(int(rate*.08))
				gesture(item[1],item[2])
			var name_ = item[0]
			check(g.trick==name_,name_+" gesture "+g.trick)
			for phase in [.29,.71]:
				for i in rate:
					if g.phase>=phase: break
					tick(1)
				if live and rate==60: await snap(0 if phase<.5 else 1,row)
			tick(int(rate*.22))
			check(g.trick=="" and g.hand==(-1 if row==1 else 1),name_+" hand")
			axis(JOY_AXIS_RIGHT_Y,1.)
			tick(int(rate*.22))
			check(g.finish.kind==g.COUNTERS[name_],name_+" finish "+g.finish.kind)
			for i in rate:
				if g.charge>=g.ideal-dt*.5: break
				tick(1)
				if live and rate==60 and i in [12,30]: await snap(2 if i==12 else 3,row)
			var before = g.makes
			axis(JOY_AXIS_RIGHT_Y,0.)
			tick(rate)
			check(g.makes==before+1,name_+" timing")
			row+=1
	if live:
		sheet.save_png("res://development/screenshots/handles.png")
	print("RS package failures ",failures)
	quit(1 if failures else 0)
