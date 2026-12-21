extends Node2D
const Blade=preload("res://blade.gd")
var lab
var blade=Blade.new()
var previous=Vector2.ZERO
var contact
var distance=0.0
var last_cut=Vector2.ZERO
var active=false
var blocked=false
var extracting
var initial_grab=Vector2.ZERO
var entry=Vector2.ZERO
var inward=Vector2.ZERO
var depth=0.0

func _ready():
	lab=get_parent()
	z_index=5
	add_child(blade)
	add_child(solid)
	lab.extra_box(solid,Vector2(29,0),Vector2(34,8))
	sync_solid()
	blade.hide()

func stop():
	active=false
	blocked=false
	sync_solid()
	contact=null
	extracting=null
	distance=0
	depth=0
	blade.hide()
	blade.set_depth(0)

func pull(p):
	for stuck in get_tree().get_nodes_in_group("embedded"):
		if stuck.to_local(p).distance_to(Vector2(Blade.GRIP,0))<24:
			stop()
			active=true
			extracting=stuck
			initial_grab=p
			lab.status.text="Потяни рукоятку назад вдоль клинка"
			return true
	return false

func withdraw(p):
	var axis=Vector2.RIGHT.rotated(extracting.global_rotation)
	var shift=maxf(0,(p-initial_grab).dot(axis))
	var delta=minf(shift,extracting.depth)
	extracting.global_position+=axis*delta
	initial_grab+=axis*delta
	extracting.set_depth(extracting.depth-delta)
	if extracting.depth>0.1: return
	var part=extracting.get_parent()
	var solid_part=extracting.get_meta("solid")
	part.remove_child(solid_part)
	solid_part.queue_free()
	lab.stains.emit(extracting.global_position,axis*65)
	part.remove_child(extracting)
	extracting.queue_free()
	stop()
	lab.status.text="Нож извлечён"

func begin(p):
	stop()
	previous=p
	sync_solid()
	active=true
	blade.position=p
	blade.rotation=-0.2
	blade.show()
	sample(p,Vector2.ZERO,0)
	sync_solid()

func step(p,dt):
	if not active: return
	if is_instance_valid(extracting):
		withdraw(p)
		return
	if p.x<200 or p.x>=lab.arena_width or p.y<0 or p.y>=674:
		stop()
		return
	var motion=p-previous
	blocked=false
	if motion.length()<0.45: return
	var count=maxi(1,ceili(motion.length()/2.5))
	var speed=motion.length()/maxf(dt,0.001)
	for i in count:
		sample(previous.lerp(p,float(i+1)/count),motion/count,speed)
		if not active: return
		if blocked:
			previous=blade.position
			sync_solid()
			return
	previous=p
	sync_solid()

func sample(p,motion,speed):
	var q=PhysicsPointQueryParameters2D.new()
	q.position=p
	var target=null
	for hit in get_world_2d().direct_space_state.intersect_point(q,16):
		var b=hit.collider
		if b!=solid and (not b.has_meta("hp") or b.get_child(2).robot or b.get_child(2).charred):
			blocked=true
			if motion==Vector2.ZERO: stop()
			return
		if not b.has_meta("hp") or b.get_child(2).robot or b.get_child(2).charred: continue
		if target==null or b.z_index>target.z_index: target=b
	if not is_instance_valid(contact): contact=null
	if contact!=null and depth>0 and motion.dot(inward)>0.01 and absf(motion.normalized().dot(inward))>0.72:
		target=contact
	if target!=contact:
		contact=target
		distance=0
		depth=0
		blade.set_depth(0)
		if target!=null:
			var local=target.to_local(p)
			var extent=target.get_child(0).shape.size*0.5
			var edge=extent-local.abs()
			var normal=Vector2(signf(local.x),0) if edge.x<=edge.y else Vector2(0,signf(local.y))
			if normal==Vector2.ZERO: normal=Vector2.RIGHT
			inward=-normal.rotated(target.rotation)
			entry=p
			last_cut=p
			blade.rotation=(-inward).angle()
	blade.position=p
	if target==null:
		if motion.length()>0.1:
			blade.rotation=lerp_angle(blade.rotation,(-motion).angle(),0.24)
		return
	var forward=motion.dot(inward)
	var lateral=absf(motion.cross(inward))
	if forward>lateral*1.25 or (depth>0 and forward<0):
		depth=clampf(depth+forward*clampf(0.35+speed/1700,0.35,0.86),0,13)
		blade.set_depth(depth)
		blade.position=entry+inward*depth
		if depth>=8: embed()
		return
	if lateral<0.1: return
	depth=0
	blade.set_depth(0)
	entry=p
	distance+=lateral
	if distance>=4:
		var skin=target.get_child(2)
		skin.slash(last_cut,p)
		var amount=clampi(roundi(3+speed*0.009),4,13)
		lab.damage(target,amount,p)
		lab.stains.emit(p,-inward*randf_range(24,78)+motion.normalized()*32)
		last_cut=p
		distance=0

func embed():
	if get_tree().get_node_count_in_group("embedded")>=12:
		lab.status.text="Сначала вытащи один из ножей"
		stop()
		return
	var stuck=Blade.new()
	stuck.set_depth(depth)
	contact.add_child(stuck)
	stuck.add_to_group("embedded")
	stuck.global_position=entry+inward*depth
	stuck.global_rotation=(-inward).angle()
	stuck.z_index=4
	lab.extra_box(contact,stuck.position+Vector2(29,0).rotated(stuck.rotation),Vector2(34,8))
	var handle_shape=contact.get_child(-1)
	handle_shape.rotation=stuck.rotation
	stuck.set_meta("solid",handle_shape)
	lab.damage(contact,42,entry)
	contact.apply_central_impulse(inward*contact.mass*35)
	for i in 4: lab.stains.emit(entry,-inward*randf_range(40,110))
	lab.status.text="Потяни рукоятку назад, чтобы вытащить нож"
	stop()

# Physical back of blade and grip. The first 12 pixels are reserved for the tip.
var solid=StaticBody2D.new()
func sync_solid():
	if not active or not blade.visible or is_instance_valid(extracting):
		solid.collision_layer=0
		solid.collision_mask=0
		return
	solid.global_transform=blade.global_transform
	solid.collision_layer=1
	solid.collision_mask=1

func drop_blade():
	if not blocked and active and blade.visible and not is_instance_valid(contact) and not is_instance_valid(extracting) and get_tree().get_node_count_in_group("mobile")<80:
		var b=lab.block(lab.world,blade.to_global(Vector2(24,0)),Vector2(46,8),0.38,"00000000")
		b.rotation=blade.rotation
		b.continuous_cd=RigidBody2D.CCD_MODE_CAST_SHAPE
		var art=Blade.new()
		art.position.x=-24
		b.add_child(art)
	stop()
