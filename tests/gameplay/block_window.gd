extends SceneTree

func _initialize():
	var m=preload("res://scripts/scrimmage.gd").new()
	var s=Vector3.ZERO
	var guard=Vector3.FORWARD*1.74
	var errors=0
	m.jump=.41
	if not m.can_block_release(s,guard):errors+=1
	if m.can_block_release(s,-guard):errors+=1
	m.jump=.5
	if m.can_block_release(s,guard):errors+=1
	m.jump=.225
	m.finish_move="Layup"
	if not m.can_block_release(m.FLOOR+Vector3.BACK,m.FLOOR+Vector3.RIGHT*.86):errors+=1
	if not m.can_block_rise(Vector3(.8,3.29,0)):errors+=1
	if m.can_block_rise(Vector3(.8,3.5,0)):errors+=1
	m.stagger[5]=.1
	if m.can_block_release(s,guard):errors+=1
	m.stagger[5]=0.
	m.finish_move="Dunk"
	if m.can_block_rise(Vector3(.8,3.29,0)):errors+=1
	if m.can_block_release(s,guard):errors+=1
	print("Block window errors ",errors)
	quit(1 if errors else 0)
