extends Control
## The two punches and their targets have different silhouettes as well as
## different inks. No touch regions on the paper. All commands are buttons.
const Punch := preload("res://scripts/nightline/bus/transfer.gd")
const FOG := Color("16273f")
const EDGE := Color("395472")
const NIGHT := Color("091327")
const LABEL := Color("fff0cb")
const STROKE := Color("0d2038")
var who := ""
var pair := Vector2i.ZERO
var _feet := [Vector2.ZERO,Vector2.ZERO]
var _move: Tween


func mount(on: Control, friend: String, p: Vector2i) -> void:
	name = "Ticket"
	who = friend
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	on.add_child(self)
	resized.connect(_fit)
	_fit()
	display(p,false)


func _fit() -> void:
	if size.x>0.: custom_minimum_size.y = roundf(size.x*4./6.)


func _cell(n: int) -> Vector2:
	return Vector2(n%Punch.WIDTH,n/Punch.WIDTH)+Vector2(.5,.5)


func _ref(n: int) -> String:
	return "column %d row %d"%[n%Punch.WIDTH+1,n/Punch.WIDTH+1]


func display(pos: Vector2i, animate: bool) -> void:
	if _move and _move.is_valid(): _move.kill()
	pair = pos
	var goal := Punch.goal(who)
	accessibility_name = "Circle at "+_ref(pos.x)+", goal "+_ref(goal.x)+". Diamond at "+_ref(pos.y)+", goal "+_ref(goal.y)+"."
	var walls := PackedStringArray()
	for n in Punch.STRIPS[who][2]: walls.append(_ref(n))
	accessibility_description = "Stops at "+", ".join(walls)
	if animate:
		_move = create_tween().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
		_move.tween_method(_tween.bind(_feet[0],_feet[1]),0.,1.,.139)
	else:
		_tween(1.,Vector2.ZERO,Vector2.ZERO)


func _tween(t: float, here: Vector2, friend: Vector2) -> void:
	_feet[0] = here.lerp(_cell(pair.x),t)
	_feet[1] = friend.lerp(_cell(pair.y),t)
	queue_redraw()


func _diamond(c: Vector2, r: float) -> PackedVector2Array:
	var pts := PackedVector2Array()
	for dir in [Vector2.UP,Vector2.RIGHT,Vector2.DOWN,Vector2.LEFT]: pts.append(c+dir*r)
	return pts


func _shape(c: Vector2, r: float, round_head: bool, ink: Color, fill: bool) -> void:
	if round_head:
		draw_circle(c,r,ink,fill,-1. if fill else 4.2,true)
	elif fill:
		draw_colored_polygon(_diamond(c,r),ink)
	else:
		var pts := _diamond(c,r)
		pts.append(pts[0])
		draw_polyline(pts,ink,4.1,true)


func _draw() -> void:
	if who=="" or size.x<=0.: return
	draw_rect(Rect2(Vector2.ZERO,size),LABEL)
	draw_rect(Rect2(10,9,size.x-20.,size.y-18.),NIGHT)
	var gap := (size.x-32.)/6.
	var corner := (size-Vector2(6.,4.)*gap)*.5
	for y in 4:
		for x in 6:
			var id := y*6+x
			var c := corner+_cell(id)*gap
			var field := Rect2(c-Vector2.ONE*gap*.47,Vector2.ONE*gap*.94)
			draw_rect(field,FOG)
			if id in Punch.STRIPS[who][2]:
				draw_rect(field.grow(-3.),EDGE)
				for j in 6:
					var f := float(j*2+1)/6.
					var p := field.grow(-6.)
					var a := p.position+Vector2(maxf(f-1.,0.),minf(f,1.))*p.size
					var b := p.position+Vector2(minf(f,1.),maxf(f-1.,0.))*p.size
					draw_line(a,b,FOG,5.,true)
				draw_circle(c,9.,NIGHT,true,-1.,true)
				draw_circle(c,4.5,UITheme.MUTED,true,-1.,true)
			else:
				draw_circle(c,3.,EDGE,true,-1.,true)
		for edge in [0.,size.x]:
			draw_circle(Vector2(edge,corner.y+(y+.5)*gap),7.,UITheme.INK,true,-1.,true)
	for i in 2:
		var color := UITheme.GOLD if i==0 else UITheme.MINT
		var goal := Punch.goal(who)[i]
		var at := corner+_cell(goal)*gap
		var r := gap*(.366 if i==0 else .397)
		_shape(at,r,i==0,color,false)
		_shape(at,r-8.,i==0,Color(color,.27),false)
		if goal==pair[i]:
			for d in [Vector2.UP,Vector2.RIGHT,Vector2.DOWN,Vector2.LEFT]:
				var pos: Vector2 = at+d*gap*.408
				draw_line(pos,pos+d*gap*.04,color,4.,true)
	for i in 2:
		var color := UITheme.GOLD if i==0 else UITheme.MINT
		var c: Vector2 = corner+_feet[i]*gap
		var r := gap*(.205 if i==0 else .259)
		_shape(c+Vector2.DOWN*3.5,r+2.,i==0,NIGHT,true)
		_shape(c,r+1.6,i==0,color.lerp(Color.WHITE,.58),true)
		_shape(c,r,i==0,color,true)
		draw_circle(c,gap*.078,STROKE,true,-1.,true)
		draw_circle(c+Vector2(.5,.5),gap*.027,LABEL,true,-1.,true)
