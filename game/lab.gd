extends Node2D

const TOOLS = ["Тянуть","Манекен","Ящик","Груз","Пистолет","Дробовик","Удалить","Сброс","Винтовка","Автомат","Импульс","Лазер","Лечение","Стазис","Полёт","Масса","Токсин","Очистка","Стол","Стул","Табурет","Шкаф","Кровать","Диван","Тыква","Мяч","Бочка","Доска","Бутылка","Колесо","Взрыв","Робот","Нож","Огонь"]

var mode = 0
var world = Node2D.new()
var held: RigidBody2D
var cursor = Vector2.ZERO
var taps: Array[Vector2] = []
var trace_left=0.0
var simulation_time=0.0
var down = false
var cooldown = 0.0
var traces = []
var status = Label.new()
var bar = CanvasLayer.new()

const Art = preload("res://art.gd")

const Item = preload("res://items.gd")
const EFFECTS = ["Лечит повреждения","Фиксирует позу","Нулевая тяжесть","Увеличивает вес","Наносит урон","Снимает эффекты"]
const WEAPONS = [4,5,8,9,10,11]
var knife=preload("res://knife_tool.gd").new()
var catalog=preload("res://catalog.gd").new()
var slow = false

const Gun=preload("res://gun.gd")
const Segment=preload("res://segment.gd")
var gun: RigidBody2D
var aim=Vector2.ZERO
var trigger=false
var firing=false
var fire_button
var release_button
var undo_button
var arena_width=1280
var walls=[]
var mask=Polygon2D.new()
var guide=Line2D.new()
var recent=[]
var fx_player=preload("res://feedback.gd").new()

func layout():
	var size=get_window().size
	if size.y<=0: return
	arena_width=roundi(720.0*size.x/size.y)
	var logical=Vector2i(arena_width,720)
	if get_window().content_scale_size!=logical:
		get_window().content_scale_size=logical
	get_child(0).dims=Vector2(logical)
	get_child(0).queue_redraw()
	walls[1].position.x=arena_width+12
	for i in [2,3]:
		walls[i].position.x=(arena_width+200)*0.5
		walls[i].get_child(0).shape.size.x=arena_width-200
	mask.polygon=PackedVector2Array([Vector2(200,0),Vector2(arena_width,0),Vector2(arena_width,674),Vector2(200,674)])
	fire_button.position=Vector2(arena_width-182,24)
	grip_button.position=Vector2(arena_width-182,170)
	release_button.position=Vector2(arena_width-182,108)
	undo_button.position=Vector2(arena_width-179,676)
	for b in get_tree().get_nodes_in_group("mobile"):
		if b.position.x>arena_width-25: b.position.x=arena_width-85

func controls():
	fire_button=button_at(Vector2.ZERO,Vector2(156,74),"ОГОНЬ",24)
	var style=StyleBoxFlat.new()
	style.bg_color=Color("bc492c")
	style.set_corner_radius_all(7)
	fire_button.add_theme_stylebox_override("normal",style)
	fire_button.add_theme_stylebox_override("hover",style)
	var pressed=style.duplicate()
	pressed.bg_color=Color("e98339")
	fire_button.add_theme_stylebox_override("pressed",pressed)
	fire_button.button_down.connect(func():
		trigger=true
		firing=true)
	fire_button.button_up.connect(func(): firing=false)
	release_button=button_at(Vector2.ZERO,Vector2(156,54),"Бросить",18)
	release_button.pressed.connect(drop)
	grip_button=button_at(Vector2.ZERO,Vector2(156,54),"В руку",18)
	grip_button.pressed.connect(toggle_grip)
	undo_button=button_at(Vector2.ZERO,Vector2(169,42),"Убрать последний",16)
	undo_button.pressed.connect(undo_spawn)
	guide.width=1.5
	guide.default_color=Color(1,0.67,0.3,0.65)
	add_child(guide)
	drop()

