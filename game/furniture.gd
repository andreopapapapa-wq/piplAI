extends RigidBody2D

var kind
var lab
var broken=false
var previous_velocity=Vector2.ZERO
var spin=0.0

func setup(room,index):
	lab=room
	kind=index
	max_contacts_reported=8
	continuous_cd=CCD_MODE_CAST_SHAPE

func _integrate_forces(state):
	if broken: return
	for i in state.get_contact_count():
		var normal=state.get_contact_local_normal(i)
		var offset=state.get_contact_local_position(i)-state.transform.origin
		var incoming=previous_velocity+offset.orthogonal()*spin
		var speed=(state.get_contact_collider_velocity_at_position(i)-incoming).dot(normal)
		var threshold={18:690,19:520,20:570}[kind]
		if speed<threshold: continue
		broken=true
		shatter.call_deferred()
		break
	previous_velocity=state.linear_velocity
	spin=state.angular_velocity

func shatter():
	if not is_inside_tree(): return
	var parts=[]
	for c in get_children():
		if c is CollisionShape2D: parts.append(c)
	if kind==19: parts.pop_back() # cushion remains on seat
	var available=81-get_tree().get_node_count_in_group("mobile")
	var count=mini(available,parts.size())
	if count<2:
		broken=false
		return
	if lab.held==self: lab.held=null
	var room=get_parent()
	room.remove_child(self)
	for i in count:
		var shape=parts[i]
		var size=shape.shape.size
		var offset=shape.position
		if i in [1,2]:
			size.y-=11
			offset.y+=5.5
		var arm=offset.rotated(rotation)
		var board=lab.block(room,position+arm,size,mass/count,"503629")
		board.rotation=rotation
		board.add_to_group("boards")
		board.angular_damp=2
		board.continuous_cd=CCD_MODE_CAST_SHAPE
		lab.block_detail(board,size,kind==19 and i==0)
		board.linear_velocity=linear_velocity+arm.orthogonal()*angular_velocity+arm.normalized()*55
		board.angular_velocity=angular_velocity+randf_range(-4,4)
	queue_free()
	lab.info()
