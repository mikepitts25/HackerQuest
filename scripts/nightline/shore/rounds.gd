extends RefCounted
## The night crew and Low Tide's travelling visitors use separate decks.
## Address the hands by day so changing maps never draws a different card.
const Mail := preload("res://scripts/nightline/shore/mail.gd")
const Scenes := preload("res://scripts/nightline/shore/incidents.gd").SCENES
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
const RATE := {"xp":"+5 XP","cash":"+$8","energy":"+1 energy","heat":"−4 Heat"}


static func card(zone: String, day: int, deck: int) -> int:
	if not Scenes.has(zone) or day<=0: return -1
	var cycle := floori((day-1)/4.)
	var pos := (day-1)%4
	var order := _shuffle(zone,cycle,deck)
	if pos<2 and cycle>0 and order[0]==_shuffle(zone,cycle-1,deck)[3]:
		pos = 1-pos
	return order[pos]


static func _shuffle(zone: String, cycle: int, deck: int) -> Array:
	var rng := RandomNumberGenerator.new()
	rng.seed = hash("shore/%s/%d/%d" % [zone,cycle,deck])
	var bag := [0,1,2,3]
	var result := []
	while not bag.is_empty(): result.append(bag.pop_at(rng.randi_range(0,bag.size()-1)))
	return result


static func scene(state: Node, zone: String) -> Array:
	return Scenes[zone][card(zone,state.day,state.street_seed)]


static func picked(state: Node, zone: String) -> int:
	var found: Dictionary = state.shore.get("visits",{}).get(zone,{})
	return int(found.choice) if found.get("day",0)==state.day else -1


static func assist(state: Node, zone: String) -> String:
	if state.shore.get("team_day",0)==state.day or picked(state,zone)>=0: return ""
	if Mail.walking_with(state.shore,zone)=="": return ""
	var kind: String = ASSISTS[state.shore.friend][1]
	if kind=="energy" and state.energy>=state.max_energy: return "xp"
	if kind=="heat" and state.heat<4: return "xp"
	return kind


static func perk(zone: String) -> String:
	return RATE[ASSISTS[zone][1]]


static func choose(state: Node, here: String, zone: String, day: int, index: int, choice: int) -> bool:
	if not Mail.local(state,zone,here) or state.day!=day or picked(state,zone)>=0: return false
	if choice not in [0,1] or choice>state.energy or card(zone,day,state.street_seed)!=index: return false
	var help := assist(state,zone)
	return state.commit_reward(func(next: Node) -> void:
		if not next.shore.has("visits"): next.shore.visits = {}
		next.shore.visits[zone] = {"day":day,"choice":choice}
		Tips.give(next,zone,index,choice)
		if help!="":
			next.shore.team_day = next.day
			if help=="xp": next.add_xp(5)
			if help=="cash": next.add_cash(8)
			if help=="heat": next.add_heat(-4,true)
			if help=="energy": next.energy = mini(next.max_energy,next.energy+1))
