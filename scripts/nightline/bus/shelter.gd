extends RefCounted
## Borrowed Weather. Stand beside one witness and ask a friend to find
## another. All sixteen accounts can be read with the sound off. No clock,
## money, random seed, passenger recording or chapter decision is consumed.
const R := preload("res://scripts/nightline/bus/roster.gd")
const Film := preload("res://scripts/nightline/shore/film.gd")
const PARTS := ["handle","stitch","line","sky"]
const NOTES := ["basil","luz"]
# Two physical traces of each event. Every one has an early stop,
# so an unfinished ticket further down the line never blocks the case.
const PLACES := {
	"handle":["low_tide","kite_pier"],
	"stitch":["underpass","corp_row"],
	"line":["market","darknet"],
	"sky":["plaza","drowned_quarter"],
}
const DETAIL := {
	"handle":"The club speakers and the pier aerial still pick up the old boarding call.",
	"stitch":"There are two copies of the escape route. One on the tunnel steps, one in the city records.",
	"line":"The market ramp overlooks the lift. The café cameras had a view of it too.",
	"sky":"The clinic and the sail loft kept scraps of the original lining.",
}
const TELL := {
	"punch":"Lost property. One yellow umbrella. A conductor’s star is stamped on the handle. Fourteen passengers claim it. Fifteen. My hand went up.",
	"walt":"I fixed those ribs with a bit of rail from Train Nine. Left that little star on the handle alone. That’s the conductor’s mark.",
	"kit":"Two short rings and a long one. That’s the signal to come aboard. I tried it on my trumpet once. Cleared the whole platform.",
	"dex":"Give that yellow handle a squeeze. Two short rings, one long. I put the same bell on my bike. Now people keep trying to get on.",
	"yuzu":"See the two threads? Gold was for mending. Blue was for directions. You could read that blue line with your thumb in the dark.",
	"nils":"I could wash the gold right out of this umbrella. The blue has to stay. That was our map when the lights went out.",
	"fern":"My grandad tied a knot for every stair up from the tunnel. Third knot was the landing. That’s where you could stop for breath.",
	"dot":"One. Two. Three. Feel that big knot? That’s the landing. I taught half this city that stitch. The other half owes me wool.",
	"del":"I saw who took the line through the tunnel. A little dog with a reel of string in his mouth. No ticket.",
	"basil":"I offered that rescue dog a pie. He wouldn’t drop the string. Had to follow him through the tunnel with a plate and a fork.",
	"zia":"I raced that string all the way to the red lift. By the time I got there, it was tied to the button. I was on skates!",
	"saff":"The green lift went under before midnight. The red one kept running. I could see that string from the roof, right up to the red doors.",
	"han":"The city claimed that umbrella. I asked them to read the name inside. It said, whoever needs it. Well, I needed it.",
	"remy":"The name on the label was whoever needs it. I put that in the paper. By morning, I had a queue halfway down the pier.",
	"luz":"There was a little girl in my ward who couldn’t go outside. We opened the umbrella over her bed. A whole sky of painted suns.",
	"oona":"I painted a sun inside that yellow umbrella for every person who held it. See that tiny one by the catch? That’s mine.",
}
# Every witness in the first pair saw one half. The second pair can
# establish the other. The operator can start from either side.
const STORIES := {
	"handle":{
		"title":"A sound in the handle","crew":["punch","walt","kit","dex"],
		"lead":"There’s a bell in the handle. Which stamp makes it ring, and what did it sound like?",
		"rows":["Press the stamp","Play the boarding signal"],
		"options":[["Moon","Star","Bird"],["Long, short","Two long","Short, short, long"]],
		"answer":[1,2],"action":"Ring the bell",
		"wrong":["The catch hasn’t moved. Check the mark by the hinge.","Nobody comes up the stairs. Listen to the pauses in the signal."],
		"result":"Somewhere in the tunnel a little bell rings back. For twelve years the boarding call has been waiting for an answer.",
	},
	"stitch":{
		"title":"A map you can feel","crew":["yuzu","nils","dot","fern"],
		"lead":"There’s a stairway sewn into the hem. Follow the escape route up to the landing.",
		"rows":["Pick a thread","Stop at a knot"],
		"options":[["Blue","Gold"],["First","Second","Third","Fourth"]],
		"answer":[0,2],"action":"Trace the steps",
		"wrong":["That thread stops at a little tear. Follow the one that runs all the way round.","Keep a thumb on the hem. Feel for the knot where people caught their breath."],
		"result":"At the third step there’s a little loop for a hand. A child could follow the rail with both feet off the ground.",
	},
	"line":{
		"title":"The fastest passenger","crew":["del","basil","zia","saff"],
		"lead":"Someone ran a guide line through the dark. Put the right passenger at the right lift.",
		"rows":["Find the runner","Tie off the line"],
		"options":[["Skater","Cat","Dog"],["Red lift","Green lift"]],
		"answer":[2,0],"action":"Call the lift",
		"wrong":["The loose end is wet and covered in tooth marks.","The rope goes slack in the water. Check the other doors."],
		"result":"The red doors slide apart. There’s a muddy paw print on the button and a little drawing of a pie underneath it.",
	},
	"sky":{
		"title":"A roof to borrow","crew":["han","remy","luz","oona"],
		"lead":"The label has come loose. Restore the name and the picture inside.",
		"rows":["Return to","Paint the lining"],
		"options":[["The city","Whoever needs it","The ward"],["Suns","Clouds","Stars"]],
		"answer":[1,0],"action":"Open the umbrella",
		"wrong":["The clerk checks the newspaper and shakes his head. Who did the notice bring in?","There’s a tiny one in yellow by the catch. Ask the painter."],
		"result":"The lining opens up like a field of marigolds. One little patch right at the edge is still blank.",
	},
}
const CALLS := {
	"bea":"I’ll hold the bus. Give me the other name.",
	"min":"I’ll take the other end. I do a good lost property clerk.",
	"vera":"Two witnesses and a clean sheet of paper. I can make that stand up in court.",
	"rafi":"One of those umbrellas came up in my net. I want to know who opened it.",
	"alma":"Keep a finger on the loose thread. I’ll ask around.",
	"kiko":"Give me a second. I’m getting a very good picture on the other line.",
	"moss":"I’ve got a pencil behind my ear. Go on, give me a name.",
	"rook":"I’ll put the other caller on the headphones. Just us.",
	"paz":"I know every driver on this route. Who do you need?",
	"sena":"I’ll call from the roof. I can get a signal all the way down the line.",
}


