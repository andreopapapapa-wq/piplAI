extends Node2D

var depth=0.0

func set_depth(value):
	depth=value
	queue_redraw()

func _draw():
	var edge=depth
	draw_colored_polygon(PackedVector2Array([Vector2(edge,0),Vector2(16,-5),Vector2(44,-5),Vector2(44,5),Vector2(18,5)]),Color("98a9bd"))
	draw_colored_polygon(PackedVector2Array([Vector2(edge,0),Vector2(21,2),Vector2(44,2),Vector2(44,5),Vector2(18,5)]),Color("eef7ff"))
	draw_rect(Rect2(43,-9,4,18),Color("637180"))
	draw_rect(Rect2(47,-5,28,10),Color("713425"))
	draw_rect(Rect2(47,-5,28,3),Color("c7844b"))
	for x in [51,66]: draw_rect(Rect2(x,-1,3,3),Color("e9c696"))
	draw_rect(Rect2(74,-6,4,12),Color("929fad"))
	if depth>0:
		draw_rect(Rect2(depth,-2,7,5),Color("a61226"))
