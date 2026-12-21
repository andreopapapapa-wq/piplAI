extends Node2D

var robot
var fractured=false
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
	if charred:
		draw_bones()
		return
	if not robot:
		human()
		draw_wounds()
		if fractured:
			rect(-6,-6,12,12,"74355765")
			rect(-7,-3,14,7,"54204072")
			draw_polyline(PackedVector2Array([Vector2(-6,2),Vector2(-1,-2),Vector2(1,1),Vector2(6,-3)]),Color("e5cfae"),1.6)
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
func injure(point,power,health,kind="cut"):
	var extent=get_parent().get_child(0).shape.size*0.5
	var p=to_local(point).clamp(-extent+Vector2(3,4),extent-Vector2(3,4))
	var depth=clampf(power/90.0,0.2,1.0)
	if kind=="tear": depth=1.0
	for i in wounds.size():
		if wounds[i].pos.distance_to(p)<6:
			var old=wounds[i]
			depth=minf(1,depth+old.depth)
			if old.kind=="tear" or (kind=="impact" and old.kind!="impact"): kind=old.kind
			wounds.remove_at(i)
			break
	if wounds.size()>=6: wounds.pop_front()
	var duration=0.0 if kind=="impact" else 0.6+depth*4.2
	wounds.append({"pos":p.round(),"depth":depth,"kind":kind,"left":duration,"next":0.0})
	bleeding=maxf(bleeding,duration)
	queue_redraw()

func bleed(dt,stains):
	bleeding=0.0
	for w in wounds:
		if w.left<=0: continue
		w.left=maxf(0,w.left-dt)
		bleeding=maxf(bleeding,w.left)
		if w.left<=0: continue
		w.next-=dt
		if w.next>0: continue
		var flow=w.depth*clampf((w.left-0.35)/2.0,0,1)
		w.next=lerpf(0.19,0.033,flow)
		var axis=global_transform.x*(1 if w.pos.x>=0 else -1)
		if w.kind=="tear": axis=global_transform.y*signf(w.pos.y)
		var pulse=0.84+0.16*sin(w.left*11)
		stains.emit(to_global(w.pos),axis*flow*220*pulse+Vector2(randf_range(-13,13),16))

func heal():
	fractured=false
	wounds.clear()
	slashes.clear()
	bleeding=0
	queue_redraw()

func slash(start,end):
	if slashes.size()>=24: slashes.pop_front()
	slashes.append([to_local(start),to_local(end)])
	queue_redraw()

var charred=false
# Bone coordinates are local to the limb, shared by deep wounds and burnt remains.
const BONES={
	"skull":[-14,["  +######+  "," +#oooooo#+ ","+#oooooooo#+","##oooooooo#+","+#ooooo###o+"," #ooooo  #o+"," +#oooo  #+ ","  +##oo## o ","    #o# +++ ","    #o+++++ ","    #+   +  ","     #oooo+ ","     +##++  ","     #+     ","     +#     "]],
	"torso":[-36,["   #+      ","   +#      ","   #+      ","  +#oooo+  "," +#o#  +o+ ","  #+  ++#o ","  #oooo+ + ","  +#    #o ","  #ooooo+  ","  +#     o ","  #oooooo+ ","  +#    +o ","  #ooooo+  ","  +#    +  ","  #oooo+   ","  #+  +    ","  +#       ","  #+       ","  +#       ","  #+       ","  +#       ","  #+       ","  +#+      ","  +#       ","  +#+      ","   #+      ","   +#      "," ++##++    "," #ooooo#+  ","  +#   #o  ","  #+   #+  ","  +#o#o+   ","   +##+    ","    #+     ","    ++     "]],
	"thigh":[-20,[" ##+ ","+#o#+"," #o+ ","  o+ ","  o+ ","  #+ ","  o+ ","  o+ ","  o+ ","  o+ ","  #+ ","  o+ ","  o+ ","  o+ ","  #+ ","  o+ ","  o+ "," #o+ "," #o#+","+oo#+"," ##+ "]],
	"shin":[-23,[" #o#+"," +oo+"," #o+ "," +o+ "," +o+ "," +o+ "," +o+ "," +o+ "," +o+ "," +o+ "," +o+ "," +o+ "," +o+ "," +o+ "," +o+ "," +o+ "," +o+ ","  o+ ","  o+ "," #o+ "," #o+ "," +oo+","  +##"]],
	"upper":[-18,[" +o+ "," #oo+"," #o+ ","  o+ ","  o+ ","  o+ ","  #+ ","  o+ ","  o+ ","  o+ ","  o+ ","  #+ ","  o+ ","  o+ ","  o+ "," +o+ "," #oo+"," +#+ "]],
	"lower":[-20,[" +o+ "," #oo+"," +o+ "," + o "," + o "," + o "," + o "," + o "," + o "," + o "," + o "," + o "," + o "," + o "," + o "," +o+ "," #o+ "," +o+ "," +oo+"," +o+ ","  ++ "]]
}

func draw_bones(exposed={}):
	var data=BONES[part]
	var palette=["211717","663e2e","a36a44"] if charred else ["867956","bfb389","e4ddbb"]
	var rows=data[1]
	for y in rows.size():
		var row=rows[y]
		var py=data[0]+y*2
		for x in row.length():
			var index="+#o".find(row[x])
			if index<0: continue
			var px=x*2-row.length()
			if not charred and not exposed.has(Vector2(px,py)): continue
			rect(px,py,2,2,palette[index])
	if charred and part=="shin":
		rect(0,20,13,3,"67412e")
		rect(9,21,6,2,"a36a44")

# Use the bone grid for both tissue and exposed bone. Overlapping cuts share a mask.
func draw_wounds():
	if wounds.is_empty() and slashes.is_empty(): return
	var exposed={}
	var bounds={"skull":16,"torso":35,"thigh":20,"shin":20,"upper":16,"lower":20}[part]
	var width={"skull":16,"torso":13,"thigh":7,"shin":7,"upper":7,"lower":7}[part]
	var data=BONES[part]
	for y in range(data[0],bounds-1,2):
		if y < -bounds: continue
		var edge=width
		if part=="skull":
			if y>=10: edge=10
			elif y>=6 or y< -12: edge=13
		if part=="lower" and y>=12: edge=4
		for x in range(-width,edge-1,2):
			if x < -edge: continue
			var cell=Vector2(x,y)
			var p=cell+Vector2.ONE
			var score=-6.0
			var deep=false
			for w in wounds:
				var d=p-w.pos
				var level=w.depth*9.5-Vector2(d.x,d.y*1.14).length()
				if w.kind=="tear": level=9.0-Vector2(d.x*0.56,d.y*1.45).length()
				elif w.kind=="impact": level=-0.4-d.length()*0.32
				elif w.kind=="shot": level=w.depth*8.5-Vector2(d.x*0.8,d.y*1.25).length()
				score=maxf(score,level)
				if w.depth>=0.72 and level>1.8: deep=true
			for line in slashes:
				var near=Geometry2D.get_closest_point_to_segment(p,line[0],line[1])
				score=maxf(score,2.4-p.distance_to(near))
			if score< -4: continue
			score+=float(abs(x*17+y*23+x*y)%7)*0.22-0.65
			var shade="79234933" if score< -2 else "8e193269"
			if score>=0: shade="ad1021" if score<1.3 else "720616"
			if score>3: shade="370b11"
			rect(x,y,2,2,shade)
			if deep: exposed[cell]=true
	if not exposed.is_empty(): draw_bones(exposed)
