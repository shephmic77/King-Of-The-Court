extends Node3D
const Tracks = preload('res://scripts/signature_motion.gd')

@export var vertical_solo := false
var illustrated_guard
@export var advanced_pad := false
var match_play
var team
var defense
@export var use_blender_model := true
@export_group("Movement")
@export var run_speed := 5.0
@export var sprint_speed := 7.6
@export var acceleration := 34.0
@export var braking := 46.0
@export var turn_speed := 17.0
@export_group("Shooting")
@export var ideal := .65
@export var window := .085
@export_range(.2,1.) var deep_multiplier := .42
@export_range(.2,1.) var moving_multiplier := .64
@export_range(16.,50.) var camera_angle := 20.5
var shot_factor := 1.
@export var layup_range := 2.2
@export var gravity := 17.0

const RIM := Vector3(0,3,-4.25)
const RADIUS := .18
const SIDELINE := 9.15
const DEEP_LIMIT := 7.65
const START := Vector3(0,0,3.45)
enum State { DRIBBLE, GATHER, FLIGHT, LOOSE }
var state := State.DRIBBLE
var art = preload("res://scripts/visuals.gd").new()
var player := Node3D.new()
var ball: MeshInstance3D
var shadow: MeshInstance3D
var velocity := Vector3.ZERO
var motion := Vector3.ZERO
var charge := 0.0
var bounce := 0.0
var recovery_time := 0.
var recovery_duration := .19
var recovery_start := Vector3.ZERO
var stride := 0.0
var jump := 0.0
var age := 0.0
var attempts := 0
var makes := 0
var eligible := false
var paused := false
var feedback := ""
var hud = preload("res://scripts/practice_overlay.gd").new()
var info := Label.new()
var meter_side := 1.
var meter := ColorRect.new()
var marker := ColorRect.new()

@export_group("Ball handling")
@export var cut_speed := 6.3
const ChimpZones = preload("res://scripts/chimp_zones.gd")
const Zone = ChimpZones.Zone
const DUNK_RADIUS = ChimpZones.GREEN_RADIUS
var gesture_zone = Zone.OUT
var green_hold := false
var started_in_dunk_range := false
var green_start := Vector3.ZERO
var held_zone = Zone.OUT
var finish = preload("res://scripts/finishing.gd").new()
var automatic := false
const MOVE_NAMES = {"cross":"Crossover","wrap":"Behind the back","hesitate":"Hesitation","stepback":"Step back","inout":"In and out","scissor":"Scissor cross","stutter":"Stutter drive","double":"Double crossover"}
const MOVE_TIMES = {"cross":.36,"wrap":.46,"hesitate":.49,"stepback":.4,"inout":.45,"scissor":.42,"stutter":.48,"double":.53}
const COUNTERS = {"inout":"Cradle","scissor":"Stride stop","stutter":"Delayed scoop","double":"Split Euro"}
var recent_move := ""
var link_time := 0.
var recent_cut := 0.
var recent_hesi := 0.

var trick := ""
var queued := ""
var phase := 0.
var hand := 1.
var origin := Vector3.ZERO
var gather_from := Vector3.ZERO
var previous_control := Vector3.ZERO
var carry_speed := Vector3.ZERO
var pickup_speed := Vector3.ZERO

# Preserve the outgoing dribble tangent briefly, then settle into the authored grip.
func follow_pickup(world_target,t,dt):
	# Avoid dragging the ball across the whole body in one or two frames
	# when a hard cut and a change of hand happen together.
	if dt<=0. or t>=.22:
		return world_target
	var step = world_target-ball.position
	var soft_limit = 15.5+9.*smoothstep(.09,.22,t)
	var filtered = player.to_local(ball.position+step.limit_length(soft_limit*dt).lerp(step,smoothstep(.115,.22,t)))
	# Keep the pickup in front of the bent chest even when the hips outrun it.
	if filtered.z>0. and player.to_local(world_target).z>.32:
		var cross_body = 1.-smoothstep(.16,.53,absf(filtered.x))
		var chest_height = smoothstep(.52,.96,filtered.y)
		filtered.z = maxf(filtered.z,.665*cross_body*chest_height*smoothstep(.01,.09,t))
	return player.to_global(filtered)

func receive_ball(source,goal,t,duration):
	var u = clampf(t/duration,0.,1.)
	var result = collect_ball(source,goal,u)
	var lead = pickup_speed*t*pow(1.-u,3.)
	if source.z<.24:
		lead *= .35
	result += lead
	result.y = maxf(RADIUS,result.y)
	if source.z>=.24:
		result.z = maxf(minf(source.z,.46),result.z)
	return result
var dunk := -1.
var dunk_kind := ""
var approach_time := 0.
var dunk_entry := Vector3.ZERO
var approach_start := Vector3.ZERO
var dunk_out := Vector3.BACK
var dunk_from := Vector3.ZERO
var dunk_catch := .16
var request := 0.
var takeoff := Vector3.ZERO
var landing := Vector3.ZERO
var camera_home := Vector3.ZERO
var framing = preload("res://scripts/court_camera.gd").new()
var ground: MeshInstance3D
const MOVE_KEYS = {"cross":KEY_Q,"wrap":KEY_E,"hesitate":KEY_C,"dunk":KEY_F,"power_finish":KEY_G,"face_up":KEY_Z,"stepback":KEY_V,"post":KEY_P,"inout":KEY_X,"scissor":KEY_B}
var clock := 0.
var style := "Set shot"
var drift := Vector3.ZERO
var rise := 0.
var launched := false
var pickup_buffer := 0.
@export var fade_speed := 2.65
const DUNK_RANGES = [DUNK_RADIUS,4.25,2.65]
const TAKEOFF_RANGES = [DUNK_RADIUS,2.92,1.87]
var driving_range: float:
	get: return ChimpZones.DARK_RADIUS if athlete==Athlete.CHIMP else ChimpZones.LIGHT_RADIUS

func finish_band():
	if athlete==Athlete.CHIMP:
		return ChimpZones.at(player.position,RIM)
	if in_dunk_zone() and distance()<=driving_range: return Zone.GREEN
	return Zone.LIGHT if distance()<=driving_range else Zone.OUT

func handle_duration(move_name):
	return MOVE_TIMES[move_name]*[1.,.91,1.16][athlete]
@export var jump_gravity := 18.

var controls = preload("res://scripts/controller.gd").new()
@export_range(.05,.4) var stick_deadzone := .18
var landing_time := 0.
var fake := 0.
var flick := ""
var last_velocity := Vector3.ZERO
var plant := 0.
var cut_lean := Vector3.ZERO
var stance_weight := 0.
var back_dir := Vector3.ZERO

@export_group("Post play")
@export var backdown_speed := 2.15
@export var hook_range := 3.7
var posting := false
var post_action := ""
var post_time := 0.
var post_side := 1.
var pivot_anchor := Vector3.ZERO
var pivot_yaw := 0.
var post_fake := 0.
var post_shot := false
var post_turn := 0.
var pending_finish := ""

func prompts(pad):
	info.add_theme_font_size_override("font_size",17)
	var sony = false
	if pad:
		var ids = Input.get_connected_joypads()
		if ids.size():
			var device = Input.get_joy_name(ids[0]).to_lower()
			sony = "playstation" in device or "dualsense" in device or "dualshock" in device or "ps4" in device or "ps5" in device
		info.text = "LS Move    R2 Sprint    L2 Post    RS Dribble    Hold RS down or Square Shoot    R2 + Square Finish    Options Pause" if sony else "LS Move    RT Sprint    LT Post    RS Dribble    Hold RS down or X Shoot    RT + X Finish    Menu Pause"
	else:
		info.text = "WASD Move    Shift Sprint    Z Face up    Q Cross    C Hesi    V Step back    F Layup    G Dunk    Space Shoot    P Post    R Reset    Esc Pause"

	if posting:
		if pad:
			info.text = "Release LT to face up    A Pivot    B Drop step    LB Shimmy    X Hook / pull away to fade    RT + X Finish"
			if sony:
				info.text = "Release L2 to face up    Cross Pivot    Circle Drop step    L1 Shimmy    Square Hook / pull away to fade    R2 + Square Finish"
		else:
			info.text = "P Exit post     WASD Back down     Q Pivot     E Drop step     C Shimmy     Space Hook / pull away to fade     F Finish"

enum Athlete { CHIMP, LEOPARD, GORILLA }
var athlete := 0
var preferred_hand: float:
	get: return 1. if athlete==Athlete.CHIMP else -1.
var records = [Vector3i.ZERO,Vector3i.ZERO,Vector3i.ZERO]
var original_pace: Vector3

func select_athlete(index):
	if not art.skinned or index==athlete: return
	records[athlete] = Vector3i(makes,attempts,hud.streak)
	athlete = index
	var saved = records[index]
	makes = saved.x
	attempts = saved.y
	hud.score = makes
	hud.tries = attempts
	hud.pending = false
	hud.streak = saved.z
	hud.athlete = index
	art.aerial_guard = index==Athlete.LEOPARD
	art.center_build = index==Athlete.GORILLA
	var pace = [original_pace,Vector3(5.45,8.65,42.),Vector3(4.52,6.89,30.)][index]
	run_speed = pace.x
	sprint_speed = pace.y
	acceleration = pace.z
	var old = art.skinned
	player.remove_child(old)
	old.queue_free()
	art.skinned = preload("res://scripts/chimp_rig.gd").new()
	art.skinned.athlete = index
	player.add_child(art.skinned)
	reset()
	feedback = ["Playmaker","Aerial finisher","Paint protector"][index]
	display()

func _input(event):
	if team!=null and team.enabled and event is InputEventKey and event.pressed and event.keycode in [KEY_1,KEY_2,KEY_3,KEY_K,KEY_J]: return
	if team!=null and team.enabled and event is InputEventJoypadButton and event.pressed:
		if event.button_index==JOY_BUTTON_DPAD_DOWN and not paused and team.receiver<0:
			defense.start(self)
		return
	if event is InputEventKey and event.pressed and not event.echo:
		var key = event.keycode if event.keycode else event.physical_keycode
		if key in [KEY_1,KEY_2,KEY_3]: select_athlete(key-KEY_1)
		if key==KEY_J: board_input()
		if key==KEY_K: block_input()
	if event is InputEventJoypadButton and event.pressed:
		if event.button_index==JOY_BUTTON_DPAD_LEFT: select_athlete(posmod(athlete-1,3))
		if event.button_index==JOY_BUTTON_DPAD_RIGHT: select_athlete((athlete+1)%3)
		if event.button_index==JOY_BUTTON_DPAD_UP: board_input()
		if event.button_index==JOY_BUTTON_DPAD_DOWN: block_input()

