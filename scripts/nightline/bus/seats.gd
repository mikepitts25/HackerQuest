extends RefCounted
## One more seat. The second punch on a transfer belongs to a person
## whom the fare counter doesn't see. Nobody gets to rewrite the old roll.
const R := preload("res://scripts/nightline/bus/roster.gd")
const Film := preload("res://scripts/nightline/shore/film.gd")
const Book := Film.Book
const Punch := preload("res://scripts/nightline/bus/transfer.gd")
const WORK := 1
const BOARD := 2
const ARRIVE := 3
const DONE := 4
const REQUIRED := 3
const JOBS := {
	"bea":{
		"rider":"kit","run":0,"title":"The quiet half",
		"ask":"I get one free pass for playing the pier. My drummer walks. It’s a long walk with the kit.",
		"offer":"Here’s a little brass hinge, just like Mara’s. Give me a hand. When you tap in, a second seat will fold down.",
		"ride":"I was going to give her a drum roll when she got on. I see the difficulty now.",
		"find":"Hear the brushes? She’s been riding with us since the first bend. Where shall we put the hinge?",
		"ends":[
			["Under the bandstand","She comes up through the floor, right between my shoes. I’m going to have to stand a bit wider.","A little brass stage"],
			["By the heater","She fell asleep against the warm glass. The beat kept going all the way home.","A glowing foot warmer"]],
	},
	"sena":{
		"rider":"remy","run":1,"title":"Weather edition",
		"ask":"My editor sent me out to interview the band. There’s a woman under that awning who’s been waiting for a dry ride since yesterday.",
		"offer":"That’s the singer. I’ll rig a canopy with the sports section. Can we get her through the gate?",
		"ride":"She answered the first question in B flat. Can I borrow your pencil?",
		"find":"It held! She wants the canopy for her next show. Pick a page for the roof.",
		"ends":[
			["Use the racing page","She sang the odds on tonight’s skaters. I’ve never seen so much cheering for the one who came in last.","A chequered roof"],
			["Use the crossword","She got the crowd to sing the answers. Six letters, someone who holds the door. Friend.","A paper awning"]],
	},
	"paz":{
		"rider":"oona","run":1,"title":"Right of way",
		"ask":"We used to have a man at every crossing. He’d walk you all the way home if you asked. They took his pass when they took the crossings out.",
		"offer":"I know him. First time I took a corner on a board, he caught me in his coat. Can we get that coat a hook on the bus?",
		"ride":"That’s him in yellow. Look at his hand. He’s stopping the rain for us.",
		"find":"He drew the old crossings on this map. Let’s paint one back in before the lights change.",
		"ends":[
			["Across the wind garden","Had to paint round a fellow practising the trumpet. He’s got one foot on either side of the road.","Yellow crossing stripes"],
			["Up to the launch ramp","He took my brush. Showed me how to paint whitecaps on the ends of the stripes.","A row of whitecaps"]],
	},
	"rook":{
		"rider":"zia","run":3,"title":"False start",
		"ask":"The little girl who fires the starting pistol never sees the finish. She’s still finding her bus money when I get there.",
		"offer":"She’s my best sound engineer. I let her fire the confetti at closing. Let’s get her to the pier before you.",
		"ride":"I’ll jump off at the corner and race you to the line. Tell her not to blink.",
		"find":"She saw it. You should’ve heard her scream. I caught the sound of the race, too. Pick a sample for my next set.",
		"ends":[
			["Loop the wheels","There’s a little squeak just before the turn. Every time I hear it I lean to the left.","A pair of spinning wheels"],
			["Loop the crowd","Halfway through the first cheer I can hear my name. Nobody’s ever played that bit back to me.","A pink sound wave"]],
	},
	"min":{
		"rider":"yuzu","run":0,"title":"Two in a coat",
		"ask":"The back half of my sea dragon is down here with me. His pass expired. The front half’s in court, eating grapes.",
		"offer":"I can work five shadows with one hand, but it takes two people to make a dragon sneeze. Let’s get him upstairs.",
		"ride":"We’ve got the tail in the luggage rack. I’m sorry about your sandwich.",
		"find":"He’s in! Right on cue. They want him in the next show, too. Which end should get the star on the door?",
		"ends":[
			["Put it on the tail","He came out backwards to take his bow. The whole front row got a good look at my stitching.","A star on a blue tail"],
			["Give them half each","They’ve discovered they can make a whole star by sitting down together. They’ve gone for a drink.","Two halves of a star"]],
	},
	"rafi":{
		"rider":"punch","run":2,"title":"Off duty",
		"ask":"END OF SHIFT. PLEASE REMOVE INSPECTOR WITH THE OTHER TOOLS.",
		"offer":"I pulled this little guy out of a drainage pipe. He’d been trying to get home by post. Let’s see if he fits on a passenger pass.",
		"ride":"I AM FACING THE OTHER WAY. I CAN SEE THE WHOLE CITY.",
		"find":"Look at the date on his badge. He worked the day Nine went down. They owe him twelve years off. How does a machine take a holiday?",
		"ends":[
			["Go paddling with Rafi","MY RUBBER BOOTS LEAK. I HAVE FOUND A FISH. HE MAY TRAVEL FREE.","A diving flag"],
			["Take the scenic loop","NOBODY ASKED ME TO COUNT ANYTHING. I COUNTED SEVENTEEN TYPES OF CLOUD.","A little silver cloud"]],
	},
	"vera":{
		"rider":"han","run":3,"title":"All rise",
		"ask":"First verdict I gave, my clerk stood up with me. She knew I was nervous. Been standing up for me ever since.",
		"offer":"Axiom retired her this morning. Cut her travel allowance at midnight. I’d like to buy that woman a drink.",
		"ride":"I haven’t told her where we’re going. She thinks I can’t dance. Strictly speaking, she’s right.",
		"find":"She brought the ledger with her. Three hundred and nine late journeys home. What do we write on the last page?",
		"ends":[
			["Enter the time she left","Four in the morning. The floor was empty. She was teaching me to turn under her arm.","A four o’clock dial"],
			["Leave a space to sign","She passed it round the floor. My favourite signature was a heel print in cherry cordial.","A row of red heel marks"]],
	},
	"kiko":{
		"rider":"walt","run":3,"title":"House lights",
		"ask":"My girl wants to see me light the last seam. Won’t let her through on a child’s ticket. She turned sixteen at midnight.",
		"offer":"I’ve got two pairs of proper welding goggles and one old movie camera. I’d like her to call the shot.",
		"ride":"She’s got a list of demands. A close-up of my gloves. Two pies. My good side.",
		"find":"The sparks went right over our heads. She got it in one. What do we put in the little window on the way home?",
		"ends":[
			["Run the film backwards","She says I look like a wizard catching stars. Took me an hour to work out how she did it.","A trail of amber sparks"],
			["Hold on the last frame","That’s the two of us in the side of the boat. I’d forgotten how tall she’s got.","A pair of bright frames"]],
	},
	"alma":{
		"rider":"dex","run":0,"title":"Training wheels",
		"ask":"I’ve got somebody halfway up the café stairs trying to get a bike to a gig. They’ll let the bike on the bus if the rider walks.",
		"offer":"That’s Pix’s old bike. She used to give her sister a lift on the crossbar. Hold this end of the sail. I can make us a rack.",
		"ride":"Funny thing. There are two bells on here. I was about to take one off.",
		"find":"One for each girl. We can keep the bells together, or give one a new job on the bus.",
		"ends":[
			["Keep both on the bike","I put them on opposite ends. Takes both hands to ring them. People turn and look for the other bike.","Twin blue bells"],
			["Hang one by the rack","Every time the rider gets off, she rings out. I ring back. Just to say we’ll be here.","A brass bell"]],
	},
	"moss":{
		"rider":"saff","run":1,"title":"High water mark",
		"ask":"The tide’s taken the library steps. There’s a man out there on the top one who’s been reading the same page for an hour.",
		"offer":"He gets off at the Plaza. I know his handwriting. He leaves spare parts taped to the inside covers of books.",
		"ride":"He turned the page when we pulled away. Very slowly, with his little finger.",
		"find":"Sol’s father. He’s written an address on the page. It’s the old stop for Nine. How do we mark it for him?",
		"ends":[
			["Plant a reading light","From the water it’s just one warm dot. He sat down underneath and finished the chapter.","A green reading lamp"],
			["Press a flower there","He showed me how to fold the petals over the corner. You can feel where you are with your eyes shut.","A pressed lily"]],
	},
}


