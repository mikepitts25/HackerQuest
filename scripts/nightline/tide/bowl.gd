extends Control
## A small enamel bowl drawn at device resolution. Only a change to the
## ticket or viewport redraws it. Every ingredient has a distinct silhouette.
const RIM := Color("fff1c8")
const INK := Color("401636")
var picks: Array = []


func _draw() -> void:
	if picks.size()!=3: return
	var scale_factor := minf(size.x,size.y)/276.
	draw_set_transform(size*.5,0.,Vector2.ONE*scale_factor)
	_disc(Vector2(0,14),119,Color("070e21"))
	_disc(Vector2(0,7),119,INK)
	_disc(Vector2.ZERO,119,Color("f23d39"))
	_disc(Vector2.ZERO,113,RIM)
	_disc(Vector2.ZERO,107,Color("9d263b"))
	_disc(Vector2.ZERO,102,Color("341835"))
	var soup := int(picks[0])
	if soup>=0:
		_disc(Vector2.ZERO,101,[Color("db6c1a"),Color("bb222b"),Color("bd8661")][soup])
		draw_arc(Vector2.ZERO,94,.46,1.26,25,Color("ffb55a"),4.,true)
		draw_arc(Vector2.ZERO,96,2.77,3.98,27,Color("ffd982"),3.,true)
		for j in 17:
			var a := j*2.39
			var dot := Vector2.from_angle(a)*(83.+8.*sin(j*3.1))
			_disc(dot,4.-1.4*cos(a),Color("ffce73"))
			_disc(dot,2.2,Color("bc5328"))
		for j in 9:
			var noodle := PackedVector2Array()
			for i in 33:
				var p := Vector2(-71.+4.4*i,-39.+j*10.+sin(i*.67+j*.8)*7.)
				noodle.append(p.rotated(.489))
			draw_polyline(noodle,Color("a43a20"),8.,true)
			draw_polyline(noodle,Color("ffc956"),6.,true)
			draw_polyline(noodle,Color("ffe798"),2.,true)
	_topping(int(picks[1]))
	_finish(int(picks[2]))
	# Two lacquered chopsticks rest across the right edge.
	for s in [-1,1]:
		var start := Vector2(26+9*s,124)
		var end := Vector2(114+6*s,-113)
		draw_line(start+Vector2(1,5),end+Vector2(1,5),INK,9.,true)
		draw_line(start,end,Color("eb7230"),8.,true)
		draw_line(start,end,Color("ffc567"),3.,true)
		draw_line(end.lerp(start,.2),end,Color("0e5551"),10.,true)
		for j in 2:
			draw_line(end.lerp(start,.04+.037*j),end.lerp(start,.056+.037*j),UITheme.MINT,10.,true)


func _disc(p: Vector2, radius: float, color: Color) -> void:
	draw_circle(p,radius,color,true,-1.,true)


func _tile(p: Vector2, w: float, h: float, tilt: float, color: Color) -> void:
	var shape := PackedVector2Array()
	for d in [Vector2(-1,-1),Vector2(-1,1),Vector2(1,1),Vector2(1,-1)]:
		shape.append(p+(d*Vector2(w,h)*.5).rotated(tilt))
	draw_colored_polygon(shape,color)


func _topping(which: int) -> void:
	for i in 3:
		var at := Vector2.from_angle(2.84+.845*i)*58.
		match which:
			0:
				_disc(at,26.,Color("b5582d"))
				_disc(at,23.,RIM)
				_disc(at+Vector2(2,2),15.,Color("fe711a"))
				_disc(at,12.,Color("ffc71a"))
				_disc(at-Vector2(4,4),4.,Color("fff1b1"))
			1:
				var a := sin(i*10.)*.56
				_tile(at+Vector2(0,5),34,34,a,Color("be6235"))
				_tile(at,34,34,a,Color("e7ad6e"))
				_tile(at,29,30,a,Color("fff4cc"))
				for j in 4: _disc(at+Vector2(sin(j*6.8),cos(j*2.9))*7.,1.4,Color("e9be87"))
			2:
				var tilt := i*.85-.4
				draw_arc(at,14,tilt,tilt+PI*1.53,19,Color("993328"),19.,true)
				for j in 9:
					_disc(at+Vector2.from_angle(tilt+j*.581)*14.,9.-.36*j,Color("ff7746") if j%2==0 else RIM)
				_tile(at+Vector2(16,-9).rotated(tilt),20,15,tilt+.5,Color("f74331"))


func _finish(which: int) -> void:
	if which<0: return
	if which==2:
		for i in 3:
			var a := i*.55-1.25
			var at := Vector2(16.,28.)+Vector2.from_angle(a)*24.
			_tile(at,51,31,a,Color("0a302d"))
			for j in 6:
				_tile(at+Vector2(0,-12.+j*4.9).rotated(a),48,2,a,Color("1a5943"))
		return
	for i in 18:
		var at := Vector2(18.,34.)+Vector2.from_angle(i*2.4)*sqrt(i)*8.46
		if which==0:
			_tile(at+Vector2(0,3),13,13,i*.8,Color("e67a20"))
			_tile(at,13,13,i*.8,Color("ffcf12"))
			_tile(at,8,7,i*.8,Color("fff470"))
		else:
			draw_arc(at+Vector2(0,3),6.1,0.,TAU,13,Color("135844"),5.,true)
			draw_arc(at,6.,0.,TAU,13,Color("92e854") if i%2 else Color("50d061"),4.,true)