func _ready():
	original_pace = Vector3(run_speed,sprint_speed,acceleration)
	# Interpolate rendered frames during play. Pose capture scripts advance manually.
	if get_tree().current_scene==self:
		get_tree().physics_interpolation = true
	for action in MOVE_KEYS:
		if not InputMap.has_action(action):
			InputMap.add_action(action)
			var key = InputEventKey.new()
			key.physical_keycode = MOVE_KEYS[action]
			InputMap.action_add_event(action,key)
	advanced_pad = advanced_pad or "--advanced-pad" in OS.get_cmdline_user_args()
	if vertical_solo:advanced_pad=false
	controls.advanced = advanced_pad
	add_child(controls)
	controls.scheme_changed.connect(prompts)
	add_child(art)
	ball = art.build(RIM,camera_angle)
	art.paint.set_shader_parameter("dunk_radius",DUNK_RADIUS)
	add_child(player)
	if vertical_solo:
		illustrated_guard=preload("res://scripts/river_sprite.gd").new()
		player.add_child(illustrated_guard)
		illustrated_guard.leather=ball.duplicate()
		illustrated_guard.leather.mesh=QuadMesh.new()
		illustrated_guard.leather.material_override=ShaderMaterial.new()
		illustrated_guard.leather.material_override.shader=preload("res://scripts/ink_ball.gdshader")
		art.add_child(illustrated_guard.leather)
		ball.visible=false
		art.add_child(art.torso)
		hud.solo=true
	else:
		art.chimp(player,use_blender_model)
	shadow = art.shape(art,"442c28",Vector3.ZERO,Vector3(.42,.008,.42),true)
	camera_home = art.camera.position+art.camera.basis.y*.42
	ground = art.shape(art,"241729",Vector3.ZERO,Vector3(1.25,.01,.77),true)
	if vertical_solo:
		ground.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		shadow.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	ground.material_override.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	ground.material_override.albedo_color = Color(.08,.04,.1,.28)
	shadow.material_override.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	shadow.material_override.albedo_color = Color(0.1,0.05,0.04,.38)
	var layer = CanvasLayer.new()
	add_child(layer)
	layer.add_child(hud)
	var ribbon = ColorRect.new()
	ribbon.color = Color("12121aeb")
	ribbon.position = Vector2(0,753)
	ribbon.size = Vector2(1280,47)
	layer.add_child(ribbon)
	layer.add_child(info)
	info.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	info.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	info.position = Vector2(0,753)
	info.size = Vector2(1280,47)
	info.add_theme_color_override("font_color",Color("fff2d8"))
	prompts(controls.using_pad)
	layer.add_child(meter)
	meter.rotation = -PI*.5
	meter.scale = Vector2(.58,.68)
	meter.size = Vector2(300,14)
	meter.color = Color("523941")
	var zone = ColorRect.new()
	meter.add_child(zone)
	zone.position.x = (ideal-window)*300
	zone.size = Vector2(600*window,14)
	zone.color = Color("24ffc0")
	meter.add_child(marker)
	marker.size = Vector2(5,24)
	marker.position.y = -5
	reset()
	if vertical_solo:
		match_play=preload("res://scripts/scrimmage.gd").new()
		match_play.enabled=get_tree().current_scene==self
		match_play.setup(self)
		display()

var trigger_post := false
var square_time := 0.
var stick_release := false

var tracking_board := false
var blocking := false
var deflected := false
var blocks := 0
var board_jump := -1.
var secured := false
var board_side := -1.
var boards := 0
var catch_origin := Vector3.ZERO
var catch_age := 0.

func block_input():
	if athlete!=Athlete.GORILLA or paused or dunk>=0 or board_jump>=0 or launched: return
	if state==State.DRIBBLE:
		reset()
		blocking = true
		board_side *= -1.
		player.position = Vector3(0,0,-3.7)
		player.rotation.y = 0.
		ball.position = Vector3(1.1*board_side,1.48,.45)
		var flight = .58
		motion = (RIM-ball.position)/flight+Vector3.UP*gravity*flight*.5
		age = 0.
		state = State.FLIGHT
		feedback = "Protect the rim   /   Press again to jump"
		animate_player(0.)
		reset_physics_interpolation()
	elif blocking and state==State.FLIGHT and not deflected:
		board_jump = 0.
		velocity = velocity.limit_length(1.6)

func board_input():
	if athlete!=Athlete.GORILLA or paused or dunk>=0 or board_jump>=0 or launched or blocking: return
	if state==State.DRIBBLE:
		reset()
		board_side *= -1.
		tracking_board = true
		player.position = Vector3(0,0,-2.1)
		player.rotation.y = PI
		ball.position = RIM+Vector3(.28*board_side,.18,.63)
		motion = Vector3(1.68*board_side,3.85,1.61)
		age = 0.
		state = State.FLIGHT
		feedback = "Move to the ball   /   Press again near the peak"
		animate_player(0.)
		reset_physics_interpolation()
	elif state==State.FLIGHT and ball.position.y>1.3:
		board_jump = 0.
		velocity = velocity.limit_length(2.3)
		feedback = "High point"

func board_step(dt):
	board_jump += dt
	var t = clampf((board_jump-.082)/.62,0.,1.)
	player.position += velocity*dt
	velocity = velocity.move_toward(Vector3.ZERO,dt*7.)
	player.position.y = [.81,1.13,.97][athlete]*4.*t*(1.-t)
	player.position = player.position.clamp(Vector3(-SIDELINE,0,-5.2),Vector3(SIDELINE,2,DEEP_LIMIT))
	if not blocking:
		player.rotation.y = lerp_angle(player.rotation.y,PI,1.-exp(-dt*13.))
	var target = player.to_global(Vector3(0,2.,.38))
	if blocking and not deflected and t>.23 and t<.74 and ball.position.distance_to(target)<.54:
		deflected = true
		blocks += 1
		motion = Vector3(board_side*4.2,-3.4,5.5)
		feedback = "Block   /   "+str(blocks)
	if not blocking and not secured and motion.y<=0 and t>.15 and t<.88 and ball.position.distance_to(target)<.77:
		secured = true
		boards += 1
		catch_age = 0.
		catch_origin = player.to_local(ball.position)
		eligible = false
		motion = Vector3.ZERO
		feedback = "Rebound   /   "+str(boards)
	if secured:
		catch_age += dt
		var pocket = Vector3(0,2.,.38).lerp(Vector3(.22,1.12,.6),smoothstep(.51,1.,t))
		ball.position = player.to_global(catch_origin.lerp(pocket,smoothstep(0.,.09,catch_age)))
	if t>=1.:
		if secured:
			state = State.DRIBBLE
			recovery_start = player.to_local(ball.position)
			recovery_duration = .24
			recovery_time = recovery_duration
			bounce = 0.
		elif not deflected:
			feedback = "Late or out of reach"
		secured = false
		tracking_board = false
		board_jump = -1.
		landing_time = .23

func reset():
	tracking_board = false
	blocking = false
	deflected = false
	board_jump = -1.
	secured = false
	gesture_zone = Zone.OUT
	green_hold = false
	held_zone = Zone.OUT
	finish.kind = ""
	automatic = false
	pickup_buffer = 0.
	recent_move = ""
	link_time = 0.
	recent_cut = 0
	recent_hesi = 0
	controls.reset_stick()
	trigger_post = false
	square_time = 0.
	stick_release = false
	set_post(false)
	post_shot = false
	post_turn = 0
	plant = 0
	stance_weight = 0
	landing_time = 0
	fake = 0
	cut_lean = Vector3.ZERO
	last_velocity = Vector3.ZERO
	flick = ""
	trick = ""
	queued = ""
	hand = preferred_hand
	dunk = -1
	request = 0
	clock = 0
	shot_factor = 1.
	style = "Set shot"
	launched = false
	drift = Vector3.ZERO
	rise = 0
	player.position = START
	player.rotation.y = PI if vertical_solo else 0
	state = State.DRIBBLE
	velocity = Vector3.ZERO
	motion = Vector3.ZERO
	bounce = 0
	recovery_time = 0.
	stride = 0
	charge = 0
	jump = 0
	eligible = false
	feedback = "Solo practice"
	paused = false
	animate_player(0)
	reset_physics_interpolation()
	display()

const COURT_SPEED:=.79
const GATHER_SPEED:=.89

