extends RigidBody2D

func _integrate_forces(state):
	if resting:
		if state.linear_velocity.length()<120 and absf(state.angular_velocity)<3:
			state.transform=rest_pose
			state.linear_velocity=Vector2.ZERO
			state.angular_velocity=0
			return
		resting=false
		component.still_time=0
	if lock_rotation: return
	state.angular_velocity=clampf(state.angular_velocity,-5.5,5.5)
	state.linear_velocity=state.linear_velocity.limit_length(1050)
	if has_meta("pin") and is_instance_valid(proximal):
		var angle=angle_difference(proximal.rotation,state.transform.get_rotation())
		var relative=state.angular_velocity-proximal.angular_velocity
		var lo=minf(0,(lower-angle)/state.step)
		var hi=maxf(0,(upper-angle)/state.step)
		state.angular_velocity=proximal.angular_velocity+clampf(relative,lo,hi)

var proximal: RigidBody2D
var anchor_a: Vector2
var anchor_b: Vector2
var lower: float
var upper: float

func bind_joint(parent,point,minimum,maximum):
	proximal=parent
	anchor_a=parent.to_local(point)
	anchor_b=to_local(point)
	lower=minimum
	upper=maximum
	add_to_group("articulated")

func limit_joint():
	if resting or sleeping or freeze or not has_meta("pin"): return
	if lock_rotation and get_child(2).part not in ["thigh","shin"]: return
	var delta=angle_difference(proximal.rotation,rotation)
	var bound=clampf(delta,lower,upper)
	var relative=angular_velocity-proximal.angular_velocity
	if (delta>=upper and relative>0) or (delta<=lower and relative<0):
		angular_velocity=proximal.angular_velocity
	var pivot=proximal.to_global(anchor_a)
	if absf(delta-bound)>0.00001:
		rotation=proximal.rotation+bound
	var correction=pivot-to_global(anchor_b)
	if correction.length_squared()>0.25:
		if correction.length_squared()>4.0:
			var hit=move_and_collide(correction,true,0.01)
			if hit and not hit.get_collider().has_meta("boundary"): correction=hit.get_travel()
		position+=correction

# Project the assembled pose as a unit so correcting a knee cannot detach a foot.
var colliders=[]
var bottom_y=0.0
var left_x=0.0
var right_x=0.0
var shift_x=0.0

func floor_depth(floor_y):
	var axis=transform
	bottom_y=position.y
	left_x=position.x
	right_x=position.x
	for box in colliders:
		var half=box.shape.size*0.5
		var extent=absf(axis.x.y)*half.x+absf(axis.y.y)*half.y
		var radius=absf(axis.x.x)*half.x+absf(axis.y.x)*half.y
		var center=(axis*box.position).x
		left_x=minf(left_x,center-radius)
		right_x=maxf(right_x,center+radius)
		bottom_y=maxf(bottom_y,(axis*box.position).y+extent)
	return bottom_y-floor_y

var component
var lift=0.0
var still_time=0.0
var grounded=false
var peak_speed=0.0
var previous=Vector2.INF
var previous_angle=0.0

var resting=false
var rest_pose=Transform2D.IDENTITY
var upright=Vector2.ZERO
