extends Node3D

@export_group("Movement")
@export var run_speed := 5.0
@export var sprint_speed := 7.6
@export var acceleration := 34.0
@export var braking := 46.0
@export var turn_speed := 17.0
@export_group("Shooting")
@export var ideal := .65
@export var window := .085
@export var layup_range := 2.2
@export var gravity := 17.0

const RIM := Vector3(0,3,-4.25)
const RADIUS := .18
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
var stride := 0.0
var jump := 0.0
var age := 0.0
var attempts := 0
var makes := 0
var eligible := false
var paused := false
var feedback := ""
var hud := Label.new()
var info := Label.new()
var meter := ColorRect.new()
var marker := ColorRect.new()

func _ready():
	add_child(art)
	ball = art.build(RIM)
	add_child(player)
	art.chimp(player)
	shadow = art.shape(art,"442c28",Vector3.ZERO,Vector3(.42,.008,.42),true)
	shadow.material_override.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	shadow.material_override.albedo_color = Color(0.1,0.05,0.04,.38)
	var layer = CanvasLayer.new()
	add_child(layer)
	for label in [hud,info]:
		layer.add_child(label)
		label.size = Vector2(1280,42)
		label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		label.add_theme_font_size_override("font_size",20)
		label.add_theme_constant_override("outline_size",6)
	hud.position = Vector2(32,18)
	hud.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	info.position.y = 754
	info.text = "WASD   Move      Shift   Sprint      Space   Hold & release in green      R   Reset      Esc   Pause"
	layer.add_child(meter)
	meter.position = Vector2(32,65)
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

func reset():
	player.position = START
	player.rotation.y = 0
	state = State.DRIBBLE
	velocity = Vector3.ZERO
	motion = Vector3.ZERO
	bounce = 0
	stride = 0
	charge = 0
	jump = 0
	eligible = false
	feedback = "Solo practice"
	paused = false
	animate_player(0)
	display()

func _physics_process(dt):
	if Input.is_action_just_pressed("reset"):
		reset()
		return
	if Input.is_action_just_pressed("pause"):
		paused = not paused
	if not paused:
		var axis = Input.get_vector("left","right","forward","back")
		move(Vector3(axis.x,0,axis.y),Input.is_action_pressed("sprint"),dt)
		if state == State.DRIBBLE and Input.is_action_just_pressed("shoot"):
			state = State.GATHER
			charge = 0
		if state == State.GATHER:
			charge += dt
			if not Input.is_action_pressed("shoot") or charge >= 1:
				release()
		animate_player(dt)
		if state >= State.FLIGHT:
			for substep in 4:
				advance_ball(dt/4)
				if state == State.DRIBBLE:
					break
	display()

func display():
	shadow.position = Vector3(ball.position.x,.04,ball.position.z)
	meter.visible = state == State.GATHER and not paused
	marker.position.x = charge*300
	var text = feedback
	if state == State.GATHER:
		text = "Close finish" if distance() < layup_range else "Jump shot"
	if paused:
		text = "Paused   /   Esc to resume"
	hud.text = "MANU     /     %d of %d made      •      %s" % [makes,attempts,text]

func distance():
	return Vector2(player.position.x,player.position.z-RIM.z).length()

func move(direction: Vector3, sprint: bool, dt: float):
	var speed = sprint_speed if sprint else run_speed
	if state == State.GATHER:
		speed *= .32
	velocity = velocity.move_toward(direction*speed,(braking if direction.is_zero_approx() else acceleration)*dt)
	player.position += velocity*dt
	player.position.x = clampf(player.position.x,-7.15,7.15)
	player.position.z = clampf(player.position.z,-5.2,5.2)
	var face = RIM-player.position if state == State.GATHER else direction
	if not face.is_zero_approx():
		player.rotation.y = lerp_angle(player.rotation.y,atan2(face.x,face.z),1-exp(-turn_speed*dt))

func animate_player(dt):
	var speed = velocity.length()
	bounce += dt*(5.4+.58*speed)
	stride += dt*speed*2.6
	jump = maxf(0,jump-dt)
	player.position.y = sin(jump*PI/.46)*.38
	for i in 2:
		var swing = sin(stride)*minf(.66,speed*.14)*(1 if i else -1)
		art.legs[i].rotation.x = swing
		art.arms[i].rotation.x = -swing
		if state == State.GATHER or jump>.18:
			art.arms[i].rotation.x = -2.48
	if state == State.DRIBBLE:
		var h = absf(cos(bounce))
		art.arms[1].rotation.x = -.25-1.48*h
		ball.position = player.position+player.basis*Vector3(.68,.18+.82*h,.37+.27*h)
	elif state == State.GATHER:
		ball.position = player.position+player.basis*Vector3(0,1.92,.45)

func release():
	attempts += 1
	eligible = true
	age = 0
	jump = .46
	state = State.FLIGHT
	var close = distance()<layup_range
	var error = charge-ideal
	var miss = signf(error)*maxf(0,absf(error)-window)*(1.6 if close else 3.8)
	feedback = ("Layup" if close else "Clean release") if miss==0 else ("Early" if error<0 else "Late")
	var direction = Vector3(-player.position.x,0,RIM.z-player.position.z).normalized()
	ball.position = player.position+direction*minf(.46,distance()*.4)
	ball.position.y = 2.02 if close else 1.92
	var target = RIM+Vector3(miss,0,0)
	var duration = .85 if close else 1.03+distance()*.064
	motion = (target-ball.position)/duration+Vector3.UP*gravity*duration*.5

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
		collide(RIM+radial*.39,.22,.62)
	var b = ball.position
	collide(Vector3(clampf(b.x,-1.16,1.16),clampf(b.y,2.65,4.11),clampf(b.z,-5.16,-4.95)),RADIUS,.69)
	if eligible and old.y>RIM.y and ball.position.y<=RIM.y and motion.y<0:
		var crossing = old.lerp(ball.position,(old.y-RIM.y)/(old.y-ball.position.y))
		if crossing.distance_to(RIM)<=.17:
			makes += 1
			eligible = false
			feedback = "Basket!   •   Collect the ball"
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
		var limit = 7.45 if axis==0 else 5.48
		if absf(ball.position[axis])>limit:
			ball.position[axis] = signf(ball.position[axis])*limit
			motion[axis] *= -.58
	if age>.45 and ball.position.y<1.3 and motion.y<=0 and ball.position.distance_to(player.position+Vector3.UP*.65)<1.1:
		state = State.DRIBBLE
		eligible = false
		feedback = "Ready"
		bounce = 0
