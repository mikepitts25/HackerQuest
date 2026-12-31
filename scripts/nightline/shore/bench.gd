extends VBoxContainer
## One instrument at a time. Practice works on a local copy. A real repair
## edits the saved draft, then requires a separate handoff to advance.
signal ready_to_report
signal practice_done
const Print := preload("res://scripts/nightline/print.gd")
const Mail := preload("res://scripts/nightline/shore/mail.gd")
const Hands := Mail.Hands
const Book := Mail.Book
const Board := preload("res://scripts/nightline/shore/board.gd")
const DONE := [
	"Both trams are full. No group had to split.",
	"Four shadows take a bow.",
	"Both ranges match. The probe found a wheel.",
	"Both late charges are marked.",
	"Three strips lock into one picture.",
	"The last buoy’s light reaches the dock.",
	"The bag is empty. One postcard left to read.",
	"All five reading lamps are open."
]
var _zone: String
var _city: Node
var _lead: int
var _draft: Array
var _panel: Board
var _report: Label
var _tip: Label
var _action: Button
var _hint: Button
var _keys: Array[Button] = []
var _flash: Tween


func mount(city: Node, zone: String, lead: int) -> Button:
	name = "StreetBench"
	_zone = zone
	_city = city
	_lead = lead
	_draft = Hands.fresh(zone,lead) if lead>1 else GameState.shore[zone].draft
	size_flags_horizontal = SIZE_EXPAND_FILL
	add_theme_constant_override("separation",16)
	var head := Print.row(self)
	var index := Book.CASES.find(zone)
	Print.label(head,Book.WORK[index],44,UITheme.PAPER,UITheme.DISPLAY,true)
	var stamp := Print.image(head,Print.stamp(index),Vector2(80,80))
	stamp.size_flags_vertical = SIZE_SHRINK_CENTER
	Print.label(self,Hands.brief(zone,lead),28,UITheme.TEXT,UITheme.BODY,true)
	_panel = Board.new()
	_panel.set_up(zone,lead)
	add_child(_panel)
	_report = Print.label(self,"",26,UITheme.MINT,UITheme.STRONG,true)
	_report.name = "Readout"
	_report.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_report.custom_minimum_size.y = 62
	var controls := Hands.controls(zone)
	var row: HBoxContainer
	for i in controls.size():
		if i==0 or (zone=="home" and i==3): row = Print.row(self,9)
		var key := Print.button(row,controls[i],_edit.bind(i),false,92)
		key.name = "Adjust%d"%i
		key.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		key.size_flags_horizontal = SIZE_EXPAND_FILL
		key.add_theme_font_size_override("font_size",25)
		_keys.append(key)
		if i==controls.size()-1 or (zone=="home" and i==2): Navigation.horizontal(row)
	var settings := Print.row(self)
	var reset := Print.button(settings,"Reset",_edit.bind(-1))
	reset.name = "ResetDraft"
	reset.size_flags_horizontal = SIZE_EXPAND_FILL
	_hint = Print.button(settings,"Hint",_help)
	_hint.name = "ReadClue"
	_hint.size_flags_horizontal = SIZE_EXPAND_FILL
	Navigation.horizontal(settings)
	_tip = Print.label(self,"",25,UITheme.GOLD,UITheme.STRONG,true)
	_tip.name = "Clue"
	_tip.hide()
	_action = Print.button(self,"Finish practice" if _lead>1 else "Read the finding",_complete,true,92)
	_action.name = "ReadFinding"
	_refresh()
	return _keys[0]


func _help() -> void:
	_tip.visible = not _tip.visible
	_refresh_tip()


func _refresh_tip() -> void:
	var complete := Hands.solved(_zone,_draft,_lead)
	if complete:
		_tip.hide()
		_hint.text = "Solved"
	else:
		_hint.text = "Hide hint" if _tip.visible else "Hint"
		if _tip.visible: _tip.text = Hands.clue(_zone,_draft,_lead)
	_hint.disabled = complete
	Navigation.horizontal(_hint.get_parent())


func _edit(i: int) -> void:
	if not is_visible_in_tree() or _city.current_district_id!=_zone: return
	var old := _draft
	if _lead>1:
		_draft = Hands.turn(_zone,old,_lead,i)
	else:
		Mail.edit(GameState,_city.current_district_id,_zone,i)
		_draft = GameState.shore[_zone].draft
	_refresh()
	if i==-1: return
	if _draft==old and not Hands.solved(_zone,_draft,_lead):
		var error := "Edge of the glass. Try a different direction."
		if _zone=="drowned_quarter": error = "No passage there. Try a clear square."
		if _zone=="home": error = "Look at the stamp for "+Hands.RECIPIENTS[Hands.PAIRS[_lead][_draft.size()]]+" and try again."
		_report.text = error
		_report.add_theme_color_override("font_color",UITheme.CORAL)
		return
	if _draft==old: return
	if Hands.solved(_zone,_draft,_lead): Audio.sfx("link")
	if GameState.reduced_motion: return
	if _flash: _flash.kill()
	_panel.modulate = Color(.83,.94,1.)
	_flash = create_tween().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	_flash.tween_property(_panel,"modulate",Color.WHITE,.14)


func _refresh() -> void:
	var won := Hands.solved(_zone,_draft,_lead)
	_panel.show_draft(_draft)
	_report.text = DONE[Book.CASES.find(_zone)] if won else Hands.report(_zone,_draft,_lead)
	_report.add_theme_color_override("font_color",UITheme.GREEN if won else UITheme.MINT)
	var controls := Hands.controls(_zone)
	for i in _keys.size():
		var key := _keys[i]
		var marked := Hands.tagged(_zone,_draft,i)
		Print.select(key,marked,Book.ink(_zone))
		var detail := ""
		if _zone=="corp_row":
			var row := Hands.bill(i,_lead)
			detail = ". Ended %d, charged %d" % [row[0],row[1]]
		elif _zone=="darknet" and not marked: detail = ". Misaligned"
		elif _zone=="home": detail = ". "+Hands.RECIPIENTS[i]
		key.accessibility_name = controls[i]+detail+(". Selected" if marked else "")+". "+_report.text
	_action.disabled = not won
	_action.visible = won
	_refresh_tip()


func _complete() -> void:
	if not is_visible_in_tree() or not Hands.solved(_zone,_draft,_lead): return
	if _lead>1: practice_done.emit()
	else: ready_to_report.emit()