func undo_spawn():
	while recent.size():
		var obj=recent.pop_back()
		if not is_instance_valid(obj) or not obj.is_inside_tree(): continue
		fuses.erase(obj)
		if obj==gun or (not arm_pair.is_empty() and arm_pair[0].get_parent()==obj): drop()
		held=null
		world.remove_child(obj)
		obj.queue_free()
		info()
		return

func drop():
	free_grip()
	grip_button.hide()
	trigger=false
	firing=false
	if is_instance_valid(gun):
		gun.freeze=false
		gun.z_index=0
		gun=null
		cooldown=0.0
	held=null
	guide.hide()
	queue_redraw()
	fire_button.hide()
	release_button.hide()
	info()

func spawn_gun(p):
	var q=PhysicsShapeQueryParameters2D.new()
	q.shape=RectangleShape2D.new()
	q.shape.size=Vector2(Gun.WIDTH[mode],34)
	q.transform=Transform2D(0,p)
	if get_tree().get_node_count_in_group("mobile")>=80 or get_world_2d().direct_space_state.intersect_shape(q,1):
		status.text="Нет места или достигнут лимит"
		return
	var b=block(world,p,q.shape.size,2,"00000000")
	b.set_meta("weapon",mode)
	b.add_child(Gun.new(mode))
	b.angular_damp=4
	select(0)
	status.text="Коснись оружия, чтобы поднять его"

var grip_button
var arm_pair=[]
var grip_side=1.0

func toggle_grip():
	if not arm_pair.is_empty():
		free_grip()
		return
	if not is_instance_valid(gun): return
	var distance=INF
	for piece in get_tree().get_nodes_in_group("articulated"):
		if piece.get_child(2).part!="lower" or piece.z_index<0: continue
		if not piece.lock_rotation or piece.freeze or not piece.has_meta("pin"): continue
		if not piece.proximal.has_meta("pin"): continue
		if piece.get_child(2).fractured or piece.proximal.get_child(2).fractured: continue
		var d=piece.position.distance_to(gun.position)
		if d<distance:
			distance=d
			arm_pair=[piece.proximal,piece]
	if arm_pair.is_empty():
		status.text="Сначала поставь манекен или робота на ноги"
		return
	grip_side=arm_pair[0].get_child(2).scale.x
	for piece in arm_pair:
		gun.add_collision_exception_with(piece)
	aim=arm_pair[0].position+Vector2(300*grip_side,0)
	grip_button.text="Отцепить"
	aim_gun()
	info()

func free_grip():
	for piece in arm_pair:
		if not is_instance_valid(piece): continue
		if is_instance_valid(gun): gun.remove_collision_exception_with(piece)
		if piece.lock_rotation:
			piece.rotation=0
			piece.position=piece.proximal.to_global(piece.anchor_a)-piece.anchor_b
	arm_pair.clear()
	if grip_button: grip_button.text="В руку"

func pose_grip():
	var upper=arm_pair[0]
	var wrist=arm_pair[1]
	var shoulder=upper.proximal.to_global(upper.anchor_a)
	var target=aim-shoulder
	var pitch=clampf(atan2(target.y,maxf(target.x*grip_side,1)),-0.83,1.05)
	for i in 2:
		var piece=arm_pair[i]
		piece.rotation=grip_side*(pitch-PI/2+(0.50 if i==0 else -0.24))
		piece.position=piece.proximal.to_global(piece.anchor_a)-piece.anchor_b.rotated(piece.rotation)
	var palm=wrist.to_global(Vector2(0,18))
	var axis=palm.direction_to(aim)
	if axis.x*grip_side<=0:
		axis=Vector2(grip_side*cos(pitch),sin(pitch))
		aim=palm+axis*180
	gun.position=palm-Vector2(-10,10*grip_side).rotated(axis.angle())

