extends Control
## A single input scope for the book, local conversations and the bench.
## An address belongs to the physical scene. Opening the book never makes
## someone on the other side of town available for a conversation.
signal visit(task: Dictionary)
signal tracking
const Print := preload("res://scripts/nightline/print.gd")
const PS := preload("res://scripts/nightline/shore/postscript.gd")
const Ink := preload("res://scripts/nightline/bus/printshop.gd")
const Paper := preload("res://scripts/nightline/shore/paper.gd")
const Mail := Paper.Mail
const Book := Mail.Book
const Letters := Paper.Letters
const Rounds := preload("res://scripts/nightline/shore/rounds.gd")
const Journal := preload("res://scripts/nightline/shore/journal.gd")
const Album := preload("res://scripts/nightline/shore/album.gd")
const Showcase := preload("res://scripts/nightline/shore/showcase.gd")
const Bench := preload("res://scripts/nightline/shore/bench.gd")
var root_col: VBoxContainer
var body: VBoxContainer
var back: Button
var here := ""
var entry := ""
var _city: Node
var _journal: Journal
var album: Album
var _return: Callable
var _page := ""
var _status: Label
var _active := false
var _day := 0
var _card := -1
var _bonus := ""
var _seal := -1
var _question := false


func open(city: Node, key: String) -> void:
	name = "PostOffice"
	_city = city
	here = city.current_district_id
	entry = key.trim_prefix("post_")
	if here not in Book.ZONES:
		queue_free()
		return
	if key!="" and (not Mail.local(GameState,here,city.current_district_id) or not _nearby(entry)):
		queue_free()
		return
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	theme = UITheme.theme()
	mouse_filter = MOUSE_FILTER_STOP
	_active = true
	GameState.lock_ui()
	Audio.sfx("ui_open")
	Print.background(self)
	root_col = Print.column(Print.frame(self,26,728),14)
	_journal = Journal.new(self)
	album = Album.new(self)
	_day = GameState.day
	_card = Rounds.card(here,_day,GameState.street_seed)
	if entry=="": _journal.open()
	else: _person()


func _nearby(who: String) -> bool:
	if who==Book.guest(here) and who!="ida": return true
	return here in Book.CASES and who==Book.host(here)


func turn(view: String, title: String, cancel: Callable, caption := "Back") -> void:
	_stop_recording()
	_page = view
	_return = cancel
	Print.clear(root_col)
	var bar := Print.row(root_col)
	Print.label(bar,title,27,UITheme.GOLD,UITheme.HEAD,true)
	back = Paper.button(bar,caption,"MailBack",_cancel)
	back.size_flags_horizontal = SIZE_SHRINK_END
	back.custom_minimum_size.x = 122


func sheet() -> void:
	var scroll := ScrollContainer.new()
	scroll.name = "MailScroll"
	scroll.follow_focus = true
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll.size_flags_vertical = SIZE_EXPAND_FILL
	root_col.add_child(scroll)
	body = Print.column(scroll,17)
	_status = Print.label(root_col,"",23,UITheme.CORAL,UITheme.STRONG,true)
	_status.name = "MailStatus"
	_status.hide()


func say(words: String, color := UITheme.CORAL) -> void:
	_status.text = words
	_status.add_theme_color_override("font_color",color)
	_status.show()


func fail() -> void:
	say("Couldn’t save. Nothing was spent. Free up space and try again.")


func go(task: Dictionary) -> void:
	if not _active or _city.current_district_id!=here: return
	if entry!="" and task.zone==here and task.key=="post_"+entry:
		_person()
		return
	_close()
	visit.emit(task)


func leave_book() -> void:
	if entry=="": _close()
	else: _person()


func postscript(zone: String) -> void:
	if not PS.TITLES.has(zone): return
	if not PS.ready(GameState,zone):
		Print.label(body,"Find Null’s bell in "+Book.name_of(zone)+" to bring the old postbox to life.",24,UITheme.MUTED,UITheme.BODY,true)
		Paper.button(body,"See Null’s trail","FindBell",go.bind({"key":"bells"}))
		return
	var task := PS.route(zone,here)
	var outside: bool = task.key=="passage_corp_datacenter"
	Print.label(body,"A show from "+Book.guest(zone).capitalize()+"    /    "+task.detail,24,UITheme.MINT,UITheme.BODY,true)
	Paper.button(body,"Walk to Axiom" if outside else "Visit "+str(PS.TITLES[zone]),"SeePS",go.bind(task))


