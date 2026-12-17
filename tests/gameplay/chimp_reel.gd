extends "res://tests/gameplay/handles.gd"

# Pose studies use the playable rig and simulation. Court and other players are
# hidden so the same highlights and foreshortening are easy to compare.
const ROWS=["Ready","Walk","Run","Sprint","Live dribble","Crossover","Hesitation","Behind the back","Jump shot","Left layup","Basic dunk","Backdown","Defensive slide","Steal reach","Block","Rebound","Chest pass","Eurostep","Scoop"]
const LENGTHS=[64,48,72,84,64,48,48,48,88,86,80,72,64,54,60,60,40,84,84]
const DIR="res://development/screenshots/"
var cam=Camera3D.new()
var takes=[]
func _initialize():
	await process_frame
	g=load("res://scenes/prototype/court.tscn").instantiate()
	root.add_child(g)
	g.set_physics_process(false)
	root.add_child(cam)
	cam.current=true
	cam.environment=Environment.new()
	cam.environment.background_mode=Environment.BG_COLOR
	cam.environment.background_color=Color.TRANSPARENT
	root.transparent_bg=true
	g.art.visible=false
	g.ball.reparent(g)
	for layer in g.get_children():
		if layer is CanvasLayer: layer.visible=false
	g.team=preload("res://scripts/team_drill.gd").new()
	g.defense=preload("res://scripts/defense_drill.gd").new()
	g.team.toggle(g)
	g.defense.toggle(g)
	for m in g.team.mates.values(): m.visible=false
	g.defense.opponent.visible=false
	g.team.enabled=false
	g.ground.visible=false
	g.shadow.visible=false
	sheet=Image.create(1584,ROWS.size()*132,false,Image.FORMAT_RGBA8)
	for i in ROWS.size():
		await record(i)
	sheet.save_png(DIR+"chimp_frames.png")
	var html=FileAccess.get_file_as_string("res://tests/gameplay/reel_template.txt")
	var file=FileAccess.open(DIR+"legacy_chimp.html",FileAccess.WRITE)
	file.store_string(html.replace("__TAKES__",JSON.stringify(takes)).replace("60 captured","30 captured").replace("1000)/60","1000)/30"))
	file.close()
	print("Captured ",takes.size()," actions")
	quit()

func record(i):
	g.team.enabled=i in [13,16]
	g.team.receiver=-1
	g.defense.active=false
	g.reset()
	g.player.position=Vector3(0,0,5.)
	g.player.rotation.y=PI
	g.ball.visible=i in [4,5,6,7,8,9,10,11,16,17,18]
	g.animate_player(0.)
	g.clock=0.
	var angle=0. if i==0 else (-.58 if i<5 else -.29)
	var zoom=2.65
	match i:
		1,2,3:
			angle=-1.34
			Input.action_press("forward",.54 if i==1 else 1.)
			if i==3: Input.action_press("sprint")
			tick(11)
		5,6,7: g.begin(["cross","hesitate","wrap"][i-5])
		8:
			angle=-1.
			zoom=3.7
			g.choose_shot(Vector3.ZERO)
			g.state=g.State.GATHER
			g.gather_from=g.player.to_local(g.ball.position)
			g.automatic=true
		9,10,17,18:
			angle=-1.16 if i!=17 else -.44
			zoom=4.2 if i==10 else 3.6
			g.player.position=Vector3(0,0,-2.91 if i==10 else -1.02)
			g.animate_player(0.)
			if i==10: g.start_dunk()
			else: g.start_layup("Long stride" if i==9 else ("Eurostep" if i==17 else "Scoop"),true)
		11:
			g.set_post(true)
			g.player.rotation.y=0.
			Input.action_press("forward")
			angle=1.15
		12,14,15:
			g.state=g.State.FLIGHT
			g.blocking=i!=15
			g.tracking_board=i==15
			g.ball.position=Vector3(4,4,-2)
			g.motion=Vector3.UP*4.
			if i==12:
				g.player.rotation.y=0.
				Input.action_press("right",.74)
			else:
				g.player.rotation.y=0. if i==14 else PI
				g.board_jump=0.
				zoom=4.45 if i==15 else 3.9
				angle=-.65
				if i==15:
					g.ball.position=g.player.position+Vector3(0,3.54,-.38)
					g.motion=Vector3.ZERO
					g.ball.visible=true
		13:
			g.defense.start(g)
			g.defense.reach_lock=.68
			angle=.47
		16:
			angle=-1.21
			g.team.start_pass(g,1)
	var frames=[]
	var thumbs=[]
	for step in LENGTHS[i]/2:
		if i==0:
			g.art.pose(dt*2,Vector3.ZERO,0.,.055*sin(step*.2),.21+.052*sin(step*.2),0.,0.,1.,Vector3.ZERO,false,0.,false,false)
		elif i in [1,2,3]:
			for k in 2:
				var speed = [0.,2.4,5.,7.6][i]
				g.stride += dt*speed*TAU*g.art.stance_fraction(speed,0.)/g.art.step_length(speed,0.)
				g.art.pose(dt,Vector3.BACK*speed,g.stride,0.,.12,0.,0.,1.,Vector3.ZERO,false,0.,false,false)
		elif i==16 and g.team.receiver>=0:
			if g.team.flight+dt*2<g.team.duration+.14:
				g.team.advance_pass(g,dt)
				g.team.advance_pass(g,dt)
			else: break
		else:
			tick(2)
		var target=g.player.position
		target.y=zoom*.435
		cam.fov=rad_to_deg(2.*atan(zoom/10.))
		cam.position=target+g.player.basis*Vector3(5.*sin(angle),.61,5.*cos(angle))
		cam.look_at(target)
		await RenderingServer.frame_post_draw
		var img=root.get_texture().get_image().get_region(Rect2i(240,0,800,800))
		img.convert(Image.FORMAT_RGBA8)
		img.resize(288,288,Image.INTERPOLATE_LANCZOS)
		frames.append(Marshalls.raw_to_base64(img.save_webp_to_buffer(true,.9)))
		img.resize(132,132,Image.INTERPOLATE_LANCZOS)
		thumbs.append(img)
	for sample in 12:
		var pic=thumbs[roundi(sample*(thumbs.size()-1.)/11.)]
		sheet.blit_rect(pic,Rect2i(0,0,132,132),Vector2i(sample*132,i*132))
	takes.append({"label":ROWS[i],"frames":frames})
	for key in ["forward","right","sprint"]: Input.action_release(key)
	print(ROWS[i]," ",frames.size())