func _physics_process(dt):
	var input_dt=dt
	ink_dt=dt*COURT_SPEED
	if vertical_solo:dt*=COURT_SPEED
	if match_play!=null and not paused and Input.is_action_just_pressed("team_mode"):
		match_play.enabled=not match_play.enabled
		reset()
		match_play.reset(self,false)
		display()
		return
	if Input.is_action_just_pressed("reset"):
		reset()
		if match_play!=null and match_play.enabled:
			match_play.fresh_game()
			match_play.reset(self,false)
			display()
		if team!=null and team.enabled:
			defense.toggle(self)
			team.reset(self)
		return
	if Input.is_action_just_pressed("pause"):
		paused = not paused
		prompts(controls.using_pad)
		if not (state==State.GATHER and stick_release):
			controls.reset_stick()
	if not paused:
		if not vertical_solo and not advanced_pad and use_blender_model and Input.is_action_just_pressed("team_mode"):
			if team==null:
				team = load("res://scripts/team_drill.gd").new()
				defense = load("res://scripts/defense_drill.gd").new()
			reset()
			team.toggle(self)
			framing.players = team.mates
			defense.toggle(self)
			feedback = "Team drill  /  D-pad down to defend" if team.enabled else "Solo practice"
			prompts(true)
			display()
			return
		var free = state==State.DRIBBLE and not posting and dunk<0.
		flick = controls.flick(input_dt,free and distance()<=stick_finish_range())
		held_zone = Zone.OUT
		if controls.pending!=Vector2.ZERO:
			gesture_zone = finish_band() if free else Zone.OUT
			started_in_dunk_range = free and in_dunk_zone()
			green_hold = false
		if free and started_in_dunk_range and (controls.down_time>0. or controls.pending.y>.7):
			if in_dunk_zone() and Input.is_action_pressed("sprint") and velocity.length()>=ChimpZones.SPRINT_MIN:
				green_hold = true
				green_start = player.position
		if flick in ["shoot","finish"]:
			held_zone = gesture_zone
		elif controls.armed or not free:
			green_hold = false
			gesture_zone = Zone.OUT
		square_time = maxf(0,square_time-dt)
		if trigger_post and post_action.is_empty() and not Input.is_action_pressed("hold_post"):
			trigger_post = false
			if posting:
				set_post(false)
				square_time = .4
		var axis = Input.get_vector("left","right","forward","back",stick_deadzone)
		landing_time = maxf(0,landing_time-dt)
		fake = maxf(0,fake-dt)
		post_fake = maxf(0,post_fake-dt)
		pickup_buffer = maxf(0,pickup_buffer-dt)
		if state>=State.FLIGHT and dunk<0 and ball.position.y<1.8 and Input.is_action_just_pressed("shoot"):
			pickup_buffer = .16
		link_time = maxf(0.,link_time-dt)
		if link_time==0. and recent_move in COUNTERS and feedback.begins_with(MOVE_NAMES[recent_move]):
			feedback = "Ready"
		recent_cut = maxf(0,recent_cut-dt)
		recent_hesi = maxf(0,recent_hesi-dt)
		clock += dt
		var dir = Vector3(axis.x,0,axis.y)
		if match_play!=null and match_play.enabled and match_play.step(self,dir,dt):
			display()
			return
		if team!=null and team.enabled:
			if team.step(self,dir,dt) or defense.step(self,dir,dt):
				display()
				return
		elif (match_play==null or not match_play.enabled) and not advanced_pad and (Input.is_action_just_pressed("team_pass") or Input.is_action_just_pressed("target_pass") or Input.is_action_just_pressed("set_screen") or Input.is_action_just_pressed("call_screen")):
			feedback = "Click RS to practice with teammates"
		if not advanced_pad and Input.is_action_just_pressed("jump_play") and not launched and dunk<0 and board_jump<0:
			if state==State.DRIBBLE:
				if in_dunk_zone():
					set_post(false)
					start_dunk()
				else:
					feedback = "Move closer to dunk"
			elif state>=State.FLIGHT:
				if blocking and not deflected and motion.y>0:
					board_jump = 0.
					velocity = velocity.limit_length(1.6)
				else:
					blocking = false
					tracking_board = true
					board_jump = 0.
					velocity = velocity.limit_length(2.3)
		if board_jump>=0.:
			board_step(dt)
		elif dunk>=0:
			update_dunk(dt)
		elif state == State.GATHER or launched:
			shot_step(dt*GATHER_SPEED if vertical_solo and state==State.GATHER else dt)
		elif state == State.DRIBBLE:
			handle(dir,dt)
		else:
			move(dir,Input.is_action_pressed("sprint"),dt)
		if state == State.GATHER:
			charge += dt*GATHER_SPEED if vertical_solo else dt
			var held = controls.stick_shoot if stick_release else Input.is_action_pressed("shoot")
			if automatic:
				if charge>=ideal:
					release()
			elif not held and charge<.2:
				state = State.DRIBBLE
				finish.kind = ""
				fake = .24
				origin = player.to_local(ball.position)
				feedback = "Pump fake"
				if post_shot and (not controls.using_pad or Input.is_action_pressed("hold_post")):
					set_post(true)
					post_fake = .95
					feedback = "Fake   /   Shoot again for up-and-under"
				bounce = 0
			elif not held or charge>=.88:
				release()
		if vertical_solo:
			player.position.x=clampf(player.position.x,-8.86,8.86)
			player.position.z=clampf(player.position.z,-5.08,7.51)
		animate_player(dt)
		if state >= State.FLIGHT and not secured:
			for substep in 4:
				advance_ball(dt/4)
				if state == State.DRIBBLE:
					break
	display()

var ink_dt=0.
func pose_rig(body,legacy,id):
	var rig=legacy.get_node_or_null("InkBones")
	if rig==null:
		rig=preload("res://scripts/ink_skeleton.gd").new()
		rig.name="InkBones"
		rig.top_level=true
		legacy.add_child(rig)
		legacy.layers=0
	rig.animate(self,body,legacy,id,ink_dt)

func display():
	if vertical_solo:
		if match_play==null or not match_play.enabled or match_play.phase==match_play.Phase.ATTACK:
			illustrated_guard.align_ball(self)
	else:shadow.position = Vector3(ball.position.x,.04,ball.position.z)
	var screen = art.camera.unproject_position(player.position)
	meter.position = Vector2(clampf(screen.x+meter_side*117.,15.,1255.),clampf(screen.y,250.,730.))
	meter.visible = state == State.GATHER and not paused and not automatic
	marker.position.x = charge*300
	var width = timing_window()
	meter.get_child(0).position.x = (ideal-width)*300
	meter.get_child(0).size.x = width*600
	var text = feedback
	if state == State.GATHER:
		text = (finish.kind if finish.kind!="" else style)+("   /   Finish" if automatic else "   /   Release in green")
	if controls.using_pad and not advanced_pad:
		if paused:
			info.text = "RS ← → Cross   ↑ Hesitate   ↓ Step back     Tap X Fake     Hold X Shoot     Y Dunk / Rebound     Click RS Team drill"
		elif team!=null and team.enabled:
			if defense.active or blocking or state>=State.FLIGHT:
				info.text = "A Switch   RB Target switch   X Steal   Y Block / Board   B Box out   LT Stance   RT Sprint   Click RS Solo"
			else:
				info.text = "A Pass   RB Target pass   X Shoot   Y Dunk   B Screen   LB Call screen   LT Post   RT Sprint   ↓ Defend   Click RS Solo"
		elif posting:
			info.text = "LT Back down   RS ← → Pivot   ↓ Drop step   ↑ Shimmy   X Hook / Fade   Y Dunk"
		else:
			info.text = "LS Move   RT Sprint   LT Post   RS Dribble / Down Step back   X Shoot / Layup   Y Dunk / Board   Click RS Team drill   Menu Pause"
	if paused and controls.using_pad and advanced_pad:
		info.text = "RS flick to dribble   /   Hold for layup   /   Dunk RT/R2 + RS   ↑ Two hands   ← → One hand   ↖ ↗ Windmill   ↙ ↘ Clutch"
	if paused and advanced_pad and athlete==1:
		info.text = "Explosive first step     RT/R2 + hold RS down or G    Tomahawk     RS diagonal up with sprint    Windmill"
	if paused and advanced_pad and athlete==2:
		info.text = "Power slam  RT/R2 + hold RS down or G      Boards  D-pad up / J      Blocks  D-pad down / K      Press twice to toss and jump"
	if paused:
		text = "Paused   /   Menu or Options to resume" if controls.using_pad else "Paused   /   Esc to resume"
	hud.team_mode = team!=null and team.enabled
	if vertical_solo:
		info.text=info.text.replace("Click RS Team drill   ","").replace("Y Dunk / Board","Y Dunk").replace("Click RS Team drill","")
	if match_play!=null:match_play.display(self)
	if vertical_solo and illustrated_guard!=null and is_inside_tree():
		pose_rig(player,illustrated_guard,5)
		if match_play!=null and match_play.enabled:
			for i in match_play.bots.size():
				var bot=match_play.bots[i]
				pose_rig(bot,bot.get_child(0),i)
	hud.pad = controls.using_pad
	hud.update_score(makes,attempts,text,clock)

func in_dunk_zone():
	return distance()<=DUNK_RANGES[athlete] and player.position.z>=RIM.z

func dunk_requested():
	return in_dunk_zone() and (Input.is_action_pressed("force_dunk") or Input.is_action_pressed("sprint"))

func stick_finish_range():
	# A sprint or R3 can enable a dunk beyond the last layup step.
	if dunk_requested(): return maxf(driving_range,DUNK_RANGES[athlete])
	return driving_range

func distance():
	return Vector2(player.position.x,player.position.z-RIM.z).length()

# Brake across the plant while building speed into the new lane. Splitting
# the axes avoids drifting down the old lane while the torso turns.
func plant_velocity(target: Vector3, dt: float) -> Vector3:
	var pace=velocity.length()
	if target.length_squared()<.0001:
		return velocity.move_toward(Vector3.ZERO,braking*(1.+.31*smoothstep(1.,sprint_speed,pace))*dt)
	var axis=target.normalized()
	var along=velocity.dot(axis)
	var across=velocity-axis*along
	var cut=smoothstep(.08,.95,1.-along/maxf(.01,pace))
	var traction=braking*lerpf(.56,1.23,cut)
	across=across.move_toward(Vector3.ZERO,traction*dt)
	var push=acceleration*(1.+.24*(1.-smoothstep(.1,run_speed,absf(along))))
	if along<0.:
		# Carry any unused part of this tick into the push-off.
		var stop_time=minf(dt,-along/(braking*1.37))
		along=move_toward(along,0.,braking*1.37*stop_time)
		dt-=stop_time
	along=move_toward(along,target.length(),dt*(braking if along>target.length() else push))
	return axis*along+across

func move(direction: Vector3, sprint: bool, dt: float):
	var facing = (Input.is_action_pressed("face_up") or (square_time>0 and not sprint)) and state==State.DRIBBLE
	var speed = 3.8 if facing else (sprint_speed if sprint else run_speed)
	if match_play!=null and match_play.enabled:
		speed*=match_play.pace(5)
	if state == State.GATHER:
		speed *= .32
	var reversing = maxf(0.,-velocity.normalized().dot(direction))
	var response = braking if direction.is_zero_approx() else acceleration+21.*reversing
	# Preserve the first stride on a drive. Cut the old sideways momentum
	# faster on a planted change of direction than on a gentle stick turn.
	if not vertical_solo and direction.length_squared()>.45 and velocity.length_squared()>2.25:
		var axis = direction.normalized()
		var slip = velocity.slide(axis)
		velocity -= slip*(1.-exp(-dt*6.))*smoothstep(.26,.91,slip.length()/speed)
	if green_hold and Input.is_action_pressed("sprint") and state==State.DRIBBLE:
		# Load the plant during the hold instead of running under the board.
		speed *= smoothstep(.65,1.58,distance())
		response = maxf(response,58.)
	if vertical_solo and not green_hold:
		velocity=plant_velocity(direction*speed,dt)
	else:
		velocity = velocity.move_toward(direction*speed,response*dt)
	if match_play!=null and match_play.enabled:
		velocity=match_play.edge_push(player.position,velocity,dt)
	player.position += velocity*dt
	player.position.x = clampf(player.position.x,-SIDELINE,SIDELINE)
	player.position.z = clampf(player.position.z,-5.2,DEEP_LIMIT)
	var face = RIM-player.position if facing or state == State.GATHER else direction
	if tracking_board: face = Vector3.FORWARD
	elif blocking and not deflected: face = Vector3.BACK
	if not face.is_zero_approx():
		var yaw_error = angle_difference(player.rotation.y,atan2(face.x,face.z))
		player.rotation.y += clampf(yaw_error*(1.-exp(-turn_speed*dt)),-18.*dt,18.*dt)

