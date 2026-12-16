extends RefCounted

# Local metres. X follows the active hand, Z points out from the chest.
# Each bounce starts and ends at the same floor contact, even across a switch.
const BOUNCE = [
	[Vector3(.69,0,.52),Vector3(.84,.74,.46),Vector3(.8,1,.35),Vector3(.63,.82,.54),Vector3(.69,0,.52)],
	[Vector3(.79,0,.67),Vector3(.71,.82,.48),Vector3(.64,1.12,.37),Vector3(.8,.77,.57),Vector3(.79,0,.67)],
	[Vector3(.85,0,.48),Vector3(.89,.62,.39),Vector3(.9,.87,.35),Vector3(.87,.81,.41),Vector3(.85,0,.48)]
]
# Different changes of direction through the same low contact.
const CROSS = [
	[Vector3(.72,.96,.48),Vector3(.99,.8,.44),Vector3(0,0,.81),Vector3(-.65,.57,.72),Vector3(-.77,.93,.48)],
	[Vector3(.68,1.08,.44),Vector3(.61,.73,.79),Vector3(0,0,.98),Vector3(-.94,.82,.68),Vector3(-.73,1.03,.44)],
	[Vector3(.89,.9,.45),Vector3(.8,.76,.54),Vector3(0,0,.87),Vector3(-.56,.59,.74),Vector3(-.86,.84,.43)]
]
const SHOT = [
	[Vector3(.34,.86,.62),Vector3(.14,.91,.71),Vector3(.32,1.29,.61),Vector3(.27,1.68,.49),Vector3(.22,1.92,.59)],
	[Vector3(.45,1,.57),Vector3(.39,.84,.6),Vector3(.32,1.53,.49),Vector3(.23,1.89,.39),Vector3(.17,2.12,.47)],
	[Vector3(.13,1.02,.72),Vector3(.06,.89,.78),Vector3(.06,1.21,.81),Vector3(.13,1.74,.68),Vector3(.24,2.07,.62)]
]
const FINISH = [
	[Vector3(.47,1,.56),Vector3(.34,.84,.72),Vector3(.79,1.21,.52),Vector3(.7,1.8,.34),Vector3(.46,2.14,.15)],
	[Vector3(.39,.97,.58),Vector3(.71,1.24,.5),Vector3(.72,1.81,-.08),Vector3(.48,2.03,-.31),Vector3(.44,1.96,.22)],
	[Vector3(0,1,.74),Vector3(0,.76,.76),Vector3(0,1.35,.76),Vector3(0,2.08,.55),Vector3(0,2.21,.21)]
]

static func pose(track:Array,phase:float,side:float)->Vector3:
	var frame = clampf(phase,0.,1.)*4.
	var i = mini(3,int(frame))
	var p:Vector3 = track[i].cubic_interpolate(track[i+1],track[maxi(i-1,0)],track[mini(i+2,4)],frame-i)
	p.x *= side
	return p
