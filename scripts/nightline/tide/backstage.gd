extends Control
## One modal for the optional case, nightly conversations and radio roster.
## Walking hands input back to the city. Only an explicit local choice can
## advance a case, spend energy or settle a meeting.
signal visit(task: Dictionary)
signal tracking
const Print := preload("res://scripts/nightline/print.gd")
const Story := preload("res://scripts/nightline/tide/story.gd")
const Dialogue := preload("res://scripts/nightline/tide/dialogue.gd")
const Asides := preload("res://scripts/nightline/tide/asides.gd")
const Listen := preload("res://scripts/nightline/listen.gd")
const Console := preload("res://scripts/nightline/tide/console.gd")
const Meet := preload("res://scripts/nightline/tide/meetings.gd")
const Supper := preload("res://scripts/nightline/tide/supper.gd")
const PINK := Color("ff89b4")
const TABS := ["Case","Crew","Tonight"]
const SAVE_NOTE := "Couldn’t save. Nothing was spent. Free up space and try again."
var _root: VBoxContainer
var _body: VBoxContainer
var _status: Label
var _back: Button
var _active := false
var _view := ""
var _zone := ""
var _who := ""
var _day := 0
var _stage := 0
var _question_open := false
var _entry := ""
var _supper: Supper
var _listen: Listen
var _heard := {}


func open(zone: String, key: String) -> void:
	name = "Backstage"
	_zone = zone
	_day = GameState.day
	_who = key.trim_prefix("tide_")
	_stage = Story.step(GameState.tide)
	_entry = key
	_supper = Supper.new(self)
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	theme = UITheme.theme()
	mouse_filter = MOUSE_FILTER_STOP
	_active = true
	GameState.lock_ui()
	Audio.sfx("ui_open")
	Print.background(self)
	_root = Print.column(Print.frame(self,26,728),14)
	if key=="": _journal(0)
	elif Meet.BEATS.has(_who): _encounter()
	elif _who in Story.Kitchen.PEOPLE: _supper.visit()
	else: _person()


func _page(view: String, title: String, back := "Close") -> void:
	_stop_recording()
	_listen = null
	_view = view
	Print.clear(_root)
	var bar := Print.row(_root)
	Print.label(bar,title,27,UITheme.GOLD,UITheme.HEAD,true)
	_back = _action(bar,back,"TideBack",_return)
	_back.custom_minimum_size.x = 114
	_back.size_flags_horizontal = SIZE_SHRINK_END


func _stop_recording() -> void:
	if not is_instance_valid(Audio) or Audio.on_air=="": return
	if _view=="recordings" or (is_instance_valid(_listen) and Audio.on_air==_listen.clip):
		Audio.stop_radio()


func _voice(cue: String) -> void:
	if not cue in Dialogue.TAKES: return
	var clip: String = Dialogue.TAKES[cue][0]
	var head := _back.get_parent()
	if is_instance_valid(_listen):
		head.remove_child(_listen)
		_listen.queue_free()
	_listen = Listen.new()
	_listen.mount(head,clip)
	head.move_child(_listen,_back.get_index())
	if not _heard.has(clip):
		_heard[clip] = true
		Audio.radio(clip)


func _sheet() -> void:
	var scroll := ScrollContainer.new()
	scroll.name = "TideScroll"
	scroll.follow_focus = true
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll.size_flags_vertical = SIZE_EXPAND_FILL
	_root.add_child(scroll)
	_body = Print.column(scroll,14)
	_status = Print.label(_root,"",23,UITheme.CORAL,UITheme.STRONG,true)
	_status.name = "TideStatus"
	_status.hide()


func _action(parent: Control, title: String, id: String, action: Callable, strong := false) -> Button:
	var btn := Print.button(parent,title,action,strong,88 if strong else 80)
	btn.name = id
	btn.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	btn.size_flags_horizontal = SIZE_EXPAND_FILL
	return btn


func _say(words: String, color := UITheme.CORAL) -> void:
	_status.text = words
	_status.add_theme_color_override("font_color",color)
	_status.show()