const ROOTS := {
	"bea":["A boy with a schoolbag waved from my little tram this morning.","The cleaners sent me the words to the last verse. It’s filthy."],
	"rook":["I keep her brother’s tape in its sleeve.","Half the club still taps the answer on the bar.","Paz lent me a recording. I’m still working out who’s on the other side."],
	"paz":["My brother and I listen to that record when it’s just us.","My brother gets requests for autographs. He’s learned to sign without looking up.","There’s a photo of that crossing on my charging rack."],
	"sena":["That tape belongs to Paz and her brother. Let’s see what we can do with a live singer.","Remember when the whole bay knocked back? There was one voice I could hear right over the top."],
	"min":["I’ve got rice paper left over from the kitchen show.","You remember the woman who cut the whiskers for Hare? This is her dragon."],
	"rafi":["You can see the clinic from here. My sister’s light is on.","Biscuit rode here on my trolley. He’s offered to share his seat."],
	"vera":["She found the right desk for every last one of our sealed appeals.","She made them read every price aloud. Including the fractions of a cent."],
	"kiko":["I can get us a slot after Null’s picture. We’ll have to sweep up the catnip first.","Leon’s keeping a couple of seats free at the café."],
	"alma":["I’ve still got some cloth from the fleet we sent out for Lio.","There’s a strip left from the girls’ curtains down at the pier."],
	"moss":["He borrowed our window lamp on the way out.","Those are the glasses we fixed in the garden."],
}


