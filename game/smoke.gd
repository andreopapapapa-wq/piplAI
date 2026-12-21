extends SceneTree

func _initialize():
	call_deferred("test")

func tap(pos):
	for pressed in [true,false]:
		var e=InputEventMouseButton.new()
		e.button_index=MOUSE_BUTTON_LEFT
		e.position=pos
		e.pressed=pressed
		root.push_input(e,true)
		await physics_frame
		await physics_frame
func test():
	root.size=Vector2i(1280,720)
	var lab = load("res://lab.tscn").instantiate()
	root.add_child(lab)
	var empty_start=lab.world.get_child_count()==0
	lab.doll(Vector2(500,320))
	await physics_frame
	await physics_frame
	var chest = lab.world.get_child(0).get_child(0)
	var ok=true
	for id in [4,5]:
		lab.select(id)
		lab.act(Vector2(315,320))
		await physics_frame
		await physics_frame
		ok=ok and lab.gun==null and lab.traces.is_empty() == (id==4)
		lab.act(Vector2(315,320))
		lab.act(chest.position)
		lab.cooldown=0
		lab.trigger=true
		await physics_frame
		await physics_frame
		ok=ok and lab.cooldown>0 and lab.gun!=null
		if id==4:
			var injured=false
			for part in chest.get_parent().get_children():
				if part.get_meta("hp",100)==60: injured=true
			ok=ok and injured
		lab.drop()
		lab.undo_spawn()
		await physics_frame
	ok=ok and lab.traces.size()==7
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
		await physics_frame
		lab.equip(lab.world.get_child(-1))
		lab.shoot(Vector2(800,433))
		ok=ok and lab.cooldown>0
		lab.select(7)
		await physics_frame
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
	for i in 60:
		await physics_frame
		for piece in body.get_parent().get_children():
			if piece is RigidBody2D: ok=ok and piece.position.is_finite() and abs(piece.angular_velocity)<9
	lab.select(7)
	await physics_frame
	await tap(Vector2(60,22))
	await tap(Vector2(32,120))
	ok=ok and lab.mode==4
	await tap(Vector2(490,300))
	await tap(Vector2(490,305))
	ok=ok and is_instance_valid(lab.gun)
	await tap(Vector2(850,505))
	await tap(Vector2(lab.arena_width-90,55))
	ok=ok and lab.cooldown>0
	await tap(Vector2(lab.arena_width-90,125))
	ok=ok and lab.gun==null
	await tap(Vector2(lab.arena_width-90,695))
	ok=ok and lab.world.get_child_count()==0
	lab.select(2)
	for x in [340,590]:
		for pressed in [true,false]:
			var event=InputEventMouseButton.new()
			event.position=Vector2(x,200)
			event.button_index=MOUSE_BUTTON_LEFT
			event.pressed=pressed
			root.push_input(event,true)
	for i in 3: await physics_frame
	ok=ok and lab.world.get_child_count()==2
	lab.select(8)
	lab.act(Vector2(400,350))
	var rifle=lab.world.get_child(-1)
	lab.equip(rifle)
	lab.shoot(Vector2(950,350))
	lab.drop()
	lab.select(4)
	lab.act(Vector2(540,350))
	var pistol=lab.world.get_child(-1)
	lab.equip(pistol)
	ok=ok and pistol.get_meta("weapon")==4 and lab.cooldown==0
	lab.equip(rifle)
	ok=ok and lab.cooldown>0
	lab.explode(rifle.position)
	ok=ok and lab.gun==null and not rifle.freeze and not lab.fire_button.visible
	lab.reset_room()
	ok=ok and lab.fx_player.life==0 and not lab.traces[0].visible
	lab.select(26)
	lab.act(Vector2(480,380))
	lab.ignite(lab.world.get_child(-1))
	lab.undo_spawn()
	ok=ok and lab.fuses.is_empty()
	await tap(Vector2(123,565))
	ok=ok and paused
	await tap(Vector2(123,565))
	ok=ok and not paused
	print("Arena width: ",lab.arena_width)
	lab.reset_room()
	var joints=[]
	for x in [460,980]:
		lab.doll(Vector2(x,320))
		var obj=lab.world.get_child(-1)
		lab.wake(obj.get_child(0))
		for piece in obj.get_children():
			if piece is RigidBody2D:
				piece.gravity_scale=0
				if piece.has_meta("pin"): joints.append(piece)
	var peak=0.0
	for frame in 240:
		await physics_frame
		for child in joints:
			child.angular_velocity=5.0 if frame<120 else -5.0
		await process_frame
		for child in joints:
			var angle=angle_difference(child.proximal.rotation,child.rotation)
			peak=maxf(peak,absf(angle-clampf(angle,child.lower,child.upper)))
	print("Max joint overshoot after correction (degrees): ",rad_to_deg(peak))
	ok=ok and joints.size()==18 and peak<deg_to_rad(0.1)
	lab.reset_room()
	lab.select(1)
	lab.act(Vector2(440,546))
	lab.select(4)
	lab.act(Vector2(560,410))
	await physics_frame
	lab.equip(lab.world.get_child(-1))
	lab.grip_button.pressed.emit()
	lab.aim=Vector2(900,510)
	for i in 10: await physics_frame
	ok=ok and lab.arm_pair.size()==2
	var palm=lab.arm_pair[1].to_global(Vector2(0,18))
	ok=ok and palm.distance_to(lab.gun.to_global(Vector2(-10,10)))<2
	lab.shoot(lab.aim)
	ok=ok and lab.effects.get_child_count()>0
	lab.drop()
	ok=ok and lab.arm_pair.is_empty()
	lab.reset_room()
	lab.doll(Vector2(400,320))
	var torso=lab.world.get_child(0).get_child(0)
	var skin=torso.get_child(2)
	for i in 2: lab.damage(torso,40,torso.position+Vector2(7,-8))
	ok=ok and skin.wounds.size()==1 and skin.wounds[0].depth>=0.76
	for i in 70: await physics_frame
	ok=ok and not lab.stains.spots.is_empty()
	lab.select(12)
	lab.inject(torso)
	ok=ok and skin.wounds.is_empty() and skin.bleeding==0
	lab.reset_room()
	ok=ok and lab.stains.spots.is_empty() and lab.stains.droplets.is_empty()
	lab.catalog.open_page(0)
	lab.catalog.filter_items("НоЖ")
	ok=ok and lab.catalog.cards[32].visible and not lab.catalog.cards[4].visible
	lab.catalog.open_page(1)
	lab.catalog.pick(32)
	lab.doll(Vector2(640,551))
	await physics_frame
	await physics_frame
	lab.down=true
	lab.cursor=Vector2(631,532)
	lab.act(lab.cursor)
	for i in 32: await physics_frame
	var target=lab.world.get_child(0).get_child(0)
	ok=ok and target.get_meta("hp")==100 and get_node_count_in_group("embedded")==0
	lab.cursor=Vector2(631,570)
	for i in 3: await physics_frame
	ok=ok and get_node_count_in_group("embedded")==0 and not target.get_child(2).slashes.is_empty()
	lab.knife.stop()
	lab.cursor=Vector2(590,551)
	lab.act(lab.cursor)
	lab.cursor=Vector2(653,551)
	for i in 3: await physics_frame
	var embedded=get_nodes_in_group("embedded")
	print("Knife count: ",embedded.size())
	ok=ok and embedded.size()==1
	if not embedded.is_empty():
		var stuck=embedded[0]
		var skin_part=stuck.get_parent().get_child(2)
		ok=ok and not skin_part.wounds.is_empty() and not skin_part.slashes.is_empty() and skin_part.bleeding>0
		var handle=stuck.to_global(Vector2(38,0))
		lab.act(handle)
		ok=ok and get_node_count_in_group("embedded")==1
		lab.knife.step(handle+Vector2(-30,0),0.016)
		ok=ok and get_nodes_in_group("embedded").is_empty()
	lab.down=false
	lab.catalog.clear_scene(2)
	ok=ok and lab.world.get_child_count()==0
	lab.catalog.clear_scene(1)
	ok=ok and lab.stains.droplets.is_empty()
	lab.reset_room()
	lab.doll(Vector2(640,550))
	lab.select(33)
	for i in 3: await physics_frame
	lab.act(Vector2(640,535))
	var burnt_actor=lab.world.get_child(0)
	ok=ok and burnt_actor.has_meta("burning")
	var before=burnt_actor.get_child_count()
	lab.act(Vector2(640,535))
	ok=ok and before==burnt_actor.get_child_count()
	for i in 325: await physics_frame
	var bones_count=0
	for segment in burnt_actor.get_children():
		if segment is RigidBody2D:
			bones_count+=1
			var layer=segment.get_child(2)
			ok=ok and layer.charred and layer.bleeding==0 and segment.position.is_finite()
	print("Bones: ",bones_count)
	ok=ok and bones_count==10 and burnt_actor.get_child_count()==before-1
	lab.reset_room()
	lab.reset_room()
	lab.doll(Vector2(500,110))
	var fall_actor=lab.world.get_child(0)
	var depth=0.0
	for tick in 240:
		if tick==65:
			lab.held=fall_actor.get_child(1)
			lab.wake(lab.held)
			lab.cursor=Vector2(520,670)
		if tick==130:
			lab.held=null
			lab.explode(Vector2(480,570))
		await physics_frame
		await process_frame
		for fall_piece in fall_actor.get_children():
			if fall_piece is RigidBody2D:
				for box in fall_piece.get_children():
					if box is CollisionShape2D:
						var half=box.shape.size*0.5
						var bottom=box.global_position.y+absf(box.global_transform.x.y)*half.x+absf(box.global_transform.y.y)*half.y
						depth=maxf(depth,bottom-674)
	print("Floor penetration: ",depth)
	ok=ok and depth<0.05
	lab.reset_room()
	lab.select(1)
	lab.doll(Vector2(640,350))
	var check_body=lab.world.get_child(0).get_child(0)
	var check_skin=check_body.get_child(2)
	lab.damage(check_body,15,check_body.position,"impact")
	ok=ok and check_skin.bleeding==0
	check_skin.heal()
	for offset in [-14,14]:
		lab.damage(check_body,30,check_body.position+Vector2(7,offset),"shot")
	check_skin.bleed(0.016,lab.stains)
	ok=ok and lab.stains.droplets.size()==2
	check_skin.bleed(6.0,lab.stains)
	ok=ok and check_skin.bleeding==0
	var check_head=check_body.get_parent().get_child(1)
	lab.damage(check_head,100)
	ok=ok and check_skin.wounds[-1].kind=="tear" and check_head.get_child(2).wounds[-1].kind=="tear"
	lab.reset_room()
	lab.select(19)
	lab.spawn_item(Vector2(500,600))
	for i in 45: await physics_frame
	ok=ok and get_node_count_in_group("boards")==0
	lab.reset_room()
	lab.select(19)
	lab.spawn_item(Vector2(500,480))
	var thrown=lab.world.get_child(0)
	lab.doll(Vector2(720,550))
	lab.select(0)
	lab.held=thrown
	lab.down=true
	lab.cursor=Vector2(1050,480)
	for i in 30: await physics_frame
	print("Chair fragments: ",get_node_count_in_group("boards"))
	ok=ok and get_node_count_in_group("boards")==4
	lab.down=false
	lab.reset_room()
	lab.doll(Vector2(600,550))
	var settled=lab.world.get_child(0).get_meta("segments")
	for i in 120: await physics_frame
	var poses=[]
	for limb19 in settled: poses.append(limb19.transform)
	for i in 30: await physics_frame
	for i in settled.size():
		ok=ok and settled[i].transform.is_equal_approx(poses[i])
	lab.wake(settled[0])
	ok=ok and not settled[0].resting
	lab.reset_room()
	lab.select(19)
	lab.spawn_item(Vector2(500,415))
	for i in 55: await physics_frame
	ok=ok and get_node_count_in_group("boards")==0 and lab.world.get_child_count()==1
	lab.reset_room()
	lab.select(32)
	lab.knife.begin(Vector2(550,360))
	lab.knife.drop_blade()
	var dropped20=lab.world.get_child(0)
	ok=ok and dropped20 is RigidBody2D
	lab.doll(Vector2(575,550))
	var patient20=lab.world.get_child(1).get_meta("segments")
	var touch20=false
	for i in 55:
		await physics_frame
		if dropped20 in patient20[1].get_colliding_bodies(): touch20=true
	print("Blade contact: ",touch20)
	ok=ok and touch20
	lab.reset_room()
	lab.select(1)
	lab.doll(Vector2(650,550))
	var injured20=lab.world.get_child(0).get_meta("segments")
	lab.damage(injured20[0],35)
	var bent20=0.0
	for i in 220:
		await physics_frame
		if i<40: bent20=maxf(bent20,absf(injured20[0].rotation))
	print("Bend and stand: ",bent20," ",injured20[0].lock_rotation)
	ok=ok and bent20>0.15 and injured20[0].lock_rotation
	lab.reset_room()
	lab.select(1)
	lab.doll(Vector2(500,110))
	var bones21=lab.world.get_child(0).get_meta("segments")
	var gap21=0.0
	for tick21 in 190:
		await physics_frame
		await process_frame
		for leg21 in [bones21[3],bones21[7]]:
			gap21=maxf(gap21,leg21.to_global(leg21.anchor_b).distance_to(leg21.proximal.to_global(leg21.anchor_a)))
	var calf21=bones21[3]
	print("Knee gap: ",gap21," fracture: ",calf21.get_child(2).fractured)
	ok=ok and gap21<1 and calf21.has_meta("pin") and calf21.get_child(2).fractured and not bones21[0].lock_rotation
	lab.select(12)
	lab.inject(calf21)
	for tick21 in 220: await physics_frame
	print("Recovered: ",bones21[0].lock_rotation)
	ok=ok and not calf21.get_child(2).fractured and bones21[0].lock_rotation
	lab.damage(bones21[9],30,null,"impact")
	ok=ok and bones21[9].get_child(2).fractured and bones21[9].has_meta("pin")
	lab.reset_room()
	print("Smoke test: ",ok)
	quit(0 if ok else 1)
