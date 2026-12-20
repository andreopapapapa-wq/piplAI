extends Node2D

const TOOLS = ["Тянуть","Манекен","Ящик","Груз","Пистолет","Дробовик","Удалить","Сброс"]
const PORT = Vector2(220,295)
var mode = 0
var world = Node2D.new()
var held: RigidBody2D
var cursor = Vector2.ZERO
var pending = false
var down = false
var cooldown = 0.0
var traces = []
var status = Label.new()
var bar = VBoxContainer.new()

const Art = preload("res://art.gd")

func surface(p,size,k):
	var b = block(self,p,size,0,"00000000")
	if k: b.add_child(Art.new(k,size))

func _ready():
	add_child(Art.new("room"))
	get_child(0).z_index = -1
	add_child(world)
	for x in [188,1292]: surface(Vector2(x,340),Vector2(24,700),"")
	for y in [-12,686]: surface(Vector2(740,y),Vector2(1080,24),"")
	surface(Vector2(502,613),Vector2(604,122),"")
	surface(Vector2(497,450),Vector2(198,12),"table")
	for x in [336,658]: surface(Vector2(x,484),Vector2(68,12),"seat")
	for y in [72,482]: surface(Vector2(782,y),Vector2(44,144),"")
	surface(Vector2(781,280),Vector2(12,272),"")
	add_child(bar)
	bar.position = Vector2(10,100)
	bar.add_theme_constant_override("separation",6)
	for i in TOOLS.size():
		var b = Button.new()
		b.text = TOOLS[i]
		b.alignment = HORIZONTAL_ALIGNMENT_LEFT
		b.add_theme_constant_override("h_separation",8)
		b.text = "        " + b.text
		var icon = Art.new("icon",Vector2(i,0))
		icon.position = Vector2(26,32)
		b.add_child(icon)
		b.custom_minimum_size = Vector2(176,65)
		b.add_theme_font_size_override("font_size",20)
		b.pressed.connect(select.bind(i))
		bar.add_child(b)
	add_child(status)
	status.position = Vector2(222,688)
	status.add_theme_font_size_override("font_size",16)
	reset_room()

func _draw():
	if mode in [4,5]:
		draw_circle(PORT,10,Color.ORANGE)
		draw_circle(PORT,5,Color.BLACK)

func select(i):
	held = null
	if i == 7:
		reset_room()
		return
	mode = i
	queue_redraw()
	for j in TOOLS.size():
		bar.get_child(j).modulate = Color("ffcc83") if i == j else Color("b9bac6")
	info()

func info():
	status.text = "PIPL LAB      /      %s      •      %d / 80 тел" % [TOOLS[mode],get_tree().get_node_count_in_group("mobile")]

func reset_room():
	for obj in world.get_children():
		obj.free()
	sit(336,1)
	sit(658,-1)
	var fruit = block(world,Vector2(497,420),Vector2(59,48),1,"00000000")
	fruit.add_child(Art.new("pumpkin"))
	var car = block(world,Vector2(1040,596),Vector2(420,122),55,"00000000")
	car.get_child(0).position.y = 17
	car.add_child(Art.new("car"))
	hide_lines()
	select(0)

func block(root,p,size,weight,tint):
	var b = RigidBody2D.new() if weight else StaticBody2D.new()
	root.add_child(b)
	b.position = p
	var shape = CollisionShape2D.new()
	shape.shape = RectangleShape2D.new()
	shape.shape.size = size
	b.add_child(shape)
	var face = Polygon2D.new()
	var h = size * 0.5
	face.polygon = PackedVector2Array([-h,Vector2(h.x,-h.y),h,Vector2(-h.x,h.y)])
	face.color = Color(tint)
	b.add_child(face)
	if tint in ["ffbf61","ee794d"]:
		face.hide()
		b.add_child(Art.new("crate" if tint=="ffbf61" else "steel",size))
	if weight:
		b.mass = weight
		b.add_to_group("mobile")
	return b

func limb(root,p,size,parent=null,pivot=null):
	var b = block(root,p,size,size.x*size.y/1000.0,"53d8ca" if parent else "5096ed")
	b.get_child(1).hide()
	b.add_child(Art.new("head" if int(size.x) in [32,38] else "part",size))
	b.set_meta("hp",100)
	b.contact_monitor = true
	b.max_contacts_reported = 3
	b.body_entered.connect(impact.bind(b))
	if parent:
		var pin = PinJoint2D.new()
		root.add_child(pin)
		pin.position = pivot
		pin.node_a = pin.get_path_to(parent)
		pin.node_b = pin.get_path_to(b)
		pin.angular_limit_lower = -1.1
		pin.angular_limit_upper = 1.1
		pin.angular_limit_enabled = true
		b.set_meta("pin",pin)
	return b

