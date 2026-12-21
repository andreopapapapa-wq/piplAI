extends Control

const Art=preload("res://art.gd")
const Item=preload("res://items.gd")
const Gun=preload("res://gun.gd")
const Figure=preload("res://figure.gd")
const ALL=[1,31,30,33,4,5,8,9,10,11,32,12,13,14,15,16,17,18,19,20,21,22,23,2,3,26,24,25,29,27,28]
const PAGES=[ALL,[4,5,8,9,10,11,32],[12,13,14,15,16,17],[18,19,20,21,22,23],[2,3,26,24,25,29,27,28,30,33]]
const TITLES=["Все","Оружие","Шприцы","Мебель","Вещи"]
var lab
var tabs=[]
var cards={}
var search=LineEdit.new()
var scroll=ScrollContainer.new()
var grid=GridContainer.new()
var empty=Label.new()
var page=0
var drawer=Control.new()
var section=""
var drag_btn
var erase_btn
var speed
var pause_btn
var captions=false
var normal
var selected
var hover

func style(color,border=0):
	var s=StyleBoxFlat.new()
	s.bg_color=Color(color)
	s.set_border_width_all(border)
	s.border_color=Color("f7c572")
	return s

func button(parent,x,y,w,h,title="",font=15):
	var b=Button.new()
	b.focus_mode=Control.FOCUS_NONE
	b.position=Vector2(x,y)
	b.custom_minimum_size=Vector2(w,h)
	b.size=b.custom_minimum_size
	b.text=title
	b.add_theme_font_size_override("font_size",font)
	b.add_theme_stylebox_override("normal",normal)
	b.add_theme_stylebox_override("hover",hover)
	b.add_theme_stylebox_override("pressed",selected)
	parent.add_child(b)
	return b

func init(scene):
	lab=scene
	size=Vector2(200,720)
	normal=style("050506")
	selected=style("2c231b",2)
	hover=style("1c1d21")
	var bg=ColorRect.new()
	bg.color=Color("17171a")
	bg.size=size
	add_child(bg)
	for i in 5:
		var b=button(self,i*40,0,40,44)
		b.tooltip_text=TITLES[i]
		var icon=Art.new("tab",Vector2(i,0))
		icon.position=Vector2(20,22)
		b.add_child(icon)
		b.pressed.connect(open_page.bind(i))
		tabs.append(b)
	search.position=Vector2(3,47)
	search.size=Vector2(154,39)
	search.placeholder_text="Поиск"
	search.add_theme_font_size_override("font_size",16)
	search.add_theme_stylebox_override("normal",style("0d0d10"))
	search.text_changed.connect(filter_items)
	search.text_submitted.connect(func(_value): search.release_focus())
	add_child(search)
	button(self,159,47,39,39,"×",24).pressed.connect(func():
		search.clear()
		open_page(0))
	scroll.position=Vector2(2,89)
	scroll.size=Vector2(196,451)
	scroll.horizontal_scroll_mode=ScrollContainer.SCROLL_MODE_DISABLED
	scroll.scroll_deadzone=7
	add_child(scroll)
	var rail=scroll.get_v_scroll_bar()
	rail.add_theme_stylebox_override("scroll",style("0c0c0d"))
	for state in ["grabber","grabber_highlight","grabber_pressed"]:
		rail.add_theme_stylebox_override(state,style("85858a"))
	rail.custom_minimum_size.x=6
	grid.columns=3
	grid.add_theme_constant_override("h_separation",2)
	grid.add_theme_constant_override("v_separation",2)
	scroll.add_child(grid)
	for id in ALL:
		var b=button(grid,0,0,60,62)
		b.tooltip_text=lab.TOOLS[id]
		b.pressed.connect(pick.bind(id))
		var preview=make_icon(id)
		preview.position=Vector2(30,31)
		b.add_child(preview)
		var label=Label.new()
		label.size=Vector2(60,16)
		label.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
		label.position=Vector2(0,44)
		label.add_theme_font_size_override("font_size",11)
		label.text=lab.TOOLS[id]
		label.hide()
		b.add_child(label)
		cards[id]=b
	empty.position=Vector2(16,123)
	empty.text="Ничего не найдено"
	add_child(empty)
	drag_btn=button(self,0,542,49,49)
	erase_btn=button(self,50,542,49,49)
	for b in [drag_btn,erase_btn]:
		var icon=Art.new("icon",Vector2(0 if b==drag_btn else 6,0))
		icon.position=Vector2(24,24)
		b.add_child(icon)
	drag_btn.pressed.connect(pick.bind(0))
	erase_btn.pressed.connect(pick.bind(6))
	pause_btn=button(self,100,542,49,49,"Ⅱ",21)
	pause_btn.process_mode=Node.PROCESS_MODE_ALWAYS
	pause_btn.pressed.connect(toggle_pause)
	speed=button(self,150,542,50,49,"×1",15)
	speed.pressed.connect(toggle_speed)
	button(self,0,593,99,51,"Настройки",14).pressed.connect(toggle.bind("settings"))
	button(self,100,593,100,51,"Среда",14).pressed.connect(toggle.bind("environment"))
	button(self,0,646,74,74,"Очистить\nвсё",13).pressed.connect(clear_scene.bind(0))
	button(self,75,646,62,74,"Убрать\nследы",13).pressed.connect(clear_scene.bind(1))
	button(self,138,646,62,74,"Убрать\nНПС",13).pressed.connect(clear_scene.bind(2))
	drawer.position=Vector2(202,389)
	drawer.size=Vector2(224,255)
	add_child(drawer)
	drawer.hide()
	open_page(0)

