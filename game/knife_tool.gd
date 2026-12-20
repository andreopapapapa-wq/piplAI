extends Node2D
const Blade=preload("res://blade.gd")
var lab
var blade=Blade.new()
var previous=Vector2.ZERO
var contact
var dwell=0.0
var distance=0.0
var last_cut=Vector2.ZERO
var active=false

func _ready():
	lab=get_parent()
	z_index=5
	add_child(blade)
	blade.hide()

func stop():
	active=false
	contact=null
	dwell=0
	distance=0
	blade.hide()

func pull(p):
	for stuck in get_tree().get_nodes_in_group("embedded"):
		if stuck.to_local(p).distance_to(Vector2(59,0))<28:
			var part=stuck.get_parent()
			part.remove_child(stuck)
			stuck.queue_free()
			lab.status.text="Нож извлечён"
			return true
	return false

func begin(p):
	stop()
	previous=p
	active=true
	blade.position=p
	blade.rotation=-0.44
	blade.show()
	sample(p,0)

func step(p,dt):
	if not active: return
	if p.x<200 or p.x>=lab.arena_width or p.y<0 or p.y>=674:
		stop()
		return
	var travel=p.distance_to(previous)
	var count=maxi(1,ceili(travel/4.0))
	if travel>2: dwell=0
	for i in count:
		sample(previous.lerp(p,float(i+1)/count),travel/count)
	previous=p
	blade.position=p
	if not is_instance_valid(contact): return
	if travel<1.5: dwell+=dt
	if dwell>=0.4:
		if get_tree().get_node_count_in_group("embedded")>=12:
			lab.status.text="Сначала вытащи один из ножей"
			stop()
			return
		var stuck=Blade.new()
		stuck.embedded=true
		contact.add_child(stuck)
		stuck.add_to_group("embedded")
		stuck.global_position=p-Vector2.RIGHT.rotated(blade.rotation)*10
		stuck.global_rotation=blade.rotation
		stuck.z_index=4
		cut(p,48)
		lab.status.text="Нож остался в теле  •  Коснись рукоятки, чтобы извлечь"
		stop()

func sample(p,travel):
	var q=PhysicsPointQueryParameters2D.new()
	q.position=p
	var target=null
	for hit in get_world_2d().direct_space_state.intersect_point(q,16):
		var b=hit.collider
		if not b.has_meta("hp") or b.get_child(2).robot: continue
		if target==null or b.z_index>target.z_index: target=b
	if target!=contact:
		contact=target
		distance=0
		dwell=0
		last_cut=p
		if target!=null: cut(p,17)
	elif target!=null:
		distance+=travel
		if distance>=6:
			distance-=6
			target.get_child(2).slash(last_cut,p)
			last_cut=p
			cut(p,13)

func cut(p,amount):
	lab.damage(contact,amount,p)
	for i in 3:
		lab.stains.emit(p,Vector2(randf_range(-120,120),randf_range(-120,20)))
