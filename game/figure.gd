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

func human():
	match part:
		"skull":
			rect(-7,12,14,12,RIM)
			rect(-5,12,10,11,IVORY)
			shell(-18,[[-11,22,2],[-15,30,3],[-16,33,20],[-14,30,5],[-10,23,4],[-6,16,2]])
			rect(8,-7,4,7,JOINT)
			rect(9,-7,2,2,RIM)
			rect(-10,-16,21,2,LIT)
		"torso":
			shell(-36,[[-9,19,3],[-14,28,4],[-16,33,19],[-15,31,9],[-14,28,17],[-15,30,15],[-12,25,6]])
		"upper":
			shell(-22,[[-4,9,2],[-7,15,4],[-8,16,16],[-7,14,18],[-5,11,4]])
		"lower":
			shell(-22,[[-5,10,2],[-7,14,16],[-6,12,12],[-5,11,3],[-6,14,8],[-4,10,3]])
			rect(4,12,2,6,RIM)
		"thigh":
			shell(-24,[[-6,14,3],[-9,19,13],[-8,17,12],[-7,15,12],[-6,13,7]])
		"shin":
			draw_circle(Vector2(0,-23),7,Color(RIM))
			shell(-26,[[-5,11,2],[-7,14,9],[-8,15,8],[-7,14,7],[-6,12,8],[-5,10,9],[-6,14,2],[-6,19,2],[-6,23,3]])
