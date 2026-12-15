extends SceneTree
var g
var fails = 0
var live = false
var sheet = Image.create(1200,900,false,Image.FORMAT_RGB8)
func _initialize():
	await process_frame
	g = load("res://scenes/prototype/court.tscn").instantiate()
	root.add_child(g)
	g.set_physics_process(false)
	live = DisplayServer.get_name()!="headless"
	if run_check()!=true:
		fails+=1
	if live:
		await preview()
		sheet.save_png("res://development/screenshots/finishes.png")
	print("Layup failures: ",fails)
	quit(1 if fails else 0)

func setup(kind,x,z):
	g.reset()
	g.player.position = Vector3(x,0,z)
	g.player.rotation.y = atan2(-x,g.RIM.z-z)
	g.animate_player(0)
	g.start_layup(kind,true)

func run_check():
	for row in [["Eurostep",0.,-1.35],["Long stride",.3,-1.25],["Scoop",0.,-2.77],["Reverse",2.2,-3.85],["Wrong foot",.25,-1.5],["Inside hand",1.55,-2.7],["Off balance",-1.25,-2.1],["High glass",1.78,-2.22],["Left extension",0.,-1.9],["Scoop",.46,-2.82]]:
		setup(row[0],row[1],row[2])
		var before = g.makes
		var bank = false
		var top = 0.
		var first = 0.
		for i in 114:
			var vz = g.motion.z
			g._physics_process(1./60)
			if i==12:
				first = g.player.position.x
			if i==26 and row[0]=="Eurostep" and not(first>.6 and g.player.position.x<-.35):
				fails+=1
			if vz<0 and g.motion.z>0 and g.ball.position.y>3.:
				bank = true
			top = maxf(top,g.player.position.y)
		print(row[0]," score ",g.makes-before," bank ",bank," height ",top)
		if top>.7 or g.makes!=before+1 or (row[0]=="High glass" and not bank):
			fails+=1
	return true

func snap(index):
	await RenderingServer.frame_post_draw
	var img = root.get_texture().get_image()
	img.convert(Image.FORMAT_RGB8)
	var pt = g.art.camera.unproject_position(g.player.position+Vector3.UP*1.15)
	sheet.blit_rect(img,Rect2(clampi(int(pt.x)-150,0,980),clampi(int(pt.y)-150,0,500),300,300),Vector2i(index%4*300,index/4*300))

func preview():
	var index = 0
	for kind in ["Eurostep","Scoop","Reverse","Wrong foot","Inside hand","Off balance","High glass","Long stride","Left extension"]:
		setup(kind,2. if kind=="Reverse" else 1.,-3.8 if kind=="Reverse" else -1.8)
		for i in 39:
			g._physics_process(1./60)
			if (kind=="Eurostep" and i in [5,12,23]) or i==37:
				await snap(index)
				index+=1
