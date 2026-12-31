extends RefCounted
## Crew trips share the timetable's one modal, focus scope and clock.
const Bus := preload("res://scripts/nightline/bus/service.gd")
const R := Bus.Roster
const Film := Bus.Film
const Book := Film.Book
const Seats := Bus.Seats
const Ink := preload("res://scripts/nightline/bus/printshop.gd")
const Print := Ink.Print
const Salon := preload("res://scripts/nightline/bus/salon.gd")
const Desk := preload("res://scripts/nightline/bus/punch_desk.gd")
const TITLES := ["Meet","Punch","Ride","Finish","View"]
const FARES := ["Public timetable","Request bells"]
var page: Control
var selected := ""
var desk: Desk
var _return: Callable


func _init(book: Control) -> void:
	page = book
	desk = Desk.new(page)


func _rank(who: String) -> int:
	if not Film.can_join(GameState,who): return 4
	var step := Seats.stage(GameState.bus,who)
	if step==Seats.DONE: return 5
	if Film.active(GameState)==who: return 0
	if step>0: return 1
	return 2 if Seats.origin(who).zone==page.here else 3


func crew(restore := "") -> void:
	page.turn("crew","NIGHT BUS   /   CREW",page.close_book,2)
	var count := Seats.done(GameState.bus)
	var active := Film.active(GameState)
	var mode := Seats.mandate(GameState.bus)
	var body: Control = page.body
	Ink.panel(body,mode+1)
	var bar := Print.row(body)
	Ink.title(bar,"One more seat")
	var tally := Print.label(bar,"%d / 10"%count,29,UITheme.GOLD,UITheme.HEAD)
	tally.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	if mode==-1:
		Ink.story(body,"Axiom counts tickets. We count people. Punch a guest pass with a friend, then ride together and give someone a seat.",UITheme.TEXT,26)
		if Seats.ready(GameState.bus,GameState.line_history):
			Ink.key(body,"A call from Pix","Vote",hearing.bind(page.crew),true)
		else:
			Ink.story(body,"Finish three trips and all six tickets on Nine for a vote on the new express.",UITheme.MINT,24)
	else:
		Ink.key(body,"The tenth light" if count==10 else FARES[mode],"Vote",hearing.bind(page.crew),true)
		if page.at_stop(): Ink.key(body,"Take the express","Express",express.bind(page.crew))
	page.weather.entry(body,page.crew)
	var order := Seats.JOBS.keys()
	order.sort_custom(func(a: String,b: String) -> bool: return _rank(a)<_rank(b))
	var was := -1
	for who: String in order:
		var step := Seats.stage(GameState.bus,who)
		var known := Film.can_join(GameState,who)
		var rank := _rank(who)
		if rank!=was and rank>=4:
			Ink.tag(body,"Still to recruit" if rank==4 else "On board")
		was = rank
		var place := Seats.target(GameState.bus,who)
		var tint := Book.ink(place.zone) if known else UITheme.MUTED
		var panel := Print.box(body,UITheme.GLASS if known else UITheme.WELL,14,tint if rank==0 else Color.TRANSPARENT)
		var row := Print.row(panel,13)
		var icon := Print.image(row,Print.face(who),Vector2(101,107))
		icon.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		if not known: icon.modulate = Color("999db4")
		var title := Print.column(row,3)
		Ink.tag(title,who.capitalize()+("   /   With you" if active==who else "   &   "+place.who.capitalize()),tint)
		Print.label(title,Seats.JOBS[who].title,28,UITheme.PAPER,UITheme.STRONG,true)
		var note: String = Book.name_of(place.zone)+"   /   "+R.RUNS[place.run]
		if not known: note = "The B-side" if who in Film.Story.CREW else "Return Mail"
		if step==Seats.DONE: note = Seats.result(GameState.bus,who)[2]
		Ink.story(title,note,UITheme.MUTED,23)
		var label: String = TITLES[step] if known else "Info"
		var id := "Trip_"+who
		var btn := Ink.end_key(row,label,id,trip.bind(who,crew.bind(id)),label+"   /   "+who.capitalize())
		if rank==0: Print.paint(btn,UITheme.GOLD)
	page.focus(restore)


