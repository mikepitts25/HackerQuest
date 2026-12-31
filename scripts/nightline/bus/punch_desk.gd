extends RefCounted
## Keep the board in place while the player works. A held key can't carry
## through the successful punch and start a trip or choose its ending.
const Seats := preload("res://scripts/nightline/bus/seats.gd")
const Punch := Seats.Punch
const Strip := preload("res://scripts/nightline/bus/strip.gd")
const Ink := preload("res://scripts/nightline/bus/printshop.gd")
const Print := Ink.Print
var page: Control
var partner := ""
var strip: Strip
var _path := ""
var _moves: HBoxContainer
var _tools: HBoxContainer
var _undo: Button
var _reset: Button
var _note: Label
var _states: Array[Label] = []
var _keys: Array[Button] = []
var _done: Callable


func _init(book: Control) -> void:
	page = book


func lay_out(who: String, back: Callable, success: Callable) -> void:
	partner = who
	_done = success
	_states.clear()
	_keys.clear()
	_path = Seats.moves(GameState.bus,who)
	page.turn("work","TWO PUNCHES   /   "+Seats.JOBS[who].rider.to_upper(),back)
	page.spin()
	var body: Control = page.body
	Ink.voice(body,who,Punch.STRIPS[who][4],UITheme.MINT,26)
	var names := Print.row(body,12)
	var parts := ["You   /   Circle",who.capitalize()+"   /   Diamond"]
	for i in 2:
		var col := Print.column(names,1)
		var title := Ink.tag(col,parts[i],UITheme.GOLD if i==0 else UITheme.MINT)
		title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		var text := Ink.story(col,"",UITheme.TEXT,23)
		text.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		_states.append(text)
	strip = Strip.new()
	strip.mount(body,who,Punch.replay(who,_path))
	_note = Ink.story(body,"",UITheme.TEXT,25)
	_note.name = "Instructions"
	_note.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_moves = Print.row(body,10)
	for d in [3,0,2,1]:
		var move := Ink.key(_moves,"","Punch"+str(d),_tap.bind(d))
		move.custom_minimum_size.y = 107.
		move.set_meta("aim",d)
		var col := Print.column(move,0)
		col.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		col.mouse_filter = Control.MOUSE_FILTER_IGNORE
		col.alignment = BoxContainer.ALIGNMENT_CENTER
		var text := Print.label(col,Punch.DIRS[d],30,UITheme.GOLD,UITheme.HEAD)
		text.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		var forecast: String = Punch.DIRS[Punch.STRIPS[who][3][d]]
		var next := Print.label(col,forecast,24,UITheme.MINT,UITheme.STRONG)
		next.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		_keys.append(move)
	_tools = Print.row(body,10)
	_undo = Ink.key(_tools,"Undo","PunchUndo",_tap.bind(-1))
	_reset = Ink.key(_tools,"Reset","PunchReset",_tap.bind(-2))
	Ink.key(_tools,"Hint","PunchHint",_hint)
	Ink.story(body,"The top word moves your circle. The lower word moves "+who.capitalize()+"’s diamond. A wall holds a punch still. The two can’t share a hole.",UITheme.MUTED,24)
	page.focus(_update(false))


func _result(dir: int, from: int, to: int) -> String:
	return "stay" if from==to else Punch.DIRS[dir].to_lower()


func _update(animate: bool) -> String:
	var p := Punch.replay(partner,_path)
	var goal := Punch.goal(partner)
	strip.display(p,animate and not GameState.reduced_motion)
	var first := ""
	var limit := _path.length()>=Punch.LIMIT
	for i in 2:
		_states[i].text = "In place" if goal[i]==p[i] else "Move to the outline"
	_note.text = "Line up both shapes at the same time." if not limit else "Ticket full. Undo a move or reset for a fresh strip."
	_note.add_theme_color_override("font_color",UITheme.TEXT if not limit else UITheme.GOLD)
	for btn: Button in _keys:
		var d: int = btn.get_meta("aim")
		var after := Punch.slide(partner,p,d)
		btn.disabled = limit or after==p
		btn.modulate = Color("7d8499") if btn.disabled else Color.WHITE
		var other: int = Punch.STRIPS[partner][3][d]
		btn.accessibility_name = Punch.DIRS[d]+". Circle, "+_result(d,p.x,after.x)+". Diamond, "+_result(other,p.y,after.y)
		btn.accessibility_description = strip.accessibility_name
		btn.focus_neighbor_right = NodePath()
		btn.focus_neighbor_left = NodePath()
		Print.select(btn,false)
		if first=="" and not btn.disabled: first = btn.name
	_undo.disabled = _path==""
	_reset.disabled = _undo.disabled
	Navigation.horizontal(_moves)
	Navigation.horizontal(_tools)
	return "PunchUndo" if first=="" else first


func _tap(d: int) -> void:
	if not page.at_stop() or page.page!="work": return
	page.report.hide()
	if not Seats.tap(GameState,page.here,page.shift,partner,_path,d):
		page.fail()
		return
	if Seats.stage(GameState.bus,partner)==Seats.BOARD:
		Audio.sfx("turnstile",0.)
		_done.call()
		return
	_path = Seats.moves(GameState.bus,partner)
	var first := _update(true)
	var focus := page.get_viewport().gui_get_focus_owner()
	if not focus or (focus is Button and focus.disabled): page.focus(first)


func _hint() -> void:
	if not page.at_stop() or page.page!="work": return
	var dir := Punch.hint(partner,strip.pair)
	if dir<0 or _path.length()>=Punch.LIMIT:
		_note.text = "Reset for a fresh ticket. You can try as often as you like."
		return
	for btn: Button in _keys: Print.select(btn,btn.get_meta("aim")==dir)
	var after := Punch.slide(partner,strip.pair,dir)
	var other: int = Punch.STRIPS[partner][3][dir]
	if after.x==strip.pair.x:
		_note.text = "Try "+Punch.DIRS[dir]+". Your circle stays. The diamond moves "+Punch.DIRS[other].to_lower()+"."
	elif after.y==strip.pair.y:
		_note.text = "Try "+Punch.DIRS[dir]+". The diamond stays. Your circle moves "+Punch.DIRS[dir].to_lower()+"."
	else:
		_note.text = "Try "+Punch.DIRS[dir]+". The diamond moves "+Punch.DIRS[other].to_lower()+"."
	_note.add_theme_color_override("font_color",UITheme.MINT)
