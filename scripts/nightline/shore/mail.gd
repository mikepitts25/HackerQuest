extends RefCounted
## Letters are independent of the work queue and take no contract slots.
## Pass the current scene's id as 'here'. The saved return address alone
## cannot distinguish Axiom's lobby from the inside of its datacenter.
const Calls := preload("res://scripts/nightline/shore/crew_calls.gd")
const Book := preload("res://scripts/nightline/shore/addresses.gd")
const Hands := preload("res://scripts/nightline/shore/hands.gd")
const Story := preload("res://scripts/nightline/tide/story.gd")
const XP := 12
const DONE := 4


static func step(record: Dictionary, zone: String) -> int:
	return int(record.get(zone,{}).get("step",0))


static func ending(record: Dictionary, zone: String) -> int:
	return int(record.get(zone,{}).get("end",-1))


static func posted(record: Dictionary) -> int:
	var n := 0
	for zone: String in Book.STOPS:
		if step(record,zone)==DONE: n += 1
	return n


static func _ready_for(record: Dictionary, history: Dictionary, zone: String) -> bool:
	if zone=="home": return posted(record)==6
	return history.get(Book.stop(zone),"") in ["V","$"]


static func open_case(state: Node, zone: String) -> bool:
	return zone in Book.CASES and state.district_unlocked(Book.stop(zone)) and _ready_for(state.shore,state.line_history,zone)


static func kept(state: Node, zone: String) -> bool:
	if zone=="home": return state.line_history.values().count("V")>0
	return state.line_history.get(Book.stop(zone),"")=="V"


static func local(state: Node, zone: String, here: String) -> bool:
	return zone==here and zone in Book.ZONES and state.last_district==Book.stop(zone) \
		and state.district_unlocked(Book.stop(zone)) and not state.trace_active


static func next_person(record: Dictionary, zone: String) -> String:
	return Book.guest(zone) if step(record,zone)==1 else Book.host(zone)


static func objective(state: Node, zone: String, here: String) -> Dictionary:
	if not open_case(state,zone): return {}
	var who := next_person(state.shore,zone)
	var stage := step(state.shore,zone)
	var title := "Meet "+who.capitalize()
	match stage:
		1: title = "Call Ida" if zone=="home" else "Ask "+who.capitalize()
		2: title = Book.WORK[Book.CASES.find(zone)]
		3: title = "Choose a reply"
		4: title = "Revisit "+Book.venue(zone)
	return Book.route(zone,who,here,title)


static func _number(x: Variant, lo: int, hi: int) -> bool:
	return (x is int or x is float) and is_finite(x) and x>=lo and x<=hi and int(x)==x


static func valid(data: Variant, history: Variant, day: int, tide: Dictionary = {}, deck := 0) -> bool:
	if not data is Dictionary or not history is Dictionary: return false
	for key in data:
		if key in ["track","friend","visits","team_day","photos"]: continue
		if key not in Book.CASES or not data[key] is Dictionary: return false
		var letter: Dictionary = data[key]
		if not _number(letter.get("step"),1,DONE): return false
		if letter.step>=2:
			if not _number(letter.get("lead"),0,1): return false
		elif letter.has("lead"): return false
		if letter.step==2:
			if not Hands.valid(key,letter.get("draft"),int(letter.lead)): return false
		elif letter.has("draft"): return false
		if letter.step==DONE:
			if not _number(letter.get("end"),0,1): return false
		elif letter.has("end"): return false
	# All step values must have been checked before counting the letters at home.
	for zone: String in Book.CASES:
		if data.has(zone) and not _ready_for(data,history,zone): return false
	var track: Variant = data.get("track","")
	if not track is String or (track!="" and (track not in Book.CASES or not _ready_for(data,history,track) or step(data,track)==DONE)): return false
	var buddy: Variant = data.get("friend","")
	if not buddy is String or (buddy!="" and (buddy not in Book.CASES or buddy=="home" or step(data,buddy)!=DONE)): return false
	var visits: Variant = data.get("visits",{})
	if not visits is Dictionary or not _number(data.get("team_day",0),0,day): return false
	for zone in visits:
		if zone not in Book.ZONES or not visits[zone] is Dictionary: return false
		var visit: Dictionary = visits[zone]
		if not _number(visit.get("day"),1,day) or not _number(visit.get("choice"),0,2): return false
		if visit.choice==2:
			var expert: String = Calls.CALLS[zone][Calls.card(zone,int(visit.day),deck)][0]
			if visit.get("crew","")!=expert or not recruited(data,tide,expert): return false
		elif visit.has("crew"): return false
	var photos: Variant = data.get("photos",{})
	if not photos is Dictionary: return false
	for zone in photos:
		if zone not in Book.ZONES or not _number(photos[zone],0,1): return false
		if not recruited(data,tide,Book.visitor(zone)): return false
	return true