func _journal(tab: int, focus := "") -> void:
	_page("journal","THE B-SIDE","Back" if _entry!="" else "Close")
	var tabs := Print.row(_root)
	var current: Button
	for i in 3:
		var b := _action(tabs,TABS[i],"Tide"+TABS[i],_journal.bind(i,"tab"))
		Print.select(b,tab==i)
		if tab==i: current = b
	Navigation.horizontal(tabs)
	_sheet()
	var initial: Button = current
	match tab:
		0: initial = _case()
		1: _roster()
		2: _tonight()
	if focus=="tab": initial = current
	elif focus!="":
		var chosen := _root.find_child(focus,true,false) as Button
		if chosen: initial = chosen
	Navigation.push(self,initial)


func _case() -> Button:
	var data := GameState.tide
	var next := Story.objective(data)
	var n := Story.step(data)
	var completed := next.is_empty()
	var pinned: bool = data.get("pinned",false)
	var hero := Print.picture(_body,Print.tile(Print.Venues,2 if completed else 0,2),230)
	hero.size_flags_vertical = SIZE_FILL
	var heading := Print.row(_body)
	Print.label(heading,"The B-side",45,UITheme.PAPER,UITheme.DISPLAY,true)
	Print.label(heading,"COMPLETE" if completed else "%02d    /    07" % (n+1),23,UITheme.MINT,UITheme.HEAD)
	if completed:
		Print.label(_body,Story.epilogue(data),26,UITheme.TEXT,UITheme.BODY,true)
		var next_task := _supper.card()
		var radio := _action(_body,"Choose a radio partner","ChooseCrew",_journal.bind(1),not next_task)
		_action(_body,"Listen to recordings","Recordings",_recordings)
		return next_task if next_task else radio
	Print.label(_body,Story.PAGES[n],26,UITheme.TEXT,UITheme.BODY,true)
	var card := Print.column(Print.box(_body,UITheme.GLASS,14,UITheme.MINT),6)
	Print.label(card,next.title,30,UITheme.PAPER,UITheme.STRONG,true)
	Print.label(card,next.detail,23,UITheme.MINT,UITheme.BODY,true)
	var gate := Story.gate(GameState,_zone,next.zone)
	if gate!="": Print.label(card,gate,22,UITheme.GOLD,UITheme.BODY,true)
	var caption: String = next.title if _zone==next.zone else "Go to "+GameData.district_name(next.zone)
	var start := _action(card,caption if gate=="" else "Review challenge","TideGo",_go.bind(next),true)
	_action(_body,"Pause tracking" if pinned else "Track on HUD","TidePin",_pin.bind(not pinned))
	if pinned and not GameState.active_jobs.is_empty():
		Print.label(_body,"Your job keeps the guide until it’s finished. Use this page to visit the case now.",22,UITheme.MUTED,UITheme.BODY,true)
	Print.label(_body,"OPTIONAL    /    $80   +   24 XP   +   3 ALLIES",21,UITheme.GOLD,UITheme.HEAD,true)
	if n>0: _action(_body,"Listen to recordings","Recordings",_recordings)
	return start


func _recordings() -> void:
	_page("recordings","RECORDINGS","Back")
	_sheet()
	for take: Array in Dialogue.TAKES.values():
		if _stage<take[1]: continue
		var speaker: String = take[0].get_slice("_",0)
		var card := Print.column(Print.box(_body,UITheme.GLASS,14,UITheme.LINE))
		var head := Print.row(card)
		Print.image(head,Print.face(speaker),Vector2(86,86))
		Print.label(head,speaker.capitalize(),30,UITheme.PAPER,UITheme.STRONG,true)
		Listen.new().mount(head,take[0])
		Print.label(card,"“"+take[2]+"”",26,UITheme.TEXT,UITheme.BODY,true)
	var first := Navigation.first_action(_body)
	Navigation.push(self,first if first else _back)


func _pin(on: bool) -> void:
	if not Story.pin(GameState,on):
		_say(SAVE_NOTE)
		return
	if on: tracking.emit()
	_journal(0,"TidePin")
	_say("Tracking the case after active jobs." if on else "Your case and dial settings are saved.",UITheme.MINT)


