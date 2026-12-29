extends RefCounted
## A destination is a person, a guarded case or the operator's own signal desk.
const Neighbors := preload("res://scripts/nightline/rail_salvage.gd")
const GUARDS := {
	"contract_sentry":{"zone":"corp_row","at":Vector2(49.8,20.2),"case":"payroll","ink":"ff8268"},
	"contract_ice":{"zone":"darknet","at":Vector2(28.6,12.4),"case":"archive","ink":"8cd7ff"},
	"contract_guardian":{"zone":"drowned_quarter","at":Vector2(31.3,17.8),"case":"backup","ink":"76ffcd"},
}


static func zone(id: String) -> String:
	if id == "desk": return "home"
	if GUARDS.has(id): return GUARDS[id].zone
	for place: String in Neighbors.NEIGHBORS:
		if Neighbors.NEIGHBORS[place].id == id: return place
	# Roaming NPCs and bosses may disappear during a job or after sleep.
	if id in GameData.NPC_SCHEDULE or id in GameData.RIOT_CREW_BY_DISTRICT.values(): return ""
	return GameData.NPCS.get(id,{}).get("district","")


static func title(id: String) -> String:
	if id == "desk": return "4B laptop"
	if GUARDS.has(id): return GameData.ENEMIES[id].name
	for who: Dictionary in Neighbors.NEIGHBORS.values():
		if who.id == id: return who.name
	return GameData.NPCS.get(id,{}).get("name","")