# A wrap caught behind the hips must travel around the body before rising.
func collect_ball(source: Vector3, target: Vector3, progress: float):
	var u = clampf(progress,0.,1.)
	if source.z>=.24:
		return source.lerp(target,smoothstep(0.,1.,u))
	var exit_side = signf(source.x) if absf(source.x)>.08 else hand
	var outside = Vector3(.82*exit_side,maxf(.63,source.y),.57)
	var corner = Vector3(exit_side*.96,source.y,source.z)
	if u<.56:
		# Route behind-the-back pickups around the hip at near-constant speed.
		var t = u/.56
		t = t*(1.22-.22*t)
		return source.lerp(corner,t).lerp(corner.lerp(outside,t),t)
	var across = (u-.56)/.44
	across += across*across*(1.-across)*.75
	var result = outside.lerp(target,across)
	if target.x*exit_side<0.:
		result.z += .18*sin(PI*across)
	return result

func begin(name_: String):
	recent_move = name_
	link_time = handle_duration(name_)+.61
	recent_cut = 0.
	recent_hesi = 0.
	if name_=="cross":
		recent_cut = .95
	if name_=="hesitate":
		recent_hesi = .94
	pickup_speed = carry_speed
	trick = name_
	fake = 0
	back_dir = Vector3(player.position.x,0,player.position.z-RIM.z).normalized()
	if back_dir.is_zero_approx():
		back_dir = Vector3.BACK
	recovery_time = 0.
	phase = 0
	origin = player.to_local(ball.position)
	feedback = MOVE_NAMES[trick]

func set_post(enabled):
	link_time = 0.
	posting = enabled
	post_action = ""
	post_time = 0.
	post_fake = 0.
	pending_finish = ""
	trick = ""
	queued = ""
	request = 0.
	feedback = "Post up" if enabled else "Ready"
	prompts(controls.using_pad)

func gather_post(dir: Vector3,turning: bool):
	if distance()<1.23:
		set_post(false)
		start_layup("Under rim",false)
		return
	finish.kind = ""
	automatic = false
	var toward = Vector3(-player.position.x,0,RIM.z-player.position.z).normalized()
	var up_under = post_fake>0 and distance()<hook_range
	set_post(false)
	post_shot = true
	gather_from = player.to_local(ball.position)
	post_turn = player.rotation.y
	hand = -post_side
	drift = Vector3.ZERO
	if dir.dot(toward)<-.42:
		style = "Fadeaway"
		drift = -toward*fade_speed
	elif up_under:
		style = "Up and under"
		drift = toward*clampf((distance()-1.3)*.92,0.,2.)+toward.cross(Vector3.UP)*post_side*.85
	elif distance()<=hook_range and not turning:
		style = "Jump hook"
	else:
		style = "Turnaround"
	lock_difficulty()
	velocity *= .22
	state = State.GATHER
	charge = 0

func post_play(dir: Vector3,dt: float):
	var outward = Vector3(player.position.x,0,player.position.z-RIM.z).normalized()
	if outward.is_zero_approx():
		outward = Vector3.BACK
	var right = Vector3(outward.z,0,-outward.x)
	var aim = dir.dot(right)
	var shoot = shot_pressed()
	var slam = Input.is_action_just_pressed("dunk") or (shoot and turbo_finish() and (distance()<=1.35 or post_action=="Drop step"))
	if slam:
		shoot = false
	if post_action.is_empty():
		if absf(aim)>.25:
			post_side = signf(aim)
		if Input.is_action_just_pressed("cross") or flick=="cross":
			post_action = "Pivot"
		elif Input.is_action_just_pressed("wrap") or flick=="wrap":
			post_action = "Drop step"
		elif Input.is_action_just_pressed("hesitate") or flick=="hesitate":
			post_action = "Shimmy"
		if not post_action.is_empty():
			pivot_yaw = player.rotation.y
			pivot_anchor = player.position+player.basis.x*.24*post_side
			post_time = 0
			feedback = post_action
			velocity = Vector3.ZERO
	if not post_action.is_empty():
		if shoot or slam:
			pending_finish = "shoot" if shoot else "dunk"
		post_time = minf(1.,post_time+dt/(.36 if post_action=="Shimmy" else .44))
		var t = smoothstep(0.,1.,post_time)
		if post_action=="Shimmy":
			player.rotation.y = pivot_yaw+post_side*.78*sin(TAU*t)
		else:
			player.rotation.y = pivot_yaw+post_side*PI*t
			player.position = pivot_anchor-player.basis.x*.24*post_side
			if post_action=="Drop step":
				player.position -= Vector3(sin(pivot_yaw),0,cos(pivot_yaw))*minf(1.15,maxf(0.,pivot_anchor.distance_to(Vector3(0,0,RIM.z))-1.))*smoothstep(.48,1.,t)
		player.position = player.position.clamp(Vector3(-SIDELINE,0,-5.2),Vector3(SIDELINE,0,DEEP_LIMIT))
		if post_time<1:
			return
		var action = post_action
		post_action = ""
		shoot = pending_finish=="shoot"
		slam = pending_finish=="dunk"
		pending_finish = ""
		if action!="Shimmy":
			if shoot:
				gather_post(dir,action=="Pivot")
				return
			set_post(false)
			if slam:
				request = .35
				if action=="Drop step":
					if athlete==2 and in_dunk_zone():
						start_dunk()
						return
					velocity = -outward*3.
			return
	if shoot:
		gather_post(dir,false)
		return
	if slam:
		if athlete==2 and in_dunk_zone():
			set_post(false)
			start_dunk()
			return
		if distance()<=1.35 and player.position.z>RIM.z-.1:
			set_post(false)
			start_layup("Scoop",true)
		else:
			feedback = "Get closer or drop step first"
		return
	var backing = dir.dot(outward)<-.25
	var beat = .5-.5*cos(bounce*2.)
	var target = dir*backdown_speed*(1.48 if athlete==2 else 1.)*(.62+.68*beat if backing else .87)
	if distance()<.95 and backing:
		target -= outward*target.dot(outward)
	velocity = velocity.move_toward(target,dt*24.)
	player.position = (player.position+velocity*dt).clamp(Vector3(-SIDELINE,0,-5.2),Vector3(SIDELINE,0,DEEP_LIMIT))
	player.rotation.y = lerp_angle(player.rotation.y,atan2(outward.x,outward.z)+.28*post_side,1.-exp(-16.*dt))
	if post_fake<=0:
		feedback = "Backdown" if backing else "Post up"

func shot_pressed():
	if flick=="shoot" or Input.is_action_just_pressed("shoot"):
		stick_release = flick=="shoot"
		return true
	return false

func turbo_finish():
	return advanced_pad and controls.using_pad and Input.is_action_pressed("sprint")

# The next move owns the receiving hand before a sprint can cancel recovery.
# Wraps must clear the hips and doubles must finish their second bounce.
func receive_phase():
	match trick:
		"wrap","double","stutter": return [.835,.86,.89][athlete]
		"hesitate": return [.46,.48,.61][athlete]
		"stepback": return [.8,.83,.88][athlete]
	return [.675,.72,.795][athlete]

