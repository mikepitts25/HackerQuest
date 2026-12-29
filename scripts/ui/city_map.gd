extends VBoxContainer
## Route board. Use ordinary release buttons inside the parent ScrollContainer,
## so swiping from a destination will not buy a trip or start a confrontation.
signal travel_requested(district_id: String)
signal local_requested
const Line := preload("res://scripts/nightline/line.gd")
const Print := preload("res://scripts/nightline/print.gd")

var current_district := ""


func is_tracked_destination(id: String) -> bool:
	for job in GameState.active_jobs:
		if job.get("uid", "") == GameState.tracked_job and job.get("district", "") == id:
			return true
	return false


func rebuild(here: String, has_local := false) -> void:
	current_district = here
	Print.clear(self)
	add_theme_constant_override("separation",7)
	var day: Dictionary = GameState.daily_modifier()
	var header := Print.row(Print.box(self, Color("172e37"), 12, UITheme.GOLD))
	var details := Print.column(header, 3)
	Print.label(details,"DAY %d    /    %s" % [GameState.day,str(day.name).to_upper()],23,UITheme.GOLD,UITheme.HEAD)
	Print.label(details,day.desc,21,UITheme.TEXT,UITheme.BODY,true)
	if has_local:
		var button := Print.button(header,"Local map",_local)
		button.name = "LocalMap"
		Print.paint(button, UITheme.MINT)
	_station("home",-1)
	for i in 6:
		_station(Line.ORDER[i],i)


func _station(zone: String, i: int) -> void:
	var local := zone == current_district
	var available := GameState.district_unlocked(zone)
	var tracked := is_tracked_destination(zone)
	var next := Line.next_stop(GameState) == i
	var row := Print.row(Print.box(self,Color("173c43") if local else Color("0d2631"),7),12)
	var disk := Print.label(row,"H" if i < 0 else "%02d" % [i+1],26,UITheme.GOLD if next else UITheme.MUTED,UITheme.HEAD)
	disk.custom_minimum_size.x = 34
	disk.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	if i >= 0:
		Print.image(row,Print.scene(i),Vector2(103,67))
	else:
		Print.image(row,Print.tile(Print.Platform,GameState.platform_stage(),2),Vector2(103,67))
	var info := Print.column(row,0)
	var district: Dictionary = GameData.DISTRICTS[zone]
	Print.label(info,district.name,25,UITheme.TEXT if available else UITheme.MUTED,UITheme.STRONG,true)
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
	var conflict := false
	var guard: String = GameData.RIOT_CREW_BY_DISTRICT.get(current_district,"")
	if available and guard != "" and not GameState.crew_boss_defeated(guard):
		conflict = GameData.DISTRICT_TIERS.get(zone,0) > GameData.DISTRICT_TIERS.get(current_district,0)
		if conflict:
			note = "%s guards the exit" % GameData.ENEMIES[guard].name
	Print.label(info,note,20,UITheme.CORAL if conflict else (UITheme.GOLD if tracked or next else UITheme.MUTED),UITheme.BODY,true)
	var caption := "Here" if local else ("Locked" if not available else ("Face crew" if conflict else "Travel"))
	var btn := Print.button(row,caption,_travel.bind(zone),next and available and not local and not conflict,70)
	btn.custom_minimum_size.x = 123
	btn.add_theme_font_size_override("font_size",21)
	btn.disabled = not available or local


func _local() -> void:
	local_requested.emit()


func _travel(id: String) -> void:
	if id != current_district and GameState.district_unlocked(id):
		travel_requested.emit(id)
