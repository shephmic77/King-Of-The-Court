extends SceneTree
func _initialize():
	var html=FileAccess.get_file_as_string("res://development/screenshots/chimp.html")
	var rows=JSON.parse_string(html.split("const takes=")[1].split(",one=q")[0])
	var count=0
	var issues=0
	for row in rows:
		var bad=[]
		for i in row.frames.size():
			var img=Image.new()
			if img.load_webp_from_buffer(Marshalls.base64_to_raw(row.frames[i]))!=OK:
				quit(1)
				return
			var mask=BitMap.new()
			# The floor shadow stays under the player throughout flight.
			mask.create_from_image_alpha(img,.62)
			var bounds=img.get_used_rect()
			var islands=0
			for polygon in mask.opaque_to_polygons(Rect2i(Vector2i.ZERO,img.get_size()),1.):
				if absf(area(polygon))>45.: islands+=1
			var allowed=2 # all clips have a separate live ball
			if islands>allowed or islands==0 or bounds.size.y>=img.get_height():
				bad.append(i)
				issues+=1
			count+=1
		if bad: print(row.label," review ",bad)
	print(count," frames, ",issues," flagged")
	quit(1 if issues else 0)

func area(points):
	var total=0.
	for i in points.size(): total+=points[i-1].cross(points[i])
	return total*.5
