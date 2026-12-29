extends Control
## Interface shared between the cleared relay and Quests. Booting and payment
## are separate decisions. The receipt is shown over the actual rebuilt stop.
signal visit(zone: String)
signal play_arcade
const Line := preload("res://scripts/nightline/line.gd")
const Works := preload("res://scripts/nightline/construction.gd")
const Rack := preload("res://scripts/nightline/switchrack.gd")
const Print := preload("res://scripts/nightline/print.gd")

var _active := false
var _root: VBoxContainer
var _paper: ColorRect
var _station := -1
var _mode := ""
var _from_directory := false
var _hud: Control
var _tint := Color.WHITE


func open(i: int, hud: Control) -> void:
	_hud = hud
	_tint = hud.modulate
	_hud.modulate.a = 0.
	name = "StationOffice"
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_active = true
	GameState.lock_ui()
	_paper = Print.background(self)
	_root = Print.column(Print.frame(self,28,696),15)
	Audio.sfx("ui_open")
	if i < 0: _directory()
	else: _plan(i)


func _clear(mode: String) -> void:
	_mode = mode
	_paper.visible = mode != "receipt"
	Print.clear(_root)


func _top(title: String) -> Button:
	var line := Print.row(_root)
	Print.label(line,title,27,UITheme.GOLD,UITheme.HEAD,true)
	var back := Print.button(line,"Back",_back)
	back.name = "OfficeBack"
	back.custom_minimum_size.x = 116
	return back


func _body() -> VBoxContainer:
	var scroll := ScrollContainer.new()
	scroll.follow_focus = true
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll.size_flags_vertical = SIZE_EXPAND_FILL
	_root.add_child(scroll)
	return Print.column(scroll,13)


func _directory() -> void:
	_clear("directory")
	_from_directory = true
	var count := GameState.line_projects.size()
	var back := _top("CITY WORKS    /    %d OF 6 OPEN" % count)
	Print.label(_root,"REOPEN THE LINE",54,UITheme.PAPER,UITheme.DISPLAY,true)
	Print.label(_root,"Optional repairs improve the city for good. Debug a station yourself to pay for parts only.",25,UITheme.TEXT,UITheme.BODY,true)
	var list := _body()
	var preferred: Button
	for i in Works.PROJECTS.size():
		var id: String = Line.ORDER[i]
		var p: Dictionary = Works.PROJECTS[i]
		var done := GameState.line_projects.has(id)
		var ready := Works.block(GameState,i).is_empty()
		var tint := UITheme.MINT if done else (UITheme.GOLD if ready else UITheme.MUTED)
		var row := Print.row(Print.box(list,UITheme.GLASS,11,tint),13)
		var art := Print.image(row,Print.scene(i),Vector2(103,105))
		if not (done or ready): art.modulate = Color(.48,.66,.72)
		var text := Print.column(row,3)
		Print.label(text,"%02d   %s" % [i+1,GameData.DISTRICTS[id].name],21,tint,UITheme.HEAD,true)
		Print.label(text,p.name,26,UITheme.PAPER,UITheme.STRONG,true)
		var status := "Open" if done else ("From $%d" % p.parts if ready else "Closed")
		if ready and GameState.workbench_drafts.has(id):
			status = "Online   /   $%d" % p.parts if Works.panel(GameState,i).solved() else "In progress"
		Print.label(text,status,21,tint,UITheme.BODY,true)
		var view := Print.button(row,"Details" if done else "Plans",_plan.bind(i))
		view.name = "Project%d" % i
		view.custom_minimum_size.x = 114
		view.size_flags_vertical = SIZE_SHRINK_CENTER
		if i == _station or (preferred == null and ready): preferred = view
	if count==6:
		_coat(_root)
	else:
		Print.label(_root,"$%d on hand    /    Open all six for the Conductor’s Coat" % GameState.cash,23,UITheme.GOLD,UITheme.STRONG,true)
	Navigation.push(self,preferred if preferred else back)


