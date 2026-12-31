extends RefCounted
## Browsing only. The book can pin a route, request a walking partner or
## return control to the city. Even a familiar face needs a street visit.
const Print := preload("res://scripts/nightline/print.gd")
const Paper := preload("res://scripts/nightline/shore/paper.gd")
const Line := Paper.Line
const Mail := Paper.Mail
const Rounds := preload("res://scripts/nightline/shore/rounds.gd")
const Story := preload("res://scripts/nightline/tide/story.gd")
const Film := preload("res://scripts/nightline/shore/film.gd")
const Walks := preload("res://scripts/nightline/shore/walks.gd")
const Book := Mail.Book
const TABS := ["Letters","Tonight","Crew"]
var page: Control


func _init(parent: Control) -> void:
	page = parent


func open(tab := 0, focus := "") -> void:
	page.turn("book","RETURN MAIL",page.leave_book,"Back" if page.entry!="" else "Close")
	var tabs := Print.row(page.root_col)
	var picked: Button
	for i in TABS.size():
		var tab_button := Paper.button(tabs,TABS[i],"Mail"+TABS[i],open.bind(i,"tab"))
		Print.select(tab_button,i==tab)
		if tab==i: picked = tab_button
	Navigation.horizontal(tabs)
	page.sheet()
	match tab:
		0: _cases()
		1: _tonight()
		2: _crew()
	var initial := page.body.find_child(focus,true,false) as Button if focus!="" and focus!="tab" else null
	Navigation.push(page,initial if initial else picked)


func _cases() -> void:
	var head := Print.row(page.body,16)
	var linked := Mail.posted(GameState.shore)
	var seal := Print.image(head,Print.stamp(8),Vector2(114,114))
	seal.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	var text := Print.column(head,4)
	Print.label(text,"Letters for Nine",40,UITheme.PAPER,UITheme.DISPLAY,true)
	var count := "%d of 6 replies" % linked if linked<6 else "All six replies"
	var prompt := "Answer a relay to meet someone left ashore."
	for zone: String in Book.STOPS:
		if Mail.open_case(GameState,zone) and Mail.step(GameState.shore,zone)<4:
			prompt = "Follow a letter to meet someone left ashore."
			break
	if linked==6: prompt = "Take the bag home to Platform 4B." if Mail.step(GameState.shore,"home")<4 else "There’s a letter for you at home."
	Print.label(text,count+"   /   "+prompt,24,UITheme.TEXT,UITheme.BODY,true)
	var track: String = GameState.shore.get("track","")
	var order := Book.CASES.duplicate()
	# Float the current thread and the local address above the fold.
	for zone in [page.here,track]:
		if zone in order:
			order.erase(zone)
			order.push_front(zone)
	for zone: String in order:
		var step := Mail.step(GameState.shore,zone)
		var ready := Mail.open_case(GameState,zone)
		var tint := Book.ink(zone) if ready else UITheme.MUTED
		var cell := Print.row(Print.box(page.body,UITheme.GLASS if track==zone else UITheme.WELL,14,tint if track==zone else Color.TRANSPARENT),15)
		Paper.mark(cell,zone,101,step!=4)
		var col := Print.column(cell,2)
		col.alignment = BoxContainer.ALIGNMENT_CENTER
		Print.label(col,Book.name_of(zone).to_upper(),21,tint,UITheme.HEAD,true)
		Print.label(col,Book.title(zone),29,UITheme.PAPER,UITheme.STRONG,true)
		var note := "Post six replies" if zone=="home" else "Answer the "+Book.name_of(Book.stop(zone))+" relay"
		if step==4: note = "Sent   /   "+Paper.Letters.result(GameState.shore,zone)[0]
		elif ready:
			note = Mail.objective(GameState,zone,page.here).title
			if track==zone: note = "Tracking   /   "+note
		Print.label(col,note,22,UITheme.MUTED,UITheme.BODY,true)
		var open_btn := Paper.button(cell,"Read" if step==4 else ("Next" if ready else "Info"),"Letter_"+zone,detail.bind(zone))
		_side(open_btn,Book.title(zone))
		if track==zone: Print.paint(open_btn,UITheme.GOLD)