static func thread(state: Node, who: String) -> String:
	var zone := Film.home_of(who)
	if who in Film.Story.CREW:
		return ROOTS[who][["private","broadcast",""].find(state.tide.get("ending",""))]
	return ROOTS[who][Film.Mail.ending(state.shore,zone)]


static func passenger(who: String) -> String:
	return JOBS[who].rider


static func origin(who: String) -> Dictionary:
	return R.route(passenger(who),JOBS[who].run)


static func arrival(who: String) -> Dictionary:
	return R.route(passenger(who),(JOBS[who].run+1)%4)


static func stage(data: Dictionary, who: String) -> int:
	return int(data.get("trips",{}).get(who,{}).get("step",0))


static func target(data: Dictionary, who: String) -> Dictionary:
	return arrival(who) if stage(data,who)>=ARRIVE else origin(who)


static func done(data: Dictionary) -> int:
	var n := 0
	for person in data.get("trips",{}):
		if stage(data,person)==DONE: n += 1
	return n


static func mark(data: Dictionary, who: String) -> int:
	return int(data.get("trips",{}).get(who,{}).get("end",-1))


static func result(data: Dictionary, who: String) -> Array:
	var index := mark(data,who)
	return JOBS[who].ends[index] if index>=0 else []


static func rider_memory(data: Dictionary, id: String) -> String:
	for who in JOBS:
		if passenger(who)==id and stage(data,who)==DONE: return result(data,who)[1]
	return ""


static func calls(state: Node, zone: String, shift: int) -> Array:
	var active := Film.active(state)
	var list := []
	for who: String in JOBS:
		if not Film.can_join(state,who) or stage(state.bus,who)==DONE: continue
		var place := target(state.bus,who)
		if place.zone!=zone or place.run!=shift: continue
		if active==who: list.push_front(who)
		else: list.append(who)
	return list


