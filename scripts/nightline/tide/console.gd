extends VBoxContainer
## Four instruments share the same touch affordances and undoable draft.
## Signal diagrams are derived from the dials, never from an audio buffer.
signal solved
const Print := preload("res://scripts/nightline/print.gd")
const Story := preload("res://scripts/nightline/tide/story.gd")
const Dial := Story.Instrument
const Soundcheck := preload("res://scripts/nightline/tide/soundcheck.gd")
var _kind := ""
var _buttons: Array[Button] = []
var _message: Label
var _confirm: Button
var _meter: Control
var _sequence: Label
var _play: Button
var _deck: Soundcheck
var _beat := -1


func mount(kind: String) -> Button:
	set_process(false)
	_kind = kind
	name = "Instrument"
	add_theme_constant_override("separation",10)
	Print.label(self,Dial.TITLES[kind],40,UITheme.PAPER,UITheme.DISPLAY,true)
	Print.label(self,Dial.INSTRUCTIONS[kind],25,UITheme.TEXT,UITheme.BODY,true)
	var panel := Print.column(Print.box(self,UITheme.WELL,12,UITheme.MINT),8)
	if _kind=="tape":
		Print.label(panel,"FROM RAIN TO LIFT",20,UITheme.GOLD,UITheme.HEAD)
		_sequence = Print.label(panel,"",25,UITheme.MINT,UITheme.STRONG,true)
		Print.label(panel,"Tap a cut to add it. Tap it again to rewind to that cut.",22,UITheme.MUTED,UITheme.BODY,true)
	else:
		_meter = _chart(panel,-1,118)
	for i in Dial.KEYS[kind].size():
		var b := Print.button(panel,"",_turn.bind(i),false,82)
		b.name = "Channel"+str(i)
		b.alignment = HORIZONTAL_ALIGNMENT_LEFT
		b.add_theme_font_size_override("font_size",24)
		_buttons.append(b)
		if kind=="mix" or kind=="kite":
			var row := _chart(b,i,60)
			row.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var tools := Print.row(self,10)
	for t in [["Reset",_turn.bind(-1)],["Hint",_hint]]:
		var button := Print.button(tools,t[0],t[1])
		button.size_flags_horizontal = SIZE_EXPAND_FILL
		button.name = "Dial"+t[0]
	if kind=="mix":
		_play = Print.button(tools,"Play the break",_listen)
		_play.name = "CueBreak"
		_play.size_flags_horizontal = SIZE_EXPAND_FILL
		_play.disabled = GameState.music_vol<=.01
		if _play.disabled: _play.text = "Music off"
	Navigation.horizontal(tools)
	_message = Print.label(self,"",24,UITheme.MUTED,UITheme.STRONG,true)
	_message.custom_minimum_size.y = 63
	_message.name = "DialNote"
	_confirm = Print.button(self,"Check signal",_check,true,86)
	_confirm.name = "CheckSignal"
	_refresh()
	return _buttons[0]


func _chart(parent: Control, track: int, height: int) -> Control:
	var chart := Control.new()
	chart.mouse_filter = MOUSE_FILTER_IGNORE
	chart.custom_minimum_size.y = height
	parent.add_child(chart)
	chart.draw.connect(_draw_chart.bind(chart,track))
	return chart


func _draw_chart(chart: Control, track: int) -> void:
	if Story.instrument(GameState.tide)!=_kind: return
	var data: Array = GameState.tide.dials
	var width := chart.size.x
	var mid := chart.size.y*.5
	if _kind=="pumps":
		for i in 3:
			var x := width*(i+.5)/3.
			var fill := UITheme.MINT if data[i]==2 else UITheme.GOLD
			for j in 4:
				var p := Vector2(x-43.,55-j*17.)
				chart.draw_rect(Rect2(p,Vector2(86,12)),fill if j<data[i] else UITheme.LINE)
			chart.draw_string(UITheme.HEAD,Vector2(x-70,101),"%s    %d"%["ABC"[i],data[i]],HORIZONTAL_ALIGNMENT_CENTER,140,23,fill)
		return
	var want := Dial.TARGET if _kind=="mix" else Dial.SKY
	var have := Dial.output(_kind,data)
	var lead := minf(206.,width*.36)
	var dx := (width-lead-10)/8.
	if track==-1:
		chart.draw_string(UITheme.HEAD,Vector2(14,32),"TARGET",HORIZONTAL_ALIGNMENT_LEFT,-1,22,UITheme.GOLD)
		chart.draw_string(UITheme.HEAD,Vector2(14,82),"OUTPUT",HORIZONTAL_ALIGNMENT_LEFT,-1,22,UITheme.MINT)
		for j in 8:
			var x := lead+dx*(j+.5)
			if j==_beat:
				chart.draw_rect(Rect2(x-dx*.46,1,dx*.92,116),Color(1.,1.,1.,.13))
			_lamp(chart,Vector2(x,24),dx,int(want[j]),UITheme.GOLD)
			_lamp(chart,Vector2(x,74),dx,int(have[j]),UITheme.MINT if have[j]==want[j] else UITheme.CORAL)
			chart.draw_string(UITheme.HEAD,Vector2(x-dx*.5,113),str(j+1),HORIZONTAL_ALIGNMENT_CENTER,dx,18,UITheme.MUTED)
	else:
		var strip := Dial.pulses(_kind,data,track)
		var color := UITheme.MUTED if _kind=="mix" and not data[track] else UITheme.MINT
		for j in 8: _lamp(chart,Vector2(lead+dx*(j+.5),mid),dx,int(strip[j]),color)


