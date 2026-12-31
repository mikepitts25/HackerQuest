extends RefCounted
## Report from the street, use the phone for a second opinion, then try
## the two clues together. No dialogue advances until the player taps.
const Bus := preload("res://scripts/nightline/bus/service.gd")
const Case := Bus.Weather
const R := Bus.Roster
const Film := Bus.Film
const Book := Film.Book
const Ink := preload("res://scripts/nightline/bus/printshop.gd")
const Print := Ink.Print
const Listen := Ink.Paper.Listen
const SHOTS := [
	"A yellow handle and a small star stamped into the brass.",
	"A wet stairway with a knotted rope tied to the rail.",
	"A dog runs to the lift with the reel of string.",
	"The little suns painted inside a yellow umbrella.",
]
var page: Control
var _id := ""
var _who := ""
var _guest := ""
var _helper := ""
var _picked := [-1,-1]
var _rows: Array[HBoxContainer] = []
var _commit: Button
var _exit: Callable


func _init(book: Control) -> void:
	page = book


func _open() -> bool:
	return Case.available(GameState.line_history)


func entry(parent: Control, cancel: Callable) -> void:
	var progress := Case.progress(GameState.bus)
	var note := "The Underpass" if not _open() else ("The umbrella" if progress==4 else "%d of 4"%progress)
	Ink.key(parent,"Borrowed Weather   /   "+note,"Weather",start.bind(cancel))


func voice(who: String, context := "") -> void:
	var paper := who in Case.NOTES
	var card := Print.column(Print.box(page.body,UITheme.WELL,14),6)
	var bar := Print.row(card,13)
	if context!="": Print.image(bar,Print.face(who),Vector2(76,76))
	var header := who.capitalize()+"   /   "+context if context!="" else "Borrowed Weather"
	Ink.tag(bar,header+"   /   Note" if paper else header,UITheme.GOLD if paper else UITheme.MINT)
	if not paper:
		var b := Listen.new()
		b.mount(bar,"shelter_"+who)
		b.accessibility_name = "Recording from "+who.capitalize()
	Ink.story(card,"“"+Case.TELL[who]+"”",UITheme.TEXT,26)


func _panel(id: String) -> void:
	var i := Case.PARTS.find(id)
	var sheet: Texture2D = load("res://assets/nightline/bus/weather.png")
	var size := sheet.get_size()
	var rect := Rect2(0,size.y*i*.25,size.x,size.y*.25).grow(-6)
	var art := Print.picture(page.body,Print._region(sheet,rect),152.)
	art.accessibility_name = SHOTS[i]
	art.resized.connect(func() -> void:
		if art.size.x>0.: art.custom_minimum_size.y = roundf(art.size.x*rect.size.y/rect.size.x))


func start(cancel: Callable) -> void:
	_exit = cancel
	_index()


func _index(select := "") -> void:
	page.turn("weather","NIGHT BUS   /   LOST PROPERTY",_exit)
	var body: Control = page.body
	Ink.title(body,"Borrowed Weather")
	if not _open():
		Ink.voice(body,"rafi","We keep finding open umbrellas under the tracks. Call the Underpass relay. You’ll hear what I mean.")
		Ink.story(body,"Resolve the Underpass ticket on Train Nine, then bring a friend to the night bus. Until then you can still hear each rider’s story on their route.",UITheme.MUTED,25)
		Ink.key(body,"All riders","SeeRiders",page.regulars,true)
		page.focus("SeeRiders")
		return
	var count := Case.progress(GameState.bus)
	var kept: bool = GameState.line_history.underpass=="V"
	var note := "I heard the wheels on your recording. Underneath that, one little ring." if kept else "No tape left to play. I went down myself. There’s a bell under the tracks."
	Ink.voice(body,"rafi",note+" We pulled up a yellow umbrella. Sixteen people came to claim it. Help me work out what happened?")
	if count==4:
		Ink.key(body,"Back to the Underpass" if not GameState.bus.has("loan") else "Where is it now?","Shelter",finish,true)
	else:
		Ink.story(body,"Choose a lead. Find one rider at a stop and ask your crew to call another. There’s no time limit.",UITheme.TEXT,25)
	Ink.tag(body,"%d of 4   /   Witness accounts"%count)
	var first := ""
	for id: String in Case.PARTS:
		var found := Case.done(GameState.bus,id)
		var info: Dictionary = Case.STORIES[id]
		var line := Print.row(Print.box(body,UITheme.GLASS,14),14)
		var text := Print.column(line,4)
		Ink.story(text,info.title,UITheme.PAPER,28)
		var hint := "With "+str(GameState.bus.weather[id][2]).capitalize() if found else ""
		if not found:
			for who: String in info.crew:
				if Case.site(who,page.here) and who in R.pair(page.here,page.shift):
					hint = who.capitalize()+" at this stop"
					break
			if hint=="": hint = Book.name_of(Case.PLACES[id][0])+" or "+Book.name_of(Case.PLACES[id][1])
		var key := "Lead_"+id
		Ink.story(text,hint,UITheme.MINT if found else UITheme.MUTED,23)
		Ink.end_key(line,"Revisit" if found else "Find",key,lead.bind(id),("Revisit " if found else "Find ")+info.title)
		if first=="" and not found: first=key
	page.focus(select if select!="" else ("Shelter" if count==4 else first))