func equip(b):
	drop()
	gun=b
	cooldown=maxf(0,b.get_meta("ready_at",0.0)-simulation_time)
	gun.freeze=true
	gun.z_index=3
	aim=b.position+Vector2.RIGHT*(300 if b.position.x<(arena_width+200)/2 else -300)
	fire_button.show()
	release_button.show()
	grip_button.show()
	guide.show()
	aim_gun()
	info()

func aim_gun():
	if not is_instance_valid(gun): return
	if not arm_pair.is_empty():
		for piece in arm_pair:
			if not is_instance_valid(piece) or not piece.lock_rotation or not piece.has_meta("pin"):
				drop()
				return
		pose_grip()
	var dir=gun.position.direction_to(aim)
	if dir==Vector2.ZERO: dir=Vector2.RIGHT
	gun.rotation=dir.angle()
	gun.get_child(2).scale.y=-1 if dir.x<0 else 1
	guide.points=PackedVector2Array([gun.position,aim])
	queue_redraw()

func _draw():
	if not is_instance_valid(gun): return
	draw_arc(aim,12,0,TAU,32,Color("ffd181"),2)
	for d in [Vector2.LEFT,Vector2.RIGHT,Vector2.UP,Vector2.DOWN]:
		draw_line(aim+6*d,aim+17*d,Color.WHITE,2)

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
	bar.add_child(catalog)
	catalog.init(self)

func open_page(index):
	catalog.open_page(index)

func inject(b):
	if not b.has_meta("hp") or b.get_child(2).charred:
		status.text="Выбери манекен"
		return
	wake(b)
	for part in b.get_parent().get_children():
		if not part is RigidBody2D: continue
		if not part.has_meta("weight"): part.set_meta("weight",part.mass)
		match mode:
			12:
				part.set_meta("hp",100)
				part.get_child(2).heal()
				b.get_parent().pain=0.0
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
		if part.get_child(2).part=="torso": part.get_child(2).syringe(Item.SERUM[mode-12])
	info()

func extra_box(b,pos,size):
	var shape=CollisionShape2D.new()
	shape.shape=RectangleShape2D.new()
	shape.shape.size=size
	shape.position=pos
	b.add_child(shape)

func spawn_item(p):
	var size=Item.SIZES[mode-18]
	var q=PhysicsShapeQueryParameters2D.new()
	q.shape=RectangleShape2D.new()
	q.shape.size=size
	q.transform=Transform2D(0,p)
	if get_tree().get_node_count_in_group("mobile")>=80 or get_world_2d().direct_space_state.intersect_shape(q,1):
		status.text="Нет места или достигнут лимит"
		return
	var b=block(world,p,size,[8,4,3,19,11,14,1,1,10,2,0.5,4][mode-18],"00000000",false,mode in [18,19,20])
	if mode in [18,19,20,21,22,23]: b.angular_damp=3.0
	if mode==26: b.set_meta("barrel",true)
	if mode in [18,19,20]:
		b.setup(self,mode)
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
			extra_box(b,Vector2(4,0),Vector2(51,11))
	if mode==22:
		b.get_child(0).shape.size=Vector2(172,35)
		b.get_child(0).position.y=-2.5
		extra_box(b,Vector2(-81,-26),Vector2(10,14))
		extra_box(b,Vector2(-51,-25),Vector2(43,11))
		for x in [-80,80]: extra_box(b,Vector2(x,24),Vector2(10,18))
	if mode==23:
		b.get_child(0).shape.size=Vector2(160,36)
		b.get_child(0).position.y=15
		for x in [-71,71]:
			extra_box(b,Vector2(x,-8),Vector2(18,10))
			extra_box(b,Vector2(x*0.93,37),Vector2(12,10))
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
var stains=preload("res://stains.gd").new()

func ignite(b):
	if b.has_meta("barrel") and not fuses.has(b):
		fuses[b]=0.14
		b.modulate=Color(2,1.3,0.7)