func _roster() -> void:
	var partner: String = GameState.tide.get("partner","")
	Print.label(_body,"Radio crew",40,UITheme.PAPER,UITheme.DISPLAY,true)
	Print.label(_body,"One partner on air at a time. Switch for free from Quests.",24,UITheme.TEXT,UITheme.BODY,true)
	for id: String in Story.CREW:
		var ally: Dictionary = Story.CREW[id]
		var unlocked := Story.recruited(GameState.tide,id)
		var live := partner==id
		var cell := Print.column(Print.box(_body,UITheme.GLASS,13,UITheme.MINT if live else UITheme.LINE))
		var bar := Print.row(cell,14)
		var face := Print.image(bar,Print.face(id),Vector2(128,128))
		face.size_flags_vertical = SIZE_SHRINK_CENTER
		if not unlocked: face.modulate = Color(.71,.74,.85)
		var copy := Print.column(bar,5)
		Print.label(copy,id.capitalize()+"   /   "+ally.title,25,UITheme.MINT if live else UITheme.PAPER,UITheme.STRONG,true)
		Print.label(copy,ally.perk,23,UITheme.TEXT,UITheme.BODY,true)
		if unlocked:
			var b := _action(cell,"On air    /    Go solo" if live else "Call "+id.capitalize(),"Radio_"+id,_radio.bind("" if live else id,id))
			Print.select(b,live)
			if live:
				var walking: bool = GameState.tide.get("together",false)
				var row := Print.row(cell,10)
				_action(row,"Radio only" if walking else "Bring along","BringAlong",_invite.bind(id,not walking))
				_action(row,"Talk to "+id.capitalize(),"LocalStory",_local_story.bind(id))
				Navigation.horizontal(row)
				if walking:
					var status := "At work here. I’ll join you when you leave." if _zone==Story.POSTS[id] else "Walking with you. I’ll ride when you ride."
					Print.label(cell,status,23,UITheme.MINT,UITheme.BODY,true)
		else:
			Print.label(cell,{"rook":"Isolate the knock.","paz":"Recover the lift log.","sena":"Finish The B-side."}[id],22,UITheme.GOLD,UITheme.STRONG,true)


func _radio(id: String, source: String) -> void:
	if not Story.partner(GameState,id):
		_say(SAVE_NOTE)
		return
	Audio.sfx("link")
	_journal(1,"Radio_"+source)
	_say(id.capitalize()+" is on the radio." if id!="" else "Solo. The line’s open whenever you need it.",UITheme.MINT)


func _invite(who: String, on: bool) -> void:
	if not Story.invite(GameState,who,on):
		_say(SAVE_NOTE)
		return
	Audio.sfx("link")
	_journal(1,"BringAlong")
	if not on: _say("Radio only. You still have "+who.capitalize()+"’s help.",UITheme.MINT)


func _local_story(who: String, answered := false) -> void:
	var words: Array = Asides.LOCAL[who][_zone]
	_page("aside",GameData.district_name(_zone).to_upper(),"Back")
	_sheet()
	_portrait(who,words[0],words[1])
	if answered:
		Print.label(_body,"YOU    /    "+words[2],23,UITheme.GOLD,UITheme.STRONG,true)
		Print.label(_body,"“"+words[3]+"”",30,UITheme.MINT,UITheme.BODY,true)
		Navigation.push(self,_action(_body,"Back to crew","EndAside",_return,true))
	else:
		Navigation.push(self,_action(_body,words[2],"AskLocal",_local_story.bind(who,true),true))


