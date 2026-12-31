extends RefCounted
## The night crew and Low Tide's travelling visitors use separate decks.
## Address the hands by day so changing maps never draws a different card.
const Mail := preload("res://scripts/nightline/shore/mail.gd")
const Calls := preload("res://scripts/nightline/shore/crew_calls.gd")
const Scenes := Calls.Scenes
const Tips := preload("res://scripts/nightline/shore/tips.gd")
const ASSISTS := {
	"plaza":["Bea gets the tickets stamped.","cash"],
	"market":["Min packs you a meal.","energy"],
	"underpass":["Rafi covers your tracks.","heat"],
	"corp_row":["Vera collects a finder’s fee.","cash"],
	"darknet":["Kiko shows you a shortcut.","xp"],
	"drowned_quarter":["Alma saves you a seat on the ferry.","energy"],
	"corp_datacenter":["Moss slips your name off the roster.","heat"],
}
const BACKSTAGE := {
	"rook":["Rook plays your set on the radio.","xp"],
	"paz":["Paz splits the courier fee.","cash"],
	"sena":["Sena spots the patrol early.","heat"],
}
const RATE := {"xp":"+5 XP","cash":"+$8","energy":"+1 energy","heat":"−4 Heat"}


static func card(zone: String, day: int, deck: int) -> int:
	return Calls.card(zone,day,deck)


static func offer(state: Node, zone: String) -> Array:
	return Calls.CALLS[zone][card(zone,state.day,state.street_seed)]


static func can_call(state: Node, zone: String) -> bool:
	return Mail.recruited(state.shore,state.tide,offer(state,zone)[0])


static func scene(state: Node, zone: String) -> Array:
	return Scenes[zone][card(zone,state.day,state.street_seed)]


static func picked(state: Node, zone: String) -> int:
	var found: Dictionary = state.shore.get("visits",{}).get(zone,{})
	return int(found.choice) if found.get("day",0)==state.day else -1


static func companion(state: Node, zone: String) -> String:
	var id := Mail.Story.walking_with(state.tide,zone)
	return id if id!="" else Mail.walking_with(state.shore,zone)


static func favour(who: String) -> Array:
	if who in BACKSTAGE: return BACKSTAGE[who]
	return ASSISTS[Mail.Book.hometown(who)]


static func assist(state: Node, zone: String) -> String:
	if state.shore.get("team_day",0)==state.day or picked(state,zone)>=0: return ""
	var friend := companion(state,zone)
	if friend=="": return ""
	var kind: String = favour(friend)[1]
	if kind=="energy" and state.energy>=state.max_energy: return "xp"
	if kind=="heat" and state.heat<4: return "xp"
	return kind


static func perk(zone: String) -> String:
	return RATE[ASSISTS[zone][1]]


static func choose(state: Node, here: String, zone: String, day: int, index: int, choice: int, caller := "") -> bool:
	if not Mail.local(state,zone,here) or state.day!=day or picked(state,zone)>=0: return false
	if choice not in [0,1,2] or (choice==1 and state.energy<1) or card(zone,day,state.street_seed)!=index: return false
	if choice==2:
		if not can_call(state,zone) or caller!=offer(state,zone)[0]: return false
	elif caller!="": return false
	var help := assist(state,zone)
	return state.commit_reward(func(next: Node) -> void:
		if not next.shore.has("visits"): next.shore.visits = {}
		next.shore.visits[zone] = {"day":day,"choice":choice}
		if choice==2: next.shore.visits[zone].crew = caller
		Tips.give(next,zone,index,choice)
		if help!="":
			next.shore.team_day = next.day
			if help=="xp": next.add_xp(5)
			if help=="cash": next.add_cash(8)
			if help=="heat": next.add_heat(-4,true)
			if help=="energy": next.energy = mini(next.max_energy,next.energy+1))