func burn(piece):
	if not piece.has_meta("hp"): return
	var skin=piece.get_child(2)
	var group=piece.get_parent()
	if skin.robot or skin.charred or group.has_meta("burning"): return
	group.set_meta("burning",true)
	var flame=preload("res://fire.gd").new()
	flame.lab=self
	group.add_child(flame)

func explode(p):
	fx_player.play(30)
	if effects.get_child_count()>=6: effects.get_child(0).free()
	var fx=Burst.new()
	fx.position=p
	effects.add_child(fx)
	for b in get_tree().get_nodes_in_group("mobile"):
		var delta=b.position-p
		var strength=1.0-delta.length()/255.0
		if strength<=0: continue
		if strength>0.42: burn(b)
		if b.has_meta("barrel") and strength>0.22:
			ignite(b)
			continue
		if b==gun: drop()
		wake(b)
		var direction=(delta.normalized()+Vector2.UP*0.48).normalized()
		b.apply_central_impulse(direction*strength*minf(740*b.mass,2400))
		if not b.has_meta("hp"): b.apply_torque_impulse(randf_range(-3800,3800)*strength)
		damage(b,int(85*strength))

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
	walls.append(b)

func _ready():
	add_child(Art.new("room"))
	get_child(0).z_index = -1
	add_child(world)
	add_child(knife)
	add_child(fx_player)
	for x in [188,1292]: surface(Vector2(x,340),Vector2(24,700),"")
	for y in [-12,686]: surface(Vector2(740,y),Vector2(1080,24),"")
	for wall in walls: wall.set_meta("boundary",true)

	mask.polygon=PackedVector2Array([Vector2(200,0),Vector2(1280,0),Vector2(1280,674),Vector2(200,674)])
	mask.clip_children=CanvasItem.CLIP_CHILDREN_ONLY
	mask.z_index=2
	add_child(mask)
	mask.add_child(stains)
	mask.add_child(effects)
	menu()
	controls()
	layout()
	get_viewport().size_changed.connect(layout)
	bar.add_child(status)
	status.mouse_filter=Control.MOUSE_FILTER_IGNORE
	status.z_index=5
	status.position = Vector2(222,688)
	status.add_theme_font_size_override("font_size",16)
	reset_room()

func select(i):
	knife.stop()
	taps.clear()
	down=false
	if is_instance_valid(gun): drop()
	held = null
	if i == 7:
		reset_room()
		return
	mode = i
	queue_redraw()
	catalog.highlight()
	info()

func info():
	status.text = "PIPL LAB      /      %s      •      %d / 80 тел" % [TOOLS[mode],get_tree().get_node_count_in_group("mobile")]

	if is_instance_valid(gun): status.text=TOOLS[gun.get_meta("weapon")]+"    •    Тяни оружие, коснись цели и нажми ОГОНЬ"
	if not arm_pair.is_empty(): status.text="Укажи цель перед персонажем и нажми ОГОНЬ"
	if mode in WEAPONS: status.text+="    •    Коснись свободного места"
	if mode==33: status.text="Огонь   •   Коснись манекена"
	if mode==32: status.text="Нож   •   Вдоль тела — порез  •  Остриём внутрь — укол"
	if mode==30: status.text+="     •     Коснись поля для взрыва"
	if mode in range(12,18): status.text += "     •     "+EFFECTS[mode-12]+"  /  Коснись манекена"

func reset_room():
	drop()
	recent.clear()
	for obj in world.get_children():
		obj.free()
	stains.clear()
	fuses.clear()
	for fx in effects.get_children(): fx.free()
	taps.clear()
	down=false
	cooldown=0
	trace_left=0
	fx_player.life=0
	fx_player.queue_redraw()
	for voice in fx_player.voices: voice.stop()
	hide_lines()
	select(0)

func block(root,p,size,weight,tint,segment=false,furniture=false):
	var b
	if furniture: b=Furniture.new()
	elif segment: b=Segment.new()
	else: b=RigidBody2D.new() if weight else StaticBody2D.new()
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
		b.continuous_cd=RigidBody2D.CCD_MODE_CAST_SHAPE
		b.add_to_group("mobile")
	return b

