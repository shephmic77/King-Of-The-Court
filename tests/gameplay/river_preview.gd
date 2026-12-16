extends SceneTree

func _initialize():
	await process_frame
	var game = load("res://scenes/prototype/court.tscn").instantiate()
	root.add_child(game)
	game.set_physics_process(false)
	var frames = PackedStringArray()
	var first
	var changes = 0
	for i in 72:
		for k in 3:
			game._physics_process(1./60.)
		await RenderingServer.frame_post_draw
		var frame = root.get_texture().get_image()
		frame.resize(800,500)
		var area = frame.get_region(Rect2i(171,48,106,70))
		if i==0: first = area
		if i==16:
			for x in 106:
				for y in 70:
					if absf(area.get_pixel(x,y).g-first.get_pixel(x,y).g)>.045: changes+=1
		frames.append(Marshalls.raw_to_base64(frame.save_webp_to_buffer(true,.84)))
	var file = FileAccess.open("res://development/screenshots/river.html",FileAccess.WRITE)
	file.store_string("""<!doctype html><title>Run It Back | River court</title>
<style>body{background:#191519;color:#ffca85;font:16px system-ui;display:grid;place-content:center;min-height:95vh}img{width:min(96vw,960px)}button{margin:auto;padding:.65em 2em;color:inherit;background:#30262a;border:0;cursor:pointer}</style>
<img alt="In-game waterfall and court"><button>Pause</button>
<script>let frames="""+JSON.stringify(frames)+""",i=0,playing=true;
let img=document.querySelector('img'),button=document.querySelector('button');
button.onclick=()=>{playing=!playing;button.textContent=playing?'Pause':'Play'};
setInterval(()=>{if(playing)img.src='data:image/webp;base64,'+frames[i++%frames.length]},50)</script>""")
	file.close()
	print("Waterfall pixels changed ",changes," / 7420")
	quit(0 if changes>1000 else 1)
