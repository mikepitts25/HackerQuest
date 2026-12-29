extends PanelContainer
## Side-by-side slots always line up, including the slot number a command
## addresses. The little scope is a rendering of the current buffer.
const Print := preload("res://scripts/nightline/print.gd")
const Patch := preload("res://scripts/nightline/patch_program.gd")
const BASE := Color("081d28")
var _targets: Array[Label] = []
var _values: Array[Label] = []
var _scope: Control
var _result: Label
var _chain: Label
var _count: Label
var _word := ""
var _tint := UITheme.MINT
var _pulse: Tween


func build(patch: Patch) -> void:
	name = "Buffer"
	var skin := UITheme.surface(11, UITheme.LINE)
	skin.shadow_size = 0
	skin.set_content_margin_all(2)
	add_theme_stylebox_override("panel",skin)
	var rows := Print.column(self,1)
	var bar := _bar(rows,UITheme.GLASS,51)
	Print.label(bar,">_",26,UITheme.MINT,UITheme.mono_font())
	Print.label(bar,patch.file.file,25,UITheme.TEXT,UITheme.mono_font())
	_scope = Control.new()
	_scope.mouse_filter = MOUSE_FILTER_IGNORE
	_scope.size_flags_horizontal = SIZE_EXPAND_FILL
	bar.add_child(_scope)
	_scope.draw.connect(_trace)
	_result = Print.label(bar,"",22,UITheme.MINT,UITheme.HEAD)
	var bank := _bar(rows,BASE,136)
	var col := Print.column(bank,0)
	col.custom_minimum_size.x = 112
	col.size_flags_horizontal = SIZE_SHRINK_BEGIN
	for nameplate: String in ["SLOT","TARGET","BUFFER"]:
		var title := Print.label(col,nameplate,21 if nameplate=="SLOT" else 24,
			UITheme.PAPER if nameplate=="BUFFER" else UITheme.MUTED,UITheme.HEAD)
		title.custom_minimum_size.y = 31 if nameplate=="SLOT" else (46 if nameplate=="TARGET" else 55)
	for i in patch.source.length():
		var pair := Print.column(bank,0)
		var pin := Print.label(pair,str(i+1),22,UITheme.MUTED,UITheme.mono_font())
		var target := Print.label(pair,"",33,UITheme.PAPER,UITheme.mono_font())
		var value := Print.label(pair,"",37,UITheme.MINT,UITheme.mono_font())
		_targets.append(target)
		_values.append(value)
		for l in [pin,target,value]: l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		pin.custom_minimum_size.y = 31
		target.custom_minimum_size.y = 46
		value.custom_minimum_size.y = 55
	var tail := _bar(rows,UITheme.GLASS,49)
	Print.label(tail,"STACK",22,UITheme.MUTED,UITheme.HEAD).custom_minimum_size.x = 112
	_chain = Print.label(tail,"",25,UITheme.PAPER,UITheme.mono_font())
	Print.space(tail)
	_count = Print.label(tail,"",23,UITheme.TEXT,UITheme.STRONG)


func _bar(parent: Control, fill: Color, h: int) -> HBoxContainer:
	var panel := Print.box(parent,fill,0)
	panel.custom_minimum_size.y = h
	var skin := panel.get_theme_stylebox("panel") as StyleBoxFlat
	skin.set_border_width_all(0)
	skin.set_corner_radius_all(2)
	skin.content_margin_left = 16
	skin.content_margin_right = 16
	return Print.row(panel,9)


func refresh(patch: Patch, failed: bool, reduced: bool, preview := false) -> void:
	var goal := patch.goal()
	var chain := PackedStringArray()
	for i in patch.steps: chain.append(Patch.KEYS[i])
	_chain.text = " > ".join(chain) if not chain.is_empty() else "_"
	_count.text = "%d / %d" % [patch.steps.size(),patch.limit]
	_count.add_theme_color_override("font_color", UITheme.CORAL if patch.steps.size()>patch.limit else UITheme.TEXT)
	var hit := 0
	var last := _word
	_word = patch.output
	_tint = UITheme.GOLD if preview else (UITheme.CORAL if failed else UITheme.MINT)
	if _pulse and _pulse.is_valid(): _pulse.kill()
	for i in _values.size():
		var tag := _targets[i]
		var bit := _values[i]
		var aligned := goal[i] == _word[i]
		hit += int(aligned)
		tag.text = goal[i]
		tag.accessibility_name = "Target slot %d, %s" % [i+1,goal[i]]
		bit.text = _word[i]
		bit.accessibility_name = "Slot %d, %s, %s" % [i+1,_word[i],"match" if aligned else "mismatch"]
		var ink := UITheme.MINT if aligned else (UITheme.CORAL if failed else (UITheme.GOLD if preview else UITheme.PAPER))
		bit.add_theme_color_override("font_color",ink)
		var style := UITheme.surface(5,Color("104443") if aligned else (Color("49282b") if failed else Color("153441")))
		style.shadow_size = 0
		style.set_content_margin_all(0)
		style.set_border_width_all(0)
		style.border_width_bottom = 5 if aligned else 1
		style.border_color = ink if aligned or failed else UITheme.LINE
		bit.add_theme_stylebox_override("normal",style)
		bit.modulate.a = 1.
		if not reduced and not last.is_empty() and last[i] != _word[i]:
			if not _pulse or not _pulse.is_valid(): _pulse = create_tween().set_parallel(true)
			bit.modulate.a = .55
			_pulse.tween_property(bit,"modulate:a",1.,.14).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	_result.text = "PATCH OK" if patch.passed else ("REJECTED" if failed else "%d / %d MATCH" % [hit,goal.length()])
	if preview: _result.text = "PREVIEW"
	_result.add_theme_color_override("font_color",_tint)
	_scope.queue_redraw()


func _trace() -> void:
	if _word.is_empty() or _scope.size.x < 32: return
	var dx := (_scope.size.x-18.) / (_word.length()*6)
	var y := _scope.size.y*.5
	var last := Vector2(9,y+8)
	for h: float in [y-10,y+10]:
		_scope.draw_dashed_line(Vector2(8,h),Vector2(_scope.size.x-8,h),UITheme.LINE,1.,4.)
	for i in _word.length():
		var byte := _word.unicode_at(i)
		for j in 6:
			var end := Vector2(9+(i*6+j+1)*dx, y+(-8 if byte & (1 << (5-j)) else 8))
			var elbow := Vector2(last.x,end.y)
			_scope.draw_line(last,elbow,_tint,2.)
			_scope.draw_line(elbow,end,_tint,2.)
			last = end