const Furniture=preload("res://furniture.gd")
const Figure=preload("res://figure.gd")
func limb(root,p,size,part,side,parent=null,pivot=null,angle=0.0):
	var b = block(root,p,size,size.x*size.y/1000.0,"53d8ca" if parent else "5096ed",true)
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
		var angles={"skull":Vector2(-24,30),"thigh":Vector2(-84,38),"shin":Vector2(-3,112),"upper":Vector2(-122,68),"lower":Vector2(-125,3)}[part]
		pin.angular_limit_lower=deg_to_rad(angles.x if side>0 else -angles.y)
		pin.angular_limit_upper=deg_to_rad(angles.y if side>0 else -angles.x)
		pin.angular_limit_enabled = false
		b.bind_joint(parent,pivot,pin.angular_limit_lower,pin.angular_limit_upper)
		b.set_meta("pin",pin)
	return b

func wake(b):
	if not is_instance_valid(b) or not b.is_inside_tree(): return
	if b.has_meta("hp"):
		b.get_parent().interrupt()
		for segment in b.get_parent().get_meta("segments"):
			segment.still_time=0.0
			segment.resting=false
			segment.sleeping=false
	if b.has_meta("hp") and not b.get_parent().has_meta("loose"):
		b.get_parent().set_meta("loose",true)
		for joint in b.get_parent().get_children():
			if joint is RigidBody2D: joint.lock_rotation=false
	if b.freeze and b.has_meta("hp"):
		for part in b.get_parent().get_children():
			if part is RigidBody2D: part.freeze = false

func doll(p):
	p.y=minf(p.y,551.0)
	var root = preload("res://recovery.gd").new()
	world.add_child(root)
	var face=1 if p.x<(arena_width+200)/2 else -1
	root.add_to_group("actors")
	var segments=[]
	root.set_meta("segments",segments)
	var chest=limb(root,p,Vector2(32 if mode==31 else 26,70),"torso",face)
	limb(root,p+Vector2(0,-56),Vector2(34,36) if mode==31 else Vector2(32,32),"skull",face,chest,p+Vector2(0,-36))
	for side in [-1,1]:
		var thigh=limb(root,p+Vector2(0,52),Vector2(17,44),"thigh",face,chest,p+Vector2(0,33),0.0)
		var calf=limb(root,p+Vector2(0,97),Vector2(15,48),"shin",face,thigh,p+Vector2(0,74),0.0)
		var sole=CollisionShape2D.new()
		sole.shape=RectangleShape2D.new()
		sole.shape.size=Vector2(25,7)
		sole.position=Vector2(face*5.5,21.5)
		calf.add_child(sole)
		var arm=limb(root,p+Vector2(0,-9),Vector2(15,39),"upper",face,chest,p+Vector2(0,-26),0.0)
		var hand=limb(root,p+Vector2(0,29),Vector2(13,40),"lower",face,arm,p+Vector2(0,10),0.0)
		for piece in [thigh,calf,arm,hand]:
			piece.z_index=-1 if side<0 else 1
			if side<0: piece.get_child(2).self_modulate*=Color("abb2c4")
	for a in root.get_children():
		if a is RigidBody2D:
			for b in root.get_children():
				if b is RigidBody2D and a!=b: a.add_collision_exception_with(b)
			segments.append(a)
			a.upright=a.position-p
			a.continuous_cd=RigidBody2D.CCD_MODE_CAST_SHAPE
			for shape in a.get_children():
				if shape is CollisionShape2D: a.colliders.append(shape)
			a.lock_rotation=true
			a.angular_damp=7.5
			a.physics_material_override=PhysicsMaterial.new()
			a.physics_material_override.friction=1.0

func impact(other,b):
	var v = b.linear_velocity
	if other is RigidBody2D:
		v -= other.linear_velocity
	if v.length()>330: wake.call_deferred(b)
	if v.length() > 610:
		damage.call_deferred(b,int((v.length()-610)*0.1),null,"impact")

