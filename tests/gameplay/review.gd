extends SceneTree
var game
var rig
var camera
const DIR = "res://development/screenshots/character/"
var sheet = Image.create(1440,1350,false,Image.FORMAT_RGB8)
func shot(label,index,width=480,height=450):
	await RenderingServer.frame_post_draw
	var img=root.get_texture().get_image()
	img.convert(Image.FORMAT_RGB8)
	var src=img.get_region(Rect2i((img.get_width()-width)/2,(img.get_height()-height)/2,width,height))
	src.save_png(DIR+label+".png")
	src.resize(360,450)
	sheet.blit_rect(src,Rect2i(0,0,360,450),Vector2i(index%4*360,index/4*450))

func frame(yaw,height,size):
	camera.size=size
	camera.position=Vector3(5*sin(yaw),height,5*cos(yaw))
	camera.look_at(Vector3(0,height,0))

func _initialize():
	await process_frame
	game=load("res://scenes/prototype/court.tscn").instantiate()
	game.use_blender_model=false
	root.add_child(game)
	game.set_physics_process(false)
	game.art.visible=false
	for c in game.get_children():
		if c is CanvasLayer:c.visible=false
	for c in game.player.get_children():c.visible=false
	game.player.position=Vector3.ZERO
	rig=preload("res://scripts/chimp_rig.gd").new()
	game.player.add_child(rig)
	camera=Camera3D.new()
	root.add_child(camera)
	camera.projection=Camera3D.PROJECTION_ORTHOGONAL
	camera.current=true
	var light=DirectionalLight3D.new()
	root.add_child(light)
	light.rotation_degrees=Vector3(-35,-35,0)
	light.light_energy=1.55
	var fill=DirectionalLight3D.new()
	root.add_child(fill)
	fill.rotation_degrees=Vector3(-18,142,0)
	fill.light_energy=1.4
	RenderingServer.set_default_clear_color(Color("998f83"))
	for i in 4:
		frame([0.,PI/2,PI,.72][i],.97,2.14)
		await shot(["front","side","back","three_quarter"][i],i,640,800)
	frame(.26,1.67,.77)
	await shot("face",4,640,800)
	frame(0,.74,1.54)
	var cage = MeshInstance3D.new()
	var geo = ImmediateMesh.new()
	var ink = StandardMaterial3D.new()
	ink.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	ink.albedo_color = Color("241c20")
	geo.surface_begin(Mesh.PRIMITIVE_LINES,ink)
	for e in JSON.parse_string(FileAccess.get_file_as_string(DIR+"cage.json")):
		for p in e:
			geo.surface_add_vertex(Vector3(p[0],p[1],p[2]))
	geo.surface_end()
	cage.mesh=geo
	root.add_child(cage)
	rig.visible=false
	camera.size=2.13
	await shot("wire",5,640,800)
	cage.visible=false
	rig.visible=true
	game.art.visible=true
	for c in game.art.get_children():
		if c!=game.ball and c is VisualInstance3D:c.visible=false
	game.player.position=Vector3(0,0,3.45)
	var origin=game.player.position
	for i in 4:
		game.player.rotation.y=0.
		frame(.48,1.04,2.44 if i<2 else 3.)
		camera.position+=origin
		if i>=2: camera.position.y+=.25
		game.art.shooting=i==2
		for j in 16:
			game.art.pose(.016,Vector3.ZERO,0.,-.26 if i<2 else .15,[.92,.43,.21,0.][i],.0 if i<3 else .89,1. if i==2 else 0.,1.,[Vector3(.52,.91,.55),Vector3(.74,.63,.35),Vector3(.218,1.923,.59),Vector3(.55,1.94,.59)][i],true,0.,false,i==3)
		game.ball.position=origin+[Vector3(.52,.91,.55),Vector3(.74,.63,.35),Vector3(.218,1.923,.59),Vector3(.55,1.94,.59)][i]
		if i==2:game.art.shooting=true
		rig.drive(game.art)
		await shot(["ready","dribble","jumper","extension"][i],i+6,640,800)
		if i==2:
			frame(PI/2,1.35,1.96)
			camera.position.z+=.2
			camera.position+=origin
			await RenderingServer.frame_post_draw
			root.get_texture().get_image().get_region(Rect2i(320,0,640,800)).save_png(DIR+"jumper_side.png")
	game.art.shooting=false
	game.art.camera.current=true
	light.visible=false
	fill.visible=false
	for c in game.art.get_children():
		if c is VisualInstance3D:c.visible=true
	game.reset()
	rig.drive(game.art)
	await RenderingServer.frame_post_draw
	var actual=root.get_texture().get_image()
	actual.save_png(DIR+"court.png")
	game.art.camera.position.y-=1.55
	await shot("gameplay",10,320,400)
	game.player.rotation.y=PI
	game.animate_player(0)
	game.art.camera.position.y-=1.55
	rig.drive(game.art)
	await shot("away",11,320,400)
	sheet.save_png(DIR+"review.png")
	quit()
