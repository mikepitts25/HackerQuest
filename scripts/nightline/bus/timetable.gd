extends Control
## One modal owns the clock, the public timetable, crew trips and the
## local conversations. A distant portrait can only give you directions.
const Bus := preload("res://scripts/nightline/bus/service.gd")
const R := Bus.Roster
const Seats := Bus.Seats
const Dispatch := preload("res://scripts/nightline/bus/dispatch.gd")
const Book := Bus.Film.Book
const Ink := preload("res://scripts/nightline/bus/printshop.gd")
const Print := Ink.Print
const CaseBook := preload("res://scripts/nightline/bus/casebook.gd")
const TABS := ["Stops","Riders","Crew"]
var city: Node
var here := ""
var shift := -1
var body: VBoxContainer
var back: Button
var page := ""
var report: Label
var _head: VBoxContainer
var _back: Callable
var _active := false
var _topic := ""
var _tab: Button
var dispatch: Dispatch
var weather: CaseBook
var _previous := ""


func open(world: Node, point: Area3D = null, passenger := "", interview := "") -> void:
	name = "Timetable"
	city = world
	dispatch = Dispatch.new(self)
	weather = CaseBook.new(self)
	here = city.current_district_id
	shift = Bus.run(GameState)
	_active = true
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	theme = UITheme.theme()
	mouse_filter = Control.MOUSE_FILTER_STOP
	GameState.lock_ui()
	Audio.sfx("ui_open")
	Print.background(self)
	_head = Print.column(Print.frame(self,26,742),14)
	if passenger!="":
		arrived(passenger)
		return
	if not point:
		stops()
		return
	var walker: String = point.get_meta("bus_rider","")
	var now := Bus.street_time(GameState)
	var chatting := now>=34.21 and now<63.
	# Small rooms can put a job within reach of both the door and the
	# worker. A deliberate tap on the worker still opens their own route.
	if walker!="" and (not chatting or not at_stop()): rider(walker,close_book)
	elif at_stop() and chatting:
		if not weather.resume(interview): meeting()
	else: arrival()


func at_stop() -> bool:
	return _active and is_instance_valid(city.bus_stop) and here==city.current_district_id \
		and Bus.local(GameState,here,shift) and city.player.in_reach(city.bus_stop.target)


func turn(view: String, heading: String, cancel: Callable, tab := -1) -> void:
	_end_call()
	if view not in ["work","trip"]: _silence()
	page = view
	_back = cancel
	Print.clear(_head)
	var bar := Print.row(_head,16)
	Print.label(bar,heading,29,UITheme.GOLD,UITheme.HEAD,true)
	back = Ink.end_key(bar,"Close" if cancel==close_book else "Back","BusBack",_cancel,"Close night bus" if cancel==close_book else "Back",124.)
	_tab = null
	if tab>=0:
		var tabs := Print.row(_head)
		for j in TABS.size():
			var btn := Ink.key(tabs,TABS[j],"Bus"+TABS[j],[stops,regulars,crew][j])
			Print.select(btn,j==tab)
			if tab==j: _tab = btn
		Navigation.horizontal(tabs)
	var scroll := ScrollContainer.new()
	scroll.name = "BusScroll"
	scroll.follow_focus = true
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll.size_flags_vertical = SIZE_EXPAND_FILL
	_head.add_child(scroll)
	body = Print.column(scroll,16)
	report = Ink.story(_head,"",UITheme.CORAL,24)
	report.name = "BusMessage"
	report.hide()


func focus(key := "") -> void:
	var pick := body.find_child(key,true,false) as Button if key!="" else null
	if not pick or pick.disabled: pick = _tab if _tab else back
	Navigation.push(self,pick)
	if not body.is_ancestor_of(pick): return
	# Following focus while a long answer wraps can move the pictures
	# off the top of a fresh page. Keep them if the action also fits.
	await get_tree().process_frame
	if not is_inside_tree() or not is_instance_valid(pick): return
	await get_tree().process_frame
	if not is_instance_valid(pick) or not _active or not pick.has_focus() or not body.is_ancestor_of(pick): return
	var scroll := body.get_parent() as ScrollContainer
	if pick.get_global_rect().end.y+scroll.scroll_vertical<=scroll.get_global_rect().end.y:
		scroll.scroll_vertical = 0