func show_letter(zone: String) -> void:
	_journal.detail(zone)


func can_take_photo(zone: String) -> bool:
	if not _active or zone!=here or _city.current_district_id!=here: return false
	var face := "stamp" if here=="home" else Book.guest(here)
	if entry!=face or not Album.Film.together(GameState,here) or Album.Film.choice(GameState.shore,here)>=0: return false
	var shop: Node = _city.world_container.get_child(0).get_node_or_null("ReturnMail")
	return shop!=null and _city.player.in_reach(shop.counter if here=="home" else shop.tap)


func _person() -> void:
	if entry==Book.guest(here):
		if Mail.step(GameState.shore,here)==1: _testimony()
		else: _encounter()
	else:
		_keeper()


func _keeper(discovered := false) -> void:
	turn("counter",Book.venue(here).to_upper(),_close,"Close")
	sheet()
	var data: Dictionary = Letters.CASES[here]
	var step := Mail.step(GameState.shore,here)
	var who := Book.host(here)
	var known := Mail.open_case(GameState,here)
	var speaker := Book.narrator(here) if known else who
	if step==2: speaker = Book.guest(here)
	Paper.portrait(body,here,speaker)
	var words := Letters.introduction(GameState,here)
	match step:
		1: words = data.job
		2: words = data.leads[GameState.shore[here].lead][1]
		4: words = Letters.result(GameState.shore,here)[3]
	var caption := Book.title(here).to_upper()
	if step==2: caption += "   /   "+Book.guest(here).to_upper()+"’S CLUE"
	if step==3:
		Paper.finding(body,here,discovered)
	elif here=="home" and not known:
		Print.label(body,words,29,UITheme.TEXT,UITheme.BODY,true)
	else:
		Paper.speak(body,words,caption)
	var primary: Button
	if not known:
		if here=="home": primary = _ida_button(true)
		else: primary = Paper.button(body,"Find the relay","FindRelay",_journal.detail.bind(here),true)
	elif step==0:
		primary = Paper.button(body,"Help with "+Book.title(here),"AcceptLetter",_advance.bind(0,-1),true)
	elif step==1:
		primary = _send_to_witness()
	elif step==2:
		primary = _operate_button()
	elif step==3:
		primary = Paper.button(body,"Choose a reply","ReadChoices",_decision,true)
	else:
		var extra := Letters.follow_up(GameState,here)
		if extra!="": Paper.speak(body,extra)
		primary = Paper.button(body,"Read the letter","SeeLetter",_delivered.bind(false),true)
		var bar := Print.row(body)
		Paper.button(bar,"Practice 1","Practice2",_operate.bind(2))
		Paper.button(bar,"Practice 2","Practice3",_operate.bind(3))
		Navigation.horizontal(bar)
	if step<2 and known:
		var ask := Paper.button(body,data.ask,"AskMore",_answer)
		if _question:
			ask.hide()
			Paper.speak(body,data.answer)
	if here=="home":
		if known and step!=1: _ida_button()
		album.offer(_keeper)
		Paper.button(body,Album.progress(),"PhotoAlbum",album.open_album.bind(_keeper))
	var more := Print.row(body)
	Paper.button(more,"Look closer","Watch",_showcase.bind(false))
	Paper.button(more,"Return Mail","OpenBook",_journal.open)
	Navigation.horizontal(more)
	Navigation.push(self,primary)


func _answer() -> void:
	_question = true
	turn("question",Book.title(here).to_upper(),_keeper)
	sheet()
	Paper.portrait(body,here,"ida" if here=="home" else entry)
	var scene: Dictionary = Letters.CASES[here]
	Print.label(body,scene.ask,26,Book.ink(here),UITheme.STRONG,true)
	Paper.speak(body,scene.answer)
	Navigation.push(self,Paper.button(body,"Back to the story","ResumeStory",_keeper,true))


func _ida_button(strong := false) -> Button:
	var tag := "Talk to Ida" if Rounds.picked(GameState,here)!=-1 else "Call Ida   /   Tonight’s encounter"
	return Paper.button(body,tag,"CallIda",_encounter,strong)