func detail(zone: String, pin_focus := false) -> void:
	page.turn("notes","RETURN MAIL",open.bind(0,"Letter_"+zone))
	page.sheet()
	Paper.chapter(page.body,zone)
	var stage := Mail.step(GameState.shore,zone)
	var first: Button
	if stage==4:
		Paper.letter(page.body,zone)
		first = _route(Mail.objective(GameState,zone,page.here),"Revisit "+Book.venue(zone))
		page.postscript(zone)
		Paper.finding(page.body,zone)
	elif Mail.open_case(GameState,zone):
		var script: Dictionary = Paper.Letters.CASES[zone]
		var who := Book.narrator(zone)
		var note: String = script.job
		if stage==0: note = Paper.Letters.introduction(GameState,zone)
		if stage==2:
			note = script.leads[GameState.shore[zone].lead][1]
			who = Book.guest(zone)
		if stage==3: Paper.finding(page.body,zone)
		else: Paper.speak(page.body,note,who.to_upper()+"    /    "+str(stage+1)+" OF 4")
		var task := Mail.objective(GameState,zone,page.here)
		first = _route(task,task.title)
		var track: bool = GameState.shore.get("track","")==zone
		var pin := Paper.button(page.body,"Pause tracking" if track else "Track on HUD","TrackMail",_pin.bind(zone,not track))
		if pin_focus: first = pin
		if track and not GameState.active_jobs.is_empty():
			Print.label(page.body,"Your job keeps the guide until it’s finished. You can visit this address now.",23,UITheme.MUTED,UITheme.BODY,true)
		Print.label(page.body,"Final reply    /    $%d   +   %d XP"%[Book.fee(zone),Mail.XP],23,UITheme.GOLD,UITheme.STRONG,true)
	else:
		first = _locked(zone)
	Paper.tape(page.body,zone)
	Navigation.push(page,first if first else page.back)


func _locked(zone: String) -> Button:
	var spot := Book.stop(zone)
	if zone=="home":
		Print.label(page.body,"Each of the six stations lights a window on Stamp’s postbox. Send all six letters to open the last envelope.",28,UITheme.TEXT,UITheme.BODY,true)
		for next: String in Book.STOPS:
			if Mail.step(GameState.shore,next)<4: return Paper.button(page.body,"See "+Book.title(next),"NextLetter",detail.bind(next),true)
		return null
	var next_index := Line.next_stop(GameState)
	var next_stop: String = Line.ORDER[next_index] if next_index<6 else spot
	Print.label(page.body,"Answer the relay in "+Book.name_of(spot)+" to start this letter. Either ticket choice opens it.",28,UITheme.TEXT,UITheme.BODY,true)
	if next_index<6:
		var gate := Line.block(GameState,next_index)
		if gate!="":
			Print.label(page.body,gate,26,UITheme.GOLD,UITheme.STRONG,true)
		else:
			var title := "Next relay   /   "+Book.name_of(next_stop)
			return _route({"zone":next_stop,"title":title,"detail":Line.CHAPTERS[next_index].name,"key":"relay"},title)
	return null


func _route(task: Dictionary, text: String) -> Button:
	var gate := Story.gate(GameState,page.here,task.zone)
	var detail: String = task.detail if gate=="" else gate
	Print.label(page.body,detail,24,UITheme.MINT if gate=="" else UITheme.GOLD,UITheme.STRONG,true)
	var title := "Review challenge" if gate!="" else ("Walk to Axiom" if task.key=="passage_corp_datacenter" else text)
	return Paper.button(page.body,title,"VisitAddress",page.go.bind(task),true)


func _pin(zone: String, on: bool) -> void:
	if not Mail.pin(GameState,zone if on else ""):
		page.fail()
		return
	if on: page.tracking.emit()
	Audio.sfx("link")
	detail(zone,true)
	page.say("Tracking "+Book.title(zone)+"." if on else "Tracking paused. Your letter stays here.",UITheme.MINT)


func _side(btn: Button, subject: String) -> void:
	btn.custom_minimum_size.x = 115
	btn.size_flags_horizontal = Control.SIZE_SHRINK_END
	btn.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	btn.accessibility_name = btn.text+"   /   "+subject


func _tonight() -> void:
	Print.label(page.body,"Night %d   /   Around town"%GameState.day,38,UITheme.PAPER,UITheme.DISPLAY,true)
	Print.label(page.body,"Look for a gold envelope. Each neighbour has a new story after you sleep.",25,UITheme.TEXT,UITheme.BODY,true)
	_album(1)
	var order := [page.here]+Book.ZONES.filter(func(z: String) -> bool: return z!=page.here)
	for zone: String in order:
		var who := Book.guest(zone)
		var ready := GameState.district_unlocked(Book.stop(zone))
		var task := Book.route(zone,who,page.here)
		var done := Rounds.picked(GameState,zone)>-1
		var cell := Print.row(Print.box(page.body,UITheme.WELL,14),14)
		Print.image(cell,Print.face(who),Vector2(99,99)).size_flags_vertical = Control.SIZE_SHRINK_CENTER
		var col := Print.column(cell,3)
		col.alignment = BoxContainer.ALIGNMENT_CENTER
		Print.label(col,who.capitalize()+"   /   "+Book.name_of(zone),24,Book.ink(zone),UITheme.STRONG,true)
		var subtitle: String = Rounds.scene(GameState,zone)[0] if ready else "Reach %d REP"%GameData.STATUS_RANKS[GameData.DISTRICTS[Book.stop(zone)].status_req].rep
		if done: subtitle = "Helped   /   "+subtitle
		if Film.active(GameState)==Book.visitor(zone) and Film.choice(GameState.shore,zone)<0: subtitle = "Photo with "+Book.visitor(zone).capitalize()
		Print.label(col,subtitle,23,UITheme.TEXT,UITheme.BODY,true)
		if ready and Rounds.can_call(GameState,zone):
			var friend: String = Rounds.offer(GameState,zone)[0].capitalize()
			if not done or Rounds.picked(GameState,zone)==2:
				Print.label(col,("With " if done else "Can help   /   ")+friend,22,UITheme.MINT,UITheme.STRONG,true)
		var label := "Visit" if ready else "Locked"
		if ready and task.key=="passage_corp_datacenter": label = "To door"
		if ready and Story.gate(GameState,page.here,task.zone)!="": label = "Rival"
		if ready and zone=="home": label = "To post"
		var btn := Paper.button(cell,label,"Knock_"+who,page.go.bind(task))
		_side(btn,who.capitalize())
		btn.disabled = not ready


