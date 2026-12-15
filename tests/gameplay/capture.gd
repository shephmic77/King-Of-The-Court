extends SceneTree
func _initialize():
	await process_frame
	var game = load("res://scenes/prototype/court.tscn").instantiate()
	root.add_child(game)
	await RenderingServer.frame_post_draw
	var img = root.get_texture().get_image()
	img.resize(896,560)
	img.save_png("res://development/screenshots/practice.png")
	quit()
