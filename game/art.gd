extends Node2D
var kind
var dims
var lights = []
func _init(k,d=Vector2.ZERO):
	kind=k
	dims=d

func box(x,y,w,h,c):
	draw_rect(Rect2(x,y,w,h),Color(c))

func beam(x,y,u,v,c,w):
	draw_line(Vector2(x,y),Vector2(u,v),Color(c),w)

func glow(x,y,r,c):
	var gradient = Gradient.new()
	gradient.colors = PackedColorArray([Color(Color(c),0.27),Color(Color(c),0.0)])
	var t = GradientTexture2D.new()
	t.gradient = gradient
	t.fill = GradientTexture2D.FILL_RADIAL
	t.fill_from = Vector2(0.5,0.5)
	t.fill_to = Vector2(1,0.5)
	t.width = 128
	t.height = 128
	lights.append(t)
	draw_texture_rect(t,Rect2(x-r,y-r,2*r,2*r),false)

func icon():
	var c="ffffff"
	match int(dims.x):
		0:
			beam(-10,-13,7,13,c,5)
			beam(-10,-14,-10,5,c,4)
			beam(-10,-13,7,-6,c,4)
		1:
			box(-9,-12,18,17,c)
			box(3,-8,3,4,"212226")
			box(-6,7,12,4,c)
		2:
			draw_rect(Rect2(-10,-10,20,20),Color.WHITE,false,3)
			for i in [-1,1]: beam(-9,i*9,9,-i*9,c,2)
		3:
			draw_arc(Vector2(0,-6),6,0,TAU,20,Color.WHITE,3)
			box(-10,-4,20,14,c)
		4,5:
			box(-12,-7,26,6,c)
			beam(-5,-4,-9,9,c,6)
			if dims.x==5:
				box(0,0,10,3,c)
				box(-16,-3,8,7,c)
		6:
			box(-8,-5,16,16,c)
			box(-11,-10,22,3,c)
			box(-4,-13,8,3,c)
			for x in [-4,2]: box(x,-2,2,10,"222327")
		7:
			draw_arc(Vector2.ZERO,10,-PI/2,PI,24,Color.WHITE,3)
			beam(-5,-10,2,-15,c,3)
			beam(-5,-10,2,-5,c,3)

func _draw():
	lights.clear()
	match kind:
		"room": room()
		"icon": icon()
		"pumpkin":
			glow(0,0,66,"ff910d")
			box(-4,-33,8,15,"77733c")
			for i in [-2,2,-1,1,0]:
				var h=24-abs(i)*3
				for y in range(-h,h,2):
					var w=2+2*floor(5*sqrt(1.0-pow(float(y)/h,2)))
					box(i*10-w,y,2*w,2,"be5624")
					box(i*10-w+2,y,2*w-4,2,"ff932c" if i else "ffb640")
					if y < 0: box(i*10-w+3,y,3,2,"ffcf71")
		"crate","steel":
			var wood=kind=="crate"
			var h=dims.x/2
			var edge="c49059" if wood else "97a3ad"
			var dark="503323" if wood else "30333e"
			box(-h,-h,h*2,h*2,dark)
			for i in 5: box(-h+5+i*(dims.x-10)/5,-h+5,(dims.x-10)/5-2,dims.y-10,"95623c" if wood else "59616c")
			for i in [-1,1]:
				box(-h+2,i*(h-5)-3,dims.x-4,6,edge)
				if wood: beam(-h+6,i*(h-7),h-6,-i*(h-7),edge,6)
				for j in [-1,1]: draw_circle(Vector2(i,j)*(h-6),2,dark)
		"part","head":
			var w=dims.x/2
			var h=dims.y/2
			box(-w+3,-h-2,w*2-6,h*2+4,"686873")
			box(-w,-h+1,w*2,h*2-2,"82828e")
			box(-w+2,-h+3,w*2-4,h*2-6,"c0c0cb")
			box(-w+4,-h,w*2-8,h*2-4,"e1e1e8")
			box(-w+4,-h,w*2-8,3,"fafaff")
			if kind=="head":
				box(w-10,-7,4,7,"787885")
				box(w-10,-7,3,2,"a7a7b2")
				box(-w+5,h-3,w*2-10,3,"b7b7c1")
			else:
				draw_circle(Vector2(0,-h+6),3,Color("b1b1bd"))
		"table","seat":
			box(-dims.x/2,-6,dims.x,12,"57372b")
			box(-dims.x/2+2,-5,dims.x-4,7,"a36940")
			box(-dims.x/2+2,-5,dims.x-4,2,"dda575")

func room():
	box(0,0,1280,720,"303039")
	for x in range(200,1280,110):
		for y in range(0,674,110):
			box(x+1,y+1,108,108,"35353e" if (x+y)%220 else "383840")
			box(x+3,y+1,106,2,"404049")
			for dx in [6,102]: box(x+dx,y+6,3,3,"292932")
	for x in [340,655,1030]:
		glow(x,40,310,"9ea8bc")
		glow(x,35,110,"e1ebff")
		box(x-80,0,160,29,"191c22")
		box(x-76,22,152,16,"abb3c3")
		box(x-72,24,144,11,"ffffff")
	for y in range(50,674,4):
		box(200,y,1080,4,Color(0,0,0,0.28*y/674))
	box(200,674,1080,46,"111216")
	box(200,674,1080,4,"646674")
	box(0,0,200,720,"15161b")
	box(196,0,4,720,"07080c")
	draw_string(ThemeDB.fallback_font,Vector2(18,45),"PIPL  /  LAB",0,-1,26,Color.WHITE)
