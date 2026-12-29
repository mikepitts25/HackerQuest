extends RefCounted
## Editable clips and paired orders. The state service owns the draft and
## only pays for an explicit, successful test.
const Print := preload("res://scripts/nightline/print.gd")
const Tasks := preload("res://scripts/nightline/job_tasks.gd")


# Keep the entire name, position and value on the real button. Bars below
# the text are just visual aids for the two endpoints or the size of a load.
class Piece extends Button:
	var data: Dictionary
	var index: int
	var selected: bool


	func setup(p: Dictionary, i: int, on_press: Callable) -> void:
		data = p
		index = i
		var place: int = p.tray.find(i)
		selected = place>=0
		name = "Pick%d" % i
		text = p.labels[i]
		accessibility_name = text+". "+("In slot %d. Remove." % (place+1) if selected else "Add.")
		size_flags_horizontal = SIZE_EXPAND_FILL
		custom_minimum_size = Vector2(90,102)
		focus_mode = FOCUS_ALL
		autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		add_theme_font_size_override("font_size",24)
		disabled = not selected and p.tray.size()==p.answer.size()
		for state: String in ["normal","hover","pressed","disabled"]:
			var fill := Color("12504f") if selected else Color("193946")
			if state=="pressed": fill = Color("13636a")
			if state=="hover": fill = fill.lightened(.08)
			if state=="disabled": fill = Color("112935")
			var style := UITheme.surface(8,fill)
			style.shadow_size = 0
			style.set_border_width_all(2)
			style.border_color = UITheme.MINT if selected else UITheme.LINE
			style.set_content_margin_all(8)
			style.content_margin_bottom = 42
			add_theme_stylebox_override(state,style)
		pressed.connect(Print._click)
		pressed.connect(on_press)


	func _draw() -> void:
		var tint := UITheme.MINT if selected else (UITheme.LINE if disabled else UITheme.GOLD)
		var y := size.y-25.
		var w := size.x-34.
		if data.kind=="pack":
			var count := clampi(int(data.values[index]),1,20)
			var width := minf(24.,w/float(count))
			for j in count:
				draw_rect(Rect2(17+j*width,y-8,width-3,16),tint)
		else:
			var edge: Array = data.edges[index]
			for j in 40:
				var pos := j if j<20 else 39-j
				var stamp := absi(hash(edge[0 if j<20 else 1]))
				var h := 2.+float((stamp >> (pos%19))%13)
				draw_rect(Rect2(17+j*w/40.,y-h,3,2*h),tint)
		if selected:
			draw_rect(Rect2(size.x-56,y-15,44,30),UITheme.INK)
			draw_string(UITheme.HEAD,Vector2(size.x-47,y+8),"#%d" % (data.tray.find(index)+1),HORIZONTAL_ALIGNMENT_LEFT,-1,22,UITheme.MINT)


static func draw(rows: VBoxContainer, job: Dictionary, edit: Callable, verify: Callable, hint: Callable) -> void:
	var p: Dictionary = job.puzzle
	var tape: bool = p.kind=="splice"
	var rev := int(p.revision)
	var step := int(job.step)
	var panel := Print.column(Print.box(rows,UITheme.GLASS,14,UITheme.MINT),6)
	Print.label(panel,p.rule,26,UITheme.PAPER,UITheme.STRONG,true)
	var line := Print.row(panel,7)
	var full: bool = p.tray.size()==p.answer.size()
	var caption := "Tap a clip to add it. Tap again to remove." if tape else "Tap two items to pack them. Tap again to remove."
	var ink := UITheme.MUTED
	if full: caption = "Test the tape or tap a clip to take it out." if tape else "Check the order or tap an item to take it out."
	if p.feedback:
		caption = p.feedback
		ink = UITheme.GOLD if caption.begins_with("Clue") else UITheme.CORAL
	var note := Print.label(line,caption,22,ink,UITheme.BODY,true)
	note.name = "TrayFeedback"
	note.custom_minimum_size.y = 56
	var total := Tasks.total(p)
	Print.label(line,"%d / %d %s" % [total,p.goal,p.unit],26,UITheme.MINT if total==p.goal else UITheme.GOLD,UITheme.HEAD)
	if p.has("captions"):
		var script_lines: Array[String] = []
		for pick in p.tray: script_lines.append(p.captions[int(pick)])
		var text := "The words you recover will appear here." if script_lines.is_empty() else "“"+" ".join(script_lines)+"”"
		var transcript := Print.label(panel,text,23,UITheme.MUTED if script_lines.is_empty() else UITheme.MINT,UITheme.BODY,true)
		transcript.custom_minimum_size.y = 62
		transcript.name = "Transcript"
	_slots(rows,p,tape)
	var row: HBoxContainer
	for i in p.labels.size():
		if i%2==0: row = Print.row(rows,10)
		var button := Piece.new()
		button.setup(p,i,edit.bind(job.uid,step,rev,i))
		row.add_child(button)
		if i%2==1: Navigation.horizontal(row)
	var actions := Print.row(rows,10)
	var undo := Print.button(actions,"Undo",edit.bind(job.uid,step,rev,-1))
	undo.name = "UndoPick"
	undo.custom_minimum_size.x = 128
	undo.disabled = p.tray.is_empty()
	var left := int(p.clues)-int(p.hints_used)
	if p.clues>0:
		var clue := Print.button(actions,"Clue (%d)" % left,hint.bind(job.uid,step,rev))
		clue.name = "TrayClue"
		clue.disabled = left<=0 or p.feedback.begins_with("Clue") or Tasks.clue(p)==""
	var test := Print.button(actions,"Test tape" if tape else "Check order",verify.bind(job.uid,step,rev),true,86)
	test.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	test.name = "TestOrder"
	test.disabled = not full
	Navigation.horizontal(actions)


static func _slots(rows: VBoxContainer, p: Dictionary, tape: bool) -> void:
	var strip := Print.row(Print.box(rows,Color("071923"),6),7)
	strip.name = "WorkStrip"
	for i in p.answer.size():
		var on: bool = i<p.tray.size()
		var tint := UITheme.MINT if on else UITheme.MUTED
		var label := "%02d" % (i+1)
		if on:
			var pick := int(p.tray[i])
			if tape:
				label = "%s\n↓  %d s\n%s" % [p.edges[pick][0],p.values[pick],p.edges[pick][1]]
			else: label = "%s\n%d %s" % [p.types[pick],p.values[pick],p.unit]
		var cell := Print.box(strip,Color("183f46") if on else UITheme.GLASS,7)
		cell.custom_minimum_size.y = 98. if tape else 76.
		cell.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		var l := Print.label(cell,label,21,tint,UITheme.STRONG,true)
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
