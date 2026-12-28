extends Button
## Working parts of the telephone exchange, test bench and tape rack. Draw
## on a real focusable Button so the same control serves pointer and pad.
const TRIM := Color("70939d")
const TRAY := Color("071923")
const WIRE := [Color("ff7545"),Color("f9bb49"),Color("54d9d4"),Color("e27cc2"),Color("adaced"),Color("9ee678")]
const STAMPS := ["Pearl","Moon","Fin","Sun","Reef","Wing","Star","Wave"]
var kind: String
var spec: Dictionary
var index: int
var done: bool
var file: String
var highlight := false


func setup(p: Dictionary, instrument: Dictionary, which: int, reveal: bool, action: Callable) -> void:
	kind = p.kind
	index = which
	spec = instrument
	var chosen: int = p.answer.find(index)
	done = chosen>=0 and chosen<int(p.progress)
	highlight = reveal
	name = "Part%d" % index
	text = p.labels[index]
	file = text
	accessibility_name = text + (" • done" if done else "")
	focus_mode = Control.FOCUS_ALL
	clip_text = true
	disabled = done
	custom_minimum_size = Vector2(102.,118. if kind=="repair" else 106.)
	size_flags_horizontal = SIZE_EXPAND_FILL
	mouse_default_cursor_shape = CURSOR_ARROW if done else CURSOR_POINTING_HAND
	# Keep the full label available to accessibility and keyboard navigation.
	for color in ["font_color","font_pressed_color","font_focus_color","font_hover_color",
			"font_hover_pressed_color","font_disabled_color","font_outline_color"]:
		add_theme_color_override(color,Color.TRANSPARENT)
	for state in ["normal","hover","pressed","disabled"]:
		var ink := Color("123441")
		match state:
			"pressed": ink = Color("245662")
			"hover": ink = Color("1b4453")
			"disabled": ink = Color("0d252f")
		var metal := UITheme.surface(9,ink)
		metal.shadow_size = 0
		metal.set_content_margin_all(4)
		metal.set_border_width_all(3 if reveal else 2)
		metal.border_color = UITheme.GOLD if reveal else (Color("33776f") if done else (UITheme.LINE if state=="normal" else UITheme.MUTED))
		add_theme_stylebox_override(state,metal)
	pressed.connect(action)


func _draw() -> void:
	if not spec: return
	var y := 2. if is_pressed() else 0.
	draw_set_transform(Vector2(0,y))
	match kind:
		"signal": _wire()
		"repair": _dial()
		"decrypt": _tape()
	if done:
		draw_rect(Rect2(Vector2(6,5),size-Vector2(12,10)),Color(TRAY,.43))
		_check(Vector2(size.x-19,19))
	elif highlight:
		draw_circle(Vector2(size.x-17,16),6,UITheme.GOLD,true,-1,true)


func _type(label: String, x: float, y: float, pt: int, color: Color, font: Font = UITheme.STRONG) -> void:
	var w := font.get_string_size(label,HORIZONTAL_ALIGNMENT_LEFT,-1,pt).x
	draw_string(font,Vector2(roundf(x-w*.5),roundf(y)),label,HORIZONTAL_ALIGNMENT_LEFT,-1,pt,color)


func _check(at: Vector2) -> void:
	draw_circle(at,13,UITheme.MINT,true,-1,true)
	draw_polyline(PackedVector2Array([at+Vector2(-7,0),at+Vector2(-2,5),at+Vector2(7,-6)]),TRAY,3.8,true)


