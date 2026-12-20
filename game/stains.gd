extends Node2D
var spots=[]
var droplets=[]
func emit(pos,vel):
	if droplets.size()<96: droplets.append([pos,vel])

func clear():
	spots.clear()
	droplets.clear()
	queue_redraw()

func _physics_process(dt):
	if droplets.is_empty(): return
	for i in range(droplets.size()-1,-1,-1):
		var d=droplets[i]
		d[1].y+=980*dt
		d[0]+=d[1]*dt
		if d[0].y>=673:
			if spots.size()>=150: spots.pop_front()
			spots.append(Vector2(d[0].x,randf_range(3,12)))
			droplets.remove_at(i)
	queue_redraw()

func _draw():
	for s in spots:
		draw_rect(Rect2(s.x-s.y,671,s.y*2,3),Color("780d1e"))
		draw_rect(Rect2(s.x-2,669,6,3),Color("a41523"))
	for d in droplets:
		draw_line(d[0],d[0]-d[1]*0.023,Color("ae0e25"),2)
