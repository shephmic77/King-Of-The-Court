extends RefCounted

# Each exclusion is local to one frame. The original atlas pixel can still
# be part of a neighboring player's hand or foot. Never erase it globally.
const EDGES={
	68:[Rect2i(286,247,2,10)],
	69:[Rect2i(0,26,2,10)],
	227:[Rect2i(241,70,5,25)],
	228:[Rect2i(0,190,5,17)],
	238:[Rect2i(237,123,4,25)],
	239:[Rect2i(260,89,6,24),Rect2i(0,184,4,22)],
	240:[Rect2i(0,177,6,25)],
	241:[Rect2i(269,47,18,38)],
	242:[Rect2i(0,154,18,60)],
	245:[Rect2i(244,57,3,8)],
	246:[Rect2i(0,150,3,14)],
	268:[Rect2i(265,199,7,50)],
	269:[Rect2i(0,42,7,26)],
	278:[Rect2i(246,183,7,26)],
	279:[Rect2i(0,91,8,26),Rect2i(263,185,2,12)],
	280:[Rect2i(256,190,3,16),Rect2i(0,95,2,7)],
	281:[Rect2i(0,99,3,10)],
	284:[Rect2i(236,197,11,28)],
	285:[Rect2i(0,100,11,27),Rect2i(263,200,8,23)],
	286:[Rect2i(0,84,9,30)]
}

static var isolated={}

static func clean(frame:Image,id:int):
	for rect in EDGES[id]:
		frame.fill_rect(rect.grow(1).intersection(Rect2i(Vector2i.ZERO,frame.get_size())),Color.TRANSPARENT)

static func apply(actor:Sprite3D,id:int):
	if not EDGES.has(id):return
	if not isolated.has(id):
		var image=actor.texture.get_image()
		if image.is_compressed():image.decompress()
		var crop=image.get_region(Rect2i(actor.region_rect))
		clean(crop,id)
		isolated[id]=ImageTexture.create_from_image(crop)
	actor.texture=isolated[id]
	actor.region_rect=Rect2(Vector2.ZERO,actor.texture.get_size())