static func working(state: Node, here: String, shift: int, who: String, step: int) -> bool:
	if who not in JOBS or not Film.can_join(state,who) or Film.active(state)!=who: return false
	var place := target(state.bus,who)
	return stage(state.bus,who)==step and R.run_now(state.bus)==shift and place.run==shift and Film.Mail.local(state,place.zone,here)


static func start(state: Node, here: String, shift: int, who: String) -> bool:
	if not working(state,here,shift,who,0): return false
	return state.commit_reward(func(next: Node) -> void:
		if not next.bus.has("trips"): next.bus.trips = {}
		next.bus.trips[who] = {"step":WORK,"path":""})


static func moves(data: Dictionary, who: String) -> String:
	return data.get("trips",{}).get(who,{}).get("path","")


# A draft follows normal saves, including backgrounding and travel.
# Only the final matched punches stamp a transfer, on a successful write.
static func tap(state: Node, here: String, shift: int, who: String, path: String, dir: int) -> bool:
	if not working(state,here,shift,who,WORK) or path!=moves(state.bus,who): return false
	var trip: Dictionary = state.bus.trips[who]
	if dir==-1 or dir==-2:
		if path.is_empty(): return false
		trip.path = "" if dir==-2 else path.left(-1)
		return true
	var pos := Punch.replay(who,path)
	var after := Punch.slide(who,pos,dir)
	if after==pos: return false
	if after==Punch.goal(who):
		return state.commit_reward(func(next: Node) -> void: next.bus.trips[who] = {"step":BOARD})
	if path.length()>=Punch.LIMIT: return false
	trip.path += Punch.ARROWS[dir]
	return true


static func aboard(state: Node, here: String, shift: int, rider: String) -> String:
	var who := Film.active(state)
	if working(state,here,shift,who,BOARD) and passenger(who)==rider: return who
	return ""


static func finish(state: Node, here: String, shift: int, who: String, pick: int) -> bool:
	if pick not in [0,1] or not working(state,here,shift,who,ARRIVE): return false
	return state.commit_reward(func(next: Node) -> void: next.bus.trips[who] = {"step":DONE,"end":pick})


static func ready(data: Dictionary, history: Dictionary) -> bool:
	if done(data)<REQUIRED: return false
	for zone: String in Book.STOPS:
		if history.get(zone,"") not in ["V","$"]: return false
	return true


static func mandate(data: Dictionary) -> int:
	return int(data.get("mandate",-1))


static func decide(state: Node, here: String, pick: int) -> bool:
	if pick not in [0,1] or mandate(state.bus)!=-1 or not ready(state.bus,state.line_history): return false
	if here not in R.STOPS or not Film.Mail.local(state,here,here): return false
	return state.commit_reward(func(next: Node) -> void: next.bus.mandate = pick)


static func valid(data: Dictionary, shore: Dictionary, tide: Dictionary, history: Dictionary) -> bool:
	var trips: Variant = data.get("trips",{})
	if not trips is Dictionary: return false
	for who in trips:
		if not who in JOBS or not Film.Mail.recruited(shore,tide,who) or not trips[who] is Dictionary: return false
		var trip: Dictionary = trips[who]
		if not Film.Mail._number(trip.get("step"),WORK,DONE): return false
		if trip.step==WORK:
			if not Punch.valid(who,trip.get("path")): return false
		elif trip.has("path"): return false
		if trip.step==DONE:
			if not Film.Mail._number(trip.get("end"),0,1): return false
		elif trip.has("end"): return false
	if data.has("mandate"):
		if not Film.Mail._number(data.mandate,0,1) or not ready(data,history): return false
	return true


static func normalize(data: Dictionary) -> void:
	if data.has("mandate"): data.mandate = int(data.mandate)
	for trip: Dictionary in data.get("trips",{}).values():
		trip.step = int(trip.step)
		if trip.has("end"): trip.end = int(trip.end)
