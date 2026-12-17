extends Node2D
const SKY=preload("res://assets/courts/gorge.png")
const RIM=Vector2(1030,216)
const INK=Color("21171d")
const MILK=Color("ffdfa9")
var actor=preload("res://scripts/guard_2d.gd").new()
var pad=preload("res://scripts/controller.gd").new()
var points=0
var paused=false
var armed=true
var charge=0.
var last=""
func _ready():
	add_child(pad)
	add_child(actor)
	actor.bucket.connect(scored)
	get_viewport().size_changed.connect(fit)
	fit()

func fit():
	var size=get_viewport_rect().size
	scale=Vector2.ONE*minf(size.x/1280.,size.y/800.)
	position=(size-Vector2(1280,800)*scale)*.5

func scored():
	points+=1
	queue_redraw()

func _unhandled_key_input(e):
	if not e.pressed or e.echo:return
	match e.keycode:
		KEY_Q: actor.begin("Cross")
		KEY_E: actor.begin("Wrap")
		KEY_C: actor.begin("Hesi")
		KEY_V: actor.begin("Stepback")
		KEY_F: actor.finish()
		KEY_G: actor.finish(true)
		KEY_TAB: get_tree().change_scene_to_file("res://scenes/prototype/court.tscn")

func _physics_process(dt):
	if Input.is_action_just_pressed("pause"):
		paused=!paused
		queue_redraw()
	if paused:return
	if Input.is_action_just_pressed("reset"):actor.reset()
	var drive=Input.get_axis("left","right")
	if Input.is_action_pressed("forward"):drive=1.
	if Input.is_action_pressed("back"):drive=-1.
	var stick=Input.get_vector("flick_left","flick_right","flick_up","flick_down")
	if stick.length()<.28:armed=true
	if armed and stick.length()>.62:
		armed=false
		actor.begin("Cross" if absf(stick.x)>absf(stick.y) else ("Wrap" if stick.y>0 else "Hesi"))
	if Input.is_action_just_pressed("jump_play"):actor.finish(true)
	if Input.is_action_just_pressed("shoot") and drive>.15 and actor.position.x>553:actor.finish()
	elif Input.is_action_pressed("shoot") and actor.action=="":
		charge+=dt
		if charge>=.16:actor.begin("Shot")
	elif Input.is_action_just_released("shoot") and charge>0. and charge<.16:
		actor.begin("Fake" if absf(drive)<.1 else "Shot")
	if not Input.is_action_pressed("shoot"):charge=0.
	actor.advance(dt,drive,Input.is_action_pressed("sprint"),Input.is_action_pressed("hold_post") or Input.is_key_pressed(KEY_P))
	var status=actor.action if actor.action else ("Post" if actor.post else "Live")
	if last!=status or pad.using_pad or last=="":last=status;queue_redraw()

func bar(a,b,w,c):
	draw_line(a,b,INK,w+6,true)
	draw_line(a,b,c,w,true)

func label(x,y,s,n,col=MILK):
	draw_string(ThemeDB.fallback_font,Vector2(x,y),s,HORIZONTAL_ALIGNMENT_LEFT,-1,n,col)

func _draw():
	draw_texture_rect(SKY,Rect2(-355,0,2010,670),false)
	draw_rect(Rect2(0,0,1280,669),Color("21153050"))
	draw_rect(Rect2(0,669,1280,72),Color("42272a"))
	draw_rect(Rect2(0,669,1280,9),Color("d38a51"))
	draw_line(Vector2(0,669),Vector2(1280,669),MILK,3.)
	for x in range(0,1280,144):
		draw_rect(Rect2(x,679,141,54),Color("673830"))
		draw_rect(Rect2(x+4,683,133,4),Color("864734"))
	bar(Vector2(1210,669),Vector2(1210,230),24,Color("632e2b"))
	bar(Vector2(1210,230),Vector2(1092,139),21,Color("9b4233"))
	bar(Vector2(1210,641),Vector2(1210,422),55,Color("96362b"))
	bar(Vector2(1090,60),Vector2(1090,239),14,MILK)
	for i in range(9):
		draw_line(RIM+Vector2(i*12-48,0),RIM+Vector2(i*6-31,73),MILK,2,true)
		draw_line(RIM+Vector2(i*12-48,0),RIM+Vector2(i*6-17,73),MILK,2,true)
	bar(RIM-Vector2(49,0),RIM+Vector2(56,0),7,Color("f56325"))
	draw_rect(Rect2(0,0,1280,56),Color("19151df5"))
	label(30,37,"RUN IT BACK",26)
	label(262,36,"20   /   CHIMP",20,Color("ffa442"))
	label(573,36,"PAUSED" if paused else last.to_upper(),20)
	label(1090,36,"MAKES   %02d"%points,20)
	draw_rect(Rect2(0,735,1280,65),INK)
	label(34,775,"LS  Move     RT  Sprint     RS  Handles     X  Fake / Shot / Drive     Y  Dunk     LT  Post     Back  Reset" if pad.using_pad else "A D  Move     Shift  Sprint     Q E C V  Handles     Space  Fake / Shoot     F  Finish     G  Dunk     P  Post     R  Reset",19)