func make_icon(id):
	var icon
	if id==33:
		icon=Art.new("fire")
	elif id==32:
		icon=Node2D.new()
		var blade=preload("res://blade.gd").new()
		blade.rotation=-0.75
		blade.position=Vector2(-20,19)
		blade.scale=Vector2.ONE*1.14
		icon.add_child(blade)
	elif id in [1,31]:
		icon=Figure.new("skull",1,id==31)
		icon.scale=Vector2.ONE*1.35
	elif id in [2,3]:
		icon=Art.new("crate" if id==2 else "steel",Vector2(82,82))
		icon.scale=Vector2.ONE*0.52
	elif id in lab.WEAPONS:
		icon=Gun.new(id,true)
		icon.scale*=0.77
	elif id==24:
		icon=Art.new("pumpkin")
		icon.scale=Vector2.ONE*0.67
	else:
		icon=Item.new(id,true)
		icon.scale*=1.24
	return icon

func pick(id):
	search.release_focus()
	drawer.hide()
	lab.select(id)

func open_page(index):
	page=index
	search.clear()
	search.release_focus()
	pick(0)
	filter_items("")

func filter_items(query):
	var key=query.strip_edges().to_lower()
	var count=0
	for id in cards:
		var show_item=id in PAGES[page] if key.is_empty() else lab.TOOLS[id].to_lower().contains(key)
		cards[id].visible=show_item
		if show_item: count+=1
	empty.visible=count==0
	scroll.scroll_vertical=0
	for i in tabs.size():
		mark(tabs[i],i==page and key.is_empty())
	highlight()

func mark(b,active):
	b.add_theme_stylebox_override("normal",selected if active else normal)
	b.add_theme_stylebox_override("hover",selected if active else hover)

func highlight():
	for id in cards: mark(cards[id],lab.mode==id)
	mark(drag_btn,lab.mode==0)
	mark(erase_btn,lab.mode==6)

func toggle_pause():
	lab.knife.stop()
	lab.trigger=false
	lab.firing=false
	lab.down=false
	lab.held=null
	lab.taps.clear()
	get_tree().paused=not get_tree().paused
	pause_btn.text="▶" if get_tree().paused else "Ⅱ"

func toggle_speed():
	lab.slow=not lab.slow
	Engine.time_scale=0.25 if lab.slow else 1.0
	speed.text="×¼" if lab.slow else "×1"

func clear_scene(which):
	pick(0)
	if which==0:
		lab.reset_room()
		return
	if which==1:
		lab.stains.clear()
		for fx in lab.effects.get_children(): fx.queue_free()
	else:
		for obj in lab.world.get_children():
			if obj is RigidBody2D: continue
			lab.world.remove_child(obj)
			obj.queue_free()
	lab.info()

func toggle(which):
	if drawer.visible and which==section:
		drawer.hide()
		return
	search.release_focus()
	section=which
	for n in drawer.get_children():
		drawer.remove_child(n)
		n.queue_free()
	drawer.show()
	button(drawer,0,0,224,49,"Закрыть   ×").pressed.connect(drawer.hide)
	if section=="settings":
		var sound=button(drawer,0,51,224,49,"Звук")
		mark(sound,not AudioServer.is_bus_mute(0))
		sound.pressed.connect(func():
			AudioServer.set_bus_mute(0,not AudioServer.is_bus_mute(0))
			mark(sound,not AudioServer.is_bus_mute(0)))
		var labels=button(drawer,0,102,224,49,"Подписи предметов")
		mark(labels,captions)
		labels.pressed.connect(func():
			captions=not captions
			for b in cards.values():
				b.get_child(0).position.y=22 if captions else 31
				b.get_child(1).visible=captions
			mark(labels,captions))
		for i in 2:
			var fps=[30,60][i]
			var b=button(drawer,0,153+i*51,224,49,str(fps)+" FPS")
			mark(b,Engine.max_fps==fps)
			b.pressed.connect(set_fps.bind(fps))
	else:
		for i in 3:
			var strength=[0,320,980][i]
			var b=button(drawer,0,51+i*51,224,49,["Невесомость","Слабая гравитация","Земная гравитация"][i])
			b.pressed.connect(set_gravity.bind(strength))
		button(drawer,0,204,224,49,"Переключить свет").pressed.connect(func():
			var room=lab.get_child(0)
			room.modulate=Color("606078") if room.modulate==Color.WHITE else Color.WHITE)

func set_fps(fps):
	Engine.max_fps=fps
	drawer.hide()

func set_gravity(strength):
	for actor in get_tree().get_nodes_in_group("actors"):
		for segment in actor.get_meta("segments"):
			segment.resting=false
			segment.still_time=0.0
	PhysicsServer2D.area_set_param(get_world_2d().space,PhysicsServer2D.AREA_PARAM_GRAVITY,strength)
	for b in get_tree().get_nodes_in_group("mobile"): b.sleeping=false
	drawer.hide()
