extends RefCounted
## A continuation in the same journal. Use Backstage's existing modal,
## save errors and return path so a conversation never owns a second lock.
const Print := preload("res://scripts/nightline/print.gd")
const Kitchen := preload("res://scripts/nightline/tide/kitchen.gd")
const Story := preload("res://scripts/nightline/tide/story.gd")
const Ticket := preload("res://scripts/nightline/tide/ticket.gd")
const Asides := preload("res://scripts/nightline/tide/asides.gd")
const EARLY := {
	"teo":["Galley duty","Paz is my sister. Same eyes, she says. If you see her up at the charging rack, tell her I can still beat her to the end of the pier."],
	"kettle":["Please insert tin","I was a ticket machine once. Same principle, really. One way or return. Spicy or mild."],
	"aya":["Second shift","I wash the outside of the windows. The people inside put their palms up to the glass so I know which rooms are occupied. Sometimes I get a high five."],
}
const NOTES := [
	"Paz’s brother is still cooking on the ferry. She says he’s got something for you.",
	"After the flood, someone left soup outside the shelter for the two of them. Teo’s tin fits the old vending machine in the café.",
	"The name on the deposit slip is Aya Mori. She’s still washing the high windows on Corp Row.",
]
var _page: Control
var _stage: int
var _shift: int
var _who: String
var _here: String


func _init(page: Control) -> void:
	_page = page
	_here = page._zone
	_who = page._who


func card() -> Button:
	var info: Dictionary = GameState.tide.get("kitchen",{})
	var stage := Kitchen.progress(GameState.tide)
	var count := int(info.get("served",0))
	var next := Kitchen.objective(GameState,_here)
	var frame := Print.column(Print.box(_page._body,UITheme.WELL,14,UITheme.GOLD),11)
	var row := Print.row(frame,17)
	Print.image(row,Print.tile(Print.Kitchen,3,2),Vector2(122,122)).size_flags_vertical = Control.SIZE_SHRINK_CENTER
	var text := Print.column(row,6)
	Print.label(text,"Second Helpings",31,UITheme.GOLD,UITheme.HEAD,true)
	var line: String
	if stage<3: line = NOTES[stage]
	elif count<Kitchen.GOAL:
		line = "%s serves supper. Cook on three shifts to open both counters.   %d / %d" % [GameData.district_name(info.first),count,Kitchen.GOAL]
	else:
		line = "Both kitchens are open. Serve one order each shift, on Corp Row or at the ferry."
	Print.label(text,line,23,UITheme.TEXT,UITheme.BODY,true)
	if not GameState.district_unlocked(Kitchen.PEOPLE.teo):
		var required: int = GameData.STATUS_RANKS[GameData.DISTRICTS[Kitchen.PEOPLE.teo].status_req].rep
		Print.label(frame,"Find Teo when the Drowned Quarter opens at %d REP." % required,23,UITheme.MINT,UITheme.STRONG,true)
		return null
	if next.is_empty():
		Print.label(frame,"Served tonight. Sleep to meet another customer.",23,UITheme.MINT,UITheme.STRONG,true)
		return null
	var gate := Story.gate(GameState,_here,next.zone)
	Print.label(frame,next.detail,23,UITheme.MINT,UITheme.STRONG,true)
	if gate!="": Print.label(frame,gate,22,UITheme.GOLD,UITheme.BODY,true)
	var actions := Print.row(frame)
	var go: Button = _page._action(actions,next.title if gate=="" else "Review challenge","SupperGo",_page._go.bind(next),true)
	var pinned: bool = info.get("pinned",false)
	_page._action(actions,"Pause tracking" if pinned else "Track on HUD","SupperPin",_pin.bind(not pinned))
	Navigation.horizontal(actions)
	if pinned and not GameState.active_jobs.is_empty():
		Print.label(frame,"The HUD shows your active job first. You can visit the kitchen from here.",22,UITheme.MUTED,UITheme.BODY,true)
	return go


func _pin(on: bool) -> void:
	if not Kitchen.pin(GameState,on):
		_page._say(_page.SAVE_NOTE)
		return
	if on: _page.tracking.emit()
	_page._journal(0,"SupperPin")


