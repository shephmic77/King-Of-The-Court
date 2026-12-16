extends "res://tests/gameplay/handles.gd"

func _initialize():
	await process_frame
	g=load("res://scenes/prototype/court.tscn").instantiate()
	root.add_child(g)
	g.set_physics_process(false)
	for layer in g.get_children():
		if layer is CanvasLayer: layer.visible=false
	var camera=Camera3D.new()
	root.add_child(camera)
	camera.current=true
	camera.fov=39.
	var frames=[]
	for i in 80:
		frames.append(Image.create(900,400,false,Image.FORMAT_RGB8))
	for athlete in 3:
		g.select_athlete(athlete)
		for action in 4:
			g.reset()
			g.player.position=Vector3(0,0,-2.88 if action==3 else 5.)
			g.player.rotation.y=PI
			g.animate_player(0.)
			match action:
				0:
					Input.action_press("forward")
					Input.action_press("sprint")
				1: g.begin("cross")
				2:
					g.choose_shot(Vector3.ZERO)
					g.state=g.State.GATHER
					g.automatic=true
					g.gather_from=g.player.to_local(g.ball.position)
				3: g.start_dunk()
			for j in 20:
				tick(3)
				var target=Vector3(g.player.position.x,1.62 if action==3 else 1.23,g.player.position.z)
				camera.position=target+Vector3(3.8,.48,-3.55) if action!=3 else target+Vector3(5.7,.6,1.2)
				camera.look_at(target)
				await RenderingServer.frame_post_draw
				var frame=root.get_texture().get_image().get_region(Rect2i(340,0,600,800))
				frame.convert(Image.FORMAT_RGB8)
				frame.resize(300,400,Image.INTERPOLATE_LANCZOS)
				frames[action*20+j].blit_rect(frame,Rect2i(0,0,300,400),Vector2i(300*athlete,0))
			Input.action_release("forward")
			Input.action_release("sprint")
	var data=[]
	for frame in frames:
		data.append(Marshalls.raw_to_base64(frame.save_webp_to_buffer(true,.84)))
	var file=FileAccess.open("res://development/screenshots/motion.html",FileAccess.WRITE)
	file.store_string("""<!doctype html><meta name="viewport" content="width=device-width"><title>Run It Back • Motion study</title>
<style>body{margin:5vh auto;width:min(96vw,1000px);background:#18161b;color:#fff1da;font: bold 16px system-ui}h1{font:italic 900 2em system-ui}span{color:#ffb238}div{display:flex;text-align:center;margin:1em auto}b{flex:1}img{width:100%}button{background:#353037;color:inherit;font:inherit;border:none;padding:.6em;cursor:pointer;margin:3px}button.active{color:black;background:#ffb238}input{width:100%;accent-color:#ffb238}</style>
<h1>RUN IT BACK <span> / MOTION STUDY</span></h1>
<div><b>20 • Chimp</b><b>15 • Snow Leopard</b><b>36 • Gorilla</b></div>
<img alt="Game footage comparing the three players"><input type=range min=0 max=79 value=0 aria-label="Frame">
<button>Run</button><button>Cross</button><button>Shot</button><button>Dunk</button><button>Pause</button><button>½ speed</button>
<script>const frames="""+JSON.stringify(data)+""",buttons=document.querySelectorAll('button'),slider=document.querySelector('input');let i=0,play=true,slow=false;
function draw(){document.querySelector('img').src='data:image/webp;base64,'+frames[i];slider.value=i;buttons.forEach((b,n)=>b.classList.toggle('active',n===Math.floor(i/20)));buttons[4].textContent=play?'Pause':'Play'}
buttons.forEach((b,n)=>b.onclick=()=>{if(n<4)i=n*20;else if(n===4)play=!play;else{slow=!slow;b.textContent=slow?'1× speed':'½ speed'}draw()});
slider.oninput=()=>{play=false;i=+slider.value;draw()};function step(){if(play){i=(i+1)%80;draw()}setTimeout(step,slow?100:50)}draw();setTimeout(step,50)</script>""")
	file.close()
	print("Saved 80 synchronized frames")
	quit()