func sit(x,s):
	var root = Node2D.new()
	world.add_child(root)
	var chest = limb(root,Vector2(x,433),Vector2(26,74))
	var head = limb(root,Vector2(x,376),Vector2(32,34),chest,Vector2(x,395))
	head.get_child(2).scale.x = s
	var thigh = limb(root,Vector2(x+25*s,469),Vector2(54,16),chest,Vector2(x,464))
	var shin = limb(root,Vector2(x+47*s,511),Vector2(15,68),thigh,Vector2(x+47*s,474))
	limb(root,Vector2(x+54*s,545),Vector2(29,12),shin,Vector2(x+47*s,541))
	var arm = limb(root,Vector2(x+6*s,423),Vector2(14,42),chest,Vector2(x,405))
	arm.rotation = -s*0.23
	var hand = limb(root,Vector2(x+25*s,451),Vector2(13,38),arm,Vector2(x+12*s,441))
	hand.rotation = -s*0.94
	for part in root.get_children():
		if part is RigidBody2D:
			part.freeze = true
			for other in root.get_children():
				if other is RigidBody2D and other != part: part.add_collision_exception_with(other)

func wake(b):
	if b.freeze:
		for part in b.get_parent().get_children():
			if part is RigidBody2D: part.freeze = false

func doll(p):
	var root = Node2D.new()
	world.add_child(root)
	var chest = limb(root,p,Vector2(48,72))
	limb(root,p+Vector2(0,-59),Vector2(38,40),chest,p+Vector2(0,-37))
	for s in [-1,1]:
		var leg = limb(root,p+Vector2(13*s,58),Vector2(21,40),chest,p+Vector2(13*s,37))
		limb(root,p+Vector2(13*s,101),Vector2(20,42),leg,p+Vector2(13*s,79))
		var arm = limb(root,p+Vector2(36*s,-12),Vector2(17,40),chest,p+Vector2(30*s,-29))
		limb(root,p+Vector2(36*s,31),Vector2(16,40),arm,p+Vector2(36*s,9))

func impact(other,b):
	var v = b.linear_velocity
	if other is RigidBody2D:
		v -= other.linear_velocity
	if v.length() > 610:
		damage(b,int((v.length()-610)*0.1))

func damage(b,amount):
	if not b.has_meta("hp"): return
	var hp = max(0,b.get_meta("hp")-amount)
	b.set_meta("hp",hp)
	b.get_child(2).modulate = Color("ae232b").lerp(Color.WHITE,hp/100.0)
	if hp == 0 and b.has_meta("pin"):
		b.get_meta("pin").queue_free()
		b.remove_meta("pin")

func shoot(p):
	if cooldown > 0: return
	var wide = mode == 5
	cooldown = 0.7 if wide else 0.2
	for i in range(7 if wide else 1):
		var dir = PORT.direction_to(p).rotated((i-3)*0.052 if wide else 0.0)
		var end = PORT+dir*1500
		var hit = get_world_2d().direct_space_state.intersect_ray(PhysicsRayQueryParameters2D.create(PORT,end))
		if hit:
			end = hit.position
			if hit.collider is RigidBody2D:
				wake(hit.collider)
				hit.collider.apply_impulse(dir*(160 if wide else 480),end-hit.collider.position)
				damage(hit.collider,20 if wide else 40)
		if traces.size() <= i:
			var line = Line2D.new()
			line.width = 3
			add_child(line)
			traces.append(line)
		traces[i].points = PackedVector2Array([PORT,end])
		traces[i].default_color = Color.ORANGE if wide else Color.AQUA
		traces[i].show()
	get_tree().create_timer(0.08).timeout.connect(hide_lines)

func hide_lines():
	for line in traces: line.hide()

func _unhandled_input(e):
	if e is InputEventMouseButton and e.button_index == MOUSE_BUTTON_LEFT and e.pressed:
		cursor = e.position
		pending = cursor.x > 200 and cursor.y > 0 and cursor.y < 674
		down = pending

func _input(e):
	if e is InputEventMouseButton and not e.pressed:
		down = false
		held = null
	if e is InputEventMouseMotion and down and mode == 0:
		cursor = e.position

func act(p):
	var space = get_world_2d().direct_space_state
	if mode in [4,5]:
		shoot(p)
	elif mode in [1,2,3]:
		var count = get_tree().get_node_count_in_group("mobile")
		if count + (10 if mode == 1 else 1) > 80:
			status.text = "Лимит физики • Удали лишние предметы"
			return
		var q = PhysicsShapeQueryParameters2D.new()
		q.shape = RectangleShape2D.new()
		q.shape.size = Vector2(94,206) if mode == 1 else Vector2(84,84)
		q.transform = Transform2D(0,p+Vector2(0,21) if mode == 1 else p)
		if space.intersect_shape(q,1):
			status.text = "Здесь мало места"
			return
		if mode == 1: doll(p)
		elif mode == 2: block(world,p,Vector2(82,82),3,"ffbf61")
		else: block(world,p,Vector2(54,54),18,"ee794d")
	else:
		var q = PhysicsPointQueryParameters2D.new()
		q.position = p
		var hits = space.intersect_point(q,1)
		if hits.is_empty(): return
		var b = hits[0].collider
		if b is RigidBody2D:
			if mode == 6:
				var obj = b if b.get_parent() == world else b.get_parent()
				world.remove_child(obj)
				obj.queue_free()
			elif down:
				wake(b)
				held = b
	info()

func _physics_process(dt):
	cooldown -= dt
	if pending:
		pending = false
		act(cursor)
	if is_instance_valid(held):
		var diff = cursor.clamp(Vector2(223,25),Vector2(1240,640))-held.position
		held.apply_central_force((diff*150-held.linear_velocity*18).limit_length(18000)*held.mass)