func _plan(i: int, error := "") -> void:
	_station = i
	_clear("plan")
	var id: String = Line.ORDER[i]
	var p: Dictionary = Works.PROJECTS[i]
	var done := GameState.line_projects.has(id)
	var back := _top("%02d    /    %s" % [i+1,GameData.DISTRICTS[id].name.to_upper()])
	var list := _body()
	Print.image(list,Print.scene(i),Vector2(0,227))
	Print.label(list,p.name.to_upper(),48,UITheme.PAPER,UITheme.DISPLAY,true)
	Print.label(list,p.news if done else p.pitch,27,UITheme.TEXT,UITheme.BODY,true)
	var perk := Print.column(Print.box(list,UITheme.GLASS,16,UITheme.MINT),6)
	Print.label(perk,"OPEN   /   PERMANENT" if done else "PERMANENT BENEFIT",22,UITheme.MUTED,UITheme.HEAD,true)
	Print.label(perk,p.benefit,28,UITheme.MINT,UITheme.STRONG,true)
	var record: String = GameState.line_history.get(id,"")
	if not record.is_empty():
		var entry: Dictionary = Line.CHAPTERS[i]
		var row := Print.row(Print.box(list,Color("102532"),14),12)
		var story := Print.column(row,4)
		Print.label(story,entry.who,23,UITheme.GOLD,UITheme.HEAD,true)
		Print.label(story,entry.tape if record == "V" else entry.cut,23,UITheme.TEXT,UITheme.BODY,true)
		if record == "V": preload("res://scripts/nightline/listen.gd").new().mount(row,Line.TAPES[i])
	var entry_button: Button = back
	if not error.is_empty():
		Print.label(_root,error,24,UITheme.CORAL,UITheme.STRONG,true)
	var why := Works.block(GameState,i)
	if done:
		if i == 4: _cabinet(_root)
		if i == 5: Print.label(list,"Switch between Daybreak and the rainy night in Settings.",23,UITheme.MUTED,UITheme.BODY,true)
		if GameState.line_projects.size()==6: _coat(list)
		entry_button = Print.button(_root,"Visit the station",_visit,true,83)
		entry_button.name = "VisitStation"
	elif not why.is_empty():
		Print.label(_root,why,27,UITheme.GOLD,UITheme.STRONG,true)
		Print.label(_root,"Parts   $%d    /    With labour   $%d" % [p.parts,p.crew],24,UITheme.MUTED,UITheme.BODY,true)
	else:
		var memory := Works.panel(GameState,i)
		var wired := memory.solved()
		var line := Print.row(_root)
		Print.label(line,"$%d on hand" % GameState.cash,26,UITheme.PAPER,UITheme.STRONG,true)
		Print.label(line,"Save $%d by debugging" % (p.crew-p.parts) if not wired else "System online",24,UITheme.MINT,UITheme.STRONG)
		if not wired:
			var verb := "Resume repair" if GameState.workbench_drafts.has(id) else "Debug memory"
			entry_button = Print.button(_root,"%s    /    $%d parts" % [verb,p.parts],_debug_memory,true,84)
			entry_button.name = "WireBoard"
		var price: int = p.parts if wired else p.crew
		var text := ("Review parts" if wired else "Hire a crew") + "    /    $%d" % price
		if price>GameState.cash:
			text += "    /    $%d short" % (price-GameState.cash)
		var hire := Print.button(_root,text,_quote.bind(wired),wired)
		hire.name = "ReviewBill"
		hire.disabled = price>GameState.cash or (not wired and memory.ones==0)
		if wired and not hire.disabled: entry_button = hire
	if not _from_directory:
		Print.button(_root,"All stations",_directory).name = "AllStations"
	Navigation.push(self,entry_button)


func _debug_memory() -> void:
	if _mode != "plan" or not Works.block(GameState,_station).is_empty(): return
	_clear("board")
	var rack := Rack.new()
	rack.name = "Rack"
	_root.add_child(rack)
	rack.leave.connect(_back)
	rack.review.connect(_quote.bind(true))
	rack.mount(self,_station)


