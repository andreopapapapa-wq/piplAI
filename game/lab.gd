extends Node2D

const TOOLS = ["Тянуть","Манекен","Ящик","Груз","Пистолет","Дробовик","Удалить","Сброс","Винтовка","Автомат","Импульс","Лазер","Лечение","Стазис","Полёт","Масса","Токсин","Очистка","Стол","Стул","Табурет","Шкаф","Кровать","Диван","Тыква","Мяч","Бочка","Доска","Бутылка","Колесо","Взрыв","Робот"]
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
var bar = CanvasLayer.new()

const Art = preload("res://art.gd")

const Item = preload("res://items.gd")
const CATEGORIES = ["База","Оружие","Шприцы","Мебель","Вещи"]
const PAGES = [[31,1,2,3,30,7],[4,5,8,9,10,11],[12,13,14,15,16,17],[18,19,20,21,22,23],[24,25,26,27,28,29]]
const EFFECTS = ["Лечит повреждения","Фиксирует позу","Нулевая тяжесть","Увеличивает вес","Наносит урон","Снимает эффекты"]
const WEAPONS = [4,5,8,9,10,11]
var page = 0
var tabs = []
var cards = []
var slow = false

func button_at(pos,extent,title,font_size):
	var btn=Button.new()
	btn.position=pos
	btn.size=extent
	btn.text=title
	btn.focus_mode=Control.FOCUS_NONE
	btn.add_theme_font_size_override("font_size",font_size)
	bar.add_child(btn)
	return btn

func menu():
	bar.layer=4
	add_child(bar)
	for i in CATEGORIES.size():
		var tab=button_at(Vector2(8+92*(i%2),62+52*(i/2)),Vector2(88,48),CATEGORIES[i],16)
		tab.pressed.connect(open_page.bind(i))
		tabs.append(tab)
	var pause_btn=button_at(Vector2(100,166),Vector2(88,48),"Пауза",16)
	pause_btn.process_mode=Node.PROCESS_MODE_ALWAYS
	pause_btn.pressed.connect(func():
		down=false
		held=null
		get_tree().paused = not get_tree().paused
		pause_btn.text = "Пуск" if get_tree().paused else "Пауза")
	for i in 6:
		var b=button_at(Vector2(8+92*(i%2),230+100*(i/2)),Vector2(88,94),"",15)
		b.pressed.connect(pick.bind(i))
		cards.append(b)
	var drag=button_at(Vector2(8,542),Vector2(180,49),"Тянуть",18)
	drag.pressed.connect(select.bind(0))
	var erase=button_at(Vector2(8,598),Vector2(180,49),"Удалить",18)
	erase.pressed.connect(select.bind(6))
	var speed=button_at(Vector2(8,654),Vector2(180,49),"Время  ×1",17)
	speed.pressed.connect(func():
		slow = not slow
		Engine.time_scale = 0.25 if slow else 1.0
		speed.text = "Время  ×0.25" if slow else "Время  ×1")
	open_page(0)

func pick(slot):
	select(PAGES[page][slot])

func open_page(index):
	select(0)
	page=index
	for i in tabs.size():
		tabs[i].modulate=Color("ffce7e") if i==page else Color("b8bfce")
	for i in 6:
		var b=cards[i]
		var id=PAGES[page][i]
		for child in b.get_children(): child.queue_free()
		var icon=Art.new("icon",Vector2(id,0)) if id<8 else Item.new(id,true)
		icon.position=Vector2(44,32)
		b.add_child(icon)
		b.text="\n\n"+TOOLS[id]
	highlight()

func highlight():
	for i in cards.size():
		cards[i].modulate=Color("ffca76") if PAGES[page][i]==mode else Color.WHITE