func _send_to_witness() -> Button:
	var task := Mail.objective(GameState,here,here)
	var call := _testimony if here=="home" else go.bind(task)
	return Paper.button(body,task.title,"ToWitness",call,true)


func _operate_button() -> Button:
	var lead: int = GameState.shore[here].lead
	return Paper.button(body,Book.WORK[Book.CASES.find(here)],"Operate",_operate.bind(lead),true)


func _testimony() -> void:
	turn("testimony",Book.title(here).to_upper(),_keeper if here=="home" else _close,"Back" if here=="home" else "Close")
	sheet()
	var scene: Dictionary = Letters.CASES[here]
	Paper.portrait(body,here,Book.guest(here))
	Paper.speak(body,scene.witness)
	Print.label(body,"Choose one lead. It changes the task ahead.",23,UITheme.GOLD,UITheme.STRONG,true)
	var first: Button
	for i in 2:
		var b := Paper.button(body,scene.leads[i][0],"Lead%d"%i,_advance.bind(1,i))
		Print.select(b,false,Book.ink(here))
		if i==0: first = b
	if Rounds.picked(GameState,here)==-1:
		Paper.button(body,"Tonight   /   "+Rounds.scene(GameState,here)[0],"StreetStory",_encounter)
	if here!="home": album.offer(_testimony)
	Navigation.push(self,first)


func _clue() -> void:
	turn("handoff",Book.title(here).to_upper(),_keeper if here=="home" else _close,"Back" if here=="home" else "Close")
	sheet()
	var scene: Dictionary = Letters.CASES[here]
	var guest := Book.guest(here)
	var lead: Array = scene.leads[GameState.shore[here].lead]
	Paper.portrait(body,here,guest)
	Paper.speak(body,lead[1],lead[0].to_upper())
	var first: Button
	if here=="home":
		first = _operate_button()
	else:
		first = Paper.button(body,"Back to "+Book.host(here).capitalize(),"ToKeeper",go.bind(Book.route(here,Book.host(here),here)),true)
	if Rounds.picked(GameState,here)==-1:
		Paper.button(body,"Tonight   /   "+Rounds.scene(GameState,here)[0],"StreetStory",_encounter)
	if here!="home": album.offer(_clue)
	Navigation.push(self,first)


func _operate(lead: int) -> void:
	var practice := lead>1
	if (practice and Mail.step(GameState.shore,here)!=4) or (not practice and Mail.step(GameState.shore,here)!=2): return
	turn("practice" if practice else "bench",("PRACTICE   /   " if practice else "")+Book.venue(here).to_upper(),_keeper if practice else _save_draft)
	sheet()
	var bench := Bench.new()
	body.add_child(bench)
	bench.ready_to_report.connect(_advance.bind(2,-1))
	bench.practice_done.connect(_practiced)
	Navigation.push(self,bench.mount(_city,here,lead))


func _save_draft() -> void:
	var saved := GameState.save_game()
	_keeper()
	if not saved: say("The controls are still set, but couldn’t be saved. Free some space and try again.")


func _practiced() -> void:
	_keeper()
	say("Practice complete. Your original reply is safe.",UITheme.MINT)


func _decision() -> void:
	turn("decision",Book.title(here).to_upper(),_keeper)
	sheet()
	var scene: Dictionary = Letters.CASES[here]
	Paper.portrait(body,here,entry if here!="home" else "ida")
	Paper.speak(body,scene.decision)
	Print.label(body,"Preview either reply before sending.",23,UITheme.GOLD,UITheme.STRONG,true)
	for i in 2: Paper.button(body,scene.endings[i][0],"Reply%d"%i,_confirm.bind(i))
	Navigation.push(self,body.get_node("Reply0"))


func _confirm(which: int) -> void:
	turn("confirm","RETURN MAIL",_decision)
	sheet()
	_seal = which
	Paper.chapter(body,here)
	var ending: Array = Letters.CASES[here].endings[which]
	Print.label(body,ending[0],36,Book.ink(here),UITheme.STRONG,true)
	Paper.speak(body,ending[2])
	Print.label(body,ending[1],27,UITheme.TEXT,UITheme.BODY,true)
	var reward := "$%d  +  %d XP"%[Book.fee(here),Mail.XP]
	if here!="home": reward += "  +  "+entry.capitalize()+" joins your crew"
	Print.label(body,"Permanent choice   /   "+reward,23,UITheme.GOLD,UITheme.STRONG,true)
	Paper.button(body,"Send this letter","SendLetter",_advance.bind(3,which),true)
	Navigation.push(self,Paper.button(body,"Let me think","NotYet",_decision))


