extends Node2D
var pain=0.0
var delay=0.5
var rising=false
var elapsed=0.0
var goal=Vector2.ZERO

func interrupt():
	rising=false
	delay=0.55
	elapsed=0.0

func hurt(amount):
	interrupt()
	pain=maxf(pain,clampf(amount*0.025,0.42,1.3))

func update_pose(dt,parts,held):
	if not has_meta("loose") or has_meta("burning"): return
	var chest=parts[0]
	if chest.freeze or chest.gravity_scale<=0 or (is_instance_valid(held) and held.get_parent()==self):
		interrupt()
		return
	var face=chest.get_child(2).scale.x
	if pain>0:
		pain=maxf(0,pain-dt)
		var bend=face*minf(1,pain*4)
		for p in parts:
			if not connected_to_chest(p,chest): continue
			var angle={"torso":0.55,"skull":0.85,"upper":-0.25,"lower":-1.6,"thigh":-0.46,"shin":0.26}[p.get_child(2).part]
			p.rotation=rotate_toward(p.rotation,bend*angle,dt*3.2)
			if p!=chest: p.limit_joint()
			p.angular_velocity=clampf(angle_difference(p.rotation,bend*angle)*8,-4,4)
		return
	for i in [0,1,2,3,6,7]:
		if parts[i].get_child(2).fractured or parts[i].get_meta("hp")<26 or (i>0 and not parts[i].has_meta("pin")): return
	if not rising:
		if not chest.grounded: return
		delay-=dt
		if delay>0: return
		goal=Vector2(clampf(chest.position.x,225,get_parent().get_parent().arena_width-25),552)
		var query=PhysicsShapeQueryParameters2D.new()
		query.shape=RectangleShape2D.new()
		query.shape.size=Vector2(38,194)
		query.transform=Transform2D(0,goal+Vector2(0,23))
		var exclude:Array[RID]=[]
		for p in parts: exclude.append(p.get_rid())
		query.exclude=exclude
		if get_world_2d().direct_space_state.intersect_shape(query,1):
			delay=0.5
			return
		rising=true
		for p in parts:
			p.resting=false
			p.sleeping=false
	var aligned=true
	elapsed+=dt
	var crouch=clampf(1-elapsed/0.85,0,1)
	for p in parts:
		if not connected_to_chest(p,chest): continue
		var offset=p.upright
		var angle=0.0
		match p.get_child(2).part:
			"thigh": angle=-0.68
			"shin": angle=0.56
			"torso","skull": angle=0.35
		var diff=goal+offset-p.position
		var turn=angle_difference(p.rotation,angle*crouch*face)
		if diff.length()>3 or absf(turn)>0.06: aligned=false
		p.rotation+=clampf(turn,-dt*3.0,dt*3.0)
		if p!=chest: p.limit_joint()
		p.angular_velocity=clampf(turn*10,-5,5)
		p.linear_velocity=(diff*8+Vector2.UP*16).limit_length(195)
	if aligned and crouch==0:
		for p in parts:
			if not connected_to_chest(p,chest): continue
			p.rotation=0
			p.lock_rotation=true
			p.angular_velocity=0
			p.linear_velocity=Vector2.ZERO
		remove_meta("loose")
		interrupt()
	elif elapsed>2.6:
		interrupt()
		delay=1.5

func connected_to_chest(piece,chest):
	while piece!=chest:
		if not piece.has_meta("pin") or piece.get_child(2).fractured: return false
		piece=piece.proximal
	return true
