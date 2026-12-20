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
		"car": car()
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
	for x in [740,750]:
		box(x,0,3,551,"9899a3")
	for y in range(0,552,14): box(740,y,12,3,"848490")
	for y in [0,418,552]:
		var start=760 if y<552 else 200
		var rows=9 if y==0 else 8
		box(start,y,804-start,rows*16,"b5a09c")
		for row in rows:
			for x in range(start-22*(row%2),804,44):
				var a=max(x,start)
				var w=min(x+44,804)-a-3
				box(a,y+row*16,w,13,["944643","893d40","994c48","78383a"][absi(int(x/22)+row*3)%4])
				box(a,y+row*16,w,2,"c47869")
				box(a,y+row*16+11,w,2,"673338")
	box(775,144,12,274,"777985")
	box(778,144,4,274,"dee0ec")
	for y in [144,402]: box(770,y,22,16,"565766")
	for x in [336,658]:
		var side=1 if x==336 else -1
		box(x-35*side-3,403,7,82,"936140")
		for dx in [-26,26]: box(x+dx-3,484,7,68,"815235")
	for x in [412,582]:
		box(x-5,450,10,102,"653a2b")
		box(x-4,450,4,102,"b08352")
	box(200,546,604,6,"88848a")
	box(200,674,1080,46,"111216")
	box(200,674,1080,4,"646674")
	box(0,0,200,720,"15161b")
	box(196,0,4,720,"07080c")
	draw_string(ThemeDB.fallback_font,Vector2(18,45),"PIPL  /  LAB",0,-1,26,Color.WHITE)
	draw_string(ThemeDB.fallback_font,Vector2(18,80),"ИНСТРУМЕНТЫ",0,-1,16,Color("a5a7b5"))
	draw_string(ThemeDB.fallback_font,Vector2(955,228),"03",0,-1,112,Color("474751"))
	draw_string(ThemeDB.fallback_font,Vector2(966,260),"Г А Р А Ж",0,-1,23,Color("62626d"))

func car():
	var path=PackedVector2Array([Vector2(-210,48),Vector2(-210,-12),Vector2(-162,-28),Vector2(-88,-70),Vector2(34,-70),Vector2(112,-24),Vector2(195,-9),Vector2(210,7),Vector2(210,48)])
	draw_colored_polygon(path,Color("a30972"))
	draw_polyline(path,Color("570e47"),5)
	box(-206,7,412,32,"b81080")
	box(-206,41,412,9,"68174f")
	box(-202,0,399,3,"df309e")
	for s in [-1,1]:
		var pane=PackedVector2Array([Vector2(-24+6*s,-60),Vector2(-24+62*s,-60),Vector2(-24+119*s,-24),Vector2(-24+6*s,-24)])
		draw_colored_polygon(pane,Color("242632"))
		draw_polyline(pane,Color("65104f"),4)
		beam(-20+40*s,-56,8+40*s,-28,"3e4050",7)
		var x=s*137
		for r in [39,32,23,18,8]:
			draw_circle(Vector2(x,39),r,Color({39:"241825",32:"111216",23:"818492",18:"34353e",8:"babcc5"}[r]))
		for i in 8:
			var dir=Vector2.from_angle(i*PI/4)
			draw_line(Vector2(x,39)+dir*6,Vector2(x,39)+dir*20,Color("979ba7"),4)
	for x in [-111,-10]: box(x,-13,17,5,"f0badc")
	box(-24,-21,3,60,"83105f")
	box(-210,-6,24,12,"fa454e")
	box(180,-3,25,11,"fff4c2")
