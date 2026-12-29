extends Button
## An addressed bit. Holding a key previews exactly which cells will change.
const Bank := preload("res://scripts/nightline/memory_bank.gd")
var board: Bank
var index: int
var highlight := false
var affected := false
var fault := false


func setup(source: Bank, i: int, handle: Callable) -> void:
	board = source
	index = i
	name = "Switch%d" % index
	size_flags_horizontal = SIZE_EXPAND_FILL
	size_flags_vertical = SIZE_EXPAND_FILL
	custom_minimum_size = Vector2(78,78)
	focus_mode = FOCUS_ALL
	pressed.connect(handle.bind(i))
	for kind: String in ["normal","disabled","hover","pressed"]:
		var fill := Color("102b38")
		if kind == "pressed": fill = Color("355e68")
		if kind == "hover": fill = Color("1d434e")
		var s := UITheme.surface(8,fill)
		s.set_content_margin_all(0)
		s.shadow_size = 0
		add_theme_stylebox_override(kind,s)


func refresh(hint: int, failure: int) -> void:
	highlight = index == hint
	fault = index == failure
	disabled = board.solved()
	accessibility_name = ("Hint. " if highlight else "") + board.describe(index)
	queue_redraw()


func preview(on: bool) -> void:
	if on == affected: return
	affected = on
	queue_redraw()


func _draw() -> void:
	if not board: return
	var hub := size*.5
	var span := minf(size.x,size.y)
	var active := board.tiles[index] == 1
	var ink := UITheme.CORAL if active else (UITheme.MINT if board.solved() else UITheme.MUTED)
	var lit := highlight or affected
	var face := Rect2(Vector2(5,5),size-Vector2(10,10))
	if active or lit or board.solved():
		draw_rect(face, Color(UITheme.GOLD if lit else ink,.16))
	if lit or fault:
		draw_rect(face, UITheme.GOLD if lit else UITheme.CORAL, false, 4 if highlight or fault else 2)
	var mark := UITheme.GOLD if lit else ink
	draw_string(UITheme.HEAD,Vector2(12,26),board.address(index),HORIZONTAL_ALIGNMENT_LEFT,-1,20,mark)
	var radius := clampi(roundi(span*.42),32,56)
	var mono := UITheme.mono_font()
	var dy := (mono.get_ascent(radius)-mono.get_descent(radius))*.5
	draw_string(mono,Vector2(0,hub.y+dy+5),str(board.tiles[index]),HORIZONTAL_ALIGNMENT_CENTER,size.x,radius,mark)
	if active or board.solved():
		draw_rect(Rect2(size.x-22,13,10,10),ink)
	elif affected:
		draw_rect(Rect2(size.x-22,13,10,10),UITheme.GOLD,false,2)
