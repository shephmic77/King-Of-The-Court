extends SceneTree

const Guard=preload("res://scripts/river_sprite.gd")
const Isolation=preload("res://scripts/cel_isolation.gd")

func pieces(img:Image):
	var mask=BitMap.new()
	mask.create_from_image_alpha(img,.46)
	var result=[]
	for poly in mask.opaque_to_polygons(Rect2i(Vector2i.ZERO,img.get_size()),.5):
		var r=Rect2(poly[0],Vector2.ZERO)
		for point in poly:r=r.expand(point)
		if r.get_area()>8:result.append([r,poly])
	result.sort_custom(func(a,b):return a[0].get_area()>b[0].get_area())
	return result

func _initialize():
	var guard=Guard.new()
	var sheet=-1
	var img:Image
	var failures=0
	var touched=0
	for id in Guard.CELLS.size():
		if guard.atlas_index(id)!=sheet:
			sheet=guard.atlas_index(id)
			img=Guard.SHEETS[sheet].get_image()
			if img.is_compressed():img.decompress()
		var crop=img.get_region(Rect2i(Guard.CELLS[id]))
		var before=pieces(crop)
		if Isolation.EDGES.has(id):
			touched+=1
			Isolation.clean(crop,id)
			var after=pieces(crop)
			if after.size()==1 and before.size()>0 and after[0][1]==before[0][1]:continue
			print("Check isolation ",id," remaining ",after.size())
		elif before.size()==1:continue
		failures+=1
		for piece in before:print("Frame ",id," component ",piece[0])
	print("Audited ",Guard.CELLS.size()," frames, ",touched," isolated, ",failures," failures")
	guard.free()
	quit(1 if failures else 0)