static func normalize(data: Dictionary) -> Dictionary:
	for zone: String in Book.CASES:
		if not data.has(zone): continue
		var letter: Dictionary = data[zone]
		for key in ["step","lead","end"]:
			if letter.has(key): letter[key] = int(letter[key])
		if letter.has("draft"):
			for i in letter.draft.size(): letter.draft[i] = int(letter.draft[i])
	for visit: Dictionary in data.get("visits",{}).values():
		visit.day = int(visit.day)
		visit.choice = int(visit.choice)
	for zone: String in data.get("photos",{}):
		data.photos[zone] = int(data.photos[zone])
	if data.has("team_day"): data.team_day = int(data.team_day)
	return data


static func _track(next: Node, zone: String) -> void:
	if zone=="":
		next.shore.erase("track")
		return
	next.shore.track = zone
	if next.tide.get("pinned",false): next.tide.pinned = false
	if next.tide.get("kitchen",{}).get("pinned",false): next.tide.kitchen.pinned = false


static func pin(state: Node, zone: String) -> bool:
	if zone!="" and (not open_case(state,zone) or step(state.shore,zone)==DONE): return false
	return state.commit_reward(_track.bind(zone))


static func invite(state: Node, zone: String) -> bool:
	if zone!="" and (zone=="home" or zone not in Book.CASES or step(state.shore,zone)!=DONE): return false
	return state.commit_reward(func(next: Node) -> void:
		if zone=="": next.shore.erase("friend")
		else:
			next.shore.friend = zone
			if next.tide.get("together",false): next.tide.together = false)


static func walking_with(record: Dictionary, here: String) -> String:
	var zone: String = record.get("friend","")
	return Book.host(zone) if zone!="" and zone!=here else ""


static func recruited(record: Dictionary, tide: Dictionary, who: String) -> bool:
	if who in Story.CREW: return Story.recruited(tide,who)
	return who in Book.VISITORS and step(record,Book.hometown(who))==DONE


# Like the relay desk, edits survive normal saves, including travel and
# app backgrounding. Awards and completed steps always require a disk write.
static func edit(state: Node, here: String, zone: String, i: int) -> bool:
	if not local(state,zone,here) or step(state.shore,zone)!=2 or not open_case(state,zone): return false
	if i < -1 or i>=Hands.controls(zone).size(): return false
	var letter: Dictionary = state.shore[zone]
	var after := Hands.turn(zone,letter.draft,letter.lead,i)
	if after==letter.draft: return false
	letter.draft = after
	return true


static func advance(state: Node, here: String, zone: String, who: String, expected: int, choice := -1) -> bool:
	if not local(state,zone,here) or not open_case(state,zone): return false
	if expected!=step(state.shore,zone) or expected==DONE or who!=next_person(state.shore,zone): return false
	if expected==1 or expected==3:
		if choice not in [0,1]: return false
	elif choice!=-1: return false
	if expected==2 and not Hands.solved(zone,state.shore[zone].draft,state.shore[zone].lead): return false
	return state.commit_reward(func(next: Node) -> void:
		if expected==0: next.shore[zone] = {}
		var letter: Dictionary = next.shore[zone]
		letter.step = expected+1
		if expected==1:
			letter.lead = choice
			letter.draft = Hands.fresh(zone,choice)
		if expected==2: letter.erase("draft")
		if expected==3:
			letter.end = choice
			if next.shore.get("track","")==zone: _track(next,"")
			next.add_cash(Book.fee(zone))
			next.add_xp(XP)
		else: _track(next,zone))
