extends Node2D
var age=0.0
var eject:Vector2
var axis:Vector2
func _process(dt):
	age+=dt
	if age>0.72: queue_free()
	else: queue_redraw()
func _draw():
	var t=age/0.72
	for i in 10:
		var center=axis*age*(30+i*12)+Vector2(sin(i*3.4)*12,-age*(30+i*6)+cos(i*4.2)*9)
		draw_circle(center,4+age*(16+i),Color(0.7,0.68,0.66,0.095*(1-t)))
	var pos=eject+Vector2(-axis.x*80*age,470*age*age-182*age)
	draw_set_transform(pos,age*17)
	draw_rect(Rect2(-5,-2,10,4),Color("ad7430"))
	draw_rect(Rect2(-4,-2,8,2),Color("f6ce7b"))