func _here(who: String) -> bool:
	return page.at_stop() and Case.site(who,page.here) and who in R.pair(page.here,page.shift) and (GameState.reduced_motion or
		(Bus.second(GameState)>=34.21 and Bus.second(GameState)<63.))


func _nearest(who: String, allow_locked := false) -> int:
	# Prefer a local run over any crossing. Otherwise offer the closest
	# unlocked departure. All four are also available on the rider's page.
	var best := -1
	for delta in 4:
		var n: int = (page.shift+delta)%4
		var place := R.place(who,n)
		if not Case.site(who,place): continue
		if not allow_locked and Bus.gate(GameState,page.here,place)!="": continue
		if place==page.here: return n
		if best==-1: best=n
	return best


func lead(id: String) -> void:
	if not _open(): return
	_id = id
	if Case.done(GameState.bus,id):
		_result()
		return
	var info: Dictionary = Case.STORIES[id]
	page.turn("lead","BORROWED WEATHER   /   WITNESSES",_index.bind("Lead_"+id))
	var body: Control = page.body
	Ink.title(body,info.title)
	Ink.story(body,info.lead)
	Ink.story(body,Case.DETAIL[id]+" Meet one rider there to check.",UITheme.MUTED,24)
	var first := ""
	for who: String in info.crew:
		var row := Print.row(Print.box(body,UITheme.GLASS,14),14)
		var n := _nearest(who)
		var direct := _here(who)
		var showing := n if n!=-1 else _nearest(who,true)
		var zone := R.place(who,showing)
		var key := "Find_"+who
		var photo := Print.image(row,Print.face(who),Vector2(94,94))
		photo.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		var col := Print.column(row,3)
		Ink.tag(col,who.capitalize()+"   /   "+R.JOBS[who],Book.ink(zone))
		Ink.story(col,Book.name_of(zone)+"   /   "+R.RUNS[showing],UITheme.TEXT,24)
		var caption := "Ask" if direct else ("Meet" if n!=-1 else "Gate")
		Ink.end_key(row,caption,key,_seek.bind(who,n),caption+" "+who.capitalize())
		if direct or (first=="" and n!=-1): first=key
	page.focus(first)


func _seek(who: String, n: int) -> void:
	if not page.visible or page.page!="lead" or Case.part(who)!=_id: return
	if _here(who):
		_ask(who)
	else:
		var run := n if n>=0 else _nearest(who,true)
		page.go(R.place(who,run),run,"",who)


func resume(who: String) -> bool:
	if who=="" or not page.at_stop() or not _open(): return false
	if who=="shelter" and page.here=="underpass" and Case.progress(GameState.bus)==4:
		_home(page.meeting)
		return true
	if not _here(who) or Case.done(GameState.bus,Case.part(who)): return false
	local(who,page.meeting)
	return true


