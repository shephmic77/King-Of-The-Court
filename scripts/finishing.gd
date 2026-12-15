extends RefCounted

# Local +X is the left hand for the chimp facing local +Z.
var kind := ""
var start := Vector3.ZERO
var forward := Vector3.ZERO
var left := Vector3.ZERO
var length := 0.
var side := 1.
var clock := 0.
var plant := .41
var hand := 1.
var exit_pos := Vector3.ZERO
var airborne := false
var turn := 0.
var reach := 0.

func plan(name_: String, pos: Vector3, hoop: Vector3):
	kind = name_
	start = pos
	forward = Vector3(-pos.x,0,hoop.z-pos.z)
	length = maxf(0.,forward.length()-1.26)
	forward = forward.normalized() if forward.length()>.02 else Vector3.FORWARD
	if kind=="Under rim":
		# Step around the cylinder before raising the ball past rim height.
		var away = Vector3(pos.x,0,maxf(.12,pos.z-hoop.z))
		if pos.z<hoop.z+.18:
			away.x = (1. if pos.x>=0 else -1.)*maxf(.72,absf(pos.x))
			away.z = .42
		forward = -away.normalized()
		exit_pos = Vector3(0,0,hoop.z)-forward*1.28
	left = Vector3(forward.z,0,-forward.x)
	side = 1. if pos.x>0 else -1.
	plant = .33 if kind=="Wrong foot" else .42
	clock = 0.
	hand = -side if kind=="Inside hand" else 1.
	turn = 0.
	reach = 0.
	airborne = false

func path(t):
	if kind=="Under rim":
		return start.lerp(exit_pos,smoothstep(.02,.4,t))
	var first = smoothstep(0.,.206,t)
	var second = smoothstep(.206,plant,t)
	var progress = (.48*first+.52*second)*.81+.19*clampf((t-plant)/.32,0.,1.)
	if kind=="Long stride":
		progress = .46*first+.36*second+.18*clampf((t-plant)/.29,0.,1.)
	var lateral = 0.
	match kind:
		"Eurostep":
			lateral = -.81*first+1.27*second+.22*clampf((t-plant)/.3,0,1)
		"Reverse":
			var target = Vector3(-side*.98,0,-3.72)
			return start.lerp(target,.87*smoothstep(0.,plant,t)+.13*clampf((t-plant)/.29,0.,1.))
		"Off balance":
			lateral = .56*side*progress
		"Inside hand":
			lateral = -.35*side*second
		"High glass":
			return start+forward*minf(length,maxf(0.,(start.z+2.22)/maxf(.1,-forward.z)))*progress
	return start+forward*length*progress+left*lateral

func pose(t):
	clock = t
	reach = smoothstep(plant-.06,.65,t)
	match kind:
		"Eurostep": turn = -.71*smoothstep(0.,.17,t)+1.16*smoothstep(.17,.42,t)
		"Reverse": turn = side*1.62*smoothstep(.15,.61,t)
		"Scoop": turn = -.45*sin(PI*t/.82)
		"Off balance": turn = .61*side*reach
		_: turn = -.26*sin(PI*clampf(t/.63,0.,1.))

func pocket(t):
	var carry = Vector3(.37,1.04,.64)
	match kind:
		"Eurostep": carry = Vector3(-.63,.96,.51).lerp(Vector3(.63,1.27,.48),smoothstep(.17,.38,t))
		"Scoop": carry = Vector3(.67,.53,.45)
		"Reverse": carry = Vector3(-.42,.86,.6)
		"Inside hand": carry.x = -.53*hand
	return carry

func release_point():
	match kind:
		"Long stride": return Vector3(.42,1.92,.71)
		"Under rim": return Vector3(.77,1.77,.33)
		"Scoop": return Vector3(.89,1.55,.36)
		"Reverse": return Vector3(.71,1.98,.19)
		"High glass": return Vector3(.49,2.12,.28)
		"Inside hand": return Vector3(.54*hand,1.92,.55)
		"Off balance": return Vector3(.77,1.84,.29)
		"Eurostep": return Vector3(.67,1.94,.46)
		"Wrong foot": return Vector3(.42,1.88,.7)
	return Vector3(.55,1.94,.59)
