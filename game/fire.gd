extends Node2D
static var halo: GradientTexture2D
var age=0.0
var parts=[]
var lab
var released=false

static func texture():
	if halo==null:
		halo=GradientTexture2D.new()
		halo.width=64
		halo.height=64
		halo.fill=GradientTexture2D.FILL_RADIAL
		halo.fill_from=Vector2(0.5,0.5)
		halo.fill_to=Vector2(1,0.5)
		halo.gradient=Gradient.new()
		halo.gradient.offsets=PackedFloat32Array([0,0.3,0.68,1])
		halo.gradient.colors=PackedColorArray([Color.WHITE,Color(1,1,1,0.82),Color(1,1,1,0.24),Color(1,1,1,0)])
	return halo

func _ready():
	z_index=2
	for piece in get_parent().get_children():
		if piece is RigidBody2D: parts.append(piece)

func _physics_process(dt):
	age+=dt
	if age>=1.15 and not released:
		released=true
		lab.wake(parts[0])
		parts[0].apply_central_impulse(Vector2(90,0))
	for piece in parts:
		var skin=piece.get_child(2)
		if skin.charred: continue
		var t=age-absf(piece.position.y-parts[0].position.y)*0.002
		skin.modulate=Color.WHITE.lerp(Color("371e19"),clampf(t/3.5,0,1))
		if t>=3.65 or age>4.1:
			skin.heal()
			skin.charred=true
			skin.modulate=Color.WHITE
			piece.modulate=Color.WHITE
			piece.set_meta("hp",0)
			skin.queue_redraw()
	if age>=5.2: queue_free()
	else: queue_redraw()

func _draw():
	var power=clampf(minf(age*4,(4.9-age)*0.82),0,1)
	var tex=texture()
	for i in parts.size():
		var p=parts[i].position
		var phase=age*6+i*4.77
		var f=power*(0.9+0.1*sin(phase))
		draw_texture_rect(tex,Rect2(p-Vector2(84,108),Vector2(168,168)),false,Color(1,0.24,0.03,0.13*f))
		for j in 5:
			var u=fposmod(age*(1.4+i*0.053)+i*0.61+j*0.2,1)
			var offset=Vector2(sin(phase+j*7.4)*(12+u*19),-u*82)
			var q=p+offset
			var size=Vector2(18,32)*(1-u*0.69)*f
			var color=Color("fff5be").lerp(Color("ff4b09"),u)
			color.a=(1-u)*f*0.85
			draw_texture_rect(tex,Rect2(q-size,size*2),false,color)
			if j==1:
				var smoke=p+offset*1.6-Vector2(0,42)
				draw_texture_rect(tex,Rect2(smoke-Vector2(38,42),Vector2(76,84)),false,Color(0.1,0.08,0.08,0.44*(1-u)*f))
			if j==2: draw_rect(Rect2(p+offset*1.8,Vector2(2,4)),Color(1,0.64,0.19,f*(1-u)))
