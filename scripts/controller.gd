extends Node

signal scheme_changed(pad: bool)
const BUTTONS = {
	"force_dunk": JOY_BUTTON_RIGHT_STICK, "shoot": JOY_BUTTON_X, "dunk": JOY_BUTTON_Y,
	"cross": JOY_BUTTON_A, "wrap": JOY_BUTTON_B,
	"hesitate": JOY_BUTTON_LEFT_SHOULDER, "stepback": JOY_BUTTON_RIGHT_SHOULDER,
	"face_up": JOY_BUTTON_LEFT_STICK, "pause": JOY_BUTTON_START, "reset": JOY_BUTTON_BACK
}
const AXES = {
	"left":[JOY_AXIS_LEFT_X,-1.], "right":[JOY_AXIS_LEFT_X,1.],
	"forward":[JOY_AXIS_LEFT_Y,-1.], "back":[JOY_AXIS_LEFT_Y,1.],
	"sprint":[JOY_AXIS_TRIGGER_RIGHT,1.], "hold_post":[JOY_AXIS_TRIGGER_LEFT,1.],
	"flick_left":[JOY_AXIS_RIGHT_X,-1.], "flick_right":[JOY_AXIS_RIGHT_X,1.],
	"flick_up":[JOY_AXIS_RIGHT_Y,-1.], "flick_down":[JOY_AXIS_RIGHT_Y,1.]
}
const SIMPLE = {
	"team_pass":JOY_BUTTON_A,"shoot":JOY_BUTTON_X,"jump_play":JOY_BUTTON_Y,
	"set_screen":JOY_BUTTON_B,"call_screen":JOY_BUTTON_LEFT_SHOULDER,
	"target_pass":JOY_BUTTON_RIGHT_SHOULDER,"team_mode":JOY_BUTTON_RIGHT_STICK,
	"pause":JOY_BUTTON_START,"reset":JOY_BUTTON_BACK
}
var advanced := false
var using_pad := false
var armed := true

func bind(action,event):
	if not InputMap.has_action(action):
		InputMap.add_action(action)
	event.device = -1
	if not InputMap.action_has_event(action,event):
		InputMap.action_add_event(action,event)

func _ready():
	# InputMap persists across court reloads. Remove only the previous pad events.
	for layout in [BUTTONS,SIMPLE]:
		for action in layout:
			if not InputMap.has_action(action): InputMap.add_action(action)
			for event in InputMap.action_get_events(action):
				if event is InputEventJoypadButton and event.button_index==layout[action]:
					InputMap.action_erase_event(action,event)
	var buttons = BUTTONS if advanced else SIMPLE
	for action in buttons:
		var button = InputEventJoypadButton.new()
		button.button_index = buttons[action]
		bind(action,button)
	for action in AXES:
		var axis = InputEventJoypadMotion.new()
		axis.axis = AXES[action][0]
		axis.axis_value = AXES[action][1]
		bind(action,axis)
	Input.joy_connection_changed.connect(connection)
	using_pad = not Input.get_connected_joypads().is_empty()

func connection(_id,connected):
	reset_stick()
	armed = true
	using_pad = connected or not Input.get_connected_joypads().is_empty()
	scheme_changed.emit(using_pad)

func _input(event):
	var pad = using_pad
	if event is InputEventJoypadButton or (event is InputEventJoypadMotion and absf(event.axis_value)>.24):
		pad = true
	elif event is InputEventKey and event.pressed:
		pad = false
	if pad!=using_pad:
		using_pad = pad
		scheme_changed.emit(pad)

var finish_axis := Vector2.ZERO
var hold_time := 0.
var deferred_move := ""
var pending := Vector2.ZERO
var down_time := 0.
var stick_shoot := false

func reset_stick():
	pending = Vector2.ZERO
	deferred_move = ""
	hold_time = 0.
	armed = false
	down_time = 0.
	stick_shoot = false

# Wait briefly before deciding between a down flick and a held shot.
func flick(dt,inside=false):
	var stick = Input.get_vector("flick_left","flick_right","flick_up","flick_down",0.)
	if not advanced:
		if stick.length()<.34:
			armed = true
		if not armed or stick.length()<.72: return ""
		armed = false
		if absf(stick.x)>absf(stick.y): return "cross"
		return "stepback" if stick.y>0 else "hesitate"
	if deferred_move!="":
		if stick.length()<.34:
			var action = deferred_move
			reset_stick()
			armed = true
			return action
		hold_time += dt
		if hold_time>=.15:
			deferred_move = ""
			return "finish"
		return ""
	# Allow one physics tick for both axes of a diagonal to arrive.
	if pending!=Vector2.ZERO:
		var sample = stick if stick.length()>.66 else pending
		pending = Vector2.ZERO
		armed = stick.length()<.34
		var move = ""
		if absf(sample.y)>.41 and absf(sample.x)>.41:
			move = "wrap" if sample.y>0 else ("inout" if sample.x<0 else "scissor")
		elif absf(sample.x)>absf(sample.y):
			move = "cross"
		elif sample.y<0:
			move = "hesitate"
		if move!="":
			if inside and not armed:
				finish_axis = sample
				deferred_move = move
				hold_time = 2.*dt
				return ""
			return move
		if armed:
			return "stepback"
		down_time = dt*2.
		return ""
	if stick.length()<.34:
		var quick = down_time>0. and not stick_shoot
		reset_stick()
		armed = true
		return "stepback" if quick else ""
	if down_time>0:
		down_time += dt
		if not stick_shoot and down_time>=.15:
			stick_shoot = true
			return "shoot"
		return ""
	if not armed or stick.length()<.72:
		return ""
	armed = false
	pending = stick
	return ""