func damage(b,amount,point=null,kind="cut"):
	if not is_instance_valid(b) or not b.has_meta("hp") or b.get_child(2).charred: return
	var hp = max(0,b.get_meta("hp")-amount)
	b.set_meta("hp",hp)
	var skin=b.get_child(2)
	if skin.robot:
		skin.modulate=Color("ae232b").lerp(Color.WHITE,hp/100.0)
	elif amount>0:
		if hp>0 and b.has_meta("pin") and skin.part in ["upper","lower","thigh","shin"]:
			if (kind=="impact" and amount>=22) or (kind=="shot" and (amount>=55 or hp<=30)):
				skin.fractured=true
		skin.injure(b.position if point==null else point,amount,hp,kind)
		if not b.freeze and not b.get_parent().has_meta("burning"):
			wake(b)
			b.get_parent().hurt(amount)
	if hp == 0 and b.has_meta("pin"):
		if not skin.robot:
			var other=b.proximal
			var adjacent=other.get_child(2)
			skin.injure(b.to_global(b.anchor_b),90,0,"tear")
			if not adjacent.charred:
				adjacent.injure(other.to_global(b.anchor_a),90,other.get_meta("hp"),"tear")
		b.get_meta("pin").queue_free()
		b.remove_meta("pin")

func shoot(p):
	aim=p
	aim_gun()
	if cooldown > 0 or not is_instance_valid(gun): return
	var weapon=gun.get_meta("weapon")
	var axis=Vector2.RIGHT.rotated(gun.rotation)
	var origin=gun.position+axis*(Gun.WIDTH[weapon]/2.0+1)
	var wide = weapon == 5
	cooldown = {4:0.2,5:0.7,8:0.9,9:0.11,10:0.45,11:0.065}[weapon]
	gun.set_meta("ready_at",simulation_time+cooldown)
	hide_lines()
	for i in range(7 if wide else 1):
		var dir = axis.rotated((i-3)*0.052 if wide else 0.0)
		var end = origin+dir*maxi(2000,arena_width*2)
		var hit = get_world_2d().direct_space_state.intersect_ray(PhysicsRayQueryParameters2D.create(gun.position,end,1,[gun.get_rid()]))
		if hit:
			end = hit.position
			if hit.collider is RigidBody2D:
				ignite(hit.collider)
				wake(hit.collider)
				hit.collider.apply_central_impulse(dir*{4:480,5:160,8:850,9:185,10:1400,11:0}[weapon])
				damage(hit.collider,{4:40,5:20,8:100,9:14,10:0,11:8}[weapon],end,"shot")
				if hit.collider.has_meta("hp") and not hit.collider.get_child(2).charred and not hit.collider.get_child(2).robot and weapon!=10:
					var spray=preload("res://hit.gd").new()
					spray.velocity=dir
					for j in 5: stains.emit(end,dir.rotated(randf_range(-0.9,0.9))*randf_range(70,300))
					spray.position=end
					if effects.get_child_count()>=8: effects.get_child(0).free()
					effects.add_child(spray)
		if traces.size() <= i:
			var line = Line2D.new()
			line.width = 3
			add_child(line)
			traces.append(line)
		traces[i].points = PackedVector2Array([origin,end])
		traces[i].default_color = Color("ff4868") if weapon==11 else (Color("ffc47a") if weapon!=10 else Color.AQUA)
		traces[i].show()
		if i==0:
			fx_player.shot(weapon,origin,end,axis,Color(Gun.ACCENT[weapon]))
			if weapon in [4,5,8,9]:
				var smoke=preload("res://smoke_fx.gd").new()
				smoke.position=origin
				smoke.eject=gun.position-origin
				smoke.axis=axis
				if effects.get_child_count()>=8: effects.get_child(0).free()
				effects.add_child(smoke)
	trace_left=0.05

