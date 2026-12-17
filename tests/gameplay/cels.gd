extends SceneTree
func _initialize():
	var atlas=load("res://assets/characters/guard_cels.svg").get_image()
	var issues=0
	for i in 24:
		var cel=atlas.get_region(Rect2i(i%4*400,i/4*380,400,380))
		var box=cel.get_used_rect()
		var mask=BitMap.new()
		mask.create_from_image_alpha(cel,.5)
		var parts=mask.opaque_to_polygons(Rect2i(0,0,400,380),1.)
		if parts.size()!=1 or box.end.y<373 or box.end.y>376 or box.position.x<=0 or box.end.x>=400:
			print(i," ",box," separated shapes ",parts.size())
			issues+=1
	atlas.resize(800,1140,Image.INTERPOLATE_LANCZOS)
	atlas.save_png("res://development/screenshots/cels.png")
	print("24 drawings checked, ",issues," issues")
	quit(1 if issues else 0)