func say(words: String, color := UITheme.CORAL) -> void:
	report.text = words
	report.add_theme_color_override("font_color",color)
	report.show()


func fail() -> void:
	say("Couldn’t save. Check free space and try again. Your place is safe.")


func stops(turn_index := -1, active_key := "") -> void:
	turn("stops","NIGHT BUS   /   NIGHT %d"%GameState.day,close_book,0)
	var n := shift if turn_index<0 else turn_index
	var strip := Print.row(body)
	var names := Print.column(strip,2)
	Ink.tag(names,"Now" if n==shift else "Meet on run %d of 4"%(n+1),UITheme.MINT)
	Ink.title(names,R.RUNS[n])
	Ink.end_key(strip,"Next run","NextRun",stops.bind((n+1)%4,"NextRun"),"Preview "+R.RUNS[(n+1)%4],157.)
	Ink.story(body,"Meet at a stop or ride along. The clock pauses here. Waiting for a run is free and keeps the same night.",UITheme.MUTED,24)
	var zones := R.STOPS.duplicate()
	if here in zones:
		zones.erase(here)
		zones.push_front(here)
	for zone: String in zones:
		var cast := R.pair(zone,n)
		var picked := Bus.chosen(GameState,zone,n)
		var place := Book.name_of(zone)
		var tag: String = cast[0].capitalize()+" & "+cast[1].capitalize()
		var row := Print.row(Print.box(body,UITheme.GLASS,14,Book.ink(zone) if here==zone else Color.TRANSPARENT),13)
		var heads := Print.row(row,3)
		heads.size_flags_vertical = SIZE_SHRINK_CENTER
		for who: String in cast: Print.image(heads,Print.face(who),Vector2(76,88))
		var note := Print.column(row,4)
		Ink.tag(note,place,Book.ink(zone))
		Print.label(note,tag,26,UITheme.PAPER,UITheme.STRONG,true)
		var title: String = Bus.Scenes[R.key(zone,n)].title
		Ink.story(note,("Met   /   " if picked!=-1 else "")+title,UITheme.MUTED,22)
		var why := Bus.gate(GameState,here,zone)
		var text := "Meet" if why=="" else "Gate"
		Ink.end_key(row,text,"Stop_"+zone,go.bind(zone,n),text+" at "+place+" with "+tag)
	Ink.tag(body,"%d of 32 meetings   /   %s"%[GameState.bus.get("chats",{}).size(),R.RUNS[shift]])
	focus(active_key)


func go(zone: String, n: int, with_friend := "", interview := "") -> void:
	if not _active or here!=city.current_district_id: return
	var why := Bus.gate(GameState,here,zone)
	if why!="":
		say(why,UITheme.GOLD)
		return
	if not Bus.meet(GameState,here,zone,n):
		fail()
		return
	shift = n
	if here==zone and at_stop():
		if with_friend!="": dispatch.trip(with_friend,meeting)
		elif not weather.resume(interview): meeting()
		return
	if interview!="": city.bus_interview = {"zone":zone,"shift":n,"subject":interview}
	close_book()
	city.follow(Bus.station(zone))


func regulars(active_key := "") -> void:
	turn("riders","NIGHT BUS   /   "+R.RUNS[shift].to_upper(),close_book,1)
	Ink.title(body,"Where is everyone?")
	weather.entry(body,regulars)
	Ink.story(body,"Pick a rider to see their route and what happened at the last stop.",UITheme.MUTED,25)
	for who: String in R.RIDERS:
		var visit := R.route(who,shift)
		var row := Print.row(Print.box(body,UITheme.GLASS,14),14)
		Print.image(row,Print.face(who),Vector2(118,118)).size_flags_vertical = SIZE_SHRINK_CENTER
		var text := Print.column(row,3)
		Print.label(text,who.capitalize()+"   /   "+R.JOBS[who],25,UITheme.PAPER,UITheme.STRONG,true)
		Ink.tag(text,Book.name_of(visit.zone),Book.ink(visit.zone))
		Ink.story(text,visit.duty,UITheme.MUTED,24)
		Ink.end_key(row,"Route","Rider_"+who,rider.bind(who,regulars.bind("Rider_"+who)),"Route for "+who.capitalize())
	focus(active_key)


