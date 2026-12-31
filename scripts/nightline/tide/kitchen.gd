extends RefCounted
## Second Helpings. The three people are always in the city. Solving the
## B-side gives Teo a reason to trust the operator with his only keepsake.
## A single shift is shared between both stoves, even after both are open.
const PEOPLE := {"teo":"drowned_quarter","kettle":"darknet","aya":"corp_row"}
const PLACES := {"drowned_quarter":"teo","corp_row":"aya"}
const STOPS := [
	["teo","Find Paz’s brother","Drowned Quarter  /  The Skylark"],
	["kettle","Recreate the soup","Darknet Cafe  /  Kettle’s counter"],
	["aya","Return the lunch tin","Corp Row  /  Cleaning lift"],
]
const INGREDIENTS := [
	["Gold broth","Chilli broth","Miso broth"],
	["Egg","Tofu","Prawn"],
	["Corn","Scallions","Nori"],
]
const FIRST := ["Teo’s tin","I remember golden soup. Three little moons with yellow centres. Paz picked the sweet kernels out of mine and I let her.",[0,0,0],
	"The moons are eggs. Sweet kernels are corn.","A match! Tin 04. A. Mori. Window crew, Corp Row. I’ve been keeping her deposit warm for twelve years."]
# Each shift brings one short order, a plainer hint and a reply. All
# nine use distinct combinations. None depends on recognizing a color.
const ORDERS := [
	["Window crew","A bowl the colour of the sun. Cubes of tofu, please. And a strip of that seaweed that sticks to the roof of your mouth.",[0,1,2],
		"Gold, tofu and nori. He likes to save the seaweed for last.","Glass is clean. Sky’s filthy. I’ll come back tomorrow."],
	["Tugboat pilot","Something hot enough to make me cry. Prawns. And the little green rings, like the ones round the lights in the fog.",[1,2,1],
		"Chilli for heat, prawns and sliced scallions.","Perfect. For the record I was chopping onions."],
	["Early edition","I’ve got wet papers to dry and five minutes. Miso with a soft egg. Could you put something sweet in it?",[2,0,0],
		"Corn is the sweet one. Add it to the miso and egg.","You can have a paper. Sports page will need a minute."],
	["Patient seven","Gold broth. The curly pink things with tails. And lots of the spring onion. My date’s got a cold.",[0,2,1],
		"Prawns have tails. Scallions are spring onions.","She says she can smell it from upstairs. It’s a miracle."],
	["Booth six","Turn the heat up. I’ll have my usual little white cubes. And sweetcorn. Don’t tell the others I called it sweet.",[1,1,0],
		"Spicy chilli, tofu cubes and corn.","Next time, two spoons. I think the person in booth five likes me."],
	["Cable diver","Miso for me. I like a bowl that tastes like the bottom of the sea. Shellfish and a dry sheet of seaweed.",[2,2,2],
		"Miso, prawn and nori.","It’s good to see what I’m eating. My lamp went out at lunch."],
	["First train","Gold soup, egg, something green. Nothing from the ocean. I’ve just come off a six-month crossing.",[0,0,1],
		"Scallions grow on land. Add them to gold broth and egg.","Thank you. I thought I was going to start growing gills."],
	["Last song","The red soup. An egg cut in half. Got any of those black sheets that go all wavy when you dip them?",[1,0,2],
		"Chilli, egg and a sheet of nori.","This is the best part of doing the late set. Don’t tell the audience."],
	["Night nursery","Miso, little cubes and yellow kernels. My kid thinks the corn in the bottom is buried treasure.",[2,1,0],
		"Miso, tofu and corn.","Look at that. We’ve struck gold again."],
]
const XP := 6
const TIPS := 12
const GOAL := 3


static func ready(record: Dictionary) -> bool:
	return int(record.get("step",0))==7


static func progress(record: Dictionary) -> int:
	return int(record.get("kitchen",{}).get("step",0))


static func valid(record: Dictionary, day: int) -> bool:
	var pot: Variant = record.get("kitchen",{})
	if not pot is Dictionary: return false
	if pot.is_empty(): return true
	if not ready(record) or not pot.get("pinned",false) is bool: return false
	for key in ["step","served","day"]:
		var n: Variant = pot.get(key,0)
		if not (n is int or n is float) or not is_finite(n) or n<0 or n>9.0e15 or n!=int(n): return false
	var stage := progress(record)
	var count := int(pot.get("served",0))
	var shift := int(pot.get("day",0))
	if stage>3 or count>shift or shift>day or (count==0)!=(shift==0): return false
	var kitchen: Variant = pot.get("first","")
	if not kitchen is String: return false
	if stage<3: return kitchen=="" and count==0
	return PLACES.has(kitchen) and not (pot.get("pinned",false) and day==shift)


static func operating(record: Dictionary, zone: String) -> bool:
	if progress(record)!=3 or not PLACES.has(zone): return false
	return record.kitchen.first==zone or int(record.kitchen.get("served",0))>=GOAL


static func served(state: Node) -> bool:
	return int(state.tide.get("kitchen",{}).get("day",0))==state.day


static func order(record: Dictionary) -> Array:
	if progress(record)<3: return FIRST
	# A skipped night never changes a ticket. Every ninth customer closes
	# the circuit. Both possible first counters see all nine requests.
	var count := int(record.kitchen.get("served",0))
	var offset := 0 if record.kitchen.first=="corp_row" else 4
	return ORDERS[(count*5+offset)%ORDERS.size()]


static func objective(state: Node, here: String) -> Dictionary:
	if not ready(state.tide) or served(state): return {}
	var stage := progress(state.tide)
	if stage<3:
		var step: Array = STOPS[stage]
		return {"zone":PEOPLE[step[0]],"key":"tide_"+step[0],"title":step[1],"detail":step[2]}
	var zone: String = here if operating(state.tide,here) else state.tide.kitchen.first
	return {"zone":zone,"key":"tide_"+PLACES[zone],"title":"Cook for the night shift","detail":GameData.district_name(zone)+"  /  "+order(state.tide)[0]}


static func pin(state: Node, value: bool) -> bool:
	if not ready(state.tide) or served(state) or not state.district_unlocked(PEOPLE.teo): return false
	return state.commit_reward(func(next: Node) -> void:
		if not next.tide.has("kitchen"): next.tide.kitchen = {}
		if value: next.shore.erase("track")
		next.tide.kitchen.pinned = value)


static func advance(state: Node, stage: int, zone: String, who: String, meal: Array = [], first := "") -> bool:
	if not ready(state.tide) or progress(state.tide)!=stage or served(state): return false
	if not PEOPLE.has(who) or PEOPLE[who]!=zone or not state.district_unlocked(PEOPLE.teo) or not state.district_unlocked(zone): return false
	if objective(state,zone).key!="tide_"+who or state.last_district!=zone: return false
	if stage==2:
		if not PLACES.has(first): return false
	elif first!="": return false
	if stage in [1,3]:
		if meal!=order(state.tide)[2]: return false
	elif not meal.is_empty(): return false
	return state.commit_reward(func(next: Node) -> void:
		if not next.tide.has("kitchen"): next.tide.kitchen = {}
		var info: Dictionary = next.tide.kitchen
		info.step = mini(3,stage+1)
		info.pinned = stage!=3
		if info.pinned: next.shore.erase("track")
		if stage==2: info.first = first
		if stage==3:
			info.day = next.day
			info.served = int(info.get("served",0))+1
			next.energy = mini(next.max_energy,next.energy+2)
			next.add_cash(TIPS)
			next.add_xp(XP))
