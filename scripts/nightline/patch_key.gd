extends Button
## Single-use command. A queued key becomes a rewind point, with its step
## number printed in the right margin. The letter stays put for the stack.
const Patch := preload("res://scripts/nightline/patch_program.gd")
var index: int
var _order := -1
var _hot := false
var _accent := UITheme.MUTED


func build(patch: Patch, i: int, handler: Callable) -> void:
	index = i
	name = "Op%d" % index
	text = patch.command(i)
	_hot = patch.hot == i
	custom_minimum_size = Vector2(80,86)
	size_flags_horizontal = SIZE_EXPAND_FILL
	focus_mode = FOCUS_ALL
	pressed.connect(handler.bind(i))
	add_theme_font_override("font",UITheme.mono_font())
	add_theme_font_size_override("font_size",25)


func refresh(patch: Patch, hint: int) -> void:
	_order = patch.steps.find(index)
	var queued := _order >= 0
	var suggested := hint == index
	_accent = UITheme.GOLD if suggested else (UITheme.MINT if queued else UITheme.MUTED)
	var ink := Color("514021") if suggested else (Color("124441") if queued else Color("123340"))
	var title := Patch.KEYS[index] + ". " + text.replace("·"," dot ")
	if suggested: title = "Hint. " + title
	if _hot: title += ". Adds Heat."
	if queued: title += " Step %d. Press to rewind to before this command." % (_order+1)
	accessibility_name = title
	for status: String in ["normal","hover","pressed"]:
		var panel := UITheme.surface(8,ink.lightened(.08) if status=="hover" else (ink.darkened(.24) if status=="pressed" else ink))
		panel.shadow_size = 0
		panel.set_border_width_all(3 if queued or suggested else 2)
		panel.border_color = _accent if queued or suggested else UITheme.LINE
		panel.content_margin_left = 58
		panel.content_margin_right = 40
		panel.content_margin_top = 8
		panel.content_margin_bottom = 8
		add_theme_stylebox_override(status,panel)
	for state: String in ["font_color","font_focus_color","font_hover_color","font_pressed_color"]:
		add_theme_color_override(state,UITheme.PAPER if not queued else UITheme.MINT)
	queue_redraw()


func _draw() -> void:
	var y := size.y*.5 + (2 if is_pressed() else 0)
	draw_rect(Rect2(10,y-21,40,42),UITheme.INK)
	draw_string(UITheme.HEAD,Vector2(10,y+9),Patch.KEYS[index],HORIZONTAL_ALIGNMENT_CENTER,40,26,_accent)
	var x := size.x - 26.
	if _order >= 0:
		draw_circle(Vector2(x,y),15,UITheme.MINT,true,-1,true)
		draw_string(UITheme.HEAD,Vector2(x-14,y+8),str(_order+1),HORIZONTAL_ALIGNMENT_CENTER,28,23,UITheme.INK)
	if _hot:
		draw_string(UITheme.HEAD,Vector2(x-14,y+10 if _order<0 else y-17),"!",HORIZONTAL_ALIGNMENT_CENTER,28,28 if _order<0 else 21,UITheme.CORAL)