func _tonight() -> void:
	Print.label(_body,"Around town",40,UITheme.PAPER,UITheme.DISPLAY,true)
	Print.label(_body,"People move after you sleep. Each has one story to share this shift.",24,UITheme.TEXT,UITheme.BODY,true)
	for id: String in Meet.BEATS:
		var spot := Meet.roll(id,GameState.day,GameState.street_seed)
		var open := GameState.district_unlocked(spot.zone)
		var done := Meet.picked(GameState,id)>=0
		var card := Print.row(Print.box(_body,UITheme.GLASS,12),11)
		var face := Print.image(card,Print.face(id),Vector2(102,102))
		face.size_flags_vertical = SIZE_SHRINK_CENTER
		var text := Print.column(card,4)
		Print.label(text,id.capitalize()+"   /   "+GameData.district_name(spot.zone),24,UITheme.MINT if open else UITheme.MUTED,UITheme.STRONG,true)
		var detail: String = spot.scene[0] if open else "%d REP needed" % GameData.STATUS_RANKS[GameData.DISTRICTS[spot.zone].status_req].rep
		Print.label(text,"Met   /   "+detail if done else detail,23,UITheme.TEXT,UITheme.BODY,true)
		var go := _action(card,"Visit" if open else "Locked","Find_"+id,_go.bind(spot))
		go.custom_minimum_size.x = 122
		go.size_flags_horizontal = SIZE_SHRINK_END
		go.disabled = not open
		go.accessibility_name = go.text+" · "+id.capitalize()


func _portrait(id: String, title: String, words: String, kicker := "") -> void:
	var frame := PanelContainer.new()
	frame.add_theme_stylebox_override("panel",StyleBoxEmpty.new())
	_body.add_child(frame)
	var cover := ColorRect.new()
	cover.mouse_filter = MOUSE_FILTER_IGNORE
	frame.add_child(cover)
	var mat := ShaderMaterial.new()
	mat.shader = preload("res://assets/nightline/tide/duet.gdshader")
	_plate(mat,Print.face(id),"face","crop")
	_plate(mat,Print.district(_zone),"place","street")
	cover.material = mat
	var caption := MarginContainer.new()
	frame.add_child(caption)
	caption.add_theme_constant_override("margin_right",16)
	caption.add_theme_constant_override("margin_bottom",24)
	var label := Print.column(caption,7)
	label.alignment = BoxContainer.ALIGNMENT_END
	Print.label(label,kicker if kicker!="" else id.to_upper(),27,PINK,UITheme.HEAD,true)
	Print.label(label,title,45,UITheme.PAPER,UITheme.DISPLAY,true)
	frame.resized.connect(func() -> void:
		if frame.size.x<1: return
		frame.custom_minimum_size.y = roundf(frame.size.x*.552)
		caption.add_theme_constant_override("margin_left",roundi(frame.size.x*.563))
		mat.set_shader_parameter("ratio",frame.size.aspect()))
	_body.add_theme_constant_override("separation",23)
	Print.label(_body,"“"+words+"”",32,UITheme.TEXT,UITheme.BODY,true)


func _plate(mat: ShaderMaterial, art: AtlasTexture, sheet: String, region: String) -> void:
	var size := art.atlas.get_size()
	var start := art.region.position/size
	var span := art.region.size/size
	mat.set_shader_parameter(sheet,art.atlas)
	mat.set_shader_parameter(region,Vector4(start.x,start.y,span.x,span.y))


func _person() -> void:
	var target := Story.objective(GameState.tide)
	if _entry!=target.get("key","") or _zone!=target.get("zone",""):
		_idle()
		return
	var scene := Dialogue.visit(GameState.tide)
	var line := Dialogue.line(scene,GameState.line_history)
	_page("talk","THE B-SIDE   /   %02d" % (_stage+1))
	if scene in ["opening","courier","garden"]: _voice(scene)
	_sheet()
	_portrait(line[0],line[1],line[2],"SENA   /   RADIO" if _who=="array" else "")
	var answer := Print.label(_body,"“"+line[4]+"”",26,UITheme.MINT,UITheme.BODY,true)
	answer.visible = _question_open
	var ask := _action(_body,line[3],"AskMore",_ask.bind(answer))
	ask.visible = not _question_open
	var first: Button
	match scene:
		"opening":
			first = _action(_body,"I’ll listen. Show me the mixer.","StartCase",_advance.bind(""),true)
		"courier":
			var gate := Story.gate(GameState,_zone,"market")
			Print.label(_body,"Find the lift log. Either lead gets us to the roof. "+gate,24,UITheme.GOLD,UITheme.STRONG,true)
			first = _action(_body,"Ask Dove   /   Rewind a Market tape","LeadTape",_advance.bind("tape"))
			_action(_body,"Ask Otis   /   Restart the Underpass pumps","LeadPumps",_advance.bind("pumps"))
		"garden":
			first = _action(_body,"Let’s try the ferry aerial.","TryArray",_advance.bind(""),true)
		"coda":
			Print.label(_body,"Both choices pay $80 and 24 XP. You’ll get a chance to confirm.",23,UITheme.MUTED,UITheme.BODY,true)
			first = _action(_body,"Let the whole bay hear it","PlayPublic",_finale.bind("broadcast"))
			_action(_body,"Cut one copy for the two of them","PlayPrivate",_finale.bind("private"))
		_:
			first = _action(_body,Story.Instrument.TITLES[scene],"Operate",_operate,true)
	Navigation.push(self,first if _question_open else ask)


