extends Node2D
var voices=[]
var sounds={}
var next=0
var muzzle=Vector2.ZERO
var contact=Vector2.ZERO
var axis=Vector2.RIGHT
var tint=Color.WHITE
var life=0.0

func _ready():
	z_index=4
	for i in 4:
		var player=AudioStreamPlayer.new()
		add_child(player)
		voices.append(player)
	for id in [4,5,8,9,10,11,30]:
		var duration={4:0.14,5:0.34,8:0.26,9:0.10,10:0.32,11:0.12,30:0.66}[id]
		var freq={4:155,5:82,8:105,9:190,10:290,11:970,30:58}[id]
		var data=PackedByteArray()
		var count=int(22050*duration)
		data.resize(count*2)
		var rumble=0.0
		for i in count:
			var u=float(i)/count
			var noise=randf_range(-1,1)
			rumble=lerpf(rumble,noise,0.12)
			var tone=sin(TAU*freq*i/22050.0*(1.0-0.42*u))
			var sample=tone*0.35+noise*0.52
			if id==30: sample=tone*0.5+rumble*1.5
			if id in [10,11]: sample=tone*0.6
			data.encode_s16(i*2,int(clampf(sample,-1,1)*14500*exp(-5*u)))
		var wav=AudioStreamWAV.new()
		wav.format=AudioStreamWAV.FORMAT_16_BITS
		wav.mix_rate=22050
		wav.data=data
		sounds[id]=wav

func play(id):
	if DisplayServer.get_name()=="headless": return
	var player=voices[next]
	next=(next+1)%voices.size()
	player.stream=sounds[id]
	player.play()

func shot(id,start,end,dir,color):
	play(id)
	muzzle=start
	contact=end
	axis=dir
	tint=color
	life=0.10
	queue_redraw()

func _process(dt):
	if life>0:
		life-=dt
		queue_redraw()

func _draw():
	if life<=0: return
	var t=life*10
	var normal=axis.orthogonal()
	draw_circle(muzzle,18*t,Color(tint,0.3))
	draw_colored_polygon(PackedVector2Array([muzzle-normal*7*t,muzzle+axis*36*t,muzzle+normal*7*t]),Color("ffefb0"))
	for i in 9:
		var v=Vector2.from_angle(i*2.4)
		var p=contact+v*(1-t)*(24+i*2)
		draw_line(p,p+v*9,Color(tint,t),2)
