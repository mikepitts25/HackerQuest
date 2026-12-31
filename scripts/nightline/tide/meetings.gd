extends RefCounted
## Each person lives in two districts. A private shuffle deals all four
## scenes once per four shifts. Changing rooms or reloading never rerolls.
const BEATS := {"jin":["plaza","low_tide"], "orla":["market","kite_pier"],
	"buoy":["underpass","corp_row"], "mako":["darknet","drowned_quarter"]}
const SCENES := {
	"plaza":[
		["Ghost exposure", "Watch the photo come up. That’s my mum waving out the window. The tower in the picture? Went up six years after she died.",
			"Ask about the camera", "Double exposure. Her last roll, my first one. I thought I’d used it all up.",
			"Print him a copy", "I’ll send it to Dad. He still writes her address first on everything."],
		["Lost in translation", "I’m supposed to photograph the city’s fastest courier. She keeps finishing the run before I can find my glasses.",
			"Shoot the wake", "Two gold lines and a crowd looking the wrong way. That might be the cover.",
			"Stand in for a test shot", "Three, two … got her! Sorry. You make an excellent blur."],
	],
	"low_tide":[
		["Outside the frame", "Everyone here dances except me. Occupational hazard. Soon as I take this thing off my neck, what do I do with my hands?",
			"Show him your worst move", "Oh, wow. That’s terrible. Do it again.",
			"Hold his camera for a song", "You took a whole roll of the ceiling. Probably the only bit of the club I didn’t have."],
		["Unlisted", "Those two met on this floor forty years ago. Asked for a portrait. Made me swear it would never touch a screen.",
			"Offer a paper sleeve", "She’s writing her number on it. I’m fairly sure he has it.",
			"Help set up a darkroom", "First print’s in the wash. Hear that? They’re singing the wrong words together."],
	],
	"market":[
		["Rain check", "I keep a jar of rain from every place I’ve lived. Just dropped the last of Dock Six. Six is a car park now.",
			"Offer today’s rain", "Same clouds. I suppose you’ve got me there.",
			"Rescue a drop from the lid", "Here. Take a seed. It’ll want a dreadful amount of water."],
		["The smallest orchard", "City inspector says I can’t keep an orchard in a shopping trolley. Look at that little pear and tell me what else to call it.",
			"Call it a fruit stand", "Very good. Today’s entire stock is reserved.",
			"Help wheel it upstairs", "One more step. Now the bees won’t have to cross the road."],
	],
	"kite_pier":[
		["Borrowed skyline", "I planted these so the ferry crews could tell which way the wind blows. Then the flowers all turned to look at the club.",
			"Ask what’s playing", "I don’t know its name. Goes right through your boots. Irises love it.",
			"Tie ribbons to the stems", "Look down there. A deckhand just waved a tea towel at us."],
		["Cloud kitchen", "Every night I set out two cups for the fog. Every morning one of them’s empty.",
			"Look under the bench", "Ah. Hello, whiskers. Tomorrow, a saucer.",
			"Set up a rain barrel", "That’ll do the whole roof. Including our mysterious four-legged guest."],
	],
	"underpass":[
		["Unscheduled buoy", "ASSIGNMENT. Mark deepest point. PROBLEM. Water gone. REQUEST. New purpose.",
			"Mark the driest point", "ASSIGNED. You are standing in it. Congratulations.",
			"Hang a lamp on the fin", "LIGHTHOUSE ONLINE. Please steer all ships around this pillar."],
		["Spare parts", "RECOVERED. One left boot. One left boot. One left boot. STATISTICAL CONCERN.",
			"Suggest a parade", "FORMATION READY. Left. Left. Left.",
			"Search the other drain", "THREE PAIRS. City walking pattern restored."],
	],
	"corp_row":[
		["Lunch break", "TODAY’S SPECIAL. Thirty minutes in the sun. Sold out. Next available slot in eleven years.",
			"Share a warm vent", "SUN SUBSTITUTE ACCEPTED. Lunch smells of toast.",
			"Turn the mirrored sign", "DAYLIGHT DELIVERED. Building manager blinking. Excellent."],
		["Floor zero", "DIRECTORY. Ground floor deleted. Elevator requests proof that we are here.",
			"Say “here” together", "TWO WITNESSES. Doors opening. Thank you for existing.",
			"Chalk a zero on the floor", "ARRIVED. Would you like to go somewhere else? Me neither."],
	],
	"darknet":[
		["Soundings", "Found an old whistle in the silt. Put it to my lips and every dog in the district sat down.",
			"Ask if it works on people", "Only one. I sat down quite hard when it happened.",
			"Help tune the whistle", "Two short ones for supper. Best attendance the night kitchen’s ever had."],
		["Third shift", "That hum is my ear picking up a tugboat. Captain’s been reading a detective story over the radio. I missed a chapter.",
			"Accuse the captain", "Knew it. Never trust a narrator with his own boat.",
			"Hold the aerial steady", "It was the diver. Well. That feels personal."],
	],
	"drowned_quarter":[
		["The deep end", "See those white lines under the water? Used to race my sister down that pool. I’d always give her a head start.",
			"Ask who won", "Her. By about as much as she wins by now, without the head start.",
			"Lift out the finish flag", "She’ll hang that on the boat. Tell everyone I finally conceded."],
		["Good silver", "I find a spoon here every week. Same pattern as the one we had growing up. I think I’m swimming over our old kitchen.",
			"Ask about dinner", "Potatoes, mostly. Five ways on payday. Six if you count burnt.",
			"Pull up the cutlery drawer", "There’s my name. Scratched it in there the day I learned to write."],
	],
}
const PAY := ["+5 XP", "−1 energy   ·   +$14"]