func _ask(answer: Label) -> void:
	_stop_recording()
	if _who=="sena": _voice("ray")
	_question_open = true
	answer.show()
	_body.get_node("AskMore").hide()
	Navigation.push(self,Navigation.first_action(_body))


func _idle() -> void:
	_page("idle",GameData.district_name(_zone).to_upper())
	_sheet()
	var line := Dialogue.greet(_who,GameState.tide)
	if _who=="array":
		Print.picture(_body,Print.district("kite_pier"),306)
		Print.label(_body,line,27,UITheme.TEXT,UITheme.BODY,true)
	else:
		var title: String = Story.CREW.get(_who,{}).get("title","Tape trader" if _who=="dove" else "Electrician")
		_portrait(_who,title,line,_who.to_upper())
	var case_button := _action(_body,"The B-side    /    Case notes","ToCase",_journal.bind(0),true)
	if Story.recruited(GameState.tide,_who):
		_action(_body,"Choose a radio partner","ChooseCrew",_journal.bind(1))
	Navigation.push(self,case_button)


func _operate() -> void:
	var kind := Story.instrument(GameState.tide)
	if kind=="": return
	_page("instrument","THE B-SIDE    /    "+("AERIAL" if kind=="kite" else kind.to_upper()),"Back")
	_sheet()
	var desk := Console.new()
	_body.add_child(desk)
	desk.solved.connect(_advance.bind(""))
	Navigation.push(self,desk.mount(kind))


func _finale(ending: String) -> void:
	_page("finale","LAST TRACK","Back")
	_sheet()
	var public := ending=="broadcast"
	Print.picture(_body,Print.tile(Print.Venues,2 if public else 3,2),304)
	Print.label(_body,"Over the bay" if public else "One copy",42,UITheme.PAPER,UITheme.DISPLAY,true)
	var result := "The recording goes in Rook’s set. The lights on Kite Pier will tap back in pink." if public else "Paz and her brother get the only copy. A little golden kite will hang over the booth."
	Print.label(_body,result,27,UITheme.TEXT,UITheme.BODY,true)
	Print.label(_body,"Final choice   /   Sena joins either way",23,UITheme.GOLD,UITheme.STRONG,true)
	_action(_body,"Broadcast the recording" if public else "Give them the record","ConfirmRecord",_advance.bind(ending),true)
	var back := _action(_body,"Let me think","NotYet",_return)
	Navigation.push(self,back)