func inject(b):
	if not b.has_meta("hp"):
		status.text="Выбери манекен"
		return
	wake(b)
	for part in b.get_parent().get_children():
		if not part is RigidBody2D: continue
		if not part.has_meta("weight"): part.set_meta("weight",part.mass)
		match mode:
			12:
				part.set_meta("hp",100)
				part.get_child(2).modulate=Color.WHITE
			13: part.freeze=true
			14:
				part.gravity_scale=0
				part.linear_velocity=Vector2.UP*55
			15:
				part.mass=part.get_meta("weight")*4
				part.gravity_scale=1.6
			16: damage(part,32)
			17:
				part.gravity_scale=1
				part.mass=part.get_meta("weight")
		part.modulate=Color.WHITE if mode==17 else Color.WHITE.lerp(Color(Item.SERUM[mode-12]),0.42)
	info()

func spawn_item(p):
	var size=Item.SIZES[mode-18]
	var q=PhysicsShapeQueryParameters2D.new()
	q.shape=RectangleShape2D.new()
	q.shape.size=size
	q.transform=Transform2D(0,p)
	if get_tree().get_node_count_in_group("mobile")>=80 or get_world_2d().direct_space_state.intersect_shape(q,1):
		status.text="Нет места или достигнут лимит"
		return
	var b=block(world,p,size,[8,4,3,19,11,14,1,1,10,2,0.5,4][mode-18],"00000000")
	if mode==26: b.set_meta("barrel",true)
	if mode in [18,19,20]:
		var top=0 if mode==19 else -size.y/2
		b.get_child(0).shape.size=Vector2(size.x,10)
		b.get_child(0).position.y=top+5
		for side in [-1,1]:
			var leg=CollisionShape2D.new()
			leg.shape=RectangleShape2D.new()
			leg.shape.size=Vector2(9,size.y/2-top)
			leg.position=Vector2(side*(size.x/2-8),top/2+size.y/4)
			b.add_child(leg)
		if mode==19:
			var back=CollisionShape2D.new()
			back.shape=RectangleShape2D.new()
			back.shape.size=Vector2(8,55)
			back.position=Vector2(-27,-27)
			b.add_child(back)
	if mode in [25,29]:
		var circle=CircleShape2D.new()
		circle.radius=size.x/2
		b.get_child(0).shape=circle
		b.physics_material_override=PhysicsMaterial.new()
		b.physics_material_override.bounce=0.82 if mode==25 else 0.25
	b.add_child(Art.new("pumpkin") if mode==24 else Item.new(mode))
	info()

const Burst=preload("res://blast.gd")
var fuses={}
var effects=Node2D.new()

func ignite(b):
	if b.has_meta("barrel") and not fuses.has(b):
		fuses[b]=0.14
		b.modulate=Color(2,1.3,0.7)

func explode(p):
	if effects.get_child_count()>=6: effects.get_child(0).free()
	var fx=Burst.new()
	fx.position=p
	effects.add_child(fx)
	for b in get_tree().get_nodes_in_group("mobile"):
		var delta=b.position-p
		var strength=1.0-delta.length()/255.0
		if strength<=0: continue
		if b.has_meta("barrel") and strength>0.22:
			ignite(b)
			continue
		wake(b)
		var direction=(delta.normalized()+Vector2.UP*0.48).normalized()
		b.apply_central_impulse(direction*strength*minf(1250*b.mass,3400))
		b.apply_torque_impulse(randf_range(-12000,12000)*strength)
		damage(b,int(110*strength))

func tick_fuses(dt):
	for b in fuses.keys():
		if not is_instance_valid(b) or not b.is_inside_tree():
			fuses.erase(b)
			continue
		fuses[b]-=dt
		if fuses[b]<=0:
			var p=b.position
			fuses.erase(b)
			if held==b: held=null
			world.remove_child(b)
			b.queue_free()
			explode(p)
			info()

func surface(p,size,k):
	var b = block(self,p,size,0,"00000000")
	if k: b.add_child(Art.new(k,size))

