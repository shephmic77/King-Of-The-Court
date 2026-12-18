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
var clear_cylinder=false
var exit_pos := Vector3.ZERO
var airborne := false
var entry_velocity := Vector3.ZERO
var clearance_step := Vector3.ZERO
var turn := 0.
var reach := 0.

var athlete := 0
func plan(name_: String, pos: Vector3, hoop: Vector3, profile=0):
	athlete = profile
	kind = name_
	start = pos
	entry_velocity = Vector3.ZERO
	forward = Vector3(-pos.x,0,hoop.z-pos.z)
	length = maxf(0.,forward.length()-1.26)
	forward = forward.normalized() if forward.length()>.02 else Vector3.FORWARD
	clear_cylinder=kind=="Under rim" or (kind=="Scoop" and forward.length()>0. and start.distance_to(Vector3(0,0,hoop.z))<1.23)
	if clear_cylinder:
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
	if athlete==0 and kind=="Eurostep":plant=.45
	if kind=="Stride stop":
		plant = .46
	elif kind=="Delayed scoop":
		plant = .37
	clock = 0.
	hand = -side if kind=="Inside hand" else 1.
	if athlete==1:
		if kind!="Inside hand": hand = -1.
		plant -= .039
	elif athlete==2:
		hand = -side if kind=="Inside hand" else (-1. if pos.x>=0 else 1.)
		plant += .032
	turn = 0.
	reach = 0.
	airborne = false
	# Correct the plant, keeping hand contact through the whole release.
	pose(.65)
	var yaw = atan2(forward.x,forward.z)+turn
	var predicted = authored_path(.65)+Basis(Vector3.UP,yaw)*release_point()
	var offset = Vector3(predicted.x,0,predicted.z-hoop.z)
	var safe = Vector3(offset.x,0,maxf(.19,offset.z))
	if safe.length()<1.04:
		safe = safe.normalized()*1.04
	clearance_step = safe-offset
	pose(0.)

func path(t):
	# Carry the last drive tangent into the first plant, then meet the authored path.
	var u = clampf(t/.2,0.,1.)
	return authored_path(t)+clearance_step*smoothstep(.04,plant+.1,t)+entry_velocity*t*(1.-u)*(1.-u)*(1.-.66*smoothstep(3.39,4.19,length))

func authored_path(t):
	if clear_cylinder:
		return start.lerp(exit_pos,smoothstep(.02,.4,t))
	var first = smoothstep(0.,.206,t)
	var second = smoothstep(.206,plant,t)
	if athlete==0 and kind in ["Eurostep","Split Euro"]:
		# Sell the first step, hesitate briefly, then attack the other lane.
		first = smoothstep(0.,.191,t)
		second = smoothstep(.219,plant,t)
	var progress = (.48*first+.52*second)*.81+.19*clampf((t-plant)/.32,0.,1.)
	if kind=="Long stride":
		progress = .46*first+.36*second+.18*clampf((t-plant)/.29,0.,1.)
	# Carry momentum across the two plants for gathers near the free-throw line.
	var long_gather = smoothstep(3.39,4.19,length)
	var through = .81*clampf(t/plant,0.,1.)+.19*clampf((t-plant)/.32,0.,1.)
	progress = lerpf(progress,through,.66*long_gather)
	var lateral = 0.
	match kind:
		"Scoop":
			if athlete==0:
				# Stay low through one continuous outside stride, then lift.
				progress=.8*smoothstep(0.,.53,t)+.2*smoothstep(.3,.73,t)
				lateral=.4*smoothstep(0.,.38,t)-.19*smoothstep(.38,.73,t)
		"Cradle":
			lateral = -.4*first+.97*second
		"Stride stop":
			progress = .68*first+.29*second+.03*clampf((t-plant)/.3,0,1)
			lateral = .48*first-.24*second
		"Delayed scoop":
			lateral = .62*smoothstep(.13,.66,t)
		"Split Euro":
			lateral = .98*first-1.66*second-.24*smoothstep(plant,.69,t)
		"Eurostep":
			lateral = -1.12*first+1.86*second+.31*clampf((t-plant)/.3,0,1)
			if athlete==0:
				# Hold the outside plant before driving across the defender.
				lateral=-1.48*first+2.43*second+.25*smoothstep(plant,.73,t)
				progress=lerpf(progress,smoothstep(0.,.66,t),.28)
		"Reverse":
			var target = Vector3(-side*.98,0,-3.72)
			if start.distance_to(target)>3.5:
				target = start.move_toward(target,3.5)
			return start.lerp(target,.87*smoothstep(0.,plant,t)+.13*clampf((t-plant)/.29,0.,1.))
		"Off balance":
			lateral = .72*side*progress
		"Inside hand":
			lateral = -.47*side*second
		"High arc":
			return start+forward*minf(length,maxf(0.,(start.z+2.22)/maxf(.1,-forward.z)))*progress
	if athlete==1:
		# One-foot takeoff with forward travel through the release.
		progress = lerpf(progress,.71*clampf(t/plant,0.,1.)+.29*smoothstep(plant,.73,t),.36)
		lateral *= .84
	elif athlete==2:
		# Gather the second foot under the hips before going up.
		progress = lerpf(progress,.93*smoothstep(.0,plant-.045,t)+.07*smoothstep(plant,.73,t),.6)
		lateral *= .55
	var result=start+forward*length*progress+left*lateral
	if athlete==0 and kind in ["Eurostep","Scoop"]:
		# On baseline approaches leave room for the trailing shoe.
		result.z=maxf(minf(start.z,-4.91),result.z)
	return result

