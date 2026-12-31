extends VBoxContainer
## Route board. Use ordinary release buttons inside the parent ScrollContainer,
## so swiping from a destination will not buy a trip or start a confrontation.
signal travel_requested(district_id: String)
signal local_requested
const Art := preload("res://scripts/ui/signal_art.gd")
const Line := preload("res://scripts/nightline/line.gd")
const Print := preload("res://scripts/nightline/print.gd")

var current_district := ""


func is_tracked_destination(id: String) -> bool:
	for job in GameState.active_jobs:
		if job.get("uid", "") == GameState.tracked_job and job.get("district", "") == id:
			return true
	return false


func rebuild(here: String, has_local := false, branches := false) -> void:
	current_district = here
	Print.clear(self)
	add_theme_constant_override("separation",7)
	var day: Dictionary = GameState.daily_modifier()
	var header := Print.row(Print.box(self, UITheme.GLASS, 12, UITheme.GOLD))
	var details := Print.column(header, 3)
	Print.label(details,"DAY %d    /    %s" % [GameState.day,str(day.name).to_upper()],23,UITheme.GOLD,UITheme.HEAD,true)
	Print.label(details,day.desc,21,UITheme.TEXT,UITheme.BODY,true)
	if has_local:
		var button := Print.button(header,"Local map",_local)
		button.name = "LocalMap"
		Print.paint(button, UITheme.MINT)
		Art.button(button, "pin", 27, UITheme.INK, 6)
		button.custom_minimum_size.x = 158
	_station("home",-1)
	for i in 6:
		_station(Line.ORDER[i],i)
	if branches:
		Print.label(self,"OFF THE LINE",21,UITheme.GOLD,UITheme.HEAD)
		_branch("low_tide","Techno club   /   Rook")
		_branch("kite_pier","Roof garden   /   Sena")


func _branch(zone: String, caption: String) -> void:
	var here := zone==current_district
	var card := Print.row(Print.box(self,UITheme.LIVE if here else UITheme.WELL,8),14)
	var scene := Print.image(card,Print.district(zone),Vector2(154,94))
	Art.brackets(scene,UITheme.MINT if here else UITheme.GOLD,4.)
	var info := Print.column(card,2)
	info.alignment = BoxContainer.ALIGNMENT_CENTER
	Print.label(info,GameData.district_name(zone),27,UITheme.PAPER,UITheme.STRONG,true)
	Print.label(info,caption,21,UITheme.MUTED,UITheme.BODY,true)
	var btn := Print.button(card,"Here" if here else "Travel",_travel.bind(zone))
	btn.name = "Visit_"+zone
	btn.accessibility_name = btn.text+" · "+GameData.district_name(zone)
	btn.custom_minimum_size.x = 123
	btn.disabled = here
	btn.add_theme_color_override("font_disabled_color",UITheme.MINT)


func _station(zone: String, i: int) -> void:
	var local := zone == current_district
	var available := GameState.district_unlocked(zone)
	var tracked := is_tracked_destination(zone)
	var next := Line.next_stop(GameState) == i
	var stop := Print.row(self, 9)
	var marker := Control.new()
	marker.custom_minimum_size.x = 55
	marker.mouse_filter = MOUSE_FILTER_IGNORE
	stop.add_child(marker)
	var onward := i+1 < Line.ORDER.size() and GameState.district_unlocked(Line.ORDER[i+1])
	marker.draw.connect(_marker.bind(marker,i,local,available,next,onward))
	var ticket := Print.box(stop, UITheme.LIVE if local else UITheme.WELL, 8)
	ticket.size_flags_horizontal = SIZE_EXPAND_FILL
	var row := Print.row(ticket, 12)
	var view := Print.scene(i) if i >= 0 else Print.tile(Print.Platform, GameState.platform_stage(), 2)
	var scene := Print.image(row,view,Vector2(108,76))
	if not available: scene.modulate = Color(.55,.65,.82)
	if local: Art.brackets(scene,UITheme.MINT,4.)
	var info := Print.column(row,0)
	var district: Dictionary = GameData.DISTRICTS[zone]
	Print.label(info,district.name,26,UITheme.TEXT if available else UITheme.MUTED,UITheme.STRONG,true)
	var note := "Home  /  "+GameState.apartment_name()
	if i >= 0:
		var record: String = GameState.line_history.get(zone,"")
		if record != "":
			note = "Voice saved" if record == "V" else "Fare collected"
		elif next:
			note = "Incoming call" if Line.block(GameState,i).is_empty() else "Signal on hold"
		else:
			note = Line.CHAPTERS[i].name
	if not available:
		note = "%d REP needed" % GameData.STATUS_RANKS[district.status_req].rep
	elif tracked:
		note = "Tracked work"
	var guard := GameData.transit_guard(current_district,zone)
	var conflict := available and guard!="" and not GameState.crew_boss_defeated(guard)
	if conflict:
		note = "%s guards the exit" % GameData.ENEMIES[guard].name
	Print.label(info,note,21,UITheme.CORAL if conflict else (UITheme.GOLD if tracked or next else UITheme.MUTED),UITheme.BODY,true)
	var caption := "Here" if local else ("Locked" if not available else ("Face crew" if conflict else "Travel"))
	var btn := Print.button(row,caption,_travel.bind(zone),next and available and not local and not conflict,70)
	btn.custom_minimum_size.x = 123
	btn.add_theme_font_size_override("font_size",21)
	btn.disabled = not available or local
	btn.accessibility_name = caption + " · " + district.name + ". " + note
	if conflict: Print.ink(btn, UITheme.CORAL.lightened(.18))
	if local: btn.add_theme_color_override("font_disabled_color", UITheme.MINT)


func _marker(view: Control, i: int, local: bool, available: bool, next: bool, onward: bool) -> void:
	var point := (view.size*.5).round()
	var color := UITheme.MINT if local else (UITheme.GOLD if next else UITheme.MUTED)
	var track := UITheme.MINT if available else UITheme.LINE
	if i > -1:
		view.draw_line(Vector2(point.x, -4.), point, track, 4.)
	if i < Line.ORDER.size()-1:
		view.draw_line(point, Vector2(point.x,view.size.y+4.), UITheme.MINT if onward else UITheme.LINE, 4.)
	if local or next: view.draw_circle(point,27.,Color(color,.20),true,-1.,true)
	view.draw_circle(point,21.,color if local else UITheme.INK,true,-1.,true)
	view.draw_circle(point,21.,color if available or next else UITheme.LINE,false,3.,true)
	var caption := "H" if i < 0 else "%02d" % [i+1]
	view.draw_string(UITheme.HEAD,Vector2(0,point.y+8),caption,HORIZONTAL_ALIGNMENT_CENTER,view.size.x,24,UITheme.INK if local else color)


func _local() -> void:
	local_requested.emit()


func _travel(id: String) -> void:
	if id != current_district and GameState.district_unlocked(id):
		travel_requested.emit(id)