func _lamp(chart: Control, pos: Vector2, width: float, count: int, color: Color) -> void:
	if count==0:
		chart.draw_circle(pos,4.,UITheme.MUTED,false,2.,true)
		return
	var w := minf(width*.62,27.)
	for i in count:
		var step := w/count
		chart.draw_rect(Rect2(pos+Vector2(-w*.5+i*step,-13),Vector2(step-2,26)),color)


func _turn(index: int) -> void:
	var before: Array = GameState.tide.dials
	if not Story.edit(GameState,_kind,index): return
	_refresh()
	if index>=0 and _kind=="pumps" and before==GameState.tide.dials:
		_note("That valve is blocked. Check for an empty source or a full tank.",UITheme.GOLD)


func _refresh() -> void:
	var data: Array = GameState.tide.dials
	if _deck: _deck.mix_channels(data)
	var done := Dial.issue(_kind,data)==""
	for i in _buttons.size():
		var b := _buttons[i]
		var legend: String = Dial.KEYS[_kind][i]
		var active := false
		var extra := ""
		match _kind:
			"mix":
				active = data[i]==1
				b.text = ("ON    " if active else "OFF  ")+legend
				extra = " · beats "+_beats(Dial.pulses(_kind,data,i))
			"kite":
				active = data[i]>0
				b.text = "%s   +%d   →" % [legend,data[i]]
				extra = " · beats "+_beats(Dial.pulses(_kind,data,i))
			"pumps": b.text = "Open valve    /    "+legend
			"tape":
				active = i in data
				b.text = ("%02d    /    " % (data.find(i)+1) if active else "+     ")+legend
		b.accessibility_name = b.text+extra
		Print.select(b,active)
		for child: Control in b.get_children(): child.queue_redraw()
	if _kind=="tape":
		var order := ["Rain"]
		for i in data: order.append(Dial.REELS[i].split(" → ")[1])
		_sequence.text = "  →  ".join(order)
	else:
		_meter.queue_redraw()
		if _kind=="pumps": _meter.accessibility_name = "Gauges A %d, B %d, C %d. Target 2 each." % data
		else:
			var target := Dial.TARGET if _kind=="mix" else Dial.SKY
			_meter.accessibility_name = "Target beats "+_beats(target)+". Output counts "+", ".join(Dial.output(_kind,data).split(""))
	_confirm.text = "Recover recording" if done else {
		"tape":"Play tape", "mix":"Check mix", "kite":"Check signal", "pumps":"Run pumps"
	}[_kind]
	var help := "You can leave and come back to this setting."
	if _kind=="mix":
		help = "No timer. Watch the output change as you switch channels." if _play.disabled else "Play the break and switch channels to hear what drops out."
		if _deck and _deck.playing: help = "Switch any channel while the break plays. Match the gold row."
	_note("It’s a match. Recover the recording." if done else help,UITheme.MINT if done else UITheme.MUTED)


func _beats(pattern: String) -> String:
	var nums := []
	for i in pattern.length():
		if pattern[i]=="1": nums.append(str(i+1))
	return ", ".join(nums)


func _hint() -> void:
	var tip := Dial.hint(_kind,GameState.tide.dials)
	_note(tip if tip!="" else "The tape is ready.",UITheme.GOLD)


func _listen() -> void:
	if _play.disabled or Story.instrument(GameState.tide)!=_kind: return
	if not _deck:
		_deck = Soundcheck.new()
		_deck.name = "MixPreview"
		add_child(_deck)
		_deck.finished.connect(_stop_preview)
	if _deck.playing:
		_stop_preview()
		return
	_deck.start(GameState.tide.dials)
	_play.text = "Stop preview"
	set_process(not GameState.reduced_motion)
	_note("Afterimage   /   Listen for the knock as the kick drops out. Try turning a channel off.",UITheme.GOLD)


func _stop_preview() -> void:
	_deck.stop()
	_play.text = "Play the break"
	set_process(false)
	_beat = -1
	_refresh()


func _process(_delta: float) -> void:
	var column := _deck.column()
	if column==_beat: return
	_beat = column
	_meter.queue_redraw()


func _note(words: String, color: Color) -> void:
	_message.text = words
	_message.add_theme_color_override("font_color",color)


func _check() -> void:
	if Story.instrument(GameState.tide)!=_kind: return
	var issue := Dial.issue(_kind,GameState.tide.dials)
	if issue=="":
		solved.emit()
		return
	Audio.sfx("hack_fail")
	_note(issue,UITheme.CORAL)
