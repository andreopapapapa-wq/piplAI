extends RigidBody2D

func _integrate_forces(state):
	if lock_rotation: return
	state.angular_velocity=clampf(state.angular_velocity,-5.5,5.5)
	state.linear_velocity=state.linear_velocity.limit_length(1050)
