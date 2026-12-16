extends SceneTree
func _initialize():
	await process_frame
	var game = load("res://scenes/prototype/court.tscn").instantiate()
	root.add_child(game)
	game.set_physics_process(false)
	for side in [-1,1]:
		game.player.position = Vector3(side*8.8,0,1.2)
		game.player.rotation.y = -side*1.97
		game.animate_player(0.)
		for i in 48:
			game._physics_process(1./60.)
		await RenderingServer.frame_post_draw
		var frame = root.get_texture().get_image()
		frame.resize(896,560)
		frame.save_png("res://development/screenshots/wing_%s.png"%side)
	quit()