func _wire() -> void:
	var ink: Color = WIRE[index]
	var pins: Array = spec.cables[index]
	var left := size.x*.175
	var right := size.x-left
	var y := 65.
	var mid := size.x*.5
	_type(pins[0],left,36,26,UITheme.PAPER)
	_type(pins[1],right,36,26,UITheme.PAPER)
	var path := PackedVector2Array()
	for i in 25:
		var t := float(i)/24.
		path.append(Vector2(lerpf(left,right,t),y+14.*sin(t*PI)))
	for x in [left,right]:
		draw_circle(Vector2(x,y),19,TRAY,true,-1,true)
		draw_arc(Vector2(x,y),15,0.,TAU,32,TRIM,3,true)
		draw_circle(Vector2(x,y),10,ink.darkened(.3),true,-1,true)
	draw_polyline(path,Color("051319"),15,true)
	draw_polyline(path,ink.darkened(.34),11,true)
	draw_polyline(path,ink,7,true)
	draw_polyline(PackedVector2Array([Vector2(mid-26,33),Vector2(mid+26,33)]),UITheme.MUTED,3,true)
	draw_polyline(PackedVector2Array([Vector2(mid+16,24),Vector2(mid+26,33),Vector2(mid+16,42)]),UITheme.PAPER,3,true)


func _dial() -> void:
	var value: int = spec.values[index]
	var low: int = spec.low
	var high: int = spec.high
	var center := Vector2(size.x*.249,91)
	var r := minf(54.,size.x*.19)
	var start := -PI+.17
	var end := -.17
	var lo := start+(end-start)*.31
	var hi := start+(end-start)*.69
	var pos: float
	if value<low:
		pos = remap(value,low-15,low,start,lo)
	elif value>high:
		pos = remap(value,high,high+15,hi,end)
	else: pos = remap(value,low,high,lo,hi)
	draw_rect(Rect2(center.x-r-8,center.y-r-8,2*r+16,r+18),TRAY)
	draw_line(center+Vector2(-r,8),center+Vector2(r,8),UITheme.LINE,2.)
	draw_arc(center,r,start,lo,24,Color("89c6ff"),11,true)
	draw_arc(center,r,lo+.04,hi-.04,24,UITheme.MINT,11,true)
	draw_arc(center,r,hi,end,24,UITheme.CORAL,11,true)
	for j in 17:
		var heading := Vector2.from_angle(lerpf(start,end,j/16.))
		draw_line(center+heading*(r-10),center+heading*(r-16 if j%4==0 else r-13),TRIM,2,true)
	var tip := center+Vector2.from_angle(pos)*(r-3)
	draw_line(center,tip,TRAY,7,true)
	draw_line(center,tip,UITheme.PAPER,4,true)
	draw_circle(center,7,UITheme.GOLD,true,-1,true)
	_type(spec.parts[index].to_upper(),size.x*.726,51,25,UITheme.MUTED,UITheme.HEAD)
	_type(str(value)+" °C",size.x*.726,89,34,UITheme.PAPER)


func _tape() -> void:
	var pigment: Color = (WIRE+[Color("f5dd9f"),Color("86c7ff")])[STAMPS.find(file)]
	var x := 16.
	var y := 12.
	var w := size.x-2*x
	var h := size.y-2*y
	var point := Vector2(x,y)
	var mid := size.x*.5
	draw_rect(Rect2(point,Vector2(w,h)),TRAY)
	draw_rect(Rect2(point,Vector2(w,h)),TRIM,false,2.)
	draw_rect(Rect2(point+Vector2(7,7),Vector2(w-14,32)),pigment)
	_type(file.to_upper(),mid,44,26,TRAY,UITheme.HEAD)
	for cx in [mid-w*.25,mid+w*.25]:
		var pin := Vector2(cx,73)
		draw_circle(pin,13,UITheme.MUTED,true,-1,true)
		draw_circle(pin,8,TRAY,true,-1,true)
		for a in 6:
			var v := Vector2.from_angle(a*TAU/6.)
			draw_line(pin+v*5.,pin+v*10.,UITheme.MUTED,2,true)
	draw_rect(Rect2(mid-w*.132,68,w*.264,10),UITheme.LINE)
	draw_rect(Rect2(mid-w*.132,68,w*(.05+.02*index),10),pigment)
	for cx in [x+14,size.x-x-14]:
		draw_circle(Vector2(cx,74),3,TRIM,true,-1,true)
