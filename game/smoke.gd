extends SceneTree

func _initialize():
	call_deferred("test")

func test():
	var lab = load("res://lab.tscn").instantiate()
	root.add_child(lab)
	await physics_frame
	await physics_frame
	var chest = lab.world.get_child(0).get_child(0)
	lab.select(4)
	assert(chest.freeze)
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
	ok = ok and get_node_count_in_group("mobile") == 17
	lab.select(6)
	lab.act(Vector2(900,300))
	ok = ok and get_node_count_in_group("mobile") == 16
	lab.select(7)
	ok = ok and lab.mode == 0 and get_node_count_in_group("mobile") == 16
	print("Smoke test: ",ok)
	quit(0 if ok else 1)