func at_door() -> void:
	if not _open(): return
	if Case.progress(GameState.bus)==4:
		if page.here=="underpass": Ink.key(page.body,"Borrowed Weather   /   The umbrella","Weather",_home.bind(page.meeting))
		return
	for who: String in R.pair(page.here,page.shift):
		if Case.site(who,page.here) and not Case.done(GameState.bus,Case.part(who)):
			Ink.key(page.body,"Borrowed Weather   /   Ask "+who.capitalize(),"Weather_"+who,local.bind(who,page.meeting))


func _home(cancel: Callable) -> void:
	_exit = cancel
	finish()


func local(who: String, cancel: Callable) -> void:
	if not _open() or not _here(who) or Case.done(GameState.bus,Case.part(who)): return
	_exit = cancel
	_id = Case.part(who)
	_ask(who)


func _ask(who: String) -> void:
	_who = who
	_helper = Film.active(GameState)
	page.turn("ask","BORROWED WEATHER   /   "+who.to_upper(),lead.bind(_id))
	Ink.title(page.body,Case.STORIES[_id].title)
	voice(who,"At the stop")
	if _helper=="":
		_helpers()
		return
	Ink.voice(page.body,_helper,Case.CALLS[_helper],UITheme.GOLD,25)
	Ink.tag(page.body,"Choose a second witness")
	for next: String in Case.links(who):
		var place := R.place(next,page.shift)
		var row := Print.row(page.body,12)
		var icon := Print.image(row,Print.face(next),Vector2(89,89))
		icon.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		var text := Print.column(row,3)
		Ink.tag(text,next.capitalize(),Book.ink(place))
		Ink.story(text,R.JOBS[next]+"   /   "+Book.name_of(place),UITheme.MUTED,24)
		var label := "Ask" if place==page.here else "Call"
		Ink.end_key(row,label,"Call_"+next,_call.bind(next),label+" "+next.capitalize()+" with "+_helper.capitalize())
	Ink.key(page.body,"Change friend","SwapCaller",_helpers)
	page.focus("Call_"+Case.links(who)[0])


func _helpers() -> void:
	page.turn("callers","BORROWED WEATHER   /   CREW",lead.bind(_id))
	Ink.title(page.body,"A second opinion")
	Ink.story(page.body,"Bring a friend to find another witness. Your choice stays with you on the street.")
	var first := ""
	for who: String in Case.CALLS:
		if not Film.can_join(GameState,who): continue
		var row := Print.row(page.body,12)
		Print.image(row,Print.face(who),Vector2(84,84))
		var key := "Bring_"+who
		var label := "Bring "+who.capitalize()
		if who in Film.Story.CREW and GameState.tide.get("partner","")!=who: label += "   /   Switch radio"
		Ink.key(row,label,key,_bring.bind(who))
		if first=="": first=key
	if first=="":
		Ink.story(page.body,"Post a letter in Return Mail or follow Rook’s B-side at Low Tide to meet your first friend.",UITheme.MUTED,25)
		Ink.key(page.body,"Find a friend","RecruitOne",page.crew,true)
		first="RecruitOne"
	page.focus(first)


func _bring(who: String) -> void:
	if page.page!="callers" or not _here(_who): return
	if not Film.bring(GameState,who):
		page.fail()
		return
	Audio.sfx("link")
	_ask(_who)


func _call(next: String) -> void:
	if page.page!="ask" or not _here(_who) or not Case.evidence(GameState,page.here,page.shift,_who,next,_helper): return
	_guest = next
	_picked = [-1,-1]
	_rows.clear()
	var info: Dictionary = Case.STORIES[_id]
	page.turn("compare","BORROWED WEATHER   /   "+_helper.to_upper(),_ask.bind(_who))
	Audio.sfx("switch")
	Ink.title(page.body,info.title)
	voice(_who,"You")
	voice(_guest,_helper.capitalize())
	Ink.story(page.body,info.lead,UITheme.PAPER,26)
	for j in 2:
		Ink.tag(page.body,info.rows[j])
		var line := Print.row(page.body,9)
		_rows.append(line)
		for i in info.options[j].size():
			var btn := Ink.key(line,info.options[j][i],"Part%d_%d"%[j,i],_choose.bind(j,i))
			btn.accessibility_name = info.rows[j]+", "+info.options[j][i]
		Navigation.horizontal(line)
	_commit = Ink.key(page.body,info.action,"UseClues",_solve,true)
	_update()
	page.focus("Part0_0")