# A link to a named meeting always shows who would take over the radio.
# A local pairing can start directly, including after a saved draft.
func offer(cancel: Callable, passenger := "") -> String:
	var initial := ""
	for who: String in Seats.calls(GameState,page.here,page.shift):
		if passenger!="" and (Seats.passenger(who)!=passenger or Seats.stage(GameState.bus,who)!=Seats.ARRIVE): continue
		var step := Seats.stage(GameState.bus,who)
		var name := who.capitalize()
		var label: String = "Bring "+name if Film.active(GameState)!=who else ["Meet "+name,"Punch with "+name,"Ride with "+name,"Finish with "+name][step]
		var btn := Ink.key(page.body,label+"    /    "+Seats.JOBS[who].title,"Local_"+who,trip.bind(who,cancel),Film.active(GameState)==who)
		if Film.active(GameState)==who: initial = btn.name
	return initial


func trip(who: String, cancel: Callable) -> void:
	selected = who
	_return = cancel
	_show()


func _present() -> bool:
	return page.at_stop() and Seats.working(GameState,page.here,page.shift,selected,Seats.stage(GameState.bus,selected))


func _show() -> void:
	var who := selected
	var entry := Seats.origin(who)
	var stage := Seats.stage(GameState.bus,who)
	var job: Dictionary = Seats.JOBS[who]
	var rider: String = job.rider
	if stage==Seats.WORK and _present():
		desk.lay_out(who,_plan,_show)
		return
	page.turn("trip","ONE MORE SEAT   /   "+who.to_upper(),_return)
	var body: Control = page.body
	if stage==Seats.DONE or (stage==Seats.ARRIVE and _present()):
		Salon.new().mount(body,who,Seats.mark(GameState.bus,who))
	else: Ink.duo(body,who,rider,Book.ink(entry.zone))
	Ink.title(body,job.title)
	Ink.tag(body,Book.name_of(entry.zone)+"   to   "+Book.name_of(entry.next)+"   /   "+R.RUNS[entry.run])
	if stage==Seats.DONE:
		var result := Seats.result(GameState.bus,who)
		Ink.tag(body,"You   /   "+result[0],UITheme.MINT)
		Ink.voice(body,rider,result[1])
		_keepsake(result[2])
		return
	if not Film.can_join(GameState,who) or not _present():
		_plan_body()
		return
	match stage:
		0:
			Ink.voice(body,rider,job.ask)
			Ink.voice(body,who,Seats.thread(GameState,who)+" "+job.offer,UITheme.GOLD)
			Ink.key(body,"Punch a guest pass with "+who.capitalize(),"StartPass",_start.bind(who),true)
			page.focus("StartPass")
		Seats.BOARD:
			Ink.tag(body,"Valid for two   /   "+rider.capitalize()+" and guest",UITheme.MINT)
			Ink.voice(body,rider,job.ride)
			var why := Bus.gate(GameState,page.here,entry.next)
			if why!="":
				Ink.story(body,why+" Your transfer will keep.",UITheme.GOLD)
				Ink.key(body,"Back to crew","TripList",page.crew)
				page.focus("TripList")
			else:
				Ink.key(body,"Ride to "+Book.name_of(entry.next),"RideTogether",page.ride_together.bind(who),true)
				page.focus("RideTogether")
		Seats.ARRIVE:
			Ink.tag(body,"Arrived   /   "+Book.name_of(entry.next),UITheme.MINT)
			Ink.voice(body,who,job.find,UITheme.GOLD)
			Ink.tag(body,"Choose what stays on the bus")
			for i in 2:
				Ink.key(body,job.ends[i][0],"FinishPass%d"%i,_choose.bind(who,i))
			page.focus("FinishPass0")


func _keepsake(title: String) -> void:
	Ink.tag(page.body,"On board   /   "+title)
	Ink.story(page.body,"Look for the new sign on the roof. "+Seats.passenger(selected).capitalize()+" will remember the trip.",UITheme.MUTED,24)
	var n := Seats.done(GameState.bus)
	var vote := Seats.ready(GameState.bus,GameState.line_history)
	if vote and (n==10 or Seats.mandate(GameState.bus)==-1):
		Ink.key(page.body,"The tenth light" if n==10 else "A call from Pix","Vote",hearing.bind(_show),true)
	Ink.key(page.body,"Crew trips    /    %d of 10"%n,"TripList",page.crew)
	Ink.key(page.body,"Back to the street","StepOff",page.close_book)
	page.focus("Vote" if page.body.find_child("Vote",true,false) else "TripList")


func _plan() -> void:
	page.turn("plan","ONE MORE SEAT   /   "+selected.to_upper(),_return)
	Ink.duo(page.body,selected,Seats.passenger(selected),Book.ink(Seats.origin(selected).zone))
	Ink.title(page.body,Seats.JOBS[selected].title)
	_plan_body()


