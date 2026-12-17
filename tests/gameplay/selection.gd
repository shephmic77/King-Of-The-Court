extends "res://tests/gameplay/handles.gd"

const PICKS = [
	[Vector2.UP,"Long stride","Two hands"],
	[Vector2.LEFT,"Scoop","Left hand"],
	[Vector2.RIGHT,"Inside hand","Right hand"],
	[Vector2(-1,-1),"Eurostep","Windmill"],
	[Vector2(1,-1),"Split Euro","Windmill"],
	[Vector2(-1,1),"Reverse","Clutch dunk"],
	[Vector2(1,1),"Delayed scoop","Clutch dunk"]
]
var click = false
var total = 0
var lowest = INF
var board = INF

func reset_at(pos):
	axis(JOY_AXIS_RIGHT_X,0.)
	axis(JOY_AXIS_RIGHT_Y,0.)
	axis(JOY_AXIS_TRIGGER_RIGHT,0.)
	g.reset()
	g.player.position = pos
	g.player.rotation.y = atan2(-pos.x,g.RIM.z-pos.z)
	g.animate_player(0)
	tick(2)

func select_move(row,slam):
	var v = row[0].normalized()
	# Run both dunk modifiers through the same geometry at both tick rates.
	axis(JOY_AXIS_TRIGGER_RIGHT,float(slam and not click))
	var press = InputEventJoypadButton.new()
	press.button_index = JOY_BUTTON_RIGHT_STICK
	press.pressed = slam and click
	Input.parse_input_event(press)
	Input.flush_buffered_events()
	axis(JOY_AXIS_RIGHT_X,v.x)
	axis(JOY_AXIS_RIGHT_Y,v.y)
	tick(roundi(.17/dt))
	var release = press.duplicate()
	release.pressed = false
	Input.parse_input_event(release)
	Input.flush_buffered_events()
	axis(JOY_AXIS_RIGHT_X,0.)
	axis(JOY_AXIS_RIGHT_Y,0.)
	axis(JOY_AXIS_TRIGGER_RIGHT,0.)

func play(pos,row,slam,chain=false):
	reset_at(pos)
	if chain:
		gesture(-.78,.78)
		axis(JOY_AXIS_LEFT_Y,-1.)
		tick(roundi(.07/dt))
	var near_start = g.distance()
	var made = g.makes
	select_move(row,slam)
	axis(JOY_AXIS_LEFT_Y,0.)
	var expected = row[2] if slam and near_start<=1.5 and pos.z>=-4.25 else ("Under rim" if near_start<1.23 else row[1])
	var actual = g.dunk_kind if g.dunk>=0 else g.finish.kind
	var hit = false
	var clearance = INF
	var glass = INF
	for i in roundi(2.9/dt):
		var prev = g.ball.position
		var airborne = g.state==g.State.FLIGHT
		var vel = g.motion
		tick(1)
		for k in 4:
			var p = prev.lerp(g.ball.position,(k+1)*.25)
			var delta = p-g.RIM
			var radial = Vector2(delta.x,delta.z).length()
			clearance = minf(clearance,Vector2(radial-.39,delta.y).length()-.22)
			glass = minf(glass,p.distance_to(p.clamp(Vector3(-1.16,2.65,-5.16),Vector3(1.16,4.11,-4.95)))-.18)
		if airborne and (g.motion-vel+Vector3.UP*g.gravity*dt).length()>.005:
			hit = true
		if g.makes>made or hit: break
	total+=1
	lowest=minf(lowest,clearance)
	board=minf(board,glass)
	var matches = actual==expected
	if near_start>3.55:
		matches = g.dunk<0 and actual in ["Eurostep","Split Euro","Scoop","Delayed scoop"]
	if not matches or g.makes<=made or clearance<0. or glass<0. or hit:
		if failures<12: print("FAIL ",pos," ",expected," got ",actual," iron ",clearance," glass ",glass," hit ",hit)
		failures+=1

func _initialize():
	await process_frame
	g = load("res://scenes/prototype/court.tscn").instantiate()
	g.advanced_pad = true
	root.add_child(g)
	g.set_physics_process(false)
	live = DisplayServer.get_name()!="headless"
	if live:
		sheet = Image.create(1200,1500,false,Image.FORMAT_RGB8)
		for r in 5:
			reset_at(Vector3(0,0,-2.86))
			select_move(PICKS[[1,2,0,3,5][r]],true)
			for col in 4:
				tick([10,6,6,7][col])
				await snap(col,r)
		sheet.save_png("res://development/screenshots/dunks.png")
	else:
		for rate in [60,120]:
			dt=1./rate
			for row in PICKS:
				click = true
				play(Vector3(.63,0,-3.15),row,true)
				click = false
				play(Vector3(0,0,-2.74),row,true)
				play(Vector3(0,0,-2.76),row,true)
				play(Vector3(0,0,-4.33),row,true)
				play(Vector3(0,0,.76),row,false)
				play(Vector3(0,0,.6),row,false,true)
				play(Vector3(0,0,.6),row,true,true)
			for pos in [Vector3(0,0,-4.25),Vector3(.13,0,-5.13),Vector3(0,0,-2.92),Vector3(0,0,-1.08),Vector3(-2.4,0,-4.78),Vector3(2.4,0,-4.78),Vector3(-3.,0,-1.4),Vector3(3.,0,-1.4)]:
				for row in PICKS:
					play(pos,row,false)
					play(pos,row,true)
	if not live:
		print(total," attempts ",failures," failures, iron margin ",lowest," glass margin ",board)
	quit(1 if failures else 0)
