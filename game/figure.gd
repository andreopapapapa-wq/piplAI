extends Node2D

var robot
var part
const INK="343846"
const JOINT="596171"
const RIM="969fb1"
const IVORY="e0e5ed"
const LIT="fafbff"
const LED="51f2ed"

func _init(type,side,mechanical):
	robot=mechanical
	part=type
	scale.x=side

func rect(x,y,w,h,tint):
	draw_rect(Rect2(x,y,w,h),Color(tint))

# Stepped shells with a shaded bevel and a narrow rim light.
func shell(top,rows):
	var y=top
	rect(rows[0][0],top-1,rows[0][1],1,INK)
	for row in rows:
		var x=row[0]
		var w=row[1]
		var h=row[2]
		rect(x,y,w,h,INK)
		rect(x+1,y,w-2,h,RIM)
		rect(x+3,y,w-5,h,IVORY)
		rect(x+w-4,y,2,h,LIT)
		y+=h
	rect(rows[-1][0],y,rows[-1][1],1,INK)

func pivot(x,y,r):
	draw_circle(Vector2(x,y),r,Color(INK))
	draw_circle(Vector2(x,y),r-1,Color(RIM))
	draw_circle(Vector2(x,y),r-3,Color(JOINT))
	rect(x-1,y-1,2,2,IVORY)

func _draw():
	if not robot:
		human()
		draw_wounds()
		return
	match part:
		"skull":
			rect(-9,12,15,12,INK)
			rect(-6,13,10,9,JOINT)
			shell(-18,[[-10,21,2],[-14,29,3],[-16,33,5],[-17,35,13],[-15,30,5],[-10,24,4],[-6,18,3]])
			rect(-10,-17,20,2,LIT)
			rect(0,-9,18,12,INK)
			rect(-3,-7,22,8,"182636")
			rect(5,-5,12,4,"167981")
			rect(8,-5,8,2,LED)
			rect(13,-5,3,2,LIT)
			pivot(-10,0,6)
			rect(-12,-1,4,2,LED)
			rect(7,8,8,2,JOINT)
			rect(9,12,4,1,RIM)
		"torso":
			rect(-10,-43,20,13,JOINT)
			rect(-13,-3,25,34,INK)
			for y in range(0,22,5): rect(-11,y,22,3,JOINT)
			shell(-35,[[-11,22,3],[-15,30,5],[-17,35,13],[-16,33,7],[-13,27,6],[-10,21,3]])
			rect(4,-22,13,6,JOINT)
			rect(6,-21,10,2,LED)
			rect(11,-13,4,6,RIM)
			shell(18,[[-12,24,4],[-15,30,10],[-12,24,5]])
			rect(-4,20,12,3,JOINT)
		"thigh":
			pivot(0,-19,8)
			shell(-17,[[-8,16,3],[-9,19,14],[-8,17,10],[-7,15,6],[-6,12,3]])
			rect(4,-10,2,14,RIM)
			rect(-5,17,10,10,JOINT)
		"shin":
			pivot(0,-22,8)
			shell(-18,[[-7,15,4],[-9,17,12],[-7,15,8],[-6,13,9],[-5,11,3]])
			rect(-5,16,10,5,JOINT)
			shell(15,[[-6,13,3],[-7,17,2],[-7,21,2],[-7,24,3]])
			rect(-7,24,24,2,INK)
		"upper":
			shell(-19,[[-6,13,2],[-9,18,12],[-8,16,6],[-7,14,9],[-6,12,6]])
			pivot(0,-14,6)
			rect(-2,-15,4,2,LED)
			rect(-5,16,10,7,JOINT)
		"lower":
			pivot(0,-18,6)
			shell(-14,[[-6,13,4],[-7,15,8],[-5,12,9]])
			rect(-4,7,9,5,JOINT)
			shell(11,[[-5,12,7],[-4,10,3]])
			rect(4,12,4,5,RIM)
			rect(-2,17,1,4,JOINT)

const EDGE="83828f"
const SKIN="b5b4bf"

func panel(x,y,w,h,top=3,bottom=3):
	rect(x,y,w,h,EDGE)
	rect(x+3,y+top,w-6,h-top-bottom,SKIN)

