extends SceneTree
func _initialize():
	await process_frame
	if run()!=true:
		quit(1)
	else:
		quit()

func run():
	for active in [true,false]:
		var game=load("res://scenes/prototype/court.tscn").instantiate()
		game.use_blender_model=active
		root.add_child(game)
		if is_instance_valid(game.art.skinned)!=active:
			return false
		game.begin("cross")
		for j in 32:
			game._physics_process(1./60)
		if active:
			var model=game.art.skinned
			if model.skeleton.get_bone_count()!=23:
				return false
			var meshes=model.find_children("*","MeshInstance3D",true,false)
			if model.cutout and (not meshes.is_empty() or model.find_children("*","Sprite3D",true,false).size()!=16):
				push_error("Expected 16 drawn parts with no character mesh")
				return false
			var triangles=0
			for m in meshes:
				if m.skin==null:
					push_error(m.name)
					return false
				triangles+=m.mesh.get_faces().size()/3
			print("23 bones, ",meshes.size()," skinned meshes, ",triangles," triangles")
			for key in model.ids:
				var pose=model.skeleton.get_bone_global_pose(model.ids[key])
				if not pose.is_finite() or absf(pose.basis.determinant()-1.)>.005:
					return false
		game.free()
	print("Illustrated and fallback model checks passed")
	return true
