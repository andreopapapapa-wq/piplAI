extends Node2D
var age=0.0
var sparks=[]
var clouds=[]
func _ready():
	for i in 48:
		sparks.append(Vector2.from_angle(randf()*TAU)*randf_range(250,1100))
	for i in 45:
		clouds.append(Vector2.from_angle(i*2.4)*randf_range(28,153))

func _process(dt):
	age+=dt
	if age>1.15: queue_free()
	else: queue_redraw()

func _draw():
	var tex=preload("res://fire.gd").texture()
	var flash=pow(maxf(0,1-age*1.52),1.45)
	var reach=1-exp(-age*10)
	var rise=Vector2.UP*age*145
	for i in clouds.size():
		var v=clouds[i]
		var p=v*reach+rise*(0.6+i%5*0.19)
		var r=42+age*38
		draw_texture_rect(tex,Rect2(p-Vector2.ONE*r,Vector2.ONE*r*2),false,Color(0.10,0.085,0.09,0.72*(1-age/1.16)))
	if flash>0:
		draw_texture_rect(tex,Rect2(-290,-290,580,580),false,Color(1,0.24,0.08,flash))
		for i in clouds.size():
			var v=clouds[i]
			var p=v*reach+rise*(0.45+i%5*0.24)
			var r=Vector2(45,59)*(0.35+flash)
			draw_texture_rect(tex,Rect2(p-r,r*2),false,Color(1,0.24,0.04,flash))
			for j in 4:
				var pos=p+Vector2(sin(i+j*3+age*15)*15,-j*8)
				var sz=Vector2(26,39)*(1.3-j*0.22)*flash
				draw_texture_rect(tex,Rect2(pos-sz,sz*2),false,Color(1,0.78-j*0.15,0.33-j*0.08,flash))
		for i in 4:
			var size=Vector2(186,142)*flash
			draw_texture_rect(tex,Rect2(rise*0.6-size,size*2),false,Color(1,0.96,0.83,flash))
	if age<0.7:
		for v in sparks:
			var p=v*age*(1-age*0.65)+Vector2.DOWN*age*age*440
			draw_line(p,p-v*0.038,Color(1,0.48,0.08,1-age/0.7),2)
			draw_rect(Rect2(p,Vector2(3,3)),Color(1,0.95,0.65,1-age/0.7))