func hide_lines():
	for line in traces: line.hide()

func _unhandled_input(e):
	if e is InputEventMouseButton and e.button_index == MOUSE_BUTTON_LEFT and e.pressed:
		catalog.search.release_focus()
		catalog.drawer.hide()
		cursor = e.position
		down = cursor.x > 200 and cursor.x < arena_width and cursor.y > 0 and cursor.y < 674
		if down: taps.append(cursor)

func _notification(what):
	if what==NOTIFICATION_APPLICATION_FOCUS_OUT:
		knife.stop()
		down=false
		trigger=false
		firing=false
		held=null
		taps.clear()

func _input(e):
	if e is InputEventMouseButton and e.button_index==MOUSE_BUTTON_LEFT and not e.pressed:
		if down and (mode==32 or knife.active): cursor=e.position
		down = false
		held = null
	if e is InputEventMouseMotion and down and mode in [0,9,11,32]:
		cursor = e.position

func act(p):
	var before=world.get_child_count()
	use_tool(p)
	if world.get_child_count()>before:
		recent=recent.filter(func(obj): return is_instance_valid(obj) and obj.is_inside_tree())
		recent.append(world.get_child(-1))

func use_tool(p):
	if mode in [0,32] and knife.pull(p): return
	if mode==32:
		knife.begin(p)
		return
	if is_instance_valid(gun):
		if gun.position.distance_to(p)<maxf(42,Gun.WIDTH[gun.get_meta("weapon")]*0.55):
			if down: held=gun
		else:
			aim=p
			aim_gun()
		return
	var space = get_world_2d().direct_space_state
	if mode in WEAPONS:
		spawn_gun(p)
	elif mode==30: explode(p)
	elif mode>=18 and mode<30: spawn_item(p)
	elif mode in [1,2,3,31]:
		var count = get_tree().get_node_count_in_group("mobile")
		if count + (10 if mode in [1,31] else 1) > 80:
			status.text = "Лимит физики • Удали лишние предметы"
			return
		var q = PhysicsShapeQueryParameters2D.new()
		q.shape = RectangleShape2D.new()
		q.shape.size = Vector2(94,203) if mode in [1,31] else Vector2(84,84)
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
		if hits.is_empty() and mode==0:
			for item in world.get_children():
				if item.has_meta("weapon") and item.position.distance_to(p)<38:
					equip(item)
					if down: held=item
					return
		if hits.is_empty(): return
		var b = hits[0].collider
		if b is RigidBody2D:
			if mode==33:
				burn(b)
				return
			if mode in range(12,18):
				inject(b)
				return
			if mode == 6:
				var obj = b if b.get_parent() == world else b.get_parent()
				fuses.erase(obj)
				world.remove_child(obj)
				obj.queue_free()
			elif b.has_meta("weapon"):
				equip(b)
				if down: held=b
			elif down:
				wake(b)
				held = b
	info()

