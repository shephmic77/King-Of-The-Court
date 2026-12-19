extends SceneTree

func _initialize():
	await process_frame
	change_scene_to_file("res://scenes/prototype/river.tscn")
	await scene_changed
	var g=current_scene
	g.set_physics_process(false)
	physics_interpolation=false
	for action in InputMap.get_actions():
		InputMap.action_erase_events(action)
		Input.action_release(action)
	var m=g.match_play
	m.enabled=true
	var render=DisplayServer.get_name()!="headless"
	var frames=[]
	var fail=0
	for game in (1 if render else 3):
		g.reset()
		m.fresh_game()
		m.reset(g,true)
		var counts={}
		var last=-1
		var shots=0
		var live=[0,0]
		var crowd=[0,0]
		var stacked=[0,0]
		var snaps=0
		var samples=0
		var last_v=[]
		for body in m.bots:last_v.append(Vector3.ZERO)
		for tick in 25200:
			var p=g.player.position
			var to=m.FLOOR-p
			var target=m.bots[m.carrier].position
			var v=Vector3.ZERO
			var dish=false
			if m.phase==m.Phase.ATTACK:
				v=Vector3(5.,0,5.)-p if m.clear_needed else to+Vector3(sin(tick*.035+game)*2.,0,0)
				if g.state==g.State.DRIBBLE and g.dunk<0. and not m.clear_needed and to.length()<2.85:
					if game==0 and m.catch_age>1.8 and m.remaining>3. and m.coverage(p,m.bots[2].position)>.47:
						dish=true
						Input.action_press("team_pass")
					else:g.start_layup("Scoop",true)
			elif m.phase==m.Phase.DEFEND:
				v=target.lerp(m.FLOOR,[.19,.43,.11][game])-p
			elif m.phase==m.Phase.BOARD:v=g.ball.position.slide(Vector3.UP)-p
			v=v.limit_length(1.)
			for pair in [["right",v.x],["left",-v.x],["forward",-v.z],["back",v.z],["sprint",1. if game!=1 else 0.]]:
				if pair[1]>.01:Input.action_press(pair[0],pair[1])
				else:Input.action_release(pair[0])
			g._physics_process(1./60.)
			if m.phase in [m.Phase.ATTACK,m.Phase.DEFEND]:
				var red=int(m.phase==m.Phase.DEFEND)
				var owner=g.player if red==0 else m.bots[m.carrier]
				var close=0
				var allies=0
				live[red]+=1
				for i in 6:
					var body=g.player if i==5 else m.bots[i]
					if body==owner:continue
					if body.position.distance_to(owner.position)<2.5:
						close+=1
						if (i>=2 and i<5)==bool(red):allies+=1
					if i==5:continue
					var v_now=body.get_meta("speed")
					if last_v[i].length()>1. and v_now.length()>1. and last_v[i].angle_to(v_now)>.22:snaps+=1
					last_v[i]=v_now
					samples+=1
				if close>=3:crowd[red]+=1
				if allies==2:stacked[red]+=1
			if dish:
				Input.action_release("team_pass")
				await process_frame
				await process_frame
			if m.pick_contact:counts["screen contact"]=true
			if m.pick_set>=0.:counts["pick set"]=true
			if m.phase!=last:
				last=m.phase
				if last==m.Phase.SHOT:
					counts[m.finish_move]=counts.get(m.finish_move,0)+1
					shots+=1
				if last==m.Phase.SWING:counts["passes"]=counts.get("passes",0)+1
			if render and tick<600:
				await process_frame
				await RenderingServer.frame_post_draw
				var image=root.get_texture().get_image()
				image.resize(640,400)
				frames.append(Marshalls.raw_to_base64(image.save_jpg_to_buffer(.84)))
			if m.phase==m.Phase.FINAL:
				print("live ",live," crowd ",crowd," stacked ",stacked," sharp ",snaps," samples ",samples)
				print(game," score ",m.score," seconds ",tick/60.," ",counts," stats ",m.box_score)
				break
		if m.phase!=m.Phase.FINAL or shots==0:
			print("Timeout ",game,m.score,m.phase,counts,m.remaining,g.player.position,g.ball.position)
			fail+=1
	if render:
		var file=FileAccess.open("res://development/screenshots/plays.html",FileAccess.WRITE)
		file.store_string("""<!doctype html><title>Run It Back | Film</title><body style="background:#18171d;color:white;font:18px system-ui;text-align:center"><h2>RUN IT BACK &bull; 3 ON 3</h2><img id="court" style="width:min(960px,95vw);display:block;margin:auto"><button onclick="playing=!playing">Play / pause</button><input id="seek" type="range" min="0" max="599" value="0" style="width:48vw" oninput="playing=false;show(+this.value)"><output id="stamp"></output> <select id="speed"><option value="1">1x</option><option value="0.5">0.5x</option><option value="0.25">0.25x</option></select><script>const film=@data;let playing=true;function show(i){seek.value=i;stamp.innerText=(i/60).toFixed(2)+' s';court.src='data:image/jpeg;base64,'+film[i]}let prev=0,carry=0;function advance(t){if(playing){carry+=Math.min(80,t-prev)*.06*Number(speed.value);if(carry>=1){show((+seek.value+Math.floor(carry))%film.length);carry%=1}}prev=t;requestAnimationFrame(advance)}show(0);requestAnimationFrame(advance)</script>""".replace("@data",JSON.stringify(frames)))
	quit(fail)
