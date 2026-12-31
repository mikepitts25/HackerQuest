extends RefCounted
## A single operator clock for the whole city, including unloaded streets.
## Opening a menu, changing maps or leaving the app never consumes a turn.
## Only Sleep deals new encounters. Riders can catch another lap for free.
const Roster := preload("res://scripts/nightline/bus/roster.gd")
const Scenes := preload("res://scripts/nightline/bus/exchanges.gd").SCENES
const Film := preload("res://scripts/nightline/shore/film.gd")
const STOPS := Roster.STOPS
const NAMES := Roster.RUNS
const Seats := preload("res://scripts/nightline/bus/seats.gd")
const Weather := preload("res://scripts/nightline/bus/shelter.gd")
const BEAT := Roster.BEAT
const LAP := 4.*BEAT
const MEET := Roster.MEET
const ARRIVE := 3.
const WORK := 20.
const Breaks := preload("res://scripts/nightline/bus/breaks.gd").LINES
const KEY := "night_bus"


static func time(state: Node) -> float:
	return float(state.bus.get("clock",MEET))


static func run(state: Node) -> int:
	return Roster.run_now(state.bus)


static func second(state: Node) -> float:
	return fmod(time(state),BEAT)


static func street_time(state: Node) -> float:
	var t := second(state)
	if not state.reduced_motion: return t
	# Still poses at both places, with the same direct access as the live street.
	return WORK if t>=16. and t<31. else 38.


static func advance(state: Node, delta: float) -> void:
	var stamp := fposmod(time(state)+delta,LAP)
	# A saved number rounded to 288 by JSON must wrap onto the next lap.
	state.bus.clock = 0. if is_equal_approx(stamp,LAP) else stamp


static func station(zone: String) -> Dictionary:
	return {"zone":zone,"key":KEY,"title":"Night bus","detail":GameData.district_name(zone)+"  /  Bus stop"}


static func gate(state: Node, here: String, zone: String) -> String:
	if zone not in STOPS: return "There’s no bus here."
	if not state.district_unlocked(zone):
		var need: int = GameData.DISTRICTS[zone].status_req
		return "Reach %d REP for %s."%[GameData.STATUS_RANKS[need].rep,GameData.district_name(zone)]
	return Film.Story.gate(state,here,zone)


static func local(state: Node, here: String, shift: int) -> bool:
	return here in STOPS and Film.Mail.local(state,here,here) and run(state)==shift


static func chosen(state: Node, here: String, shift: int) -> int:
	return int(state.bus.get("chats",{}).get(Roster.key(here,shift),-1))


# The pavement and the silent, untimed transcript tell the same story.
static func lines(state: Node, topic: String) -> Array:
	var pick := int(state.bus.get("chats",{}).get(topic,-1))
	return Scenes[topic].talk if pick<0 else Scenes[topic].again[pick]


static func memory(state: Node, who: String, shift: int) -> Dictionary:
	var last := Roster.route(who,posmod(shift-1,4))
	if last.is_empty(): return {}
	var choice := chosen(state,last.zone,last.run)
	if choice<0: return {}
	var key := Roster.key(last.zone,last.run)
	var slot := 2 if Roster.RIDERS.find(who)<8 else 3
	return {"line":Scenes[key].offers[choice][slot],"zone":last.zone,"other":last.other}


static func reply(state: Node, here: String, shift: int, names: Array, pick: int) -> bool:
	if not local(state,here,shift) or pick not in [0,1] or names!=Roster.pair(here,shift): return false
	if chosen(state,here,shift)!=-1: return false
	return state.commit_reward(func(next: Node) -> void:
		if not next.bus.has("chats"): next.bus.chats = {}
		next.bus.chats[Roster.key(here,shift)] = pick)


# Book a specific meeting at a reachable stop. A blocked trip can't change
# the timetable. On a shared ride recheck both the rider and the destination.
static func meet(state: Node, here: String, zone: String, shift: int) -> bool:
	if shift<0 or shift>=4 or gate(state,here,zone)!="": return false
	if not Film.Mail.local(state,here,here): return false
	return state.commit_reward(func(next: Node) -> void: next.bus.clock = BEAT*shift+MEET)


static func visit(state: Node, here: String, shift: int, who: String) -> bool:
	if shift<0 or shift>=4 or who not in Roster.RIDERS: return false
	if gate(state,here,Roster.place(who,shift))!="" or not Film.Mail.local(state,here,here): return false
	return state.commit_reward(func(next: Node) -> void: next.bus.clock = BEAT*shift+WORK)


static func ride(state: Node, here: String, shift: int, who: String, dest: String) -> bool:
	if not local(state,here,shift) or who not in Roster.pair(here,shift): return false
	if Roster.place(who,shift+1)!=dest or gate(state,here,dest)!="": return false
	var friend := Seats.aboard(state,here,shift,who)
	return state.commit_reward(func(next: Node) -> void:
		next.last_district = dest
		if friend!="": next.bus.trips[friend] = {"step":Seats.ARRIVE}
		next.bus.clock = BEAT*((shift+1)%4)+ARRIVE)


# An express puts the operator down at the door, with no second walk.
# The public board keeps to the next departure. A request can instead
# pick up a named rider on any run. Neither grants a crew trip stamp.
static func express(state: Node, here: String, shift: int, zone: String, n: int, who: String) -> bool:
	if not local(state,here,shift) or zone==here or gate(state,here,zone)!="": return false
	if n<0 or n>3 or who not in Roster.pair(zone,n): return false
	if Seats.mandate(state.bus)==-1 or (Seats.mandate(state.bus)==0 and n!=(shift+1)%4): return false
	return state.commit_reward(func(next: Node) -> void:
		next.last_district = zone
		next.bus.clock = BEAT*n+(MEET if Seats.mandate(state.bus)==0 else ARRIVE))


static func valid(data: Variant, shore: Dictionary = {}, tide: Dictionary = {}, history: Dictionary = {}) -> bool:
	if not data is Dictionary: return false
	var stamp: Variant = data.get("clock",MEET)
	if not (stamp is float or stamp is int) or not is_finite(stamp) or stamp<0. or stamp>=LAP: return false
	var chats: Variant = data.get("chats",{})
	if not chats is Dictionary: return false
	for key in chats:
		if key not in Scenes or not Film.Mail._number(chats[key],0,1): return false
	return Seats.valid(data,shore,tide,history) and Weather.valid(data,shore,tide,history)


static func normalize(data: Dictionary) -> Dictionary:
	Seats.normalize(data)
	if data.has("loan"): data.loan = int(data.loan)
	if data.has("clock"): data.clock = float(data.clock)
	for key: String in data.get("chats",{}): data.chats[key] = int(data.chats[key])
	return data
