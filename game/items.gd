extends Node2D
const SERUM = ["56e3a8","79ceff","f197fa","ffc24b","fa5961","e4ebff"]
const SIZES = [Vector2(152,82),Vector2(63,110),Vector2(70,63),Vector2(92,151),Vector2(172,67),Vector2(160,84),Vector2(60,48),Vector2(46,46),Vector2(54,80),Vector2(90,14),Vector2(30,52),Vector2(66,66)]
var id
var icon
func _init(index,small=false):
	id = index
	icon = small
	if id >= 18 and id < 30 and icon:
		scale = Vector2.ONE * (37.0/max(SIZES[id-18].x,SIZES[id-18].y))

func rect(x,y,w,h,c):
	draw_rect(Rect2(x,y,w,h),Color(c))

func _draw():
	if id==30:
		for i in 10:
			var v=Vector2.from_angle(i*TAU/10)
			draw_line(v*5,v*(20 if i%2 else 14),Color.ORANGE,3)
		draw_circle(Vector2.ZERO,10,Color("ff7324"))
		draw_circle(Vector2.ZERO,6,Color("fff3a1"))
		return
	if id < 12:
		rect(-18,-5,35,6,"e5edf5")
		rect(-13,1,7,9,"a9a8b7")
		rect(0,-6,12,8,["f5b04a","f96572","65f2e0","99b5ff","c69aff","f4f4fa"][id-8])
		if id == 8: rect(-4,-10,15,3,"eeeeee")
		if id == 9: rect(-3,1,6,8,"eeeeee")
		return
	if id < 18:
		draw_set_transform(Vector2.ZERO,-0.65)
		rect(-13,-6,22,12,"d9dce6")
		rect(-11,-4,18,8,SERUM[id-12])
		rect(9,-1,14,2,"e5e6ee")
		rect(-18,-2,6,4,"dddddd")
		rect(-19,-7,3,14,"dddddd")
		for x in [-8,-3,2]: rect(x,-5,1,4,"202333")
		return
	var wood="a46943"
	var light="ecb477"
	var dark="503629"
	match id:
		18,19,20:
			var size=SIZES[id-18]
			var w=size.x/2
			var h=size.y/2
			var y=0 if id==19 else -h
			for x in [-w+4,w-13]:
				rect(x,y,9,h-y,dark)
				rect(x,y,5,h-y,wood)
			if id==19:
				rect(-w,-h,8,h,wood)
				rect(-w,-h,55,18,wood)
				rect(-w,-h,55,3,light)
			rect(-w,y,size.x,10,wood)
			rect(-w,y,size.x,3,light)
		21:
			rect(-46,-75,92,150,dark)
			for x in [-43,2]:
				rect(x,-72,41,143,wood)
				rect(x+4,-66,32,128,"855031")
			for x in [-8,4]: rect(x,-5,5,12,"ffc776")
		22,23:
			var w=86 if id==22 else 80
			for x in [-w+6,w-16]: rect(x,16,10,17,dark)
			rect(-w,-6,w*2,28,wood if id==22 else "33696a")
			rect(-w,-20,w*2,18,"b6c7d7" if id==22 else "5aa6a4")
			if id==22:
				rect(-w,-33,45,13,"eeeeff")
			else:
				for x in [-w,w-20]: rect(x,-42,20,60,"488884")
		24:
			draw_circle(Vector2.ZERO,23,Color.ORANGE)
		25,29:
			draw_circle(Vector2.ZERO,23 if id==25 else 33,Color("ff693d" if id==25 else "20212a"))
			if id==25:
				draw_arc(Vector2.ZERO,16,0,PI,24,Color("ffcf78"),4)
			else:
				draw_circle(Vector2.ZERO,20,Color("707885"))
				draw_circle(Vector2.ZERO,12,Color("292935"))
		26:
			rect(-27,-40,54,80,"b54e3b")
			for y in [-35,-12,8,29]: rect(-27,y,54,5,"606979")
			rect(-7,-6,14,12,"ffbd5b")
		27:
			rect(-45,-7,90,14,wood)
			rect(-45,-7,90,4,light)
			for x in [-39,36]: rect(x,-2,4,4,dark)
		28:
			rect(-7,-26,14,20,"62a29c")
			rect(-15,-11,30,37,"397873")
			rect(-10,-5,20,19,"f1e2bb")
			rect(-7,-26,14,5,"ded5ae")