func _choose(row: int, n: int) -> void:
	if page.page!="compare" or not page.visible: return
	page.report.hide()
	_picked[row]=n
	_update()


func _update() -> void:
	var info: Dictionary = Case.STORIES[_id]
	for j in 2:
		for i in _rows[j].get_child_count():
			var btn := _rows[j].get_child(i) as Button
			var active: bool = _picked[j]==i
			Print.select(btn,active)
			btn.accessibility_description = "Selected" if active else ""
	_commit.disabled = -1 in _picked
	_commit.text = info.action if not _commit.disabled else "Choose one from each row"


func _solve() -> void:
	if page.page!="compare" or not _here(_who) or not Case.evidence(GameState,page.here,page.shift,_who,_guest,_helper): return
	var feedback := Case.test(_id,_picked)
	if feedback!="":
		Audio.sfx("shutter")
		page.say(feedback,UITheme.GOLD)
		return
	if not Case.solve(GameState,page.here,page.shift,_who,_guest,_helper,_picked):
		page.fail()
		return
	Audio.sfx("turnstile")
	_result()


func _result() -> void:
	var report: Array = GameState.bus.weather[_id]
	var info: Dictionary = Case.STORIES[_id]
	page.turn("scene","BORROWED WEATHER   /   "+Book.name_of(report[3]).to_upper(),_index.bind("Lead_"+_id))
	_panel(_id)
	Ink.title(page.body,info.title)
	Ink.voice(page.body,report[2],info.result)
	var count := Case.progress(GameState.bus)
	Ink.key(page.body,"Find the umbrella" if count==4 else "Next lead   /   %d of 4"%count,"NextLead",finish if count==4 else _index,true)
	Ink.tag(page.body,"How you found it")
	voice(report[0],"You")
	voice(report[1],str(report[2]).capitalize())
	page.focus("NextLead")


func finish() -> void:
	if not page.visible or Case.progress(GameState.bus)!=4: return
	page.turn("shelter","BORROWED WEATHER   /   THE LAST SUN",_index)
	var body: Control = page.body
	_panel("sky")
	Ink.title(body,"The last sun")
	var note := "We heard a second train because there was a second way out." if GameState.line_history.underpass=="V" else "The recording’s gone. This is what the people on the stairs remember."
	Ink.voice(body,"rafi",note+" They tied the umbrellas together along the way to the lift. The last person through opened one over the dog.")
	var painters := PackedStringArray()
	for id: String in Case.PARTS:
		var name: String = GameState.bus.weather[id][2].capitalize()
		if name not in painters: painters.append(name)
	Ink.story(body,"There’s room for one more sun. Oona lends "+_names(painters)+" a brush.",UITheme.PAPER,26)
	var picked: int = GameState.bus.get("loan",-1)
	if picked>=0:
		Ink.voice(body,"oona","Just there on the hook, right where the first drop gets through the ceiling." if picked==0 else "Your friend’s got it. Try to walk in step. Nobody likes a cold ear.",UITheme.GOLD,25)
	if not page.at_stop() or page.here!="underpass":
		Ink.key(body,"To the Underpass bus stop","GoToShelter",page.go.bind("underpass",page.shift,"","shelter"),true)
		page.focus("GoToShelter")
		return
	Ink.story(body,"Hang it at this stop or let a friend carry it outdoors in the rain. You can swap here any time.",UITheme.MUTED,24)
	if picked!=0: Ink.key(body,"Hang it at the stop","Loan0",_loan.bind(0),picked==-1)
	if picked!=1: Ink.key(body,"Give it to your crew","Loan1",_loan.bind(1))
	Ink.key(body,"Back to the street","RainStreet",page.close_book,picked!=-1)
	page.focus("Loan0" if picked==-1 else "RainStreet")


func _loan(kind: int) -> void:
	if page.page!="shelter" or not page.at_stop(): return
	if not Case.loan(GameState,page.here,kind):
		page.fail()
		return
	Audio.sfx("bloom")
	finish()


func _names(names: PackedStringArray) -> String:
	if names.size()==1: return names[0]
	return ", ".join(names.slice(0,names.size()-1))+" and "+names[-1]