func _delivered(new_letter: bool) -> void:
	turn("letter","DELIVERED" if new_letter else "SENT MAIL",_keeper)
	sheet()
	Paper.letter(body,here)
	if new_letter:
		var reward := "+$%d  +  %d XP"%[Book.fee(here),Mail.XP]
		if here!="home": reward += "   /   "+entry.capitalize()+" joins your crew"
		Print.label(body,reward,26,UITheme.GOLD,UITheme.STRONG,true)
	var first: Button
	if here!="home" and GameState.shore.get("friend","")!=here:
		var info := entry.capitalize()+" helps once a night in another district. "+Rounds.perk(here)+" on a street encounter."
		Print.label(body,info,24,UITheme.MINT,UITheme.BODY,true)
		first = Paper.button(body,"Invite "+entry.capitalize()+" along","JoinCrew",_invite,true)
	if here in Book.STOPS and Mail.posted(GameState.shore)==6 and Mail.step(GameState.shore,"home")==0:
		Paper.button(body,"Take the letters home","HomePost",go.bind(Book.route("home","stamp",here)))
	Paper.button(body,"Watch the new show","Watch",_showcase.bind(true),first==null)
	postscript(here)
	var done := Paper.button(body,"Back to the street","ToStreet",_close)
	Paper.button(body,"Letters and crew","OpenBook",_journal.open)
	Navigation.push(self,first if first else done)


func _showcase(sent: bool) -> void:
	turn("show",Book.name_of(here).to_upper(),_delivered.bind(false) if sent else _keeper)
	var title := Print.row(root_col)
	Print.label(title,Book.venue(here),43,UITheme.PAPER,UITheme.DISPLAY,true)
	Print.label(title,"DRAG TO TURN",22,Book.ink(here),UITheme.HEAD)
	var show := Showcase.new()
	show.mount(root_col,here,_city.DISTRICT_MUSIC[here])
	Navigation.push(self,show._effect)


func _invite() -> void:
	if not Mail.invite(GameState,here):
		fail()
		return
	Audio.sfx("link")
	_delivered(false)
	say(entry.capitalize()+" will meet you when you leave "+Book.name_of(here)+".",UITheme.MINT)


func _advance(expected: int, choice: int) -> void:
	var views := ["counter","testimony","bench","confirm"]
	if not _active or _page!=views[expected] or (expected==3 and choice!=_seal): return
	var who := "ida" if expected==1 and here=="home" else entry
	if not Mail.advance(GameState,_city.current_district_id,here,who,expected,choice):
		fail()
		return
	if expected<3: tracking.emit()
	_question = false
	Audio.sfx("win" if expected==3 else "turnstile" if expected==0 else "link")
	match expected:
		0,2: _keeper(expected==2)
		1: _clue()
		3: _delivered(true)


