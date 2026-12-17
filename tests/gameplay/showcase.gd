extends "res://tests/gameplay/handles.gd"

# Deterministic 60 fps replay. Hold each frame of the gathers for two frames.
func _initialize():
	await process_frame
	g = load("res://scenes/prototype/court.tscn").instantiate()
	g.advanced_pad = true
	root.add_child(g)
	g.set_physics_process(false)
	var output = "res://development/replay"
	var render = DisplayServer.get_name()!="headless"
	if render:
		DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(output))
	var frame = 0
	for play in 3:
		for a in [JOY_AXIS_LEFT_X,JOY_AXIS_LEFT_Y,JOY_AXIS_TRIGGER_RIGHT,JOY_AXIS_RIGHT_X,JOY_AXIS_RIGHT_Y]:
			axis(a,0.)
		g.reset()
		g.player.position = [Vector3(0,0,3.45),Vector3(-1.1,0,1.03),Vector3(0,0,.17)][play]
		g.player.rotation.y = 0. if play==0 else PI
		g.animate_player(0.)
		var made = g.makes
		for i in [153,157,151][play]:
			if play==0:
				match i:
					18: axis(JOY_AXIS_RIGHT_X,-1.)
					22: axis(JOY_AXIS_RIGHT_X,0.)
					32:
						axis(JOY_AXIS_RIGHT_X,.76)
						axis(JOY_AXIS_RIGHT_Y,.76)
					36:
						axis(JOY_AXIS_RIGHT_X,0.)
						axis(JOY_AXIS_RIGHT_Y,0.)
					63: axis(JOY_AXIS_RIGHT_Y,-1.)
					67: axis(JOY_AXIS_RIGHT_Y,0.)
					82:
						axis(JOY_AXIS_RIGHT_X,.76)
						axis(JOY_AXIS_RIGHT_Y,-.76)
					87:
						axis(JOY_AXIS_RIGHT_X,0.)
						axis(JOY_AXIS_RIGHT_Y,0.)
			elif play==1:
				match i:
					6: axis(JOY_AXIS_LEFT_Y,-1.)
					12:
						axis(JOY_AXIS_RIGHT_X,-.78)
						axis(JOY_AXIS_RIGHT_Y,-.78)
					26:
						axis(JOY_AXIS_RIGHT_X,0.)
						axis(JOY_AXIS_RIGHT_Y,0.)
						axis(JOY_AXIS_LEFT_Y,0.)
			else:
				match i:
					8:
						axis(JOY_AXIS_TRIGGER_RIGHT,1.)
						axis(JOY_AXIS_LEFT_Y,-1.)
					32:
						axis(JOY_AXIS_RIGHT_X,-.78)
						axis(JOY_AXIS_RIGHT_Y,-.78)
					44:
						axis(JOY_AXIS_TRIGGER_RIGHT,0.)
						axis(JOY_AXIS_LEFT_Y,0.)
						axis(JOY_AXIS_RIGHT_X,0.)
						axis(JOY_AXIS_RIGHT_Y,0.)
			tick(1)
			if i==47:
				print("Play ",play," ",g.trick," ",g.finish.kind," ",g.dunk_kind)
			if render:
				await RenderingServer.frame_post_draw
				var image = root.get_texture().get_image()
				var slow = (play==1 and i>=21 and i<65) or (play==2 and i>=40 and i<87)
				for j in (2 if slow else 1):
					image.save_jpg(output+"/%04d.jpg"%frame,.96)
					frame+=1
		if play>0: check(g.makes==made+1,"showcase finish")
	print("Replay frames ",frame)
	quit(1 if failures else 0)