static func available(history: Dictionary) -> bool:
	return history.get("underpass","") in ["V","$"]


static func part(who: String) -> String:
	for id: String in PARTS:
		if who in STORIES[id].crew: return id
	return ""


static func links(who: String) -> Array:
	var id := part(who)
	if id=="": return []
	var crew: Array = STORIES[id].crew
	return crew.slice(2) if crew.find(who)<2 else crew.slice(0,2)


static func progress(data: Dictionary) -> int:
	return data.get("weather",{}).size()


static func done(data: Dictionary, id: String) -> bool:
	return data.get("weather",{}).has(id)


static func site(who: String, zone: String) -> bool:
	var id := part(who)
	return id!="" and zone in PLACES[id]


static func evidence(state: Node, here: String, run: int, who: String, guest: String, helper: String) -> bool:
	return available(state.line_history) and not done(state.bus,part(who)) and guest in links(who) \
		and helper in CALLS and helper==Film.active(state) and Film.can_join(state,helper) \
		and site(who,here) and Film.Mail.local(state,here,here) and run==R.run_now(state.bus) and R.place(who,run)==here


static func test(id: String, picks: Array) -> String:
	if id not in PARTS or picks.size()!=2: return "Check both clues."
	var info: Dictionary = STORIES[id]
	for j in 2:
		if not Film.Mail._number(picks[j],0,info.options[j].size()-1): return "Choose one answer in each row."
		if picks[j]!=info.answer[j]: return info.wrong[j]
	return ""


static func solve(state: Node, here: String, run: int, who: String, guest: String, helper: String, picks: Array) -> bool:
	if not evidence(state,here,run,who,guest,helper) or test(part(who),picks)!="": return false
	return state.commit_reward(func(next: Node) -> void:
		if not next.bus.has("weather"): next.bus.weather = {}
		next.bus.weather[part(who)] = [who,guest,helper,here])


static func loan(state: Node, here: String, kind: int) -> bool:
	if kind not in [0,1] or state.bus.get("loan",-1)==kind or progress(state.bus)!=4: return false
	if here!="underpass" or not Film.Mail.local(state,here,here): return false
	return state.commit_reward(func(next: Node) -> void: next.bus.loan = kind)


static func valid(data: Dictionary, shore: Dictionary, tide: Dictionary, history: Dictionary) -> bool:
	var pages: Variant = data.get("weather",{})
	if not pages is Dictionary: return false
	if not pages.is_empty() and not available(history): return false
	for id in pages:
		var list: Variant = pages[id]
		if id not in PARTS or not list is Array or list.size()!=4: return false
		for value in list:
			if not value is String: return false
		if part(list[0])!=id or not site(list[0],list[3]) or list[1] not in links(list[0]) or list[2] not in CALLS: return false
		if not Film.Mail.recruited(shore,tide,list[2]): return false
		var reached := false
		for n in 4:
			if R.place(list[0],n)==list[3]: reached = true
		if not reached: return false
	return not data.has("loan") or (pages.size()==4 and Film.Mail._number(data.loan,0,1))
