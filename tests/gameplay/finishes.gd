extends SceneTree
var g
var failures = 0
func _initialize():
	await process_frame
	g = load("res://scenes/prototype/court.tscn").instantiate()
	root.add_child(g)
	g.set_physics_process(false)
	if run()!=true:
		failures += 1
	print("Finish failures: ",failures)
	quit(1 if failures else 0)

func run():
	for row in [
		["Fadeaway",0.,1.,0.,4.],
		["Pull-up",0.,2.,0.,-5.],
		["Leaning jumper",-3.,1.,5.,0.],
		["Driving layup",0.,.47,0.,-5.],
		["Driving layup",0.,1.1,0.,-5.],
		["Floater",0.,1.35,0.,-5.],
		["Driving layup",1.3,-1.9,-2.,-4.],
		["Driving layup",-1.3,-1.9,2.,-4.],
		["Driving layup",0.,-1.8,0.,-6.],
		["Close finish",0.,-3.,0.,0.],
		["Set shot",5.,3.,0.,0.]]:
		g.reset()
		g.player.position = Vector3(row[1],0,row[2])
		g.velocity = Vector3(row[3],0,row[4])
		g.choose_shot(g.velocity.normalized())
		g.state = g.State.GATHER
		var before = g.makes
		for i in 39:
			g.shot_step(1./60)
			g.charge += 1./60
			g.animate_player(1./60)
		var valid = g.player.position.y>.35 and g.style==row[0]
		if row[0]=="Fadeaway":
			valid = valid and g.player.position.z>1.9
		g.release()
		for i in 140:
			g._physics_process(1./60)
		print(row[0]," => ",g.style," made ",g.makes-before," pose ",valid)
		if not valid or g.makes!=before+1 or g.player.position.y!=0:
			failures+=1
	for speed in [0.,4.,6.,7.6]:
		g.reset()
		g.player.position = Vector3(0,0,-2.35)
		g.velocity = Vector3.FORWARD*speed
		g.request = .3
		var before = g.makes
		g.handle(Vector3.ZERO,1./60)
		if g.dunk>=0 or g.style!="Driving layup":
			failures+=1
		for i in 112:
			g._physics_process(1./60)
		if g.makes!=before+1:
			print("Failed finish at ",speed)
			failures+=1
	return true