func pose(t):
	clock = t
	reach = smoothstep(plant-.035,.65,t)
	match kind:
		"Cradle": turn = -.72*sin(PI*clampf(t/.54,0.,1.))+.25*reach
		"Stride stop": turn = .55*smoothstep(0.,.21,t)-.74*smoothstep(.25,.56,t)
		"Delayed scoop":
			reach = smoothstep(.46,.65,t)
			turn = -.52*sin(PI*clampf(t/.71,0.,1.))
		"Split Euro": turn = .88*smoothstep(0.,.18,t)-1.45*smoothstep(.18,.44,t)
		"Eurostep": turn = -.92*smoothstep(0.,.17,t)+1.55*smoothstep(.17,.42,t)
		"Reverse": turn = side*1.62*smoothstep(.15,.61,t)
		"Scoop": turn = -.6*sin(PI*t/.82)
		"Off balance": turn = .61*side*reach
		_: turn = -.37*sin(PI*clampf(t/.63,0.,1.))

	if athlete==0 and kind in ["Scoop","Eurostep","Split Euro"]:
		reach = smoothstep(plant+.028,.65,t)
		if kind=="Scoop":reach=smoothstep(.488,.65,t)
		turn += (.091 if kind=="Split Euro" else -.091)*sin(PI*clampf(t/.31,0.,1.))
	if athlete==1:
		turn = turn*.8+.38*sin(PI*clampf(t/.66,0.,1.))
		if kind!="Delayed scoop": reach = smoothstep(plant-.055,.61,t)
	elif athlete==2:
		turn = turn*.48-.26*hand*sin(PI*clampf(t/.61,0.,1.))
		reach = smoothstep(plant-.07,.65,t)

func pocket(t):
	var carry = Vector3(.44,.91,.69)
	match kind:
		"Cradle": carry = Vector3(.56,.87,.46).lerp(Vector3(.21,1.35,.55),smoothstep(.18,.39,t))
		"Stride stop": carry = Vector3(-.54,.79,.65).lerp(Vector3(.34,1.23,.69),smoothstep(.24,.45,t))
		"Delayed scoop": carry = Vector3(.54,1.06,.52).lerp(Vector3(.76,.61,.39),smoothstep(.19,.43,t))
		"Split Euro": carry = Vector3(.71,1.37,.52).lerp(Vector3(-.65,.72,.61),smoothstep(.15,.37,t))
		"Eurostep": carry = Vector3(-.73,.79,.56).lerp(Vector3(.71,1.41,.5),smoothstep(.17,.38,t))
		"Scoop":
			carry = Vector3(.81,.47,.53)
			if athlete==0:
				carry=Vector3(.61,.81,.52).lerp(Vector3(.89,.39,.58),smoothstep(.02,.32,t))
				carry+=Vector3(.05,.17,.04)*smoothstep(.34,.53,t)
		"Reverse": carry = Vector3(-.42,.86,.6)
		"Inside hand": carry.x = -.53*hand
	if athlete==1:
		if kind!="Inside hand": carry.x *= -1.
		carry.y += .09*smoothstep(.12,.28,t)
	elif athlete==2:
		carry = carry.lerp(Vector3(.18*hand,1.15,.74),.6)
	return carry

func release_point():
	var point = base_release()
	if athlete==1:
		if kind!="Inside hand": point.x = -absf(point.x)
		point.y += .085
		point.z += .055
	elif athlete==2:
		point = Vector3(hand*clampf(absf(point.x)*.71,.27,.52),maxf(2.03,point.y+.1),maxf(.47,point.z))
	return point

func base_release():
	match kind:
		"Long stride": return Vector3(.42,1.92,.71)
		"Under rim": return Vector3(.77,1.77,.33)
		"Scoop": return Vector3(.89,1.55,.36)
		"Reverse": return Vector3(.71,1.98,.19)
		"High arc": return Vector3(.49,2.12,.28)
		"Inside hand": return Vector3(.54*hand,1.92,.55)
		"Off balance": return Vector3(.77,1.84,.29)
		"Cradle": return Vector3(.57,1.99,.38)
		"Stride stop": return Vector3(.27,2.06,.42)
		"Delayed scoop": return Vector3(.81,1.64,.44)
		"Split Euro": return Vector3(.44,1.87,.69)
		"Eurostep": return Vector3(.67,1.94,.46)
		"Wrong foot": return Vector3(.42,1.88,.7)
	return Vector3(.55,1.94,.59)