func _encounter() -> void:
	var scene := Rounds.scene(GameState,here)
	var which := Rounds.picked(GameState,here)
	var stage := Mail.step(GameState.shore,here)
	var guest := Book.guest(here)
	var cancel := _close
	if here=="home": cancel = _keeper
	if stage==1: cancel = _testimony
	turn("encounter","NIGHT %d   /   "%_day+Book.name_of(here).to_upper(),cancel,"Close" if cancel==_close else "Back")
	sheet()
	Paper.portrait(body,here,guest)
	preload("res://scripts/nightline/shore/closeup.gd").new().place(body.get_node("Postcard"),here,_card,which)
	album.offer(_encounter)
	var call := Rounds.offer(GameState,here)
	if which==2:
		Ink.tag(body,scene[0]+"   /   "+call[1])
		Ink.voice(body,call[0],call[2])
		Ink.voice(body,guest,call[3],UITheme.GOLD)
	else: Paper.speak(body,scene[1] if which==-1 else scene[3+which*2],scene[0].to_upper())
	var first: Button
	if which==-1:
		var assist := Rounds.assist(GameState,here)
		if assist!="":
			var friend := Rounds.companion(GameState,here)
			var bonus := Rounds.favour(friend)
			var words: String = bonus[0] if assist==bonus[1] else friend.capitalize()+" teaches you a trick."
			Print.label(body,words+"   /   "+Rounds.RATE[assist],23,UITheme.MINT,UITheme.STRONG,true)
		if Rounds.can_call(GameState,here):
			var verb := "Ask " if Rounds.companion(GameState,here)==call[0] else "Call "
			Paper.button(body,verb+call[0].capitalize()+"    /    "+call[1],"AskCrew",_call_in.bind(call[0]))
		for i in 2:
			var offer := Rounds.Tips.quote(here,_card,i)
			var btn := Paper.button(body,scene[2+i*2]+"\n"+offer,"Answer%d"%i,_choose.bind(i))
			btn.add_theme_font_size_override("font_size",27)
			btn.custom_minimum_size.y = 107
			btn.disabled = i>GameState.energy
			if i==0: first = btn
			if btn.disabled: Print.label(body,"Out of energy. You can still help for free.",23,UITheme.GOLD,UITheme.STRONG,true)
			else:
				var tip := Rounds.Tips.detail(GameState,here,_card,i)
				if tip!="": Print.label(body,tip,23,UITheme.MUTED,UITheme.BODY,true)
	else:
		var line: String = "Helped tonight   /   "+Rounds.Tips.quote(here,_card,which)
		if _bonus!="": line += "   /   "+_bonus
		Print.label(body,line,25,UITheme.GOLD,UITheme.STRONG,true)
		if stage==1: first = Paper.button(body,"Back to "+Book.title(here),"ToStory",_testimony,true)
		elif stage==2: first = Paper.button(body,"Review your lead","CheckClue",_clue,true)
		elif here in Book.CASES and stage<4 and Mail.open_case(GameState,here):
			first = Paper.button(body,Book.title(here),"LocalLetter",_journal.detail.bind(here))
	var tonight := Paper.button(body,"Who else is up?","OpenTonight",_journal.open.bind(1))
	Navigation.push(self,first if first else tonight)


func _call_in(who: String) -> void:
	if not _active or _page!="encounter" or Rounds.picked(GameState,here)!=-1: return
	if not Rounds.can_call(GameState,here) or Rounds.offer(GameState,here)[0]!=who: return
	turn("call","TONIGHT   /   "+Book.name_of(here).to_upper(),_encounter)
	sheet()
	var guest := Book.guest(here)
	var call := Rounds.offer(GameState,here)
	Ink.duo(body,guest,who,Book.ink(here))
	Ink.title(body,Rounds.scene(GameState,here)[0])
	Ink.voice(body,guest,Rounds.scene(GameState,here)[1])
	Ink.voice(body,who,call[2],UITheme.GOLD)
	if Rounds.companion(GameState,here)!=who:
		Ink.story(body,"A single call. Your walking and radio partners stay with you.",UITheme.MUTED,24)
	var line := Rounds.Tips.quote(here,_card,2)
	var help := Rounds.assist(GameState,here)
	if help!="": line += "   /   "+Rounds.companion(GameState,here).capitalize()+" "+Rounds.RATE[help]
	var tip := Rounds.Tips.detail(GameState,here,_card,2)
	if tip!="": Ink.story(body,tip,UITheme.MUTED,24)
	var first := Paper.button(body,call[1]+"\n"+line,"Answer2",_choose.bind(2,who),true)
	first.custom_minimum_size.y = 107
	Paper.button(body,"See the other choices","ReturnToGuest",_encounter)
	Navigation.push(self,first)


func _choose(choice: int, caller := "") -> void:
	var expected := "call" if choice==2 else "encounter"
	if not _active or _page!=expected or Rounds.picked(GameState,here)!=-1: return
	var help := Rounds.assist(GameState,here)
	var friend := Rounds.companion(GameState,here)
	if not Rounds.choose(GameState,_city.current_district_id,here,_day,_card,choice,caller):
		fail()
		return
	if help!="": _bonus = friend.capitalize()+" "+Rounds.RATE[help]
	Audio.sfx("cash" if choice else "link")
	_encounter()


func _cancel() -> void:
	if _active and _return.is_valid(): _return.call()


func _stop_recording() -> void:
	if is_instance_valid(Audio) and Audio.on_air!="" and find_child("Radio_"+Audio.on_air,true,false):
		Audio.stop_radio()


func _input(event: InputEvent) -> void:
	if _active and Navigation.page()==self and event.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled()
		_cancel()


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