func _advance(choice: String) -> void:
	if not _active or _view not in ["talk","instrument","finale"]: return
	var finished := Dialogue.visit(GameState.tide)
	if not Story.advance(GameState,_stage,_zone,_entry,choice):
		_say(SAVE_NOTE)
		return
	_stage += 1
	if _stage<7: tracking.emit()
	_question_open = false
	Audio.sfx("link" if _stage<7 else "win")
	if _stage==1:
		_operate()
		return
	if _stage==3:
		_journal(0)
		return
	var note: Array = Dialogue.OUT[choice if choice!="" else finished]
	_page("result","THE B-SIDE    /    "+("COMPLETE" if _stage==7 else "RECORDED"))
	if finished in ["mix","kite"]: _voice(finished)
	_sheet()
	_portrait(note[0],"Last track" if _stage==7 else "On the wire",note[1])
	var join: String = {2:"rook",4:"paz",7:"sena"}.get(_stage,"")
	if join!="":
		var card := Print.column(Print.box(_body,UITheme.LIVE,14,UITheme.MINT),6)
		Print.label(card,join.capitalize()+(" on air" if join=="rook" else " joined the crew"),26,UITheme.MINT,UITheme.STRONG,true)
		Print.label(card,Story.CREW[join].perk,23,UITheme.TEXT,UITheme.BODY,true)
	if _stage==7:
		Print.label(_body,"+$80    /    +24 XP",25,UITheme.GOLD,UITheme.HEAD)
		Print.label(_body,Story.epilogue(GameState.tide),24,UITheme.TEXT,UITheme.BODY,true)
		Navigation.push(self,_action(_body,"Choose a radio partner","ChooseCrew",_journal.bind(1),true))
		_action(_body,"Next case   /   Second Helpings","SupperCase",_journal.bind(0))
	else:
		var next := Story.objective(GameState.tide)
		Print.label(_body,next.detail,22,UITheme.GOLD,UITheme.HEAD,true)
		var go := _action(_body,next.title,"NextLead",_go.bind(next),true)
		if join!="": _action(_body,"Radio crew","ChooseCrew",_journal.bind(1))
		Navigation.push(self,go)


func _encounter() -> void:
	var spot := Meet.at(_zone,_day,GameState.street_seed)
	if spot.get("who","")!=_who:
		_close()
		return
	var picked := Meet.picked(GameState,_who)
	var line: Array = spot.scene
	_page("meeting","AROUND TOWN   /   SHIFT %d" % _day)
	_sheet()
	_portrait(_who,line[0],line[1])
	if picked>=0:
		Print.label(_body,"YOU    /    "+line[2+2*picked],23,UITheme.GOLD,UITheme.STRONG,true)
		Print.label(_body,"“"+line[3+2*picked]+"”",27,UITheme.MINT,UITheme.BODY,true)
		Print.label(_body,"Settled    /    "+Meet.PAY[picked],22,UITheme.MUTED,UITheme.HEAD,true)
		Navigation.push(self,_action(_body,"Back to the street","TideDone",_close,true))
		return
	for i in 2:
		var b := _action(_body,line[2+2*i]+"\n"+Meet.PAY[i],"Help"+str(i),_help.bind(i))
		b.custom_minimum_size.y = 107
		b.disabled = i>GameState.energy
	if not GameState.energy: _say("You’re out of energy. The first choice is free.",UITheme.GOLD)
	Navigation.push(self,_body.get_node("Help0"))


func _help(choice: int) -> void:
	if not Meet.choose(GameState,_day,_zone,_who,choice):
		_say(SAVE_NOTE)
		return
	Audio.sfx("cash" if choice else "link")
	_encounter()


func _go(task: Dictionary) -> void:
	_close()
	visit.emit(task)


func _return() -> void:
	if _view=="aside":
		_journal(1,"LocalStory")
	elif _view=="recordings":
		_journal(0,"Recordings")
	elif _view in ["instrument","finale"]:
		var saved := _view!="instrument" or GameState.save_game()
		if Story.instrument(GameState.tide)=="pumps": GameState.quest_changed.emit()
		_person()
		if not saved: _say("Your settings are here, but couldn’t be saved. Free some space and try the controls again.")
	elif _view in ["stove","counter"] or (_view=="journal" and _who in Story.Kitchen.PEOPLE):
		_supper.visit()
	elif _view=="journal" and _entry!="":
		_person()
	else: _close()


func _input(event: InputEvent) -> void:
	if _active and Navigation.page()==self and event.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled()
		_return()


func _close() -> void:
	if not _active: return
	_stop_recording()
	_active = false
	hide()
	GameState.unlock_ui()
	queue_free()


func _exit_tree() -> void:
	_stop_recording()
	if _active and is_instance_valid(GameState): GameState.unlock_ui()
