extends Node2D
var age=0.0
var sparks=[]
var clouds=[]
func _ready():
	for i in 48:
		sparks.append(Vector2.from_angle(randf()*TAU)*randf_range(250,1100))
	for i in 19:
		clouds.append(Vector2.from_angle(i*2.4)*randf_range(30,120))

func _process(dt):
	age+=dt
	if age>1.15: queue_free()
	else: queue_redraw()

func _draw():
	var flash=maxf(0,1-age*2.3)
	var rise=Vector2.UP*age*110
	var reach=1-exp(-age*8)
	for v in clouds:
		var pos=v*reach+rise
		draw_circle(pos,22+age*32,Color(0.13,0.12,0.14,0.7*(1-age/1.16)))
	if flash>0:
		draw_arc(Vector2.ZERO,250*reach,0,TAU,80,Color(1,0.85,0.57,flash*0.65),2+flash*4)
		for i in range(10,0,-1):
			draw_circle(Vector2.ZERO,i*21,Color(1,0.33,0.04,flash*0.065))
		for v in clouds:
			var p=v*reach+rise*0.6
			draw_circle(p,flash*46,Color(1,0.24,0.025,flash))
			draw_circle(p*0.88,flash*34,Color(1,0.68,0.07,flash))
			draw_circle(p*0.72,flash*25,Color(1,0.96,0.66,flash))
		draw_circle(Vector2.ZERO,flash*58,Color("ffffd6"))
	if age<0.7:
		for v in sparks:
			var p=v*age*(1-age*0.65)+Vector2.DOWN*age*age*440
			draw_line(p,p-v*0.038,Color(1,0.48,0.08,1-age/0.7),2)
			draw_rect(Rect2(p,Vector2(3,3)),Color(1,0.95,0.65,1-age/0.7))
