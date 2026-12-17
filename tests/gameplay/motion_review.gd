extends SceneTree

# Capture actual viewport pixels every physics tick. No tweening in the viewer.
const DEST="res://development/screenshots/"
const LABELS=["Pull-up","Eurostep","Scoop","Dunk","Off ball"]
const FRAME=Vector2i(228,352)
const TICKS=135
const LEAD=30

func _initialize():
	await process_frame
	var g=load("res://scenes/prototype/river.tscn").instantiate()
	root.add_child(g)
	g.set_physics_process(false)
	physics_interpolation=false
	for action in InputMap.get_actions():
		for event in InputMap.action_get_events(action):
			if event is InputEventJoypadMotion or event is InputEventJoypadButton:InputMap.action_erase_event(action,event)
		Input.action_release(action)
	var render=DisplayServer.get_name()!="headless"
	var sheet=Image.create(8*FRAME.x,5*FRAME.y,false,Image.FORMAT_RGBA8)
	var rows=[]
	var errors=0
	for row in 5:
		g.match_play.enabled=row==4
		g.reset()
		g.match_play.reset(g,false)
		g.match_play.swipe_cooldown=10.
		g.player.position=[Vector3(-5.,0,4.),Vector3(-1.35,0,1.46),Vector3(-1.35,0,.1),Vector3(-1.35,0,-1.92),g.START][row]
		var subject=g.match_play.bots[0] if row==4 else g.player
		var art=subject.get_child(0) if row==4 else g.illustrated_guard
		var poses={}
		var parts=[]
		var strip=Image.create(FRAME.x*15,FRAME.y,false,Image.FORMAT_RGBA8)
		if row!=4:
			Input.action_press("right")
			Input.action_press("forward")
		for tick in TICKS:
			if tick==LEAD:
				Input.action_release("right")
				Input.action_release("forward")
				if row==0:Input.action_press("shoot")
				if row in [1,2]:g.start_layup(LABELS[row],true)
				if row==3:g.start_dunk()
			if row==0 and g.charge>=g.ideal-.01:Input.action_release("shoot")
			g._physics_process(1./60.)
			if tick==LEAD:
				print(LABELS[row]," ",subject.position," ",g.finish.kind," ",g.style," dunk ",g.dunk)
				if row in [1,2] and g.finish.kind!=LABELS[row]:errors+=1
				if row==3 and g.dunk<0.:errors+=1
				if row==0 and g.state!=g.State.GATHER:errors+=1
			poses[art.cel]=true
			if not render:continue
			await RenderingServer.frame_post_draw
			var view=root.get_texture().get_image()
			var pt=g.art.camera.unproject_position(subject.position.slide(Vector3.UP))
			var x=clampi(roundi(pt.x)-FRAME.x/2,0,view.get_width()-FRAME.x)
			var y=clampi(roundi(pt.y)-FRAME.y+45,0,view.get_height()-FRAME.y)
			var rect=Rect2i(Vector2i(x,y),FRAME)
			strip.blit_rect(view,rect,Vector2i(FRAME.x*(tick%15),0))
			if tick%15==14:parts.append(Marshalls.raw_to_base64(strip.save_jpg_to_buffer(.92)))
			var index=[8,23,32,42,57,72,88,112].find(tick)
			if index>=0:sheet.blit_rect(view,rect,Vector2i(FRAME.x*index,FRAME.y*row))
		Input.action_release("shoot")
		print("Unique cels ",poses.size())
		if poses.size()<5:errors+=1
		rows.append(parts)
		await process_frame
	if render:
		sheet.resize(1140,1100,Image.INTERPOLATE_LANCZOS)
		if sheet.save_png(DEST+"motion_review.png")!=OK:errors+=1
		var out=FileAccess.open(DEST+"motion_review.html",FileAccess.WRITE)
		out.store_string(HTML.replace("@data",JSON.stringify(rows)).replace("@labels",JSON.stringify(LABELS)))
		out.close()
	print("Motion review errors ",errors)
	quit(1 if errors else 0)

const HTML="""<!doctype html><meta charset="utf-8"><title>Run It Back • Motion review</title>
<style>body{background:#14131a;color:#fff2df;font:16px system-ui;margin:6vw auto;width:min(96%,1160px)}h1{font:italic 900 36px system-ui;color:#ffad39}main,footer{display:flex;gap:8px}section{flex:1;text-align:center;font-weight:bold}canvas{width:100%;display:block;margin:12px 0;border-radius:6px}input{flex:1;accent-color:#ffad39}button,select{background:#ffad39;border:0;padding:10px;font-weight:bold;border-radius:5px}output{padding:8px;font-variant-numeric:tabular-nums}</style>
<h1>RUN IT BACK</h1><p>Game capture · 60 fps · Actions start at frame 31</p><main></main>
<footer><button id="play">Pause</button><button id="prev">−1</button><button id="next">+1</button><input type="range" min="0" max="134" value="0" id="seek"><output id="count"></output><select id="speed"><option value="1">1×</option><option value=".5">½×</option><option value=".25">¼×</option></select></footer>
<script>
const film=@data,contexts=@labels.map(label=>{let s=document.createElement('section'),c=document.createElement('canvas');s.textContent=label;c.width=228;c.height=352;s.append(c);document.querySelector('main').append(s);return c.getContext('2d')});
let pos=0,playing=true,last;
function draw(){let i=Math.floor(pos);seek.value=i;count.textContent=(i+1)+' / 135';contexts.forEach((c,j)=>c.drawImage(film[j][Math.floor(i/15)],228*(i%15),0,228,352,0,0,228,352))}
function advance(t){if(playing){pos=(pos+(t-(last||t))*.06*speed.value)%135;draw()}last=t;requestAnimationFrame(advance)}
function set(i){playing=false;play.textContent='Play';pos=(i+135)%135;draw()}
play.onclick=()=>{playing=!playing;play.textContent=playing?'Pause':'Play'};prev.onclick=()=>set(Math.floor(pos)-1);next.onclick=()=>set(Math.floor(pos)+1);seek.oninput=()=>set(+seek.value);
Promise.all(film.flatMap(row=>row.map((b,i)=>{let img=new Image();img.src='data:image/jpeg;base64,'+b;row[i]=img;return img.decode()}))).then(()=>requestAnimationFrame(advance));
</script>"""