func visit() -> void:
	_stage = Kitchen.progress(GameState.tide)
	_shift = GameState.day
	var next := Kitchen.objective(GameState,_here)
	var inviting: bool = not next.is_empty() and next.zone==_here and next.key=="tide_"+_who
	_page._page("kitchen","SECOND HELPINGS")
	_page._sheet()
	var entry: Button
	var friend := Story.walking_with(GameState.tide,_here)
	if not inviting:
		var line: Array = EARLY[_who]
		if Kitchen.operating(GameState.tide,_here) and Kitchen.served(GameState):
			line = ["Pots washed","That’s the last one for tonight. I’ll put a bowl aside for you next shift."]
		elif _stage>0 and _who=="teo":
			line = ["The Skylark","You can hear the canteen from halfway across the bay. Soon as the spoons start clattering I know we’ve got enough hands to get home."]
		elif _who=="teo" and friend=="paz":
			line = ["Galley duty","Paz claims she can beat me to the end of the pier. Fine. First one there gets the night off. No boards this time."]
		elif _stage>=2 and _who=="kettle":
			line = ["In good hands","I have been promoted to stock control. It’s a fairly thin stock. I’m adding onions."]
		_page._portrait(_who,line[0],line[1])
		entry = _page._action(_page._body,"Case notes","ToCase",_page._journal.bind(0),true)
	elif _stage==0:
		var opening := "Every tug on the bay knows my voice now." if GameState.tide.ending=="broadcast" else "Paz gave me the record. We played it once, then we went out for chips."
		_page._portrait(_who,"The fourth tin",opening+" Here. One of these turned up at the shelter every night after the flood. Hot soup for two. I’d like to give it back.")
		_reply(friend)
		entry = _page._action(_page._body,"Who brought it?","AboutTin",_explain)
		_page._action(_page._body,"Take the tin to Kettle","TakeTin",_commit.bind([], ""),true)
	elif _stage==1:
		_page._portrait(_who,"The regular","Tin number four. I forget faces after the first thousand bowls. Make their usual and I can print you a deposit slip.")
		_reply(friend)
		entry = _page._action(_page._body,"Cook from Teo’s memory","MakeBowl",_stove,true)
	elif _stage==2:
		_page._portrait(_who,"One tin left","I wondered who had it. There were four tins on our window lift. One for each of us. We’d each put in a spoonful. Funny how far a little extra goes.")
		_reply(friend)
		Print.label(_page._body,"Teo has a spare stove. Pick the first counter. Feed three customers on separate shifts to open the other one too.",24,UITheme.GOLD,UITheme.STRONG,true)
		entry = _page._action(_page._body,"Start with Aya on Corp Row","ChooseRow",_review.bind("corp_row"))
		_page._action(_page._body,"Start with Teo on the ferry","ChooseBay",_review.bind("drowned_quarter"))
	else:
		var note := "We can see the first train from here. They slow down when they pass, so nobody spills their soup."
		if _who=="teo":
			note = "Paz, you can have as many bowls as you like. I want that teaspoon back before you go." if friend=="paz" else "Keep an eye on the rail. If you see two streaks of gold, put another bowl on. That’s Paz coming in."
		_page._portrait(_who,"Night kitchen",note)
		var gain := mini(2,GameState.max_energy-GameState.energy)
		Print.label(_page._body,"One order per shift   /   +$12    +6 XP    "+("+%d energy" % gain if gain>0 else "Energy full"),23,UITheme.GOLD,UITheme.STRONG,true)
		entry = _page._action(_page._body,"Cook   /   "+Kitchen.order(GameState.tide)[0],"MakeBowl",_stove,true)
	Navigation.push(_page,entry)


func _reply(friend: String) -> void:
	if friend=="": return
	var row := Print.row(_page._body,12)
	row.name = "CrewReply"
	Print.image(row,Print.face(friend),Vector2(94,94)).size_flags_vertical = Control.SIZE_SHRINK_CENTER
	Print.label(row,friend.to_upper()+"    /    “"+Asides.REPLIES[_who][friend]+"”",26,UITheme.MINT,UITheme.BODY,true)