func handle(dir,dt):
	if Input.is_action_just_pressed("hold_post"):
		trigger_post = true
		set_post(true)
		post_side = hand
	elif Input.is_action_just_pressed("post"):
		trigger_post = false
		set_post(not posting)
		post_side = hand
	if posting:
		post_play(dir,dt)
		return
	if Input.is_action_just_pressed("power_finish") and in_dunk_zone():
		start_dunk()
		return
	if flick=="shoot" and green_hold and Input.is_action_pressed("sprint"):
		# If the runner cleared the baseline during the hold, use the final
		# legal plant to orient the takeoff without teleporting the player.
		start_dunk("Signature",-1.,true)
		return
	if flick=="finish" and athlete!=Athlete.CHIMP and not (started_in_dunk_range and dunk_requested()) and held_zone==Zone.OUT:
		# Releasing the dunk modifier outside layup range leaves a dribble.
		var stick = controls.finish_axis
		if absf(stick.x)>.41 and absf(stick.y)>.41:
			flick = "wrap" if stick.y>0 else ("inout" if stick.x<0 else "scissor")
		else:
			flick = "cross" if absf(stick.x)>absf(stick.y) else "hesitate"
	if flick=="finish":
		var axis = controls.finish_axis
		var diagonal = absf(axis.x)>.41 and absf(axis.y)>.41
		if dunk_requested() and (athlete==Athlete.CHIMP or started_in_dunk_range):
			var style_name = "Two hands"
			if diagonal:
				style_name = "Windmill" if axis.y<0 else "Clutch dunk"
			elif absf(axis.x)>absf(axis.y):
				style_name = "Left hand" if axis.x<0 else "Right hand"
			start_dunk(style_name,axis.x)
		else:
			var choice = "Long stride"
			if diagonal:
				if axis.y<0:
					choice = "Eurostep" if axis.x<0 else "Split Euro"
				else:
					choice = "Reverse" if axis.x<0 else "Delayed scoop"
			elif absf(axis.x)>absf(axis.y):
				choice = "Scoop" if axis.x<0 else "Inside hand"
			start_layup(choice,true)
		return
	var move_input = flick if flick in MOVE_NAMES else ""
	for action in ["cross","wrap","hesitate","stepback","inout","scissor"]:
		if vertical_solo and action=="wrap":continue
		if Input.is_action_just_pressed(action):
			move_input = action
	if move_input!="":
		if trick.is_empty():
			begin(move_input)
		elif move_input==trick and phase<.86 and trick in ["cross","hesitate"]:
			# Continue from the current ball position into a faster counter.
			queued = ""
			begin("double" if trick=="cross" else "stutter")
		else:
			queued = move_input
	var shoot = shot_pressed()
	if pickup_buffer>0 and Input.is_action_pressed("shoot"):
		pickup_buffer = 0.
		stick_release = false
		shoot = true
	if Input.is_action_just_pressed("dunk"):
		request = .35
		feedback = "Drive closer to finish"
	var drive = velocity.dot(Vector3(-player.position.x,0,RIM.z-player.position.z).normalized())
	var linked = link_time>0. and recent_move in COUNTERS
	var simple_x = controls.using_pad and not advanced_pad
	var can_layup = distance()<=driving_range+.00001
	if athlete!=Athlete.CHIMP and flick=="shoot":
		can_layup = held_zone!=Zone.OUT
	if shoot and velocity.length()>=ChimpZones.MOVE_MIN and (can_layup or held_zone!=Zone.OUT):
		start_layup(pick_finish(drive),simple_x or turbo_finish() or stick_release)
		return
	if shoot and stick_release and can_layup and (recent_cut>0. or recent_hesi>0.):
		start_layup(pick_finish(drive),turbo_finish())
		return
	if shoot and linked and can_layup and not simple_x:
		start_layup(COUNTERS[recent_move],turbo_finish())
		return
	# Sprint may assist timing, but only a deliberate dunk input changes the finish.
	if (request>0 or (shoot and turbo_finish())) and can_layup:
		start_layup(pick_finish(drive),true)
		return
	request = maxf(0,request-dt)
	if shoot:
		trick = ""
		queued = ""
		request = 0
		post_shot = false
		automatic = false
		choose_shot(dir,can_layup)
		gather_from = player.to_local(ball.position)
		state = State.GATHER
		charge = 0
		return
	if trick.is_empty():
		move(dir,Input.is_action_pressed("sprint"),dt)
		return
	phase = minf(1,phase+dt/handle_duration(trick))
	var lateral = player.basis.x*(-hand)
	var burst = sin(PI*smoothstep(.24,1.,phase))
	if athlete==Athlete.LEOPARD:
		burst = sin(PI*smoothstep(.29,.96,phase))
	elif athlete==Athlete.GORILLA:
		burst = pow(maxf(0.,sin(PI*smoothstep(.15,1.,phase))),.78)
	var target = dir*[3.9,4.6,3.1][athlete]+lateral*cut_speed*burst*[1.,1.09,.76][athlete]
	if trick=="stepback":
		player.rotation.y = lerp_angle(player.rotation.y,atan2(-back_dir.x,-back_dir.z),1-exp(-turn_speed*dt))
		target = back_dir*7.6*sin(phase*PI)+dir*1.1
	elif trick=="hesitate":
		target = dir*(.45+burst*8.)
		if vertical_solo:target=dir*(.22+9.3*sin(PI*smoothstep(.39,1.,phase)))
	elif trick=="inout":
		target = dir*(1.8+4.5*burst)+lateral*(2.3*sin(phase*TAU)-2.1*burst)
	elif trick=="scissor":
		target = dir*(2.2+3.6*burst)+lateral*4.1*burst
	elif trick=="double":
		target = dir*3.1+lateral*4.7*sin(TAU*phase)
	elif trick=="stutter":
		target = dir*(.65+1.6*pow(sin(TAU*phase),2)+5.4*smoothstep(.55,.9,phase))
	# Let the receiving foot carry speed through the last beat.
	if athlete==Athlete.LEOPARD:
		target += dir*1.52*sin(PI*smoothstep(.46,1.,phase))
	elif athlete==Athlete.GORILLA:
		target *= .86
	var receive = receive_phase()
	var driving = Input.is_action_pressed("sprint") and dir.length_squared()>.49 and queued=="" and not green_hold and trick!="stepback"
	var exit_start = receive-.12 if driving else .76
	var exit_end = receive+.075 if driving else 1.
	var exit = smoothstep(exit_start,exit_end,phase)
	if trick!="stepback" and dir.length_squared()>.04:
		var pace = sprint_speed if driving else run_speed
		target = target.lerp(dir*pace,exit if driving else .74*exit)
	# Chimp cuts across his plant, leopard accelerates along the lane,
	# gorilla carries more of the initial direction into a change of line.
	var response = lerpf(53.,68.,burst)
	if driving:
		var alignment = velocity.normalized().dot(dir.normalized())
		var push = [74.,lerpf(48.,89.,smoothstep(.15,.85,alignment)),41.][athlete]
		response = lerpf(response,push,exit)
	velocity = velocity.move_toward(target,dt*response)
	player.position += velocity*dt
	player.position.x = clampf(player.position.x,-SIDELINE,SIDELINE)
	player.position.z = clampf(player.position.z,-5.2,DEEP_LIMIT)
	# Link at the receiving hand, avoiding a return to the idle bounce.
	if phase>=1. or (queued!="" and phase>=receive) or (driving and phase>=exit_end):
		if trick in ["cross","wrap","scissor"]:
			hand *= -1
		trick = ""
		recovery_duration = [.125,.115,.145][athlete] if driving else .095
		recovery_time = recovery_duration
		recovery_start = player.to_local(ball.position)
		bounce = 0
		if queued!="":
			begin(queued)
			queued = ""
		else:
			var next_finish = ("Eurostep" if finish_band()==Zone.DARK else "Scoop") if vertical_solo else COUNTERS.get(recent_move,"")
			feedback = MOVE_NAMES[recent_move]+"  /  "+next_finish if recent_move in COUNTERS and distance()<=driving_range else "Ready"

func pick_finish(drive):
	if athlete==1 and drive>3.6 and distance()>1.8: return "Long stride"
	if athlete==2 and drive>1. and distance()>1.4: return "Stride stop"
	if link_time>0. and recent_move in COUNTERS:
		return COUNTERS[recent_move]
	if recent_cut>0 and distance()>1.55:
		return "Eurostep"
	if recent_hesi>0:
		return "Wrong foot"
	if absf(player.position.x)>1.3 and absf(player.position.z-RIM.z)<.85:
		return "Reverse"
	if velocity.length()>3.5 and drive<1.55:
		return "Off balance"
	if distance()<1.85 or drive<1.65:
		return "Scoop"
	if absf(player.position.x)>1.5 and player.position.z>RIM.z+1.85:
		return "High arc"
	if absf(player.position.x)>1.2:
		return "Inside hand"
	return "Long stride" if drive>5. else "Left extension"

func start_layup(kind,auto):
	pickup_speed = carry_speed
	var zone = held_zone if held_zone!=Zone.OUT else ChimpZones.at(player.position,RIM)
	if vertical_solo:
		kind = "Eurostep" if distance()>ChimpZones.LIGHT_RADIUS+.00001 else "Scoop"
	elif zone==Zone.DARK and athlete==Athlete.CHIMP:
		kind = ChimpZones.outer_finish(kind,recent_cut>0.,velocity.normalized().dot(player.basis.x))
	link_time = 0.
	trick = ""
	queued = ""
	request = 0.
	post_shot = false
	automatic = auto
	gather_from = player.to_local(ball.position)
	charge = 0.
	state = State.GATHER
	style = "Driving layup"
	finish.plan("Under rim" if not vertical_solo and distance()<1.23 else kind,player.position,RIM,athlete)
	finish.entry_velocity = velocity.limit_length(sprint_speed)
	hand = finish.hand
	lock_difficulty()

func choose_shot(dir: Vector3,allow_layup=true):
	pickup_speed = carry_speed
	if distance()<1.23:
		start_layup("Under rim",false)
		return
	finish.kind = ""
	hand = preferred_hand
	var toward = Vector3(-player.position.x,0,RIM.z-player.position.z).normalized()
	var drive = velocity.dot(toward)
	var lateral = velocity-toward*drive
	style = "Set shot"
	drift = Vector3.ZERO
	if dir.dot(toward)<-.45 or drive < -2.:
		style = "Fadeaway"
		drift = -toward*fade_speed+lateral*.14
	elif allow_layup and distance()<=driving_range and (drive>1.6 or (distance()<3.2 and velocity.length()>3.5)):
		start_layup(pick_finish(drive),false)
		return
	elif distance()<layup_range:
		style = "Close finish"
	elif lateral.length()>2.5:
		style = "Leaning jumper"
		drift = lateral.limit_length(2.1)
	elif velocity.length()>1.:
		style = "Pull-up"
		drift = velocity*.13

	lock_difficulty()

# Sample before gathering brakes the player. Keep the displayed target fixed until release.
func lock_difficulty():
	meter_side = -1. if player.position.x<0. else 1.
	var range_cost = smoothstep(3.,10.,distance())
	var movement = smoothstep(.35,sprint_speed,velocity.length())
	var balance = 1.
	match style:
		"Close finish","Driving layup","Up and under":
			balance = 1.4
			movement *= .35
		"Fadeaway":
			balance = .74
		"Leaning jumper":
			balance = .81
		"Turnaround":
			balance = .9
		"Jump hook":
			balance = 1.1
	if athlete==2 and distance()>4.: balance *= .68
	if athlete==2 and style=="Jump hook": balance *= 1.12
	shot_factor = maxf(.24,balance*lerpf(1.,deep_multiplier,range_cost)*lerpf(1.,moving_multiplier,movement))

func shot_step(dt):
	if finish.kind!="":
		step_layup(dt)
		return
	var toward = RIM-player.position
	var yaw = atan2(toward.x,toward.z)
	if post_shot:
		if style=="Jump hook":
			yaw -= hand*1.06
		var delta = angle_difference(post_turn,yaw)
		if absf(delta)>2.4 and signf(delta)!=post_side:
			delta += TAU*post_side
		player.rotation.y = post_turn+delta*smoothstep(0.,.41,charge)
	else:
		player.rotation.y += clampf(angle_difference(player.rotation.y,yaw)*(1.-exp(-turn_speed*dt)),-15.*dt,15.*dt)
	if not launched:
		velocity = velocity.move_toward(drift,dt*braking)
		if charge>=ideal-.24 and charge<ideal-.14:
			launched = true
			velocity = drift
			rise = 5.35 if style=="Driving layup" else [4.4,4.92,4.15][athlete]
	if launched:
		player.position.y += rise*dt-jump_gravity*dt*dt*.5
		rise -= jump_gravity*dt
		if player.position.y<=0:
			player.position.y = 0
			launched = false
			landing_time = .23
			rise = 0
			velocity *= .42
	player.position += velocity*dt
	player.position.x = clampf(player.position.x,-SIDELINE,SIDELINE)
	player.position.z = clampf(player.position.z,-5.2,DEEP_LIMIT)

