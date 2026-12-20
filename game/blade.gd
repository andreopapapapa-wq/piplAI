extends Node2D

# Seventeen pixel-art cells from tip to pommel.
const LENGTH=47.0
const GRIP=38.0
const UNIT=LENGTH/17.0
var depth=0.0

func set_depth(value):
	depth=clampf(value,0,9*UNIT)
	queue_redraw()

func strip(x,y,w,h,tint):
	var left=maxf(x*UNIT,depth)
	var right=(x+w)*UNIT
	if right>left:
		draw_rect(Rect2(left,(y-1.5)*UNIT,right-left,h*UNIT),Color(tint))

func _draw():
	strip(0,0,10,1,"8c8c99")
	strip(1,1,9,1,"838391")
	strip(2,2,8,1,"757581")
	strip(9,0,1,3,"62626f")
	strip(8.7,0.3,0.3,2.1,"adaeb9")
	strip(10,0,1,4,"08090e")
	strip(11,0,5,2,"0c0d13")
	strip(11,2,1,1,"101117")
	strip(14,2,3,1,"090a10")
	strip(16,1,1,1,"090a10")
	strip(11,0,4,0.4,"17181f")
	if depth>0:
		draw_rect(Rect2(depth,-2,3,4),Color("761527"))
