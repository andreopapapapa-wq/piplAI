extends SceneTree

func _initialize():
	call_deferred("test")

func test():
	var lab = load("res://lab.tscn").instantiate()
	root.add_child(lab)
	var empty_start=lab.world.get_child_count()==0
	lab.doll(Vector2(500,320))
	await physics_frame
	await physics_frame
	var chest = lab.world.get_child(0).get_child(0)
	lab.select(4)
	lab.act(chest.position)
	var ok = false
	for part in chest.get_parent().get_children():
		if part.get_meta("hp",100) == 60: ok = true
	lab.cooldown = 0
	lab.select(5)
	lab.act(chest.position)
	ok = ok and not chest.freeze and lab.traces.size() == 7
	lab.select(2)
	lab.act(Vector2(900,300))
	await physics_frame
	await physics_frame
	ok = ok and get_node_count_in_group("mobile") == 11
	lab.select(6)
	lab.act(Vector2(900,300))
	ok = ok and get_node_count_in_group("mobile") == 10
	lab.select(7)
	ok = ok and lab.mode == 0 and get_node_count_in_group("mobile") == 0 and empty_start
	for i in 5: lab.open_page(i)
	lab.doll(Vector2(500,320))
	chest=lab.world.get_child(0).get_child(0)
	var original=chest.mass
	for i in [16,12,13,14,15,17]:
		lab.select(i)
		lab.inject(chest)
		match i:
			16: ok=ok and chest.get_meta("hp")==68
			12: ok=ok and chest.get_meta("hp")==100
			13: ok=ok and chest.freeze
			14: ok=ok and not chest.freeze and chest.gravity_scale==0
			15: ok=ok and chest.mass==original*4
			17: ok=ok and chest.mass==original and chest.gravity_scale==1
	lab.select(7)
	for i in range(18,30):
		lab.select(i)
		lab.act(Vector2(1000,220))
		ok=ok and get_node_count_in_group("mobile")==1
		lab.select(7)
		await physics_frame
	for i in range(8,12):
		lab.cooldown=0
		lab.select(i)
		lab.act(Vector2(336,433))
		ok=ok and lab.cooldown>0
	lab.select(26)
	lab.act(Vector2(650,300))
	lab.act(Vector2(800,300))
	lab.select(2)
	lab.act(Vector2(950,300))
	lab.select(30)
	lab.act(Vector2(510,300))
	for i in 21: await physics_frame
	ok=ok and get_node_count_in_group("mobile")==1 and lab.world.get_child(0).linear_velocity.x>0
	lab.select(7)
	ok=ok and lab.effects.get_child_count()==0 and lab.fuses.is_empty()
	lab.select(31)
	lab.act(Vector2(580,548))
	for i in 150: await physics_frame
	var body=lab.world.get_child(0).get_child(0)
	ok=ok and body.position.is_finite() and abs(body.position.y-550)<8 and body.lock_rotation
	var shins=[]
	for piece in body.get_parent().get_children():
		if piece is RigidBody2D and piece.get_child(2).part=="shin": shins.append(piece.position)
	ok=ok and shins.size()==2 and shins[0].distance_to(shins[1])<1.0
	lab.explode(body.position)
	ok=ok and not body.lock_rotation
	print("Smoke test: ",ok)
	quit(0 if ok else 1)
