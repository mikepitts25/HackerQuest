extends Control
## A small, optional album. Reading a recovered story is always free. Leaving
## an active trail via Back keeps it, and Pause returns to the main objective.
signal selected(zone: String)
const Line := preload("res://scripts/nightline/line.gd")
const Print := preload("res://scripts/nightline/print.gd")

var _active := false
var _root: VBoxContainer
var _spots: Array
var _here := ""
var _tracking := false
var _reading := ""


func open(spots: Array, here: String, zone: String, fresh: bool, tracking: bool) -> void:
	name = "BellBook"
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_to_group("full_page_background")
	_active = true
	GameState.lock_ui()
	Navigation.push(self)
	_spots = spots
	_here = here
	_tracking = tracking
	Print.background(self)
	_root = Print.column(Print.frame(self,28,696),15)
	if not zone.is_empty() and GameState.night_bells.has(zone):
		_story(zone,fresh)
	else:
		_album()


func _album() -> void:
	Print.clear(_root)
	_reading = ""
	var count := GameState.night_bells.size()
	var top := Print.row(_root)
	Print.label(top,"AFTER  HOURS    /    %d OF 6 BELLS" % count,25,UITheme.GOLD,UITheme.HEAD)
	Print.space(top)
	var back := Print.button(top,"Back",_close,false,66)
	back.custom_minimum_size.x = 104
	var card := Print.row(_root,17)
	Print.image(card,Print.face("cat"),Vector2(184,184))
	var intro := Print.column(card,7)
	Print.label(intro,"NULL’S TRAIL",52,UITheme.PAPER,UITheme.DISPLAY)
	var text := "Someone tied brass bells to six mailboxes. Answer a station, then follow the sound to read its letter."
	if count == 6:
		text = "Six bells, six letters. Null curls up in the conductor’s seat. She’s earned a ride home."
	elif _tracking:
		text = "Tap Listen for a direction and distance. Walk with the stick or tap the street. Walls can block a straight path."
	Print.label(intro,text,24,UITheme.TEXT,UITheme.BODY,true)
	var rewards := Print.row(_root,12)
	_reward(rewards,3,"Null","+1 stealth","cat")
	_reward(rewards,6,"Conductor’s Cap","Souvenir","hat_conductor")
	var scroll := ScrollContainer.new()
	scroll.follow_focus = true
	scroll.size_flags_vertical = SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_root.add_child(scroll)
	var list := Print.column(scroll,9)
	for i in 6:
		var id: String = Line.ORDER[i]
		var found := GameState.night_bells.has(id)
		var ready := GameState.line_history.has(id)
		var near := _here == id
		var active := near and _tracking
		var color := UITheme.MINT if found else (UITheme.GOLD if ready else UITheme.MUTED)
		var row := Print.row(Print.box(list,UITheme.GLASS,12,color if ready else Color.TRANSPARENT),13)
		var art := Print.image(row,Print.scene(i),Vector2(110,88))
		if not ready:
			art.modulate = Color(.43,.58,.67)
		var body := Print.column(row,3)
		Print.label(body,"%02d   %s" % [i+1,GameData.DISTRICTS[id].name],26,color,UITheme.STRONG,true)
		var info: String = _spots[i].name if found else (_spots[i].hint if ready else "Answer this stop first")
		Print.label(body,info,22,UITheme.TEXT,UITheme.BODY,true)
		if ready:
			var title := "Read" if found else ("Listen" if near else "Travel")
			var action := _story.bind(id,false) if found else _choose.bind(id)
			var b := Print.button(row,title,action,not found,77)
			b.name = "Bell_"+id
			b.size_flags_vertical = SIZE_SHRINK_CENTER
			b.custom_minimum_size.x = 134.
	if _tracking:
		Print.button(_root,"Pause search",_choose.bind(""),false,76)
	else:
		Print.button(_root,"Back to the street",_close,false,77)


func _reward(parent: Node, n: int, title: String, perk: String, id: String) -> void:
	var cat := id == "cat"
	var unlocked := GameState.owns_pet(id) if cat else GameState.owns_cosmetic(id)
	var wearing := GameState.active_pet == id if cat else GameState.is_wearing(id)
	var tile := Print.box(parent,Color("17323f") if unlocked else Color("102330"),14)
	tile.size_flags_horizontal = SIZE_EXPAND_FILL
	var info := Print.column(tile,5)
	Print.label(info,("%d BELLS    /    " % n)+perk.to_upper(),19,UITheme.MINT if unlocked else UITheme.MUTED,UITheme.HEAD,true)
	Print.label(info,title,26,UITheme.PAPER,UITheme.STRONG,true)
	if unlocked:
		var action_label := ("With you" if cat else "Wearing") if wearing else ("Bring Null" if cat else "Wear cap")
		var b := Print.button(info,action_label,_equip.bind(id),false,67)
		b.disabled = wearing
		b.name = "Wear_"+id


func _equip(id: String) -> void:
	if not _active:
		return
	if id=="cat":
		GameState.equip_pet(id)
	else:
		GameState.equip_cosmetic(id)
	if _reading.is_empty():
		_album()
	else:
		_story(_reading,false)


func _story(zone: String, fresh: bool) -> void:
	var i := Line.ORDER.find(zone)
	if i<0 or not GameState.night_bells.has(zone):
		return
	_reading = zone
	Print.clear(_root)
	var count := GameState.night_bells.size()
	var kept: bool = GameState.line_history[zone] == "V"
	var tone := UITheme.MINT if kept else UITheme.GOLD
	Print.label(_root,("BELL FOUND" if fresh else "NULL’S TRAIL")+"    /    %d OF 6" % count,26,UITheme.GOLD,UITheme.HEAD)
	var art := Print.image(_root,Print.scene(i),Vector2(0,227))
	art.size_flags_vertical = SIZE_EXPAND_FILL
	var who: String = Line.CHAPTERS[i].who.split("  /")[0]
	Print.label(_root,"%02d   %s    /    %s    /    %s" % [i+1,GameData.DISTRICTS[zone].name.to_upper(),who.to_upper(),"VOICE" if kept else "FARE"],24,tone,UITheme.HEAD,true)
	Print.label(_root,str(_spots[i].name).to_upper(),54,UITheme.PAPER,UITheme.DISPLAY,true)
	var card := Print.row(_root,18)
	var cat := Print.image(card,Print.face("cat"),Vector2(135,135))
	cat.size_flags_vertical = SIZE_SHRINK_BEGIN
	Print.label(card,_spots[i].kept if kept else _spots[i].sold,28,UITheme.PAPER,UITheme.BODY,true)
	var rewards := Print.row(_root,12)
	_reward(rewards,3,"Null","+1 stealth","cat")
	_reward(rewards,6,"Conductor’s Cap","Souvenir","hat_conductor")
	Print.button(_root,"See all bells",_album,false,76)
	Print.button(_root,"Back to the street",_close,true,84)


func _input(event: InputEvent) -> void:
	if _active and event.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled()
		if _reading.is_empty(): _close()
		else: _album()


func _choose(id: String) -> void:
	if not _active:
		return
	_close()
	selected.emit(id)


func _close() -> void:
	if not _active:
		return
	_active = false
	hide()
	GameState.unlock_ui()
	queue_free()


func _exit_tree() -> void:
	if _active and is_instance_valid(GameState):
		GameState.unlock_ui()
