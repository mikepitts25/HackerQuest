extends RefCounted
## The B-side is a separate, optional case. No seventh ticket, spare job slot
## or extra campaign gate. Progress and the chosen radio partner live in the
## operator's profile. Route and reward are checked again before each write.
const Instrument := preload("res://scripts/nightline/tide/instrument.gd")
const Kitchen := preload("res://scripts/nightline/tide/kitchen.gd")
const POSTS := {"rook":"low_tide","sena":"kite_pier","paz":"plaza"}
const CREW := {
	"rook":{"at":2,"title":"DJ","perk":"One extra command on Signal desk patches, up to the size of the deck."},
	"paz":{"at":4,"title":"Board courier","perk":"Ride my loaner at 135% walking speed. Own a board? I’ll tune it for 10% more speed."},
	"sena":{"at":7,"title":"Kite rigger","perk":"Start each campaign duel with 1 extra charge, including after the café repair."},
}
const STEPS := [
	["low_tide","rook","Meet Rook","Low Tide  /  DJ booth"],
	["low_tide","rook","Isolate the knock","Low Tide  /  Rook’s mixer"],
	["plaza","paz","Find the board courier","Plaza  /  Paz’s charging rack"],
	["market","dove","Rewind the lift tape","Market  /  Dove’s tape stall"],
	["kite_pier","sena","Find the kite rigger","Kite Pier  /  Sena’s garden"],
	["kite_pier","array","Tune the sky","Kite Pier  /  Aerial array"],
	["low_tide","rook","Choose the last track","Low Tide  /  Rook’s booth"],
]
const PUMPS := ["underpass","otis","Restart the flood pumps","Underpass  /  Otis’s pumps"]
const PAGES := [
	"During the break in Afterimage, somebody knocks on the inside of a lift door. The lift was pulled out twelve years ago.",
	"Rook recorded the club on a night it was empty. There are four channels on her mixer. Two carry the knock.",
	"A board hits the rail just after the fourth knock. Paz was the last courier on this run.",
	"Paz ran up to call the lift for her brother. They both got out, but he’s always thought she left him down there.",
	"Somebody on the roof sent the lift back down. A scrap of yellow kite paper is caught under the call button.",
	"Sena and Paz held down the call button with kite paper. The ferry aerial picked up the return channel.",
	"Paz’s brother knocked back. She hears him asking if the soup is still hot. Take the recording to Rook.",
]


static func step(record: Dictionary) -> int:
	return int(record.get("step",0))


static func objective(record: Dictionary) -> Dictionary:
	var n := step(record)
	if n>=STEPS.size(): return {}
	var row: Array = PUMPS if n==3 and record.route=="pumps" else STEPS[n]
	return {"zone":row[0],"key":"tide_"+row[1],"title":row[2],"detail":row[3]}


static func gate(state: Node, here: String, zone: String) -> String:
	var guard := GameData.transit_guard(here,zone)
	if guard=="" or state.crew_boss_defeated(guard): return ""
	var rep: int = GameData.STATUS_RANKS[GameData.RIOT_CREW_CHALLENGE_REQ[guard]].rep
	if state.crew_boss_ready(guard):
		return "Beat %s to open this exit." % GameData.ENEMIES[guard].name
	return "%s guards the exit. You have %d of %d REP. Earn more at your desk or take work that pays REP." % [GameData.ENEMIES[guard].name,state.reputation,rep]


static func instrument(record: Dictionary) -> String:
	match step(record):
		1: return "mix"
		3: return record.route
		5: return "kite"
	return ""


static func recruited(record: Dictionary, who: String) -> bool:
	return CREW.has(who) and step(record)>=CREW[who].at


static func walking_with(record: Dictionary, zone: String) -> String:
	var who: String = record.get("partner","")
	return who if record.get("together",false) and POSTS.get(who,"")!=zone else ""


static func valid(record: Variant, day := 1) -> bool:
	if not record is Dictionary: return false
	var stage: Variant = record.get("step",0)
	if not (stage is int or stage is float) or not is_finite(stage) or stage<0 or stage>STEPS.size() or stage!=int(stage):
		return false
	var route: Variant = record.get("route","")
	var ending: Variant = record.get("ending","")
	var partner: Variant = record.get("partner","")
	if not route is String or not ending is String or not partner is String: return false
	if route not in (["tape","pumps"] if stage>=3 else [""]): return false
	if ending not in (["broadcast","private"] if stage==7 else [""]): return false
	if not record.get("pinned",false) is bool or (record.get("pinned",false) and stage==7): return false
	if partner!="" and not recruited(record,partner): return false
	var together: Variant = record.get("together",false)
	if not together is bool or (together and partner==""): return false
	var desk := instrument(record)
	if desk!="" and not record.has("dials"): return false
	return Instrument.valid(desk,record.get("dials",[])) and Kitchen.valid(record,day)


static func pin(state: Node, on: bool) -> bool:
	if on and step(state.tide)>=STEPS.size(): return false
	return state.commit_reward(func(next: Node) -> void:
		next.tide.pinned = on
		if on: next.shore.erase("track"))


static func partner(state: Node, who: String) -> bool:
	if who!="" and not recruited(state.tide,who): return false
	return state.commit_reward(func(next: Node) -> void:
		next.tide.partner = who
		if who=="": next.tide.together = false)


static func invite(state: Node, who: String, on: bool) -> bool:
	if not recruited(state.tide,who) or who!=state.tide.get("partner",""): return false
	return state.commit_reward(func(next: Node) -> void:
		next.tide.together = on
		if on: next.shore.erase("friend"))


static func edit(state: Node, which: String, channel: int) -> bool:
	if state.trace_active or instrument(state.tide)!=which or which=="": return false
	if state.last_district!=objective(state.tide).zone: return false
	var before: Array = state.tide.dials
	var after: Array = Instrument.RESET[which].duplicate() if channel==-1 else Instrument.turn(which,before,channel)
	if before==after: return true
	# Keep intermediate edits in the live draft. The normal pause, travel,
	# sleep and quit saves include them. Only settlement pays a reward.
	state.tide.dials = after
	return true


static func advance(state: Node, expected: int, zone: String, key: String, choice := "") -> bool:
	var record: Dictionary = state.tide
	var target := objective(record)
	if target.is_empty() or expected!=step(record) or zone!=target.zone or key!=target.key: return false
	if state.last_district!=zone or not state.district_unlocked(zone): return false
	if expected==2:
		if choice not in ["tape","pumps"]: return false
	elif expected==6:
		if choice not in ["broadcast","private"]: return false
	elif choice!="": return false
	var kind := instrument(record)
	if kind!="" and Instrument.issue(kind,record.dials)!="": return false
	return state.commit_reward(func(next: Node) -> void:
		var data: Dictionary = next.tide
		data.step = expected+1
		data.pinned = data.step<STEPS.size()
		if data.pinned: next.shore.erase("track")
		if expected==2: data.route = choice
		var desk := instrument(data)
		data.dials = Instrument.RESET[desk].duplicate() if desk!="" else []
		if expected==1: data.partner = "rook"
		if expected==6:
			data.ending = choice
			next.add_cash(80)
			next.add_xp(24))


static func epilogue(record: Dictionary) -> String:
	if record.get("ending","")=="broadcast":
		return "The whole bay tapped back. A pink pulse runs down the roof lights every time the record turns."
	return "Paz and her brother got the only copy. Rook plays the instrumental. A little golden ray keeps watch above the booth."