func rider(who: String, cancel: Callable) -> void:
	turn("rider",R.JOBS[who].to_upper(),cancel)
	var row := Print.row(body,18)
	Print.image(row,Print.face(who),Vector2(164,164)).size_flags_vertical = SIZE_SHRINK_CENTER
	var text := Print.column(row,4)
	text.alignment = BoxContainer.ALIGNMENT_CENTER
	Ink.title(text,who.capitalize(),52)
	Ink.story(text,R.DUTY[who][shift])
	var care := _visit_card(who,cancel)
	_recall(who)
	weather.voice(who)
	var keepsake := Seats.rider_memory(GameState.bus,who)
	if keepsake!="":
		var memo := Print.column(Print.box(body,UITheme.WELL,15),6)
		Ink.tag(memo,"One more seat")
		Ink.story(memo,"“"+keepsake+"”")
	for offset in 4:
		var n := (shift+offset)%4
		var plan := R.route(who,n)
		var panel := Print.column(Print.box(body,UITheme.GLASS,15,Book.ink(plan.zone) if offset==0 else Color.TRANSPARENT),7)
		Ink.tag(panel,("Now" if offset==0 else R.RUNS[n])+"   /   "+Book.name_of(plan.zone),Book.ink(plan.zone))
		var detail := Print.row(panel,16)
		Print.image(detail,Print.face(plan.other),Vector2(94,94)).size_flags_vertical = SIZE_SHRINK_CENTER
		var copy := Print.column(detail,3)
		Ink.story(copy,plan.duty,UITheme.PAPER,26)
		Ink.story(copy,"With "+plan.other.capitalize(),UITheme.MUTED,23)
		var where := Book.name_of(plan.zone)
		var why := Bus.gate(GameState,here,plan.zone)
		if why!="":
			Ink.end_key(detail,"Gate","MeetAt%d"%n,go.bind(plan.zone,n),"Gate at "+where)
		else:
			var visit := Print.row(panel,13)
			var stop := Ink.key(visit,"Bus stop","MeetAt%d"%n,go.bind(plan.zone,n))
			stop.accessibility_name = "Meet "+who.capitalize()+" at the "+where+" bus stop"
			var drop := Ink.key(visit,"At work","Shift%d"%n,_drop_by.bind(who,n))
			drop.accessibility_name = "Visit "+who.capitalize()+" at work in "+where
			if care!="" and n==shift: drop.disabled=true
			Navigation.horizontal(visit)
	focus(care if care!="" else "MeetAt%d"%shift)


func _at_work(who: String) -> bool:
	if not city.bus_stop or not Bus.local(GameState,here,shift): return false
	for person in city.bus_stop.riders:
		if person.who==who and person.working and city.player.in_reach(person.area): return true
	return false


func _drop_by(who: String, n: int) -> void:
	if not _active or page!="rider" or here!=city.current_district_id: return
	var zone := R.place(who,n)
	var why := Bus.gate(GameState,here,zone)
	if why!="":
		say(why,UITheme.GOLD)
		return
	if not Bus.visit(GameState,here,n,who):
		fail()
		return
	close_book()
	city.follow({"zone":zone,"key":"shift_"+who})


func _visit_card(who: String, cancel: Callable) -> String:
	if not _at_work(who): return ""
	var chat: Array = Bus.Breaks[who][shift]
	var helper: String = chat[0]
	var card := Print.column(Print.box(body,UITheme.WELL,15),11)
	Ink.tag(card,"On shift   /   "+Book.name_of(here))
	Ink.voice(card,who,chat[1])
	if Bus.Film.active(GameState)==helper:
		Ink.voice(card,helper,chat[2],UITheme.GOLD)
	elif Bus.Film.can_join(GameState,helper):
		var summon := "Call and bring " if helper in Bus.Film.Story.CREW else "Bring "
		Ink.key(card,summon+helper.capitalize(),"OnBreak",_invite.bind(who,helper,cancel),true)
		return "OnBreak"
	else:
		Ink.story(card,"Bring "+helper.capitalize()+" here once you’re on the same crew.",UITheme.MUTED,24)
	Ink.key(card,"Back to the street","WorkStreet",close_book)
	return "WorkStreet"