func _quote(wired: bool) -> void:
	var bill := Works.quote(GameState,_station,wired)
	if not bill.error.is_empty():
		_plan(_station,bill.error)
		return
	_clear("quote")
	var p: Dictionary = Works.PROJECTS[_station]
	_top("CITY WORKS    /    ORDER")
	var body := _body()
	Print.image(body,Print.scene(_station),Vector2(0,255))
	Print.label(body,p.name.to_upper(),49,UITheme.PAPER,UITheme.DISPLAY,true)
	Print.label(body,p.benefit,29,UITheme.MINT,UITheme.STRONG,true)
	var details := Print.column(Print.box(body,UITheme.GLASS,20),15)
	_amount(details,"On hand",GameState.cash)
	_amount(details,"Parts",-p.parts)
	_amount(details,"Labour",0 if wired else p.parts-p.crew)
	details.add_child(HSeparator.new())
	_amount(details,"After reopening",bill.left,true)
	Print.label(body,"The work is permanent. You’ll go straight to the station when it opens.",24,UITheme.TEXT,UITheme.BODY,true)
	var confirm := Print.button(_root,"Pay $%d and reopen" % bill.price,_buy.bind(wired,GameState.cash),true,86)
	confirm.name = "PayBill"
	var no := Print.button(_root,"Keep the cash",_back)
	no.name = "CancelBill"
	Navigation.push(self,no)


func _amount(parent: Control, heading: String, value: int, bold := false) -> void:
	var row := Print.row(parent)
	var tint := UITheme.GOLD if bold else UITheme.PAPER
	Print.label(row,heading,27,tint,UITheme.STRONG,true)
	Print.label(row,("-" if value<0 else "")+"$%d" % absi(value),29,tint,UITheme.HEAD)


func _buy(wired: bool, quoted_cash: int) -> void:
	if _mode != "quote": return
	var error := Works.settle(GameState,_station,wired,quoted_cash)
	if not error.is_empty():
		_plan(_station,error)
		return
	_clear("receipt")
	visit.emit(Line.ORDER[_station])
	Audio.sfx("collar")
	var p: Dictionary = Works.PROJECTS[_station]
	Print.space(_root,true)
	var sheet := Print.column(Print.box(_root,UITheme.INK,21,UITheme.MINT),12)
	Print.label(sheet,"NOW OPEN    /    %d OF 6" % GameState.line_projects.size(),24,UITheme.MINT,UITheme.HEAD)
	Print.label(sheet,p.name.to_upper(),44,UITheme.PAPER,UITheme.DISPLAY,true)
	Print.label(sheet,p.news,25,UITheme.TEXT,UITheme.BODY,true)
	Print.label(sheet,p.benefit,25,UITheme.MINT,UITheme.STRONG,true)
	if _station == 4: _cabinet(sheet)
	if GameState.line_projects.size()==6: _coat(sheet)
	var row := Print.row(sheet)
	var more := Print.button(row,"All stations",_directory)
	more.size_flags_horizontal = SIZE_EXPAND_FILL
	more.name = "AllStations"
	var leave := Print.button(row,"Look around",_close,true,84)
	leave.name = "ExploreStation"
	leave.size_flags_horizontal = SIZE_EXPAND_FILL
	Navigation.horizontal(row)
	Navigation.push(self,leave)


func _cabinet(parent: Control) -> void:
	var play := Print.button(parent,"Play One Credit" if GameState.arcade_draft.is_empty() else "Resume One Credit",_play)
	play.name = "Cabinet"
	Print.paint(play,UITheme.MINT)


func _play() -> void:
	if not _active: return
	_close()
	play_arcade.emit()


func _coat(parent: Control) -> void:
	var worn: bool = GameState.equipped.get("outfit") == Works.COAT
	var coat := Print.button(parent,"Conductor’s Coat   /   Wearing" if worn else "Wear the Conductor’s Coat",_equip_coat)
	coat.name = "Coat"
	coat.disabled = worn


func _equip_coat() -> void:
	if GameState.equip_cosmetic(Works.COAT):
		var btn: Button = _root.find_child("Coat",true,false)
		btn.text = "Conductor’s Coat   /   Wearing"
		btn.disabled = true
		Audio.sfx("link")


func _visit() -> void:
	if not _active: return
	visit.emit(Line.ORDER[_station])
	_close()


func _back() -> void:
	match _mode:
		"board":
			if GameState.workbench_drafts.has(Line.ORDER[_station]): GameState.save_game()
			_plan(_station)
		"quote": _plan(_station)
		"plan":
			if _from_directory: _directory()
			else: _close()
		_: _close()


func _input(event: InputEvent) -> void:
	if _active and event.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled()
		_back()


func _close() -> void:
	if not _active: return
	_active = false
	_hud.modulate = _tint
	hide()
	GameState.unlock_ui()
	queue_free()


func _exit_tree() -> void:
	if _active and is_instance_valid(GameState):
		if is_instance_valid(_hud): _hud.modulate = _tint
		GameState.unlock_ui()