func step_layup(dt):
	var t = finish.clock+dt
	finish.pose(t)
	var point = finish.path(t)
	var target_yaw = atan2(finish.forward.x,finish.forward.z)+finish.turn
	player.rotation.y += clampf(angle_difference(player.rotation.y,target_yaw)*(1.-exp(-22.*dt)),-16.*dt,16.*dt)
	var old = player.position
	player.position.x = clampf(point.x,-SIDELINE,SIDELINE)
	player.position.z = clampf(point.z,-5.2,DEEP_LIMIT)
	velocity = Vector3(player.position.x-old.x,0,player.position.z-old.z)/dt
	if t>=finish.plant and not finish.airborne:
		finish.airborne = true
		launched = true
		rise = 4.25 if finish.kind=="Scoop" else [4.72,5.18,4.55][athlete]
	if launched:
		player.position.y += rise*dt-jump_gravity*dt*dt*.5
		rise -= jump_gravity*dt
		if player.position.y<=0:
			player.position.y = 0
			launched = false
			landing_time = .23
			rise = 0.
			velocity *= .4

func start_dunk(kind="Signature",axis=-1.,from_hold=false):
	if not in_dunk_zone() and not (from_hold and green_hold):
		start_layup("Long stride",true)
		return
	pickup_speed = carry_speed
	if kind=="Signature": kind = ["Left hand","Tomahawk","Power slam"][athlete]
	if athlete==2 and kind=="Two hands": kind = "Power slam"
	dunk_kind = kind
	hand = -1. if kind in ["Right hand","Tomahawk"] or (kind=="Windmill" and axis>0.) else 1.
	finish.kind = ""
	trick = ""
	queued = ""
	request = 0.
	dunk = 0.
	approach_start = player.position
	dunk_entry = velocity.limit_length(sprint_speed)
	dunk_from = player.to_local(ball.position)
	dunk_catch = .235 if dunk_from.z<.24 else clampf(.145+.055*absf(dunk_from.x-.37*hand)+.046*maxf(0.,1.-dunk_from.y),.15,.23)
	var base = Vector3(0,0,RIM.z)
	var away = (green_start if from_hold else player.position)-base
	dunk_out = Vector3(away.x,0,maxf(.76,away.z)).normalized()
	if dunk_out.z<.74:
		dunk_out = Vector3(signf(dunk_out.x)*.66,0,.752).normalized()
	landing = base+dunk_out*.68
	takeoff = base+dunk_out*clampf(away.length(),.94,TAKEOFF_RANGES[athlete])
	var run = approach_start.distance_to(takeoff)
	approach_time = run/6.35 if run>.09 else 0.
	if dunk_from.z<.24:
		approach_time = maxf(.11,approach_time)
	if dunk_entry.length()>1.:
		approach_time = maxf(.105,approach_time)
	if approach_time==0.:
		takeoff = approach_start
	velocity = Vector3.ZERO
	feedback = kind

func update_dunk(dt):
	dunk += dt
	var t = dunk-approach_time
	var yaw = atan2(-dunk_out.x,-dunk_out.z)
	player.rotation.y += clampf(angle_difference(player.rotation.y,yaw)*(1.-exp(-21.*dt)),-15.*dt,15.*dt)
	var carry = Vector3(.12*hand if dunk_kind in ["Two hands","Clutch dunk","Power slam"] else .37*hand,1.07,.58)
	if t<0.:
		var u = dunk/approach_time
		player.position = approach_start.lerp(takeoff,smoothstep(0.,1.,u))+dunk_entry*dunk*(1.-u)*(1.-u)+(landing-takeoff)*(1.55/.56)*approach_time*u*u*(u-1.)
		carry.y -= .21*sin(PI*u)
	else:
		var approach = 1.-pow(1.-minf(t/.56,1.),1.55)
		player.position = takeoff.lerp(landing,approach)
		var lift = clampf((t-.13)/.73,0,1)
		if athlete==Athlete.LEOPARD: lift = clampf((t-.09)/.82,0.,1.)
		if athlete==Athlete.GORILLA: lift = clampf((t-.16)/.67,0.,1.)
		player.position.y = [1.12,1.36,1.04][athlete]*4*lift*(1.-lift)
	if t<.54:
		var local = receive_ball(dunk_from,carry,dunk,dunk_catch)
		var rise_mix = smoothstep(maxf(.12,dunk_catch*.78-approach_time),.435,t)
		var high = Vector3(.47*hand,2.14,.125)
		if athlete==Athlete.LEOPARD and dunk_kind=="Two hands":
			# A low double pump before the two-hand extension.
			local = local.lerp(Vector3(0,.79,.73),smoothstep(.04,.19,t))
			high = Vector3(0,1.93,.25)
			rise_mix = smoothstep(.19,.417,t)
		elif dunk_kind=="Tomahawk":
			var wind = smoothstep(.035,.255,t)*(1.-smoothstep(.325,.44,t))
			local = local.lerp(Vector3(.52*hand,1.98,-.235),wind)
			high = Vector3(.49*hand,1.96,.22)
			rise_mix = smoothstep(.29,.435,t)
		elif dunk_kind=="Power slam":
			local.y -= .22*sin(PI*clampf(t/.24,0.,1.))
			high = Vector3(0,2.21,.21)
			rise_mix = smoothstep(.15,.37,t)
		elif dunk_kind=="Two hands":
			high = Vector3(0,2.155,.105)
		elif dunk_kind=="Clutch dunk":
			high = Vector3(0,2.155,.105)
			local = local.lerp(Vector3(0,.73,.62),smoothstep(.075,.21,t))
			rise_mix = smoothstep(.215,.429,t)
		elif dunk_kind=="Windmill":
			var sweep = smoothstep(.045,.435,t)
			local = local.lerp(Vector3(hand*(.39+.65*sin(PI*sweep)),1.36-.64*cos(PI*sweep),.42-.34*sweep),smoothstep(.015,.14,t))
			rise_mix = smoothstep(.32,.435,t)
		if athlete==Athlete.LEOPARD and dunk_kind!="Tomahawk":
			high.y = minf(high.y,1.99)
			if dunk_kind=="Windmill":
				local.z += .18*sin(PI*clampf(t/.405,0.,1.))
		elif athlete==Athlete.GORILLA and dunk_kind!="Power slam":
			local.x *= .79
			local.y -= .145*sin(PI*clampf(t/.24,0.,1.))
			high.y += .08
		var path = local.lerp(high,rise_mix)
		if dunk_kind==["Left hand","Tomahawk","Power slam"][athlete]:
			var signature = Tracks.pose(Tracks.FINISH[athlete],t/.435,hand)
			path = path.lerp(signature,smoothstep(.0,.13,t))
		var lifted = player.to_global(path)
		# Keep the ball on the approach side of the hoop until above the iron.
		var radial = Vector3(lifted.x,0,lifted.z-RIM.z)
		if t>.13:
			var safe = Vector3(radial.x,0,maxf(.23,radial.z))
			if safe.length()<.67:
				safe = safe.normalized()*.67
			lifted += (safe-radial)*smoothstep(.13,.27,t)
		var over = smoothstep(.435,.54,t)
		ball.position = follow_pickup(lifted.lerp(RIM+Vector3.UP*.195,over),dunk,dt)
		ball.position.y += .095*sin(PI*over)
	elif state==State.DRIBBLE:
		ball.position = RIM+Vector3.UP*.195
		motion = Vector3.DOWN*3.8
		eligible = true
		attempts += 1
		age = 0
		state = State.FLIGHT
		feedback = dunk_kind
	if t>=(1.03 if athlete==1 else .99):
		dunk = -1.

