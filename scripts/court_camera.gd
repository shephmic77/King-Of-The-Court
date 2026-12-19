extends RefCounted

# Solve the camera's framing in its local up/right plane. Each subject has
# a different depth in perspective, especially on the deep corners.
var span := .24
var center := Vector2.ZERO
var players := {}

func track(camera,home,player,velocity,ball,loose,dt):
	var inv = camera.basis.inverse()
	var feet = inv*(Vector3(player.x,0,player.z)-home)
	var glass = inv*(Vector3(0,4.18,-5.1)-home)
	var leather = inv*(ball-home)
	var top = maxf(glass.y,leather.y+.48)
	var bottom = minf(feet.y-.48,leather.y-.34)
	var weight = 1. if dt==0 else 1.-exp(-6.7*dt)
	var anchor = Vector2(player.x*.55+clampf(velocity.x*.048,-.35,.35),(top+bottom)*.5-.72-.1*maxf(0.,player.z-3.))
	if loose:
		anchor.x = lerpf(anchor.x,ball.x*.55,.29)
	var subjects = [feet,glass,leather]
	if not players.is_empty():
		var left = minf(0.,player.x)
		var right = maxf(0.,player.x)
		for mate in players.values():
			left = minf(left,mate.position.x)
			right = maxf(right,mate.position.x)
			var point=inv*(mate.position-home)
			subjects.append(point)
			bottom=minf(bottom,point.y-.48)
		# Frame the formation so a pass does not pull the lens to the receiver.
		anchor=Vector2((left+right)*.5,(top+bottom)*.5-.72)
	center = center.lerp(anchor,weight)
	var required = .155+.021*smoothstep(0.,8.,absf(player.x))
	if not players.is_empty():required=.185
	for p in subjects:
		var margin = 1.32 if p==glass else 1.02
		required = maxf(required,(absf(p.x-center.x)+margin)/(-p.z*1.48))
		required = maxf(required,(absf(p.y-center.y)+(.54 if p==feet else .4))/(-p.z*.86))
	if not players.is_empty() and dt>0. and required<span:
		required=minf(span,required+.006)
	span = lerpf(span,required,1. if dt==0 else 1.-exp(-dt*(9. if required>span else 3.4)))
	span = maxf(span,required*.95)
	camera.fov = rad_to_deg(2.*atan(span))
	camera.position = home+camera.basis.x*center.x+camera.basis.y*center.y