func support_pose(actor,dt):
	var pieces=actor.get_meta("segments")
	actor.update_pose(dt,pieces,held)
	if actor.has_meta("loose"):
		for limb in pieces:
			if limb.has_meta("pin"): limb.limit_joint()
	# Parents precede children. A broken joint starts an independent island.
	for piece in pieces:
		piece.component=piece.proximal.component if piece.has_meta("pin") else piece
		piece.lift=0.0
		piece.shift_x=0.0
		piece.grounded=false
		piece.peak_speed=0.0
		piece.component.lift=maxf(piece.component.lift,piece.floor_depth(674.0))
		if piece.left_x<200: piece.component.shift_x=maxf(piece.component.shift_x,200-piece.left_x)
		if piece.right_x>arena_width: piece.component.shift_x=minf(piece.component.shift_x,arena_width-piece.right_x)
	for piece in pieces:
		var depth=piece.component.lift
		var shift=piece.component.shift_x
		if absf(shift)>0.001:
			piece.position.x+=shift
			if piece.linear_velocity.x*shift<0: piece.linear_velocity.x=0
		if depth<=0.001: continue
		piece.position.y-=depth
		if piece.bottom_y>=673.99 and piece.linear_velocity.y>0:
			if piece.linear_velocity.y>=830 and piece.get_child(2).part=="shin":
				damage.call_deferred(piece,int((piece.linear_velocity.y-610)*0.1),null,"impact")
			piece.linear_velocity.y=0
	for piece in pieces:
		var base=piece.component
		base.grounded=base.grounded or piece.bottom_y>=673.3
		var motion=piece.position.distance_to(piece.previous)+20*absf(angle_difference(piece.previous_angle,piece.rotation))
		base.peak_speed=maxf(base.peak_speed,motion)
		piece.previous=piece.position
		piece.previous_angle=piece.rotation
	for piece in pieces:
		if piece!=piece.component: continue
		var supported=piece.lock_rotation or piece.position.y>622
		if not actor.rising and actor.pain<=0 and supported and piece.grounded and piece.peak_speed<4.0 and not (is_instance_valid(held) and held.get_parent()==actor):
			piece.still_time+=dt
		else: piece.still_time=0
	for piece in pieces:
		if piece.component.still_time<0.18: piece.resting=false
		if piece.resting or piece.sleeping or piece.freeze: continue
		var base=piece.component
		if base.still_time>0.18:
			piece.linear_velocity*=0.68
			piece.angular_velocity*=0.68
		if base.still_time>0.75 and base.peak_speed<0.9:
			piece.rest_pose=piece.transform
			piece.resting=true
			piece.linear_velocity=Vector2.ZERO
			piece.angular_velocity=0
			piece.sleeping=true



func _physics_process(dt):
	for limb_body in get_tree().get_nodes_in_group("articulated"):
		limb_body.limit_joint()
	for actor in get_tree().get_nodes_in_group("actors"): support_pose(actor,dt)
	for piece in get_tree().get_nodes_in_group("mobile"):
		if not piece.has_meta("hp"): continue
		var skin=piece.get_child(2)
		if skin.bleeding<=0: continue
		skin.bleed(dt,stains)
	tick_fuses(dt)
	simulation_time+=dt
	cooldown=maxf(0,cooldown-dt)
	if trace_left>0:
		trace_left-=dt
		if trace_left<=0: hide_lines()
	if not taps.is_empty():
		act(taps.pop_front())
	if knife.active:
		knife.step(cursor,dt)
		if not down: knife.drop_blade()
	if is_instance_valid(gun):
		if held==gun and arm_pair.is_empty():
			gun.position=cursor.clamp(Vector2(265,65),Vector2(arena_width-65,609))
		elif down: aim=cursor
		aim_gun()
		if trigger or (firing and gun.get_meta("weapon") in [9,11]):
			shoot(aim)
			trigger=false
		return
	if is_instance_valid(held):
		var diff = cursor.clamp(Vector2(223,25),Vector2(arena_width-40,640))-held.position
		if held is Furniture:
			held.apply_central_force((diff*175-held.linear_velocity*20).limit_length(17500)*held.mass)
			return
		held.apply_central_force((diff*105-held.linear_velocity*20).limit_length(9000)*held.mass)

func block_detail(board,size,cushion):
	var h=size*0.5
	var face=board.get_child(1)
	face.draw.connect(func():
		face.draw_rect(Rect2(-h+Vector2.ONE,size-Vector2.ONE*2),Color("a46943"))
		if size.x>size.y:
			face.draw_rect(Rect2(-h+Vector2.ONE,Vector2(size.x-2,2)),Color("ecb477"))
		else:
			face.draw_rect(Rect2(-h+Vector2.ONE,Vector2(2,size.y-2)),Color("d99a61"))
		if cushion:
			face.draw_rect(Rect2(-h+Vector2(9,-5),Vector2(size.x-11,7)),Color("b65545")))
