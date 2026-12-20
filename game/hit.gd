extends Node2D
var age=0.0
var drops=[]
var velocity=Vector2.ZERO

func _ready():
	z_index=1
	for i in 28:
		var dir=velocity.rotated(randf_range(-1.05,1.05))
		if i%4==0: dir=-dir
		drops.append(dir*randf_range(70,490)+Vector2.UP*randf_range(20,145))

func _process(dt):
	age+=dt
	if age>0.85: queue_free()
	else: queue_redraw()

func _draw():
	for i in drops.size():
		var v=drops[i]
		var p=v*age+Vector2.DOWN*490*age*age
		var c=Color("990f24") if i%2 else Color("cc1429")
		c.a=clampf(1.7-age*2,0,1)
		draw_line(p,p-v*0.022,c,2+i%3)
		draw_rect(Rect2(p,Vector2(3,3)),c)
