extends Button
## Live switches have a filled hub. Unpowered switches have a hollow hub.
## The source has a fixed brass surround and a lightning bolt.
const Board := preload("res://scripts/nightline/switchboard.gd")

var board: Board
var index: int
var highlight := false
var _angle := 0.0
var _turn: Tween


func setup(source: Board, i: int, handle: Callable) -> void:
	board = source
	index = i
	name = "Switch%d" % index
	size_flags_horizontal = SIZE_EXPAND_FILL
	size_flags_vertical = SIZE_EXPAND_FILL
	custom_minimum_size = Vector2(78,78)
	disabled = not board.turns(i)
	focus_mode = FOCUS_NONE if disabled else FOCUS_ALL
	pressed.connect(handle.bind(i))
	for kind: String in ["normal","disabled","hover","pressed"]:
		var fill := Color("102b38")
		if kind == "pressed": fill = Color("376064")
		if kind == "hover": fill = Color("1d434e")
		var s := UITheme.surface(9,fill)
		s.set_content_margin_all(0)
		s.shadow_size = 0
		add_theme_stylebox_override(kind,s)


func refresh(hint: int, turned := false) -> void:
	highlight = index == hint
	accessibility_name = ("Hint. " if highlight else "") + board.describe(index)
	if turned:
		if _turn and _turn.is_valid(): _turn.kill()
		_angle = 0.0
		if not GameState.reduced_motion:
			_angle = -PI*.5
			_turn = create_tween().set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
			_turn.tween_method(_tilt,_angle,0.0,.15)
	queue_redraw()


func _tilt(angle: float) -> void:
	_angle = angle
	queue_redraw()


func _draw() -> void:
	if not board: return
	var hub := size*.5
	var radius := minf(size.x,size.y)*.5
	var active := board.live.has(index)
	var generator := index == board.source
	var ink := UITheme.MINT if active else Color("8ba3af")
	var rim := UITheme.GOLD if generator else ink
	if highlight:
		draw_rect(Rect2(Vector2(8,8),size-Vector2(16,16)),UITheme.GOLD,false,5,true)
	if active:
		draw_circle(hub,radius*.79,Color(rim,.077),true,-1,true)
	draw_set_transform(hub,_angle)
	for d in 4:
		if board.tiles[index] & (1<<d):
			var edge := Vector2(Board.STEPS[d]) * (hub-Vector2.ONE*1.5)
			draw_line(Vector2.ZERO,edge,UITheme.INK,radius*.306,true)
			draw_line(Vector2.ZERO,edge,ink,radius*.168,true)
			if not active:
				draw_line(edge*.82,edge*.92,UITheme.PAPER,radius*.207,true)
	draw_set_transform(Vector2.ZERO)
	var scale := .54 if generator else (.34 if board.turns(index) else .23)
	draw_circle(hub,radius*scale,UITheme.INK,true,-1,true)
	draw_circle(hub,radius*scale,rim,false,radius*.08,true)
	if generator:
		var bolt := PackedVector2Array()
		for p: Vector2 in [Vector2(.11,-.39), Vector2(-.26,.04), Vector2(-.04,.04),
				Vector2(-.11,.39),Vector2(.26,-.04),Vector2(.04,-.04)]:
			bolt.append(hub+p*radius)
		draw_colored_polygon(bolt,rim)
	elif active:
		draw_circle(hub,radius*scale*.57,rim,true,-1,true)