static func _sequence(who: String, cycle: int, deck: int) -> Array[int]:
	var rng := RandomNumberGenerator.new()
	rng.seed = hash("night/%s/%d/%d" % [who,cycle,deck])
	var bag := [0,1,2,3]
	var out: Array[int] = []
	while not bag.is_empty():
		out.append(bag.pop_at(rng.randi_range(0,bag.size()-1)))
	return out


static func roll(who: String, day: int, deck: int) -> Dictionary:
	if not BEATS.has(who) or day<1: return {}
	var cycle := floori((day-1)/4.0)
	var offset := (day-1)%4
	var order := _sequence(who,cycle,deck)
	# Don't open a new deck with the scene that closed the previous one.
	# Swapping only the first pair keeps random access independent of age.
	if cycle>0 and offset<2 and order[0]==_sequence(who,cycle-1,deck)[3]:
		offset = 1-offset
	var deal := order[offset]
	var zone: String = BEATS[who][deal%2]
	var index := 1 if deal>=2 else 0
	return {"who":who,"day":day,"zone":zone,"key":"tide_"+who,"scene":SCENES[zone][index]}


static func at(zone: String, day: int, deck: int) -> Dictionary:
	if day<1: return {}
	for who: String in BEATS:
		if zone in BEATS[who]:
			var visit := roll(who,day,deck)
			if zone==visit.zone: return visit
	return {}


static func valid(records: Variant, day: int) -> bool:
	if not records is Dictionary: return false
	for who in records:
		if not BEATS.has(who) or not records[who] is Dictionary: return false
		var date: Variant = records[who].get("day",0)
		var choice: Variant = records[who].get("choice",-1)
		if not (date is int or date is float) or not is_finite(date) or date!=int(date) or date<1 or date>day: return false
		if not (choice is int or choice is float) or (choice!=0 and choice!=1): return false
	return true


static func picked(state: Node, who: String) -> int:
	var last: Dictionary = state.street_stories.get(who,{})
	return int(last.choice) if last.get("day",0)==state.day else -1


static func choose(state: Node, day: int, zone: String, who: String, choice: int) -> bool:
	if state.day!=day or state.last_district!=zone or not state.district_unlocked(zone): return false
	if who=="" or at(zone,day,state.street_seed).get("who","")!=who: return false
	if choice not in [0,1] or picked(state,who)!=-1 or choice>state.energy: return false
	return state.commit_reward(func(next: Node) -> void:
		next.street_stories[who] = {"day":day,"choice":choice}
		if choice==0: next.add_xp(5)
		else:
			next.use_energy(1)
			next.add_cash(14)
			next.shift_worked = true)