func _invite(who: String, friend: String, cancel: Callable) -> void:
	if not _active or page!="rider" or not _at_work(who) or friend!=Bus.Breaks[who][shift][0]: return
	if not Bus.Film.bring(GameState,friend):
		fail()
		return
	rider(who,cancel)


func _recall(who: String) -> void:
	var note := Bus.memory(GameState,who,shift)
	if note.is_empty(): return
	var box := Print.column(Print.box(body,UITheme.WELL,15),7)
	Ink.tag(box,"After "+Book.name_of(note.zone)+"   /   "+note.other.capitalize(),UITheme.MINT)
	Ink.story(box,"“"+note.line+"”")


func arrival() -> void:
	if not at_stop():
		stops()
		return
	turn("arrival","NIGHT BUS   /   "+R.RUNS[shift].to_upper(),close_book)
	var pair := R.pair(here,shift)
	Ink.duo(body,pair[0],pair[1],Book.ink(here))
	Ink.title(body,Book.name_of(here))
	for who: String in pair:
		Ink.voice(body,who,R.DUTY[who][shift])
	Ink.story(body,"They’ll meet here before the next departure. You can wait for them without spending energy or changing nights.",UITheme.MUTED,24)
	Ink.key(body,"Wait for "+pair[0].capitalize()+" and "+pair[1].capitalize(),"Wait",go.bind(here,shift),true)
	dispatch.offer(arrival)
	dispatch.local_line(arrival)
	Ink.key(body,"Timetable","Board",stops)
	focus("Wait")


func meeting(just_answered := false) -> void:
	if not at_stop():
		stops()
		return
	turn("meeting",Book.name_of(here).to_upper()+"   /   "+R.RUNS[shift].to_upper(),close_book)
	var pair := R.pair(here,shift)
	_topic = R.key(here,shift)
	var scene: Dictionary = Bus.Scenes[_topic]
	var answer := Bus.chosen(GameState,here,shift)
	var who: String = pair[0]
	var other: String = pair[1]
	Ink.duo(body,who,other,Book.ink(here),scene.prop)
	var partner := dispatch.offer(meeting)
	Ink.title(body,scene.title)
	if not just_answered:
		if answer!=-1: Ink.tag(body,"Since you last met")
		var talk := Bus.lines(GameState,_topic)
		var dialog := Print.column(body,10)
		for j in 4:
			var line := Print.row(dialog,16)
			var label := Print.label(line,pair[j%2].capitalize(),24,UITheme.GOLD if not j%2 else UITheme.MINT,UITheme.STRONG)
			label.custom_minimum_size.x = 85.
			Ink.story(line,talk[j],UITheme.TEXT,27)
	if answer==-1:
		Ink.tag(body,"Join in   /   They’ll remember this")
		for i in 2:
			Ink.key(body,scene.offers[i][0],"Reply%d"%i,_accept.bind(_topic,i))
	else:
		var panel := Print.column(Print.box(body,UITheme.WELL,16),7)
		Ink.tag(panel,"You   /   "+scene.offers[answer][0])
		if just_answered:
			Ink.voice(panel,who,scene.offers[answer][1])
			Ink.story(body,"Catch their next bus to hear how it went.",UITheme.MUTED,24)
	dispatch.local_line(meeting)
	Ink.key(body,"Ride with a regular","Departures",departures,true)
	var buttons := Print.row(body)
	for person: String in pair:
		Ink.key(buttons,person.capitalize()+"’s route","Schedule_"+person,rider.bind(person,meeting))
	Navigation.horizontal(buttons)
	weather.at_door()
	Ink.key(body,"Timetable","Board",stops)
	Ink.key(body,"Crew trips","WithCrew",crew)
	focus(partner if partner!="" else ("Reply0" if answer==-1 else "Departures"))


func _accept(topic: String, choice: int) -> void:
	if not at_stop() or page!="meeting" or topic!=_topic: return
	if not Bus.reply(GameState,here,shift,R.pair(here,shift),choice):
		fail()
		return
	Audio.sfx("link")
	meeting(true)


