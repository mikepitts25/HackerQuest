extends VBoxContainer
## Ticket and stovetop. Selection is a free local preview until the operator
## presses Serve. A bad order keeps all the chosen ingredients and the tip.
signal cooked(ingredients: Array)
const Kitchen := preload("res://scripts/nightline/tide/kitchen.gd")
const Bowl := preload("res://scripts/nightline/tide/bowl.gd")
const Print := preload("res://scripts/nightline/print.gd")
const ROWS := ["Broth","Topping","Finish"]
var _order: Array
var _choices := [-1,-1,-1]
var _tray: Bowl
var _labels: Array[Label] = []
var _keys: Array[Button] = []
var _message: Label
var _serve: Button


func mount(ticket: Array, first: bool) -> Button:
	name = "Ticket"
	add_theme_constant_override("separation",13)
	_order = ticket
	Print.label(self,ticket[0],42,UITheme.PAPER,UITheme.DISPLAY,true)
	Print.label(self,"“"+ticket[1]+"”",28,UITheme.TEXT,UITheme.BODY,true)
	var table := Print.row(Print.box(self,UITheme.WELL,14,UITheme.GOLD),14)
	_tray = Bowl.new()
	_tray.custom_minimum_size = Vector2(280,268)
	_tray.mouse_filter = Control.MOUSE_FILTER_IGNORE
	table.add_child(_tray)
	_tray.picks = _choices
	var details := Print.column(table,9)
	details.alignment = ALIGNMENT_CENTER
	for i in 3:
		Print.label(details,ROWS[i].to_upper(),20,UITheme.MUTED,UITheme.HEAD)
		_labels.append(Print.label(details,"",25,UITheme.TEXT,UITheme.STRONG,true))
	for i in 3:
		var strip := Print.row(self,10)
		for j in 3:
			var title: String = Kitchen.INGREDIENTS[i][j]
			var key := Print.button(strip,title,_select.bind(i,j),false,84)
			key.name = "Add%d%d" % [i,j]
			key.size_flags_horizontal = SIZE_EXPAND_FILL
			_keys.append(key)
		Navigation.horizontal(strip)
	_message = Print.label(self,"Pick one ingredient from each row. Change your mind as often as you like.",24,UITheme.MUTED,UITheme.STRONG,true)
	_message.name = "OrderNote"
	_message.custom_minimum_size.y = 62
	var tools := Print.row(self)
	var hint := Print.button(tools,"Hint",_hint,false,86)
	hint.name = "OrderHint"
	hint.custom_minimum_size.x = 158
	_serve = Print.button(tools,"Check recipe" if first else "Serve",_check,true,86)
	_serve.name = "Serve"
	_serve.size_flags_horizontal = SIZE_EXPAND_FILL
	Navigation.horizontal(tools)
	_draw_keys()
	return _keys[0]


func _draw_keys() -> void:
	for i in 3:
		var pick: int = _choices[i]
		var label := _labels[i]
		label.text = Kitchen.INGREDIENTS[i][pick] if pick>=0 else "Choose "+ROWS[i].to_lower()
		label.add_theme_color_override("font_color",UITheme.MINT if pick>=0 else UITheme.TEXT)
		for j in 3:
			var b := _keys[3*i+j]
			Print.select(b,pick==j,UITheme.MINT)
			b.accessibility_name = ROWS[i]+", "+b.text+(", selected" if pick==j else "")
	_tray.queue_redraw()
	_serve.disabled = -1 in _choices


func _select(row: int, column: int) -> void:
	_choices[row] = column
	_draw_keys()
	if _serve.disabled:
		_note("Choose your "+ROWS[_choices.find(-1)].to_lower()+" next.",UITheme.MUTED)
	else:
		_note("Taste check. Does your bowl match the order?",UITheme.TEXT)


func _note(text: String, ink: Color) -> void:
	_message.text = text
	_message.add_theme_color_override("font_color",ink)


func _hint() -> void:
	_note(_order[3],UITheme.GOLD)


func _check() -> void:
	for i in 3:
		if _choices[i]!=_order[2][i]:
			Audio.sfx("hack_fail")
			_note("Try a different "+ROWS[i].to_lower()+". Your other choices are still here.",UITheme.CORAL)
			return
	cooked.emit(_choices.duplicate())
