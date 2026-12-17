extends SceneTree
func _initialize():
	await process_frame
	var actor=load("res://scripts/guard_2d.gd").new()
	var stage=Node2D.new()
	root.add_child(stage)
	stage.add_child(actor)
	actor.show_shadow=false
	root.transparent_bg=true
	var takes=[]
	for move in ["Dribble","Run","Sprint","Cross","Hesi","Wrap","Stepback","Post","Fake","Shot","Euro","Scoop","Dunk"]:
		actor.reset()
		var frames=[]
		if move in ["Euro","Scoop","Dunk"]:actor.position.x={"Euro":566.,"Scoop":740.,"Dunk":810.}[move]
		if move in actor.TIMES:actor.begin(move)
		var count=roundi(actor.TIMES.get(move,1.15)*60)+8
		for i in count:
			actor.advance(1./60.,1. if move in ["Run","Sprint","Post"] else 0.,move=="Sprint",move=="Post")
			stage.position=Vector2(620,670)-actor.position
			await RenderingServer.frame_post_draw
			var side=644 if move in actor.AIR else 458
			var img=root.get_texture().get_image().get_region(Rect2i(640-side/2,696-side,side,side))
			img.convert(Image.FORMAT_RGBA8)
			img.resize(368,368,Image.INTERPOLATE_LANCZOS)
			frames.append(Marshalls.raw_to_base64(img.save_webp_to_buffer(true,.94)))
		takes.append({"label":move,"frames":frames})
		print(move," ",frames.size())
	var file=FileAccess.open("res://development/screenshots/chimp.html",FileAccess.WRITE)
	file.store_string(FileAccess.get_file_as_string("res://tests/gameplay/reel_template.txt").replace("__TAKES__",JSON.stringify(takes)))
	file.close()
	quit()
