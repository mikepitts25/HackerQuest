extends RefCounted
## Booting a repair is free. The original "wired" receipt key means the
## operator earned the parts-only price, including in older saves.
const Line := preload("res://scripts/nightline/line.gd")
const Board := preload("res://scripts/nightline/memory_bank.gd")
const COAT := "coat_conductor"
const PROJECTS := [
	{"name":"Rain shelter","crew":280,"parts":170,"benefit":"+2 max HP in every duel",
	"pitch":"The late ferry docks after the gates close. Put a roof over the platform for the families waiting out the rain.",
	"news":"The driver leaves the lights on. Three kids are doing homework under the new roof."},
	{"name":"Midnight kitchen","crew":700,"parts":430,"benefit":"+2 energy now and every morning",
	"pitch":"Jun’s neighbours still keep his stock warm. Give them a counter where the street crews can eat after midnight.",
	"news":"Two bowls of noodles on the counter. One has a sun drawn in the steam."},
	{"name":"Air exchange","crew":2100,"parts":1300,"benefit":"Lose 10 more Heat overnight",
	"pitch":"Clear the steam from the old pedestrian tunnel. Everyone could use a quiet way home away from the drones.",
	"news":"The fans are turning again. You can hear footsteps now, and the click of a dog’s claws."},
	{"name":"Public archive","crew":5200,"parts":3200,"benefit":"+3 CPU now and every morning",
	"pitch":"The records office charges families to read their own files. Open a library on their doorstep.",
	"news":"Someone has left a pair of reading glasses on a stack of records. A queue forms in the rain."},
	{"name":"After-school arcade","crew":12500,"parts":7600,"benefit":"Begin every duel with 1 charge and play One Credit",
	"pitch":"The kids here play duels on strips of cardboard. Rebuild the old cabinets so they can practise for real.",
	"news":"A girl in a school tie takes a perfect run off the champion. He buys her chips."},
	{"name":"First light","crew":27000,"parts":16400,"benefit":"Raise the carriage and unlock Daybreak",
	"pitch":"Bring the last carriage to the surface. Fit a new light on the pier, and let the whole city see the sun.",
	"news":"A red carriage breaks the surface. Every ferry on the bay blows its horn."},
]


static func block(state: Node, i: int) -> String:
	if i < 0 or i >= PROJECTS.size(): return "Station unavailable."
	var zone: String = Line.ORDER[i]
	if state.line_projects.has(zone): return "Already open."
	if state.trace_active: return "Lose the trace first."
	if not state.line_history.has(zone): return "Answer the relay in %s first." % GameData.DISTRICTS[zone].name
	if i == 5:
		return "" if state.game_beaten else "Finish the last train’s journey first."
	var boss: String = GameData.RIOT_CREW_BY_DISTRICT[zone]
	if not state.crew_boss_defeated(boss): return "Beat %s to free this station." % GameData.ENEMIES[boss].name
	return ""


static func panel(state: Node, i: int) -> Board:
	var b := Board.new(i)
	var draft: Variant = state.workbench_drafts.get(Line.ORDER[i])
	if draft is Array: b.restore(draft)
	return b


static func quote(state: Node, i: int, wired: bool) -> Dictionary:
	var reason := block(state,i)
	if not reason.is_empty(): return {"error":reason}
	var p: Dictionary = PROJECTS[i]
	var price: int = p.parts if wired else p.crew
	var bank := panel(state,i)
	if wired and not bank.solved(): return {"error":"Clear the bad bits and test the boot first."}
	if not wired and bank.ones == 0: return {"error":"Memory is clear. Finish the boot and pay for parts only."}
	if state.cash < price: return {"error":"Save another $%d for this repair." % (price-state.cash)}
	return {"error":"","price":price,"left":state.cash-price}


static func settle(state: Node, i: int, wired: bool, quoted_cash: int) -> String:
	var bill := quote(state,i,wired)
	if not bill.error.is_empty(): return bill.error
	if state.cash != quoted_cash: return "Your balance changed. Check the new price."
	var zone: String = Line.ORDER[i]
	var before := {}
	for field: String in ["cash","max_energy","energy","max_cpu","cpu","daybreak"]:
		before[field] = state.get(field)
	var draft: Variant = state.workbench_drafts.get(zone)
	state.line_projects[zone] = "wired" if wired else "crew"
	state.workbench_drafts.erase(zone)
	state.cash = bill.left
	match zone:
		"market":
			state.max_energy += 2
			state.energy += 2
		"corp_row":
			state.max_cpu += 3
			state.cpu += 3
		"drowned_quarter":
			state.daybreak = true
	var awarded: bool = state.line_projects.size() == PROJECTS.size() and not state.owns_cosmetic(COAT)
	if awarded: state.owned_cosmetics.append(COAT)
	if not state.save_game():
		for field: String in before: state.set(field,before[field])
		if draft != null: state.workbench_drafts[zone] = draft
		state.line_projects.erase(zone)
		if awarded: state.owned_cosmetics.erase(COAT)
		return "Couldn’t save the repair. Your cash is safe."
	state.stats_changed.emit()
	state.quest_changed.emit()
	if awarded: state.cosmetics_changed.emit()
	return ""
