extends RefCounted

# Distances measured from the hoop on the floor. The chimp's green area
# stops at the rim plane. The wings of the blue bands reach the baseline.
enum Zone { OUT, DARK, LIGHT, GREEN }
const GREEN_RADIUS := 1.5
const LIGHT_RADIUS := 3.55
const DARK_RADIUS := 5.05
const MOVE_MIN := .65
const SPRINT_MIN := 4.7
const COLORS := [Color("ffb344"),Color("527cff"),Color("56dcff"),Color("80ff78")]

static func at(pos: Vector3,hoop: Vector3):
	var delta = Vector2(pos.x-hoop.x,pos.z-hoop.z)
	var r = delta.length()
	if delta.y>=0 and r<=GREEN_RADIUS:
		return Zone.GREEN
	if r<=LIGHT_RADIUS:
		return Zone.LIGHT
	if r<=DARK_RADIUS:
		return Zone.DARK
	return Zone.OUT

static func outer_finish(kind,cut,hand_side):
	match kind:
		"Eurostep","Split Euro","Scoop","Delayed scoop": return kind
		"Reverse","Inside hand","Wrong foot","Off balance": return "Scoop"
		"Cradle","Stride stop": return "Eurostep"
	if cut or absf(hand_side)>.42:
		return "Eurostep"
	return "Scoop"