func _album(tab: int) -> void:
	var title: String = page.album.progress()
	var who := Film.active(GameState)
	var next := Film.destination(who)
	if next!="" and Film.choice(GameState.shore,next)<0: title = "Photo   /   "+who.capitalize()+" & "+Book.guest(next).capitalize()
	Paper.button(page.body,title,"PhotoAlbum",page.album.open_album.bind(open.bind(tab,"PhotoAlbum")))


func _crew() -> void:
	var together: String = GameState.shore.get("friend","")
	var used: bool = GameState.shore.get("team_day",0)==GameState.day
	var radio: String = GameState.tide.get("partner","")
	var current := "Walking alone"
	if radio!="" and GameState.tide.get("together",false):
		current = radio.capitalize()+(" joins outside" if Story.POSTS[radio]==page.here else " is with you")
	if together!="":
		current = Book.host(together).capitalize()+(" joins outside" if together==page.here else " is with you")
	Print.label(page.body,current,37,UITheme.PAPER,UITheme.DISPLAY,true)
	var intro := "Invite one friend after their letter. They meet you outside their own district and help on one encounter per night."
	if used: intro = "Your crew already helped tonight. After you sleep, take a friend to an encounter outside their district."
	Print.label(page.body,intro,25,UITheme.TEXT,UITheme.BODY,true)
	if radio!="": Print.label(page.body,radio.capitalize()+" stays on the radio when you switch.",22,UITheme.MINT,UITheme.STRONG,true)
	if together!="":
		var guide := Book.host(together)
		Paper.button(page.body,"Talk to "+guide.capitalize()+"   /   "+Book.name_of(page.here),"TalkAlong",_talk.bind(guide),true)
	_album(2)
	for zone: String in Rounds.ASSISTS:
		var who := Book.host(zone)
		var ready := Mail.step(GameState.shore,zone)==4
		var walking := together==zone
		var cell := Print.row(Print.box(page.body,UITheme.GLASS,14,Book.ink(zone) if walking else Color.TRANSPARENT),15)
		Print.image(cell,Print.face(who),Vector2(106,106)).size_flags_vertical = Control.SIZE_SHRINK_CENTER
		var col := Print.column(cell,3)
		col.alignment = BoxContainer.ALIGNMENT_CENTER
		Print.label(col,who.capitalize()+"   /   "+Rounds.perk(zone),26,Book.ink(zone),UITheme.STRONG,true)
		var note: String = Book.JOBS[who] if ready else "Finish "+Book.title(zone)
		Print.label(col,note,23,UITheme.TEXT,UITheme.BODY,true)
		var btn := Paper.button(cell,"Go solo" if walking else ("Invite" if ready else "Locked"),"Invite_"+who,_invite.bind(zone,not walking))
		_side(btn,who.capitalize())
		btn.disabled = not ready
	Print.label(page.body,"If a boost would go to waste, your friend teaches you something instead. You get 5 XP.",23,UITheme.MUTED,UITheme.BODY,true)


func _invite(zone: String, on: bool) -> void:
	if not Mail.invite(GameState,zone if on else ""):
		page.fail()
		return
	Audio.sfx("link")
	open(2,"TalkAlong" if on else "Invite_"+Book.host(zone))
	var who := Book.host(zone).capitalize()
	var message := "Meet "+who+" outside "+Book.name_of(zone)+"." if zone==page.here else who+" is walking with you."
	page.say(message if on else "Walking solo. You can invite someone again here.",UITheme.MINT)


func _talk(guide: String, asked := false) -> void:
	if Film.active(GameState)!=guide or not Walks.TALKS.has(guide): return
	var lines: Array = Walks.TALKS[guide][page.here]
	var leave := open.bind(2,"TalkAlong")
	page.turn("company",Book.name_of(page.here).to_upper(),leave)
	page.sheet()
	Paper.portrait(page.body,page.here,guide)
	Paper.speak(page.body,lines[0])
	if asked:
		Print.label(page.body,"YOU   /   "+str(lines[1]),24,UITheme.GOLD,UITheme.STRONG,true)
		Paper.speak(page.body,lines[2])
		var close := Paper.button(page.body,"Back to crew","EndWalk",leave,true)
		_album(2)
		Navigation.push(page,close)
	else:
		var next := Paper.button(page.body,lines[1],"AskAlong",_talk.bind(guide,true),true)
		Navigation.push(page,next)