func human():
	match part:
		"skull":
			rect(-13,-16,26,3,EDGE)
			rect(-16,-13,32,20,EDGE)
			rect(-13,7,26,4,EDGE)
			rect(-10,11,20,5,EDGE)
			rect(-13,-13,26,20,SKIN)
			rect(-10,7,20,4,SKIN)
			rect(-7,11,14,2,SKIN)
			rect(5,-7,6,6,EDGE)
		"torso":
			rect(-10,-38,20,4,EDGE)
			panel(-13,-35,26,70,0,0)
			rect(-10,35,20,3,EDGE)
		"upper":
			rect(-5,-19,10,3,EDGE)
			panel(-7,-16,14,37,0,0)
		"lower":
			panel(-7,-21,14,33,0,0)
			rect(-4,12,8,3,EDGE)
			panel(-7,15,14,9,0,3)
		"thigh":
			panel(-7,-20,14,43,0,0)
		"shin":
			panel(-7,-23,14,42,0,0)
			rect(-7,19,25,6,EDGE)
			rect(-4,18,19,4,SKIN)

func syringe(tint):
	var needle=Node2D.new()
	add_child(needle)
	needle.position=Vector2(12,0)
	needle.rotation=-0.26
	needle.draw.connect(func():
		needle.draw_rect(Rect2(0,-1,42,2),Color("b1b8c2"))
		needle.draw_rect(Rect2(6,-5,24,10),Color("345761"))
		needle.draw_rect(Rect2(8,-3,20,6),Color(tint))
		needle.draw_rect(Rect2(9,-3,18,2),Color("b5dbde"))
		needle.draw_rect(Rect2(29,-7,3,14),Color("65a2ab"))
		needle.draw_rect(Rect2(40,-5,3,10),Color("b1b8c2")))
	var tween=needle.create_tween()
	tween.tween_interval(0.65)
	tween.tween_property(needle,"modulate:a",0.0,0.2)
	tween.tween_callback(needle.queue_free)

var wounds=[]
var slashes=[]
var bleeding=0.0
var drip_time=0.0

func injure(point,power,health):
	var extent=get_parent().get_child(0).shape.size*0.5
	var p=to_local(point).clamp(-extent+Vector2(3,4),extent-Vector2(3,4))
	var depth=clampf(power/90.0,0.2,1.0)
	if health<=25: depth=1
	for i in wounds.size():
		if wounds[i].pos.distance_to(p)<6:
			depth=minf(1,depth+wounds[i].depth)
			wounds.remove_at(i)
			break
	if wounds.size()>=6: wounds.pop_front()
	wounds.append({"pos":p.round(),"depth":depth})
	bleeding=1.2+depth*2
	queue_redraw()

func heal():
	wounds.clear()
	slashes.clear()
	bleeding=0
	queue_redraw()

func slash(start,end):
	if slashes.size()>=24: slashes.pop_front()
	slashes.append([to_local(start),to_local(end)])
	queue_redraw()

func draw_wounds():
	for line in slashes:
		draw_line(line[0],line[1],Color("86132a"),3.5)
		draw_line(line[0],line[1],Color("3c0c17"),1.5)
	for wound in wounds:
		var p=wound.pos
		var deep=wound.depth>=0.76
		var w=6 if part=="torso" or part=="skull" else 4
		var r=w+3 if deep else 2+int(wound.depth*4)
		draw_set_transform(p,0)
		for y in range(-r,r+1,2):
			var span=maxi(1,int(sqrt(r*r-y*y)))
			rect(-span,y,span*2,2,"831629")
			if span>2: rect(-span+2,y,2*span-4,2,"3b101b")
		rect(-2,-2,5,5,"211c25")
		rect(-r,0,2,5,"b41021")
		rect(2,r-2,2,5,"921229")
		if deep:
			if part=="torso":
				rect(-2,-9,4,19,"9d896b")
				for y in [-7,-2,3]:
					rect(-7,y,14,3,"d4c2a4")
					rect(5,y+2,3,2,"afa184")
			elif part=="skull":
				rect(-5,-6,10,3,"cebfa6")
				rect(-6,-3,3,8,"afa184")
				rect(3,0,3,6,"e0ceb3")
			else:
				rect(-2,-8,4,7,"d7c5a5")
				rect(0,-2,2,3,"d7c5a5")
				rect(-3,2,4,7,"bfa988")
		draw_set_transform(Vector2.ZERO,0)