func departures() -> void:
	if not at_stop(): return
	turn("departures","NEXT BUS   /   "+R.RUNS[(shift+1)%4].to_upper(),meeting)
	Ink.panel(body,0)
	Ink.title(body,"Where to?")
	Ink.story(body,"It’s a free ride. Your night, jobs and energy stay the same.",UITheme.MUTED,25)
	var first := ""
	for who: String in R.pair(here,shift):
		var next := R.route(who,(shift+1)%4)
		var dest := Book.name_of(next.zone)
		var panel := Print.column(Print.box(body,UITheme.GLASS,17,Book.ink(next.zone)),15)
		var card := Print.row(panel,17)
		Print.image(card,Print.face(who),Vector2(134,134)).size_flags_vertical = SIZE_SHRINK_CENTER
		var copy := Print.column(card,4)
		Ink.tag(copy,who.capitalize()+"   /   Meet "+next.other.capitalize(),Book.ink(next.zone))
		Ink.title(copy,dest,36)
		Ink.story(copy,next.duty,UITheme.TEXT,25)
		var why := Bus.gate(GameState,here,next.zone)
		var btn := Ink.key(panel,"Ride with "+who.capitalize(),"Board_"+who,_ride.bind(who,next.zone),why=="")
		if why!="":
			Ink.story(panel,why,UITheme.GOLD,24)
			btn.disabled = true
		elif first=="": first = btn.name
	Ink.key(body,"Other runs","MoreRuns",stops)
	focus(first if first!="" else "MoreRuns")


func _ride(who: String, dest: String) -> void:
	if not at_stop() or page!="departures": return
	_depart(who,dest)


func ride_together(who: String) -> void:
	if not at_stop() or page!="trip" or dispatch.selected!=who: return
	if not Seats.working(GameState,here,shift,who,Seats.BOARD): return
	_depart(Seats.passenger(who),Seats.arrival(who).zone)


func take_express(dest: String, n: int, who: String) -> void:
	if not at_stop() or page!="express": return
	var why := Bus.gate(GameState,here,dest)
	if why!="":
		say(why,UITheme.GOLD)
		return
	_depart(who,dest,n)


func _depart(who: String, dest: String, run_index := -1) -> void:
	city.bus_stop.boarding = true
	var ok := Bus.ride(GameState,here,shift,who,dest) if run_index==-1 else Bus.express(GameState,here,shift,dest,run_index,who)
	if not ok:
		city.bus_stop.boarding = false
		fail()
		return
	close_book()
	city.ride_bus(who,dest)


func arrived(who: String) -> void:
	turn("arrived","ARRIVED   /   "+Book.name_of(here).to_upper(),close_book)
	var visit := R.route(who,shift)
	Ink.duo(body,who,visit.other,Book.ink(here))
	Ink.title(body,who.capitalize()+"   /   "+R.RUNS[shift],39)
	_recall(who)
	Ink.tag(body,"Next on the route")
	Ink.voice(body,who,visit.duty+"   /   Meet "+visit.other.capitalize())
	var partner := dispatch.offer(arrived.bind(who),who)
	Ink.key(body,"Step off the bus","OffTheBus",close_book,partner=="")
	Ink.key(body,"Wait for the meeting","Wait",go.bind(here,shift))
	Ink.key(body,"See the whole route","Itinerary",rider.bind(who,arrived.bind(who)))
	focus(partner if partner!="" else "OffTheBus")


func crew() -> void:
	dispatch.crew()


func spin() -> void:
	if _previous!="" or Audio.current_track()=="night_bus": return
	_previous = Audio.current_track()
	Audio.music("night_bus")


func _end_call() -> void:
	# Removing a scroller can take its radio button out of the tree
	# without a visibility change. End only this page’s recording.
	if is_instance_valid(Audio) and Audio.on_air!="" and find_child("Radio_"+Audio.on_air,true,false):
		Audio.stop_radio()


func _silence() -> void:
	if _previous=="": return
	if is_instance_valid(Audio) and Audio.current_track()=="night_bus": Audio.music(_previous)
	_previous = ""


func _cancel() -> void:
	if _active and _back.is_valid(): _back.call()


func _input(event: InputEvent) -> void:
	if _active and Navigation.page()==self and event.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled()
		_cancel()


func close_book() -> void:
	if not _active: return
	_active = false
	_end_call()
	_silence()
	hide()
	# A still ride opens its arrival card in this same frame.
	name = "Departed"
	GameState.unlock_ui()
	queue_free()


func _exit_tree() -> void:
	_end_call()
	_silence()
	if _active and is_instance_valid(GameState): GameState.unlock_ui()
