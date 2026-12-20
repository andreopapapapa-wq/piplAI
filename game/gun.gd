extends Node2D
const WIDTH={4:54,5:108,8:124,9:94,10:88,11:102}
const ACCENT={4:"ffbd57",5:"d38c57",8:"86cef2",9:"9ce674",10:"57efe2",11:"ff526d"}
var id
func _init(type,small=false):
	id=type
	if small: scale=Vector2.ONE*minf(0.85,66.0/WIDTH[id])

func metal(x,y,w,h,tint):
	draw_rect(Rect2(x-1,y-1,w+2,h+2),Color("141924"))
	draw_rect(Rect2(x,y,w,h),Color(tint))
	draw_rect(Rect2(x,y,w,2),Color(tint).lightened(0.35))

func _draw():
	var h=WIDTH[id]/2
	var c=ACCENT[id]
	metal(-15,0,10,15,"555866")
	metal(-4,1,10,6,"272c38")
	if id!=4:
		metal(-h,-6,h-14,11,"88563d" if id==5 else "454e61")
		metal(-h,-8,5,17,"222835")
	metal(9,-6,h-9,6,"83909e")
	metal(h-5,-8,5,10,"373f50")
	metal(-18,-9,36,13,"555f73")
	metal(-12,-7,15,5,c)
	if id==4:
		metal(-21,-10,44,6,"a9b5c1")
	if id==5:
		metal(17,0,20,6,c)
		metal(13,-10,37,4,"858996")
	if id==8:
		metal(-12,-18,28,6,"384153")
		metal(9,-20,7,10,c)
	if id==9:
		metal(7,3,10,12,"424b5a")
		metal(16,-9,15,10,c)
	if id in [10,11]:
		for i in 4: metal(6+i*7,-10,5,13,c)
		metal(h-9,-10,9,14,"8592a4")
		metal(h-4,-8,4,10,c)