func animate_player(dt):
	var gait = velocity
	if dt>0. and ground.position.y>0.:
		var displacement = player.position-ground.position
		displacement.y = 0.
		if displacement.length()<.5:
			gait = displacement/dt
	var speed = gait.length()
	var pace = clampf(speed/sprint_speed,0.,1.)
	if vertical_solo and speed>.5 and trick=="" and not posting:
		bounce += dt*PI*speed/clampf(.75+speed*.20,1.,2.25)
	else:
		bounce += dt*[1.,1.07,.88][athlete]*(5.25+.42*speed+.43*sin(clock*3.17)+.24*cos(stride))
	var lateral_stride = absf(player.basis.x.dot(gait.normalized()))
	stride += dt*speed*TAU*art.stance_fraction(speed,lateral_stride)/art.step_length(speed,lateral_stride)
	jump = maxf(0,jump-dt)
	var air = minf(1.,player.position.y/.61)
	var change = (last_velocity-velocity).length()
	var acceleration_dir = (velocity-last_velocity)/maxf(.001,dt)
	cut_lean = cut_lean.lerp((acceleration_dir/46.).limit_length(1.),1.-exp(-13.*dt))
	last_velocity = velocity
	plant = maxf(plant-dt*5.,clampf((change-.5)*1.4,0,.7))
	var dip = .29+.063*sin(clock*3.5)+plant*.48+.64*sin(PI*landing_time/.23)
	var lean = hand*.21*sin(bounce+.3)+.14*sin(stride)*pace
	if state==State.DRIBBLE and not posting and trick=="" and dunk<0:
		lean += .56*player.basis.x.dot(cut_lean)
		dip += .32*cut_lean.length()
	var side = hand
	var reach = 0.
	var follow = smoothstep(.06,.28,jump)
	if athlete==Athlete.LEOPARD: follow = smoothstep(.035,.21,jump)
	elif athlete==Athlete.GORILLA: follow = smoothstep(.13,.36,jump)
	art.two_hands = dunk>=0 and dunk_kind in ["Two hands","Clutch dunk","Power slam"]
	if dunk>=0:
		air = player.position.y/[1.12,1.36,1.04][athlete]
		var beat = dunk-approach_time
		dip = sin(PI*clampf(beat/.16,0,1))+.8*sin(PI*clampf((beat-.81)/.18,0,1))
		var secure = smoothstep(0.,dunk_catch,dunk)
		side = lerpf(clampf(dunk_from.x/.45,-1.,1.),hand,secure)
		reach = smoothstep(.0,.105,dunk)*(1. if art.two_hands else .54*(1.-smoothstep(.04,.25,beat)))
		lean = hand*(.62 if dunk_kind=="Windmill" else .27)*sin(PI*clampf(beat/.54,0.,1.))
		follow = (1.-smoothstep(.55,.79,beat)) if beat>=.54 else 0.
	elif state == State.DRIBBLE:
		player.position.y = 0
		var cycle = fposmod(bounce/PI+.5,1.)
		var h = 4.*cycle*(1.-cycle)
		stance_weight = move_toward(stance_weight,1. if Input.is_action_pressed("face_up") else 0.,dt*9.)
		var stance = stance_weight
		dip += stance*.37
		var local = Tracks.pose(Tracks.BOUNCE[athlete],cycle,hand)
		local.x += (.06*stance+.045*sin(bounce*1.37))*hand
		local.y = RADIUS+maxf(0.,(.79+.075*sin(clock*3.)-.13*stance-.09*pace)*local.y)
		local.z += pace*(.31-.16*h)
		if vertical_solo:
			# Present the bounce alongside the drawn hand in camera space.
			var facing_axis=player.basis.z.x
			var carry_sign=signf(facing_axis) if absf(facing_axis)>.4 else signf(player.basis.x.x*hand)
			var pocket=Vector3(.82*carry_sign,local.y,.13)
			local=player.basis.inverse()*pocket
		if recovery_time>0.:
			recovery_time = maxf(0.,recovery_time-dt)
			var mix = smoothstep(0.,1.,1.-recovery_time/recovery_duration)
			local = collect_ball(recovery_start,local,1.-recovery_time/recovery_duration)
			if recovery_duration>.1:
				if recovery_start.z>=.24:
					local.z += .19*sin(PI*mix)
				dip += .68*sin(PI*mix)
		if posting:
			var swing = sin(PI*post_time) if post_action!="" else 0.
			dip += .5+.26*swing
			lean = -.35*hand+.38*post_side*swing
			local = Vector3(.62*hand,.18+.61*h,.51)
			if post_action!="":
				local = local.lerp(Vector3(.21*hand,1.04,.62),minf(1.,swing*3.))
				reach = swing
		if fake>0:
			var t = 1.-fake/.24
			local = origin.lerp(local,smoothstep(0.,1.,t))+Vector3.UP*.44*sin(PI*t)
			reach = sin(PI*t)
			dip += .4*t
		if trick!="":
			var u = smoothstep(.14,.85,phase)
			var low = sin(phase*PI)
			dip += low*1.03
			if trick=="inout":
				var sell = sin(PI*smoothstep(.02,.75,phase))
				local = Vector3(hand*(.81-.77*sell+.255*sin(PI*smoothstep(.48,1.,phase))),.18+.87*absf(cos(PI*phase)),.51+.27*sell)
				lean = hand*(1.26*sin(TAU*phase+.93)-.28)*low
			elif trick=="scissor":
				side = hand*(1.-2.*smoothstep(.29,.72,phase))
				local = Vector3(.91*side,.18+.83*absf(cos(PI*phase)),.52+.31*low)
				lean = side*1.56*low
				dip += .25*low
			elif trick=="double":
				side = hand*cos(TAU*phase)
				local = Vector3(.86*side,.18+.81*absf(cos(TAU*phase)),.55+.21*absf(sin(TAU*phase)))
				lean = side*1.46*low
			elif trick=="stutter":
				var beat = absf(cos(TAU*phase))
				local = Vector3(hand*(.69+.23*beat),.18+(.62+.27*phase)*beat,.57+.17*low)
				dip = .22+.93*(1.-beat)
				lean = hand*.86*sin(TAU*phase)
			elif trick=="stepback":
				local = Vector3(hand*(.7-.38*low),.18+.83*absf(cos(phase*PI)),.56)
				dip = .65*sin(PI*clampf(phase*2,0,1))+.4*smoothstep(.7,1.,phase)
				lean = -.69*hand*low
			elif trick=="hesitate":
				local = Vector3(hand*(.65+.31*low),1.02+.31*low,.48)
				lean = hand*low*1.12
				dip = -.12*low+.95*smoothstep(.28,.62,phase)*(1.-smoothstep(.65,1.,phase))
				reach = .42*sin(PI*clampf(phase/.55,0.,1.))
			else:
				side = hand*(1.-2.*u)
				lean = side*low*2.12+.22*hand*sin(phase*TAU)
				# Stay wide until the ball clears the hip and trailing shoe.
				var depth = .5+.27*low
				var width = .94
				if trick=="wrap":
					depth = .5-1.34*smoothstep(.0,.37,minf(phase,1.-phase))
					width += .21*low
				local = Vector3(width*side,RADIUS+.83*absf(cos(phase*PI)),depth)
			# The leopard reaches into space. The center protects a lower bounce.
			if athlete==Athlete.LEOPARD:
				var sweep_out = sin(TAU*phase)*low
				if trick in ["inout","cross","double"]: local.z += .13*low
				if trick=="hesitate": local.y += .115*low
				if trick=="stepback": lean -= .32*hand*low
				lean += .28*hand*sweep_out
				local.x *= 1.+.09*low
				local.z += .08*low if trick!="wrap" else -.05*low
				local.y = RADIUS+(local.y-RADIUS)*(1.+.11*low)
			elif athlete==Athlete.GORILLA:
				if trick in ["cross","double","scissor"]:
					local.x *= 1.-.18*low
					dip += .16*low
				if trick=="hesitate":
					local.z += .13*low
					lean -= .36*hand*low
				local.y = RADIUS+(local.y-RADIUS)*.85
				local.z += .11*low if trick!="wrap" else -.07*low
				local.x += .055*side
			if trick=="cross":
				local = Tracks.pose(Tracks.CROSS[athlete],phase,hand)
				local.y = RADIUS+maxf(local.y,.6*absf(cos(PI*phase)))
				side = clampf(local.x/.42,-1.,1.)
				lean = hand*sin(TAU*phase)*[1.02,.74,.49][athlete]
			var pickup = .31 if origin.y<.55 else .225
			local = receive_ball(origin,local,phase*handle_duration(trick),pickup*handle_duration(trick))
			# Short floor contact at either end of a fast bounce.
			if trick in ["double","stutter","inout","scissor","wrap","cross","stepback"]:
				var beats = 2. if trick in ["double","stutter"] else 1.
				var tick = phase*beats
				if absf(tick-roundf(tick-.5)-.5)<=dt*.5*beats/handle_duration(trick):
					local.y = RADIUS
		ball.position = player.to_global(local)
	elif state==State.GATHER:
		recovery_time = 0.
		reach = smoothstep(0.,.2,charge)
		dip = .76*sin(PI*clampf(charge/(ideal-.24),0,1))
		if style in ["Driving layup","Jump hook","Up and under"]:
			reach *= 1.-smoothstep(.27,.53,charge)
		var pocket = Vector3(.21*hand,1.06,.65)
		if style=="Jump hook":
			pocket = Vector3(.67*hand,1.08,.37)
		elif style=="Up and under":
			pocket = Vector3(-.49*hand,.72,.62)
			dip += .32*sin(PI*clampf(charge/.45,0,1))
		var extension = smoothstep(.17,ideal,charge)
		var jumper = not post_shot and finish.kind==""
		if jumper:
			var shot_phase = clampf(charge/ideal,0.,1.)
			pocket = Tracks.pose(Tracks.SHOT[athlete],shot_phase,hand)
			extension = smoothstep(.76,1.,shot_phase)
			dip = [ .79,.61,.94 ][athlete]*sin(PI*clampf(shot_phase/[.61,.49,.7][athlete],0.,1.))
			lean = hand*[.43,.25,.07][athlete]*sin(PI*shot_phase)
			reach *= 1.-smoothstep([.52,.68,.81][athlete],1.,shot_phase)
		if finish.kind!="":
			pocket = finish.pocket(charge)
			extension = finish.reach
			dip = .89*absf(sin(TAU*minf(charge/finish.plant,1.)))
			lean = clampf(finish.turn*1.15,-1.32,1.32)
		if not jumper and athlete==Athlete.LEOPARD:
			pocket.y += .16*sin(PI*clampf(charge/.47,0.,1.))
			pocket.z += .075*(1.-extension)
		elif not jumper and athlete==Athlete.GORILLA:
			pocket.x *= .81
			pocket.z += .09
			dip += .24*sin(PI*clampf(charge/.38,0.,1.))
		var catch_time = .295 if gather_from.z<.24 else lerpf(.205,.145,smoothstep(.28,1.,gather_from.y))
		catch_time = maxf(catch_time,minf(.24,gather_from.distance_to(pocket)*.137))
		var gather = receive_ball(gather_from,pocket,charge,catch_time) if finish.kind!="" or jumper else collect_ball(gather_from,pocket,charge/catch_time)
		side = lerpf(clampf(gather_from.x/.45,-1.,1.),hand,smoothstep(0.,catch_time,charge))
		if gather_from.z<.24:
			reach *= smoothstep(.1,.22,charge)
		if finish.kind in ["Eurostep","Split Euro"]:
			# Follow the actual pocket across both hips before releasing the guide hand.
			side = lerpf(clampf(gather.x/.39,-1.,1.),hand,smoothstep(.31,.49,charge))
			reach *= 1.-.64*smoothstep(.12,.47,absf(gather.x))
		var held_ball = gather.lerp(release_point(),extension)
		# Keep a forward bow as the ball travels across a lowered chest.
		if finish.kind!="":
			var crossing = 1.-smoothstep(.08,.5,absf(held_ball.x))
			var pickup = smoothstep(0.,.08,charge)*(1.-smoothstep(.06,.7,extension))
			if gather_from.z>=.24 or charge>.19:
				held_ball.z += crossing*pickup*maxf(0.,.694-held_ball.z)
		if finish.kind=="Reverse":
			held_ball.z += .2*sin(PI*extension)
		ball.position = follow_pickup(player.to_global(held_ball),charge,dt) if finish.kind!="" or jumper else player.to_global(held_ball)
	if launched:
		lean = clampf(player.basis.x.dot(drift)*.28,-.7,.7)*air
		if finish.kind!="":
			lean = (1.04 if finish.kind=="Off balance" else .57)*air
			if finish.kind=="Split Euro":
				lean *= -1.
			if finish.kind=="Reverse":
				lean *= -finish.side
	art.gather = clampf(finish.clock/finish.plant,0.,1.) if finish.kind!="" and state==State.GATHER else -1.
	art.wrong_foot = finish.kind in ["Wrong foot","Split Euro"]
	if dunk>=0. and dunk>=approach_time:
		art.gather = clampf((dunk-approach_time)/.16,0.,1.)
		art.wrong_foot = dunk_kind=="Windmill"
	art.stop_weight = smoothstep(.2,.86,art.gather) if art.two_hands and art.gather>=0. else 0.
	if art.gather>=0. and finish.kind=="Stride stop":
		art.stop_weight = smoothstep(.33,.87,art.gather)
		dip += .31*art.stop_weight*(1.-smoothstep(finish.plant,finish.plant+.12,charge))
	if finish.kind=="Delayed scoop" and state==State.GATHER:
		reach *= 1.-smoothstep(.17,.37,charge)
		lean -= .42*sin(PI*clampf(charge/.65,0.,1.))
	art.scoop = smoothstep(.12,.36,charge)*(1.-smoothstep(.55,.72,charge)) if state==State.GATHER and finish.kind in ["Scoop","Delayed scoop"] else 0.
	art.attack_pose = state==State.GATHER and finish.kind!="" or (launched and finish.kind!="")
	art.shot_side = hand
	art.shooting = state==State.GATHER and finish.kind=="" and not post_shot
	if athlete==1:
		if dunk>=0.:
			var flight_beat = dunk-approach_time
			dip = .86*sin(PI*clampf(flight_beat/.105,0.,1.))+.61*sin(PI*clampf((flight_beat-.87)/.16,0.,1.))
		if dunk_kind=="Tomahawk" and dunk>=0.:
			lean -= .68*sin(PI*clampf((dunk-approach_time)/.55,0.,1.))
		elif trick!="":
			lean *= 1.15
			dip += .16*sin(PI*phase)
	elif athlete==2:
		dip += (.28+.15*float(posting))*(1.-air)
		if dunk>=0.:
			var power_beat = dunk-approach_time
			dip = 1.26*sin(PI*clampf(power_beat/.18,0.,1.))+.99*sin(PI*clampf((power_beat-.78)/.21,0.,1.))
		if posting: lean += .26*post_side*sin(bounce*2.)
		lean *= .72
	art.sweep = sin(phase*TAU)*hand if trick=="wrap" else 0.
	if trick in ["inout","double","scissor","stutter"]:
		art.sweep = hand*sin(phase*TAU)*(.95 if trick=="inout" else .61)
		if trick=="scissor":
			art.gather = phase
		elif trick=="stutter":
			art.gather = fposmod(phase*2.,1.)
	art.anchor_side = post_side if posting and post_action in ["Pivot","Drop step"] else 0.
	art.anchor_phase = post_time
	if art.skinned:
		var look = player.to_local(RIM)
		var gaze = clampf(atan2(look.x,look.z),-.52,.52) if look.z>0. else 0.
		var elevation = atan2(maxf(0.,RIM.y-player.position.y-1.58),maxf(.3,distance()))
		var focus = smoothstep(.05,.85,look.normalized().z)
		art.skinned.chin = lerpf(art.skinned.chin,minf(.39,elevation*.53)*focus,1.-exp(-9.*dt) if dt>0. else 1.)
		art.skinned.gaze = lerpf(art.skinned.gaze,gaze,1.-exp(-12.*dt) if dt>0. else 1.)
	art.defending = (tracking_board or (blocking and not deflected)) and state==State.FLIGHT
	art.power_plant = athlete==2 and (dunk>=0 or board_jump>=0. or posting or state==State.GATHER or launched)
	art.soaring = athlete==1 and (dunk>=0 or launched)
	var current_control = player.to_local(ball.position)
	carry_speed = ((current_control-previous_control)/dt).limit_length(5.4) if dt>0. and state==State.DRIBBLE and dunk<0. else Vector3.ZERO
	previous_control = current_control
	if board_jump>=0.:
		art.two_hands = not blocking
		if blocking:
			side = board_side
			lean = board_side*.41*sin(PI*board_jump/.71)
			art.attack_pose = true
		art.stop_weight = 1.
		dip = .9*(1.-smoothstep(.06,.18,board_jump))
		reach = 1.
		follow = 0. if secured else smoothstep(.03,.24,board_jump)*(1.-smoothstep(.48,.7,board_jump))
	if vertical_solo:
		illustrated_guard.sync(self,dt)
	else:
		art.pose(dt,player.basis.inverse()*gait,stride,lean,dip,air,reach,side,player.to_local(ball.position),state<=State.GATHER or secured,follow,launched and style=="Fadeaway",(launched and style=="Driving layup") or dunk>=0)

	ground.position = Vector3(player.position.x,.035,player.position.z)
	art.atmosphere(dt,clock,player.position,pace)
	if state==State.DRIBBLE and dunk<0:
		ball.rotate_x(-dt*(speed*1.7+1.4))
	framing.track(art.camera,camera_home,player.position,gait,ball.position,state>=State.FLIGHT,dt)