func _plan_body() -> void:
	var who := selected
	var body: Control = page.body
	var place := Seats.target(GameState.bus,who)
	var actor := who.capitalize()
	var band := who in Film.Story.CREW
	if not Film.can_join(GameState,who):
		var need := "Follow The B-side from Rook’s booth at Low Tide." if band else "Post the letter in "+Book.title(Film.home_of(who))+" to invite "+actor+" along."
		Ink.story(body,"Recruit "+actor+" first. "+need)
		Ink.key(body,"Open The B-side" if band else "See the letter","Recruit",_recruit.bind(who),true)
		page.focus("Recruit")
		return
	var current := Film.active(GameState)
	var stage := Seats.stage(GameState.bus,who)
	if stage==0: Ink.voice(body,place.who,Seats.JOBS[who].ask)
	var where := Book.name_of(place.zone)
	Ink.tag(body,TITLES[stage]+"   /   "+where+"   /   "+R.RUNS[place.run],UITheme.MINT)
	var why := Bus.gate(GameState,page.here,place.zone)
	if why=="" and stage<Seats.ARRIVE: why = Bus.gate(GameState,place.zone,place.next)
	if why!="":
		Ink.story(body,why+" You can come back any time.",UITheme.GOLD,25)
		Ink.key(body,"Crew trips","TripList",page.crew)
		page.focus("TripList")
	elif current!=who:
		var prompt := "Walk with "+actor+(" in place of "+current.capitalize() if current!="" else "")+"."
		if band: prompt += " This puts "+actor+" on your radio too."
		elif GameState.tide.get("partner","")!="": prompt += " Your radio partner stays on air."
		Ink.story(body,prompt,UITheme.TEXT,25)
		Ink.key(body,("Call and bring " if band else "Bring ")+actor,"JoinTrip",_bring.bind(who),true)
		page.focus("JoinTrip")
	elif _present():
		Ink.key(body,"Back to the ticket","ContinuePass",_show,true)
		page.focus("ContinuePass")
	else:
		Ink.story(body,"Head for the bus stop with "+actor+". The right run will wait while you walk there.",UITheme.TEXT,25)
		Ink.key(body,"Meet "+place.who.capitalize()+" in "+where,"MeetTrip",page.go.bind(place.zone,place.run,who),true)
		page.focus("MeetTrip")
	Ink.key(body,"See all trips","AllTrips",page.crew)


func _recruit(who: String) -> void:
	if selected!=who or not page.visible: return
	page.close_book()
	if who in Film.Story.CREW: page.city.open_tide()
	else:
		page.city.open_mail()
		var journal: Node = page.city.get_node_or_null("UILayer/PostOffice")
		if journal: journal.show_letter(Film.home_of(who))


func _bring(who: String) -> void:
	if selected!=who or not page.visible: return
	if not Film.bring(GameState,who):
		page.fail()
		return
	Audio.sfx("link")
	_show()


func _start(who: String) -> void:
	if page.page!="trip" or selected!=who or not _present(): return
	if not Seats.start(GameState,page.here,page.shift,who):
		page.fail()
		return
	_show()


func _choose(who: String, choice: int) -> void:
	if page.page!="trip" or selected!=who or not _present() or Seats.stage(GameState.bus,who)!=Seats.ARRIVE: return
	if not Seats.finish(GameState,page.here,page.shift,who,choice):
		page.fail()
		return
	Audio.sfx("link",.1)
	_show()