func _explain() -> void:
	var ask: Button = _page._body.get_node("AboutTin")
	ask.hide()
	var reply := Print.label(_page._body,"“Never saw them. But that little machine in the café has a better memory than I do. You’ll recognise it. Looks like a teapot with a parking meter for a head.”",25,UITheme.MINT,UITheme.BODY,true)
	_page._body.move_child(reply,ask.get_index())
	Navigation.push(_page,_page._body.get_node("TakeTin"))


func _stove() -> void:
	_page._page("stove","SECOND HELPINGS","Back")
	_page._sheet()
	var ticket := Ticket.new()
	_page._body.add_child(ticket)
	ticket.cooked.connect(_commit.bind(""))
	Navigation.push(_page,ticket.mount(Kitchen.order(GameState.tide),_stage==1))


func _review(zone: String) -> void:
	_page._page("counter","SECOND HELPINGS","Back")
	_page._sheet()
	Print.picture(_page._body,Print.tile(Print.Kitchen,3,2),312)
	Print.label(_page._body,GameData.district_name(zone),41,UITheme.PAPER,UITheme.DISPLAY,true)
	var place := "Aya’s cleaning lift" if zone=="corp_row" else "Teo’s ferry"
	Print.label(_page._body,"The first stove goes beside "+place+". Cook one order a shift for $12, 6 XP and up to 2 energy. After the third order both counters open.",26,UITheme.TEXT,UITheme.BODY,true)
	_page._action(_page._body,"Open here first","ConfirmStove",_commit.bind([],zone),true)
	Navigation.push(_page,_page._action(_page._body,"Let me think","NotYet",visit))


func _commit(meal: Array, first: String) -> void:
	var dish := Kitchen.order(GameState.tide)
	var energy := GameState.energy
	if _shift!=GameState.day or not Kitchen.advance(GameState,_stage,_here,_who,meal,first):
		_page._say(_page.SAVE_NOTE)
		return
	Audio.sfx("win" if _stage>=2 else "link")
	if _stage<3: _page.tracking.emit()
	_page._page("result","SECOND HELPINGS")
	_page._sheet()
	var next := Kitchen.objective(GameState,_here)
	if _stage==0:
		_page._portrait("teo","Three moons","Kettle lives at the café. If it asks what was in the tin, tell it I still remember the three little moons.")
	elif _stage==1:
		_page._portrait("kettle","Paid in full",dish[4])
	elif _stage==2:
		var line := "I’ll set out the good chairs. Whichever ones still have four legs." if first=="corp_row" else "Tell Teo to count me in. I’ll bring four spoons."
		_page._portrait("aya","Kitchen open",line)
	else:
		Print.picture(_page._body,Print.tile(Print.Kitchen,3,2),265)
		Print.label(_page._body,dish[0],37,UITheme.PAPER,UITheme.DISPLAY,true)
		Print.label(_page._body,"“"+dish[4]+"”",28,UITheme.TEXT,UITheme.BODY,true)
		var gain := GameState.energy-energy
		Print.label(_page._body,"+$12    /    +6 XP    /    "+("+%d energy" % gain if gain>0 else "Energy full"),25,UITheme.GOLD,UITheme.HEAD,true)
		var count: int = GameState.tide.kitchen.served
		var text := "Both counters serve one customer between them each shift."
		if count<Kitchen.GOAL: text = "Second stove   /   %d of 3 orders. Sleep to meet the next customer." % count
		if count==Kitchen.GOAL: text = "Second stove unlocked. You can now cook with Aya or Teo every shift."
		Print.label(_page._body,text,25,UITheme.MINT,UITheme.STRONG,true)
	if next.is_empty():
		Navigation.push(_page,_page._action(_page._body,"Back to the street","SupperDone",_page._close,true))
	else:
		Print.label(_page._body,next.detail,23,UITheme.GOLD,UITheme.STRONG,true)
		Navigation.push(_page,_page._action(_page._body,next.title,"NextBowl",_page._go.bind(next),true))
