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
	if id==31:
		rect(-14,-14,28,24,"c7ced9")
		rect(-11,-16,21,3,"ffffff")
		rect(-6,-8,22,9,"172131")
		rect(3,-5,10,3,"51f2ed")
		rect(-9,12,18,4,"858996")
		return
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
			var w=floor(size.x/2)
			var h=floor(size.y/2)
			var y=0 if id==19 else -h
			for x in [-w+4,w-13]:
				rect(x,y,9,h-y,"362630")
				rect(x+1,y,6,h-y-3,"945434")
				rect(x+1,y+12,2,h-y-16,"c6824b")
				rect(x-1,h-5,11,5,"343039")
			if id==19:
				rect(-w,-h,9,h,dark)
				rect(-w+1,-h+2,5,h-2,wood)
				rect(-w+2,-h,10,37,"472b26")
				rect(-w+3,-h+2,8,33,"c17d47")
				rect(-w+7,-h+4,3,28,light)
				rect(-w+10,-h+5,6,26,"79393b")
				rect(-w+11,-h+6,3,22,"d26752")
			rect(-w,y,size.x,10,dark)
			rect(-w+1,y+1,size.x-2,6,wood)
			rect(-w+1,y+1,size.x-2,2,light)
			if id==19:
				rect(-w+9,-6,size.x-11,9,"873936")
				rect(-w+11,-6,size.x-15,5,"db735a")
				rect(-w+14,-6,size.x-22,2,"ffa475")
			else:
				rect(-w+10,y+10,size.x-20,6,"673b2c")
				for x in [-w+12,w-14]: rect(x,y+11,3,3,"efb976")
		21:
			rect(-46,-75,92,150,"30232a")
			rect(-44,-72,88,137,"70412e")
			for x in [-42,1]:
				rect(x,-68,41,128,"c78950")
				rect(x+2,-66,37,124,"9c613b")
				for y in [-60,14]:
					rect(x+5,y,31,40,"69412e")
					rect(x+7,y+3,28,36,"ad6b3f")
					rect(x+8,y+3,2,35,"ca8954")
			for x in [-9,4]:
				rect(x,-10,5,17,"583921")
				rect(x,-10,3,15,"ffce79")
			rect(-46,-75,92,4,light)
			rect(-44,64,88,4,wood)
		22:
			for x in [-85,75]:
				rect(x,7,10,26,dark)
				rect(x+1,7,6,23,wood)
			rect(-86,-33,9,47,wood)
			rect(-84,-32,3,42,light)
			rect(-77,-18,161,22,"959bb1")
			rect(-77,-18,161,16,"e2dece")
			rect(-73,-28,43,12,"f4f3ea")
			rect(-69,-31,34,4,"ffffff")
			rect(-28,-20,113,26,"326079")
			rect(-26,-20,109,18,"539eb1")
			rect(-25,-20,108,3,"8bd5da")
			rect(-21,-20,7,24,"cfe5db")
			rect(-86,5,172,10,dark)
			rect(-86,5,172,5,wood)
		23:
			for x in [-72,60]: rect(x,29,12,13,dark)
			rect(-80,-38,160,71,"183944")
			for x in [-73,-24,25]:
				rect(x,-42,47,44,"306262")
				rect(x+2,-41,43,39,"478781")
				rect(x+4,-41,39,3,"72b9a5")
				for dx in [12,32]: rect(x+dx,-25,4,4,"285856")
			for x in [-62,1]:
				rect(x,-3,61,17,"32706d")
				rect(x,0,61,10,"67b3a5")
				rect(x,-2,61,3,"92d4be")
			for x in [-80,62]:
				rect(x,-13,18,40,"346560")
				rect(x,-13,18,8,"67afa0")
				rect(x+2,-13,14,2,"98d9bf")
			rect(-78,19,156,9,"245151")
		24:
			draw_circle(Vector2.ZERO,23,Color.ORANGE)
		25,29:
			draw_circle(Vector2.ZERO,23 if id==25 else 33,Color("ff693d" if id==25 else "20212a"))
			if id==25:
				draw_arc(Vector2.ZERO,22,0,TAU,32,Color("67352c"),2)
				draw_arc(Vector2(-25,0),24,-1.15,1.15,20,Color("7d3928"),2)
				draw_arc(Vector2(24,0),18,2,4.3,20,Color("7d3928"),2)
				draw_line(Vector2(-21,-7),Vector2(21,7),Color("7d3928"),2)
				draw_arc(Vector2.ZERO,17,3.8,5.1,14,Color("ffba7d"),3)
			else:
				for i in 20:
					var v=Vector2.from_angle(i*PI/10)
					draw_line(v*28,v*33,Color("393843"),5)
				draw_circle(Vector2.ZERO,22,Color("a3acb9"))
				draw_circle(Vector2.ZERO,19,Color("484b56"))
				for i in 6:
					var v=Vector2.from_angle(i*PI/3)
					draw_line(v*6,v*20,Color("99a1b0"),5)
				draw_circle(Vector2.ZERO,8,Color("c2cad5"))
				draw_circle(Vector2.ZERO,4,Color("3b3e4c"))
		26:
			rect(-27,-40,54,80,"48292e")
			rect(-25,-38,50,76,"973b32")
			rect(-20,-38,32,76,"ca5040")
			rect(-16,-38,4,76,"ea7453")
			for y in [-39,-20,15,34]:
				rect(-27,y,54,6,"383946")
				rect(-26,y,52,4,"777987")
				rect(-21,y,33,2,"c0c4c6")
			for y in range(-12,13):
				var w=13-abs(y)
				rect(-w,y,2*w,1,"ffcc50")
			rect(-2,-7,4,9,"30252c")
			rect(-2,4,4,3,"30252c")
		27:
			rect(-45,-7,90,14,wood)
			rect(-45,-7,90,4,light)
			for x in [-39,36]: rect(x,-2,4,4,dark)
		28:
			rect(-7,-26,14,20,"62a29c")
			rect(-15,-11,30,37,"397873")
			rect(-10,-5,20,19,"f1e2bb")
			rect(-7,-26,14,5,"ded5ae")