func _ready():
	add_child(Art.new("room"))
	get_child(0).z_index = -1
	add_child(world)
	for x in [188,1292]: surface(Vector2(x,340),Vector2(24,700),"")
	for y in [-12,686]: surface(Vector2(740,y),Vector2(1080,24),"")
	var mask=Polygon2D.new()
	mask.polygon=PackedVector2Array([Vector2(200,0),Vector2(1280,0),Vector2(1280,674),Vector2(200,674)])
	mask.clip_children=CanvasItem.CLIP_CHILDREN_ONLY
	mask.z_index=2
	add_child(mask)
	mask.add_child(effects)
	menu()
	add_child(status)
	status.z_index=5
	status.position = Vector2(222,688)
	status.add_theme_font_size_override("font_size",16)
	reset_room()

func _draw():
	if mode in WEAPONS:
		draw_circle(PORT,10,Color.ORANGE)
		draw_circle(PORT,5,Color.BLACK)

func select(i):
	held = null
	if i == 7:
		reset_room()
		return
	mode = i
	queue_redraw()
	highlight()
	info()

func info():
	status.text = "PIPL LAB      /      %s      •      %d / 80 тел" % [TOOLS[mode],get_tree().get_node_count_in_group("mobile")]

	if mode==30: status.text+="     •     Коснись поля для взрыва"
	if mode in range(12,18): status.text += "     •     "+EFFECTS[mode-12]+"  /  Коснись манекена"

func reset_room():
	for obj in world.get_children():
		obj.free()
	fuses.clear()
	for fx in effects.get_children(): fx.free()
	pending=false
	down=false
	cooldown=0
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

const Figure=preload("res://figure.gd")
func limb(root,p,size,part,side,parent=null,pivot=null,angle=0.0):
	var b = block(root,p,size,size.x*size.y/1000.0,"53d8ca" if parent else "5096ed")
	b.rotation=angle
	b.get_child(1).hide()
	b.add_child(Figure.new(part,side,mode==31))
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
		pin.angular_limit_lower = -0.015
		pin.angular_limit_upper = 0.015
		pin.angular_limit_enabled = false
		b.set_meta("pin",pin)
	return b

func wake(b):
	if not is_instance_valid(b) or not b.is_inside_tree(): return
	if b.has_meta("hp") and not b.get_parent().has_meta("loose"):
		b.get_parent().set_meta("loose",true)
		for joint in b.get_parent().get_children():
			if joint is RigidBody2D: joint.lock_rotation=false
			if joint is PinJoint2D:
				joint.angular_limit_lower=-1.1
				joint.angular_limit_upper=1.1
				joint.angular_limit_enabled=true
	if b.freeze:
		for part in b.get_parent().get_children():
			if part is RigidBody2D: part.freeze = false

func doll(p):
	var root = Node2D.new()
	world.add_child(root)
	var face=1 if p.x<740 else -1
	var chest=limb(root,p,Vector2(32,70),"torso",face)
	limb(root,p+Vector2(2*face,-56),Vector2(34,36),"skull",face,chest,p+Vector2(0,-36))
	for side in [-1,1]:
		var offset=side*face
		var thigh=limb(root,p+Vector2(offset*10,52),Vector2(17,44),"thigh",face,chest,p+Vector2(offset*6,33),-offset*0.17)
		var calf=limb(root,p+Vector2(offset*15,97),Vector2(15,48),"shin",face,thigh,p+Vector2(offset*14,74),-offset*0.05)
		var sole=CollisionShape2D.new()
		sole.shape=RectangleShape2D.new()
		sole.shape.size=Vector2(22,6)
		sole.position=Vector2(face*5,21)
		calf.add_child(sole)
		var arm=limb(root,p+Vector2(-offset*13,-9),Vector2(15,39),"upper",face,chest,p+Vector2(-offset*10,-26),offset*0.16)
		var hand=limb(root,p+Vector2(-offset*15,29),Vector2(13,40),"lower",face,arm,p+Vector2(-offset*15,10),-offset*0.14)
		for piece in [thigh,calf,arm,hand]:
			piece.z_index=-1 if side<0 else 1
			if side<0: piece.get_child(2).self_modulate=Color("abb2c4")
	for a in root.get_children():
		if a is RigidBody2D:
			for b in root.get_children():
				if b is RigidBody2D and a!=b: a.add_collision_exception_with(b)
			a.lock_rotation=true
			a.angular_damp=3.0
			a.physics_material_override=PhysicsMaterial.new()
			a.physics_material_override.friction=1.0

