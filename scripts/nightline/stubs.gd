extends Control
## The same six-punch card is issued on every broadcast and at the terminus.
## Lettering always shows the choice, even with motion and sound turned off.
const Line := preload("res://scripts/nightline/line.gd")
const Print := preload("res://scripts/nightline/print.gd")
const PLACES := ["PLAZA","MARKET","TUNNEL","CORP","CAFÉ","BAY"]
var _elapsed := 0.
var _end := 0
var _choices := {}


func mount(parent: Control, prologue := false, last := false, still := false) -> void:
	name = "Ticket"
	parent.add_child(self)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	custom_minimum_size.y = 121.
	var layout := Print.row(self,7)
	layout.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	layout.offset_top = 44.
	if not prologue: _choices = GameState.line_history.duplicate()
	_end = maxi(0,_choices.size()-1)
	for i in 6:
		var id: String = _choices.get(Line.ORDER[i],"")
		var tint := UITheme.MUTED if id=="" else (UITheme.MINT if id=="V" else UITheme.GOLD)
		var fill := UITheme.GLASS if id=="" else tint
		var text := "%02d\n%s" % [i+1,PLACES[i] if id=="" else ("VOICE" if id=="V" else "FARE")]
		var card := Print.box(layout,fill,5)
		card.size_flags_horizontal = SIZE_EXPAND_FILL
		card.mouse_filter = MOUSE_FILTER_IGNORE
		var type := Print.label(card,text,22,UITheme.MUTED if id=="" else UITheme.INK,UITheme.HEAD)
		type.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		type.accessibility_name = PLACES[i].capitalize()+" "+(text.get_slice("\n",1) if id!="" else "waiting")
		card.draw.connect(_punch.bind(card))
	if last: _end = 6
	_elapsed = 1. if GameState.reduced_motion or still else 0.
	set_process(_elapsed<1.)


func _punch(card: Control) -> void:
	for x in [0.,card.size.x]:
		card.draw_circle(Vector2(x,card.size.y*.49),5.5,UITheme.INK,true,-1.,true)


func _process(delta: float) -> void:
	_elapsed = minf(1.,_elapsed+delta*1.12)
	queue_redraw()
	if _elapsed>=1.: set_process(false)


func _draw() -> void:
	var step := (size.x+7.)/6.
	var initial := Vector2((step-7.)*.5,24.)
	var active := clampf(float(_end-1)+ease(_elapsed,-1.7),-.5,5.5)
	var light := initial+Vector2.RIGHT*step*active
	for dy in [-3.,3.]:
		draw_line(Vector2(0,initial.y+dy),Vector2(size.x,initial.y+dy),UITheme.LINE,2.)
		draw_line(Vector2(0,initial.y+dy),light+Vector2(0,dy),UITheme.MUTED,1.3)
	for j in 6:
		var p := initial+Vector2.RIGHT*step*j
		var choice: String = _choices.get(Line.ORDER[j],"")
		var tint := UITheme.MUTED if choice=="" else (UITheme.MINT if choice=="V" else UITheme.GOLD)
		draw_circle(p,9.,UITheme.INK,true,-1,true)
		draw_circle(p,8.,tint,false,3,true)
		if choice!="": draw_circle(p,4.,tint)
	if _elapsed<1. or _end<6:
		var tint := UITheme.GOLD if _end==0 or (_end<6 and _choices.get(Line.ORDER[_end])=="$") else UITheme.MINT
		draw_circle(light,17.,Color(tint,.16),true,-1,true)
		draw_circle(light,14.,tint,false,2.,true)
		draw_circle(light,5.,tint,true,-1,true)