func timing_window():
	return window*shot_factor*(1.+match_play.heat[5]*.17-.52*match_play.contest if match_play!=null and match_play.enabled else 1.)

func release_point():
	if finish.kind!="":
		return finish.release_point()
	match style:
		"Driving layup": return Vector3(.37*hand,1.97,.52)
		"Jump hook": return Vector3(.39*hand,2.03,.32)
		"Up and under": return Vector3(.39*hand,1.88,.53)
		"Fadeaway": return Vector3(.07*hand,1.98,.09)
	if athlete==Athlete.LEOPARD: return Vector3(.174*hand,2.12,.47)
	if athlete==Athlete.GORILLA: return Vector3(.24*hand,2.07,.62)
	return Vector3(.218,1.923,.59)

func release():
	var gathered = state==State.GATHER
	attempts += 1
	eligible = true
	age = 0
	jump = .46
	state = State.FLIGHT
	var close = style in ["Driving layup","Close finish","Up and under"] or distance()<layup_range
	var error = charge-ideal
	var tolerance = timing_window()
	var miss = signf(error)*maxf(0,absf(error)-tolerance)*(2.2 if close else 4.2)/sqrt(minf(1.,shot_factor))
	feedback = style+("   /   Clean" if miss==0 else ("   /   Early" if error<0 else "   /   Late"))
	var direction = Vector3(-player.position.x,0,RIM.z-player.position.z).normalized()
	ball.position = player.to_global(release_point()) if gathered else player.position+direction*minf(.46,distance()*.4)+Vector3.UP*1.92
	var across = direction.cross(Vector3.UP)
	if across.is_zero_approx():
		across = Vector3.RIGHT
	if gathered and finish.kind!="" and match_play!=null and match_play.enabled:
		# Automatic layups have perfect input timing. A defender who stays
		# square through the gather can still force a wide release.
		var pressure=minf(match_play.paint_pressure,match_play.contest)
		var composure=.06*match_play.heat[5]+.08*(match_play.balance[5]-.8)
		var forced=.34*smoothstep(.51+composure,1.+composure,pressure)
		if forced>absf(miss):
			miss=forced*finish.side
			if forced>.17:feedback="Smothered"
	var target = RIM+across*miss
	var duration = .85 if close else .92+distance()*.052
	if finish.kind!="":
		duration = .98
	if finish.kind in ["Scoop","Off balance","Under rim"]:
		duration = .99
	if finish.kind=="High arc":
		duration = 1.06
	elif style=="Jump hook":
		duration = 1.02
	elif style=="Up and under":
		duration = .83
	# Compensate for horizontal carry at the apex. Early and late releases retain drift.
	var carry = velocity if gathered else Vector3.ZERO
	var relative = (target-ball.position)/duration+Vector3.UP*gravity*duration*.5-carry*(1.-clampf((absf(error)-tolerance)*1.65,0.,.7))
	motion = relative+carry

func collide(point: Vector3,radius: float,restitution: float):
	var diff = ball.position-point
	var length = diff.length()
	if length >= radius or length < .00001:
		return
	var n = diff/length
	ball.position = point+n*radius
	if motion.dot(n)<0:
		motion -= n*(1+restitution)*motion.dot(n)

func advance_ball(dt: float):
	age += dt
	var old = ball.position
	ball.position += motion*dt-Vector3.UP*gravity*dt*dt*.5
	motion.y -= gravity*dt
	ball.rotate_x(dt*6)
	var v = ball.position-RIM
	var radial = Vector3(v.x,0,v.z).normalized()
	if not radial.is_zero_approx():
		var rim_point=RIM+radial*.39
		if match_play!=null and match_play.enabled and ball.position.distance_to(rim_point)<.22:
			match_play.rim_hit=true
		collide(rim_point,.22,.62)
	var b = ball.position
	collide(Vector3(clampf(b.x,-1.16,1.16),clampf(b.y,2.65,4.11),clampf(b.z,-5.16,-4.95)),RADIUS,.69)
	if eligible and old.y>RIM.y and ball.position.y<=RIM.y and motion.y<0:
		var crossing = old.lerp(ball.position,(old.y-RIM.y)/(old.y-ball.position.y))
		if crossing.distance_to(RIM)<=.17:
			makes += 1
			art.net_time = 0.
			eligible = false
			feedback = dunk_kind+"   •   Dunk!" if dunk>=0 else "Basket!   •   Collect the ball"
	if ball.position.y<=RADIUS:
		ball.position.y = RADIUS
		motion.y = -motion.y*.61 if motion.y<-.65 else 0.0
		motion.x = move_toward(motion.x,0,dt*7)
		motion.z = move_toward(motion.z,0,dt*7)
		if eligible:
			feedback = "Miss   •   Collect the ball"
		eligible = false
		state = State.LOOSE
	for axis in [0,2]:
		var limit = SIDELINE+.3 if axis==0 else (DEEP_LIMIT+.28 if ball.position.z>0. else 5.48)
		if absf(ball.position[axis])>limit:
			ball.position[axis] = signf(ball.position[axis])*limit
			motion[axis] *= -.58
	if board_jump<0. and age>.45 and ball.position.y<1.3 and motion.y<=0 and ball.position.distance_to(player.position+Vector3.UP*.65)<1.1:
		blocking = false
		tracking_board = false
		state = State.DRIBBLE
		hand = preferred_hand
		finish.kind = ""
		eligible = false
		recovery_start = player.to_local(ball.position)
		if recovery_start.x<-.08 and recovery_start.z<.24:
			hand = -1.
		recovery_duration = .32 if recovery_start.z<.24 else .19
		recovery_time = recovery_duration
		feedback = "Ready"
		bounce = 0
