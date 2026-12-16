extends "res://tests/gameplay/handles.gd"

func _initialize():
	await process_frame
	g=load("res://scenes/prototype/court.tscn").instantiate()
	root.add_child(g)
	g.set_physics_process(false)
	live=DisplayServer.get_name()!="headless"
	sheet=Image.create(1200,900,false,Image.FORMAT_RGB8)
	var total=0
	for index in 3:
		dt=1./60.
		g.select_athlete(index)
		check(g.art.skinned.skeleton.get_bone_count()==[23,38,26][index],"athlete bone count "+str(g.art.skinned.skeleton.get_bone_count()))
		var side=1. if index==0 else -1.
		g.reset()
		check(g.hand==side,"default hand")
		if live:
			g.player.position=Vector3(0,0,.96)
			g.player.rotation.y=PI
			g.animate_player(0.)
			g.begin("cross")
			tick(9)
			await snap(0,index)
			g.reset()
			g.player.rotation.y=PI
			g.animate_player(0.)
			g.choose_shot(Vector3.ZERO)
			g.state=g.State.GATHER
			g.automatic=true
			g.gather_from=g.player.to_local(g.ball.position)
			tick(34)
			await snap(1,index)
			g.reset()
			g.player.position=Vector3(.2,0,-1.44)
			g.player.rotation.y=PI
			g.animate_player(0.)
			g.start_layup("Long stride",true)
			tick(33)
			await snap(2,index)
			g.reset()
			g.player.position=Vector3(0,0,-2.88)
			g.player.rotation.y=PI
			g.animate_player(0.)
			g.start_dunk()
			tick(20)
			await snap(3,index)
		for hz in [60,120]:
			dt=1./hz
			g.reset()
			g.choose_shot(Vector3.ZERO)
			check(g.hand==side and signf(g.release_point().x)==side,"shot hand")
			for wing in [-1,1]:
				for kind in ["Long stride","Scoop","Reverse","Inside hand","Delayed scoop","Eurostep","Split Euro","Stride stop","High arc","Wrong foot","Off balance","Cradle"]:
					g.reset()
					g.player.position=Vector3(wing*1.2,0,-1.65)
					g.player.rotation.y=atan2(-g.player.position.x,g.RIM.z-g.player.position.z)
					g.animate_player(0.)
					g.start_layup(kind,true)
					if kind!="Inside hand":
						var expected=side if index!=2 else -wing
						check(signf(g.release_point().x)==expected and g.hand==expected,"layup side "+kind)
					var before=g.makes
					tick(roundi(hz*1.9))
					check(g.makes==before+1,str([index,wing,kind,hz]))
					total+=1
	if live: sheet.save_png("res://development/screenshots/styles.png")
	print(total," finishes, style failures ",failures)
	quit(1 if failures else 0)