func impact(other,b):
	var v = b.linear_velocity
	if other is RigidBody2D:
		v -= other.linear_velocity
	if v.length()>330: wake.call_deferred(b)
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
	cooldown = {4:0.2,5:0.7,8:0.9,9:0.11,10:0.45,11:0.065}[mode]
	for i in range(7 if wide else 1):
		var dir = PORT.direction_to(p).rotated((i-3)*0.052 if wide else 0.0)
		var end = PORT+dir*1500
		var hit = get_world_2d().direct_space_state.intersect_ray(PhysicsRayQueryParameters2D.create(PORT,end))
		if hit:
			end = hit.position
			if hit.collider is RigidBody2D:
				ignite(hit.collider)
				wake(hit.collider)
				hit.collider.apply_impulse(dir*{4:480,5:160,8:850,9:185,10:1400,11:0}[mode],end-hit.collider.position)
				damage(hit.collider,{4:40,5:20,8:100,9:14,10:0,11:8}[mode])
		if traces.size() <= i:
			var line = Line2D.new()
			line.width = 3
			add_child(line)
			traces.append(line)
		traces[i].points = PackedVector2Array([PORT,end])
		traces[i].default_color = Color("ff4868") if mode==11 else (Color.ORANGE if wide else Color.AQUA)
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
	if e is InputEventMouseMotion and down and mode in [0,9,11]:
		cursor = e.position

func act(p):
	var space = get_world_2d().direct_space_state
	if mode in WEAPONS:
		shoot(p)
	elif mode==30: explode(p)
	elif mode>=18 and mode<30: spawn_item(p)
	elif mode in [1,2,3,31]:
		var count = get_tree().get_node_count_in_group("mobile")
		if count + (10 if mode in [1,31] else 1) > 80:
			status.text = "Лимит физики • Удали лишние предметы"
			return
		var q = PhysicsShapeQueryParameters2D.new()
		q.shape = RectangleShape2D.new()
		q.shape.size = Vector2(94,206) if mode in [1,31] else Vector2(84,84)
		q.transform = Transform2D(0,p+Vector2(0,21) if mode in [1,31] else p)
		if space.intersect_shape(q,1):
			status.text = "Здесь мало места"
			return
		if mode in [1,31]: doll(p)
		elif mode == 2: block(world,p,Vector2(82,82),3,"ffbf61")
		else: block(world,p,Vector2(54,54),18,"ee794d")
	else:
		var q = PhysicsPointQueryParameters2D.new()
		q.position = p
		var hits = space.intersect_point(q,1)
		if hits.is_empty(): return
		var b = hits[0].collider
		if b is RigidBody2D:
			if mode in range(12,18):
				inject(b)
				return
			if mode == 6:
				var obj = b if b.get_parent() == world else b.get_parent()
				world.remove_child(obj)
				obj.queue_free()
			elif down:
				wake(b)
				held = b
	info()

func _physics_process(dt):
	tick_fuses(dt)
	cooldown -= dt
	if pending:
		pending = false
		act(cursor)
	elif down and mode in [9,11] and cursor.x>200: shoot(cursor)
	if is_instance_valid(held):
		var diff = cursor.clamp(Vector2(223,25),Vector2(1240,640))-held.position
		held.apply_central_force((diff*150-held.linear_velocity*18).limit_length(18000)*held.mass)
