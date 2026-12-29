extends Control
## A last look at the room before deciding whether to end the shift. The
## forecast and the actual day transition share GameState.overnight().
const Print := preload("res://scripts/nightline/print.gd")
var _hud: Control
var _up := false
var _day := 0
var _tint := Color.WHITE


func open(hud: Control) -> void:
	_hud = hud
	_tint = hud.modulate
	_hud.modulate.a = 0.
	name = "Nightstand"
	theme = UITheme.theme()
	set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	Print.background(self, Color(UITheme.INK,.18))
	GameState.lock_ui()
	_up = true
	_day = GameState.day
	var plan := GameState.overnight()
	var col := Print.column(Print.frame(self,26,743),12)
	var head := Print.row(Print.box(col,Color(UITheme.INK,.97),14,UITheme.GOLD))
	Print.label(head,GameState.apartment_name().to_upper(),26,UITheme.PAPER,UITheme.HEAD)
	Print.space(head)
	Print.label(head,"DAY  %d" % _day,26,UITheme.MINT,UITheme.HEAD)
	Print.space(col,true)
	var sheet := Print.column(Print.box(col,Color(UITheme.WELL,.988),22,UITheme.VIOLET),14)
	Print.label(sheet,"END YOUR SHIFT?",45,UITheme.PAPER,UITheme.DISPLAY)
	var row := Print.row(sheet,8)
	_change(row,"ENERGY",GameState.energy,plan.energy)
	if GameState.has_computer: _change(row,"CPU",GameState.cpu,plan.cpu)
	_change(row,"HEAT",GameState.heat,plan.heat)
	if plan.income+plan.bonus>0 or plan.rep>0:
		var income := "Income    +$%d" % plan.income
		if plan.rep>0: income += "     Style   +%d REP" % plan.rep
		if plan.bonus>0: income += "     New rank   +$%d" % plan.bonus
		Print.label(sheet,income,24,UITheme.MINT,UITheme.STRONG,true)
	elif not plan.active:
		Print.label(sheet,"Work a shift to earn overnight income and style rewards.",23,UITheme.MUTED,UITheme.BODY,true)
	var reset := "Sites and daily offers reset. Accepted jobs and station patches stay saved."
	var warnings: Array[String] = []
	if GameState.wired_cpu>0: warnings.append("Temporary CPU expires.")
	for id in GameData.TARGETS:
		if not GameState.line_drafts.get(id,[]).is_empty():
			warnings.append("Unsent desk patches will be cleared.")
			break
	if GameState.cafe_rig_rented and not GameState.cafe_riot_beaten:
		warnings.append("The café rental ends. Echoes reset.")
	Print.label(sheet,reset,24,UITheme.TEXT,UITheme.BODY,true)
	if not warnings.is_empty(): Print.label(sheet," ".join(warnings),24,UITheme.CORAL,UITheme.STRONG,true)
	var paper := Print.column(Print.box(sheet,UITheme.GLASS,14,UITheme.GOLD),5)
	Print.label(paper,"TOMORROW    /    "+str(plan.news.name).to_upper(),22,UITheme.GOLD,UITheme.HEAD)
	Print.label(paper,str(plan.news.desc).replace(" today.","."),26,UITheme.PAPER,UITheme.BODY,true)
	var buttons := Print.row(sheet,13)
	var stay := Print.button(buttons,"Stay up",_finish.bind(false),false,86)
	stay.name = "Stay"
	stay.size_flags_horizontal = SIZE_EXPAND_FILL
	var rest := Print.button(buttons,"Sleep until Day %d" % plan.day,_finish.bind(true),true,86)
	rest.name = "NextDay"
	rest.size_flags_horizontal = SIZE_EXPAND_FILL
	rest.size_flags_stretch_ratio = 1.7
	Navigation.horizontal(buttons)
	Navigation.push(self,stay)
	Audio.sfx("ui_open")


func _change(row: HBoxContainer, label: String, old: int, future: int) -> void:
	var panel := Print.box(row,UITheme.GLASS,10)
	panel.size_flags_horizontal = SIZE_EXPAND_FILL
	var cell := Print.column(panel,0)
	Print.label(cell,label,21,UITheme.MUTED,UITheme.HEAD)
	Print.label(cell,"%d  →  %d" % [old,future],30,UITheme.MINT if future!=old else UITheme.TEXT,UITheme.HEAD)


func _unhandled_input(event: InputEvent) -> void:
	if _up and event.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled()
		_finish(false)


func _finish(rest: bool) -> void:
	if not _up: return
	hide()
	_restore()
	if rest and _day==GameState.day and not GameState.is_ui_locked():
		GameState.sleep()
	queue_free()


func _restore() -> void:
	if not _up: return
	_up = false
	if is_instance_valid(_hud): _hud.modulate = _tint
	if is_instance_valid(GameState): GameState.unlock_ui()


func _exit_tree() -> void:
	_restore()