func hearing(cancel: Callable) -> void:
	if not Seats.ready(GameState.bus,GameState.line_history): return
	page.turn("vote","ONE MORE SEAT   /   THE VOTE",cancel)
	var mode := Seats.mandate(GameState.bus)
	var body: Control = page.body
	var full := Seats.done(GameState.bus)==Seats.JOBS.size()
	Ink.panel(body,mode+1)
	var voices: int = GameState.line_history.values().count("V")
	if mode==-1:
		Ink.title(body,"The empty column")
		var case := "I put the six voices you saved on the stand. They had to play every one." if voices==6 else "All six receipts say the car was empty. I sat there looking at my sister’s fare."
		if voices>0 and voices<6:
			case = "They read out the fares. Then I played the voices you kept. I made them listen to the gaps."
		Ink.voice(body,"pix",case+" Axiom wanted to cut the last bus on the same count.")
		var witness := ""
		for who: String in Seats.JOBS:
			if Seats.stage(GameState.bus,who)==Seats.DONE:
				witness = who
				break
		Ink.voice(body,witness,"We unfolded the spare seats right there in the hearing. The clerk had to find us a bigger room.",UITheme.GOLD)
		Ink.story(body,"The riders won an express to any open stop. Choose how it runs. The decision stays on your ticket.",UITheme.PAPER,26)
		if page.at_stop():
			Ink.key(body,"Post a public timetable","Mandate0",_vote.bind(0,cancel))
			Ink.story(body,"Meet the next pair as soon as you step off.",UITheme.MUTED,24)
			Ink.key(body,"Hang request bells","Mandate1",_vote.bind(1,cancel))
			Ink.story(body,"Choose any run and see the workers start their rounds.",UITheme.MUTED,24)
			page.focus("Mandate0")
		else:
			var stop: String = page.here if page.here in R.STOPS else Book.stop(page.here)
			if not stop in R.STOPS: stop = "plaza"
			Ink.key(body,"Vote at the "+Book.name_of(stop)+" stop","FindVote",page.go.bind(stop,page.shift),true)
			page.focus("FindVote")
		return
	Ink.title(body,"The tenth light" if full else FARES[mode])
	var line := "Oona painted a line of yellow feet up to every door. On the first run, all the feet had someone standing in them."
	if mode==1: line = "One bell in every window. The first caller was a woman at the end of the pier. She’d been ready to swim."
	Ink.voice(body,"pix",line)
	if full:
		var close := "I sat under the tenth light tonight. Lio’s voice in one ear. Mum snoring in the other." if GameState.line_history.drowned_quarter=="V" else "Mum sat down next to me under the tenth light. We talked about Lio until we missed our stop."
		Ink.voice(body,"alma","Nobody told me there’d be a little seat at the front for me. I brought a folding chair.",UITheme.GOLD)
		Ink.voice(body,"pix",close+" We stayed on for another lap.")
	Ink.tag(body,FARES[mode]+"   /   Express")
	Ink.story(body,"Meet the next pair at any public stop." if mode==0 else "Take the express on any run to catch a rider at work.",UITheme.TEXT,25)
	if page.at_stop():
		Ink.key(body,"Take the express","Express",express.bind(hearing.bind(cancel)),true)
	else:
		Ink.key(body,"Find a bus","FindStops",page.stops,true)
	Ink.key(body,"All trips","AllTrips",page.crew)
	page.focus("Express" if page.at_stop() else "FindStops")


func _vote(index: int, cancel: Callable) -> void:
	if page.page!="vote" or not page.at_stop() or Seats.mandate(GameState.bus)!=-1: return
	if not Seats.decide(GameState,page.here,index):
		page.fail()
		return
	Audio.sfx("carriage",0.)
	hearing(cancel)


func local_line(cancel: Callable) -> void:
	if Seats.mandate(GameState.bus)!=-1:
		Ink.key(page.body,"Take the express","Express",express.bind(cancel))
	elif Seats.ready(GameState.bus,GameState.line_history):
		Ink.key(page.body,"A call from Pix    /    Vote","Vote",hearing.bind(cancel))


func express(cancel: Callable, run := -1) -> void:
	var mode := Seats.mandate(GameState.bus)
	if mode==-1 or not page.at_stop(): return
	page.turn("express","NIGHT BUS   /   EXPRESS",cancel)
	var n: int = (page.shift+1)%4 if run<0 or mode==0 else run
	var bar := Print.row(page.body)
	Ink.title(bar,FARES[mode])
	if mode==1:
		Ink.end_key(bar,"Next run","NextExpress",express.bind(cancel,(n+1)%4),"Preview next run",161.)
	Ink.tag(page.body,R.RUNS[n]+"   /   One stop, no changes",UITheme.MINT)
	Ink.story(page.body,"Arrive in time for the conversation." if mode==0 else "Arrive at the start of this run. Change runs to meet a different pair.",UITheme.TEXT,25)
	for zone: String in R.STOPS:
		if zone==page.here: continue
		var pair := R.pair(zone,n)
		var bar2 := Print.row(Print.box(page.body,UITheme.GLASS,14,Book.ink(zone)),13)
		var heads := Print.row(bar2,3)
		heads.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		for person: String in pair: Print.image(heads,Print.face(person),Vector2(75,88))
		var label := Print.column(bar2,3)
		Ink.tag(label,Book.name_of(zone),Book.ink(zone))
		var cast: String = pair[0].capitalize()+" & "+pair[1].capitalize()
		Ink.story(label,cast)
		var text := "Ride" if Bus.gate(GameState,page.here,zone)=="" else "Gate"
		Ink.end_key(bar2,text,"Direct_"+zone,page.take_express.bind(zone,n,pair[0]),text+"   /   "+Book.name_of(zone)+"   /   "+cast)
	page.focus("NextExpress" if mode==1 else "Direct_"+("plaza" if page.here!="plaza" else "low_tide"))
