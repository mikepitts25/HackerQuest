extends RefCounted
## The six stations, their consequences, and the laptop's optional skill route.
## Works only on the local, fictional game economy. No external I/O.
const Patch := preload("res://scripts/nightline/patch_program.gd")
const Circuit = preload("res://scripts/nightline/circuit.gd")
const ORDER := ["plaza", "market", "underpass", "corp_row", "darknet", "drowned_quarter"]
const TAPES := ["mara","jun","inez","sol","ren","lio"]
const CALL := "Hey, it’s Pix. Train Nine is calling for help. It went under the bay twelve years ago."
const SISTER := "That’s my sister on the train. She still thinks it’s the night of the flood."
const DOORS := "I heard the doors open. For the first time in twelve years, I heard them open."
const WAITING := "Some of them made it. Can you stay with me until the next ferry?"
const EMPTY := "Did you hear anything? Leave the radio on. Please."
const CHAPTERS := [
	{"name": "The last fare", "at": Vector2(16.8, 41.3), "pay": 42, "bonus": 65, "rep": 1,
	"call": "A ticket is still printing at the Plaza. It’s warm. Can you pull the voice off it?",
	"who": "Mara  /  conductor", "tape": "“The water’s at the third step. Leave your bags. I’m counting heads, not tickets.”",
	"cut": "The printer spits out a damp roll of bills. The conductor’s seat goes quiet.",
	"lead": "One more call is coming from the Market. Byte Bully has the line."},
	{"name": "Paper lanterns", "at": Vector2(57.5, 20.25), "pay": 120, "bonus": 190, "rep": 3,
	"call": "The lanterns just lit up in the order of the stations. Someone’s signalling from inside.",
	"who": "Jun  /  night cook", "tape": "“I held a hot tin against the glass. She drew a little sun in the steam.”",
	"cut": "The till opens. At the noodle counter a burner clicks off by itself.",
	"lead": "The next light is below street level. Find the Tunnel Warden’s stop."},
	{"name": "High water", "at": Vector2(41, 15), "pay": 300, "bonus": 420, "rep": 5,
	"call": "The tunnel is full of umbrellas. All open. I can hear a dog barking under the tracks.",
	"who": "Inez  /  paramedic", "tape": "“That sound isn’t a pump. It’s a second train, on the other side of the glass.”",
	"cut": "Your balance climbs. The pounding on the other side of the glass stops.",
	"lead": "The transit office kept a second passenger list in Corp Row."},
	{"name": "The other manifest", "at": Vector2(7.5, 22.5), "pay": 620, "bonus": 950, "rep": 24,
	"call": "Two lists. Same names. One has a time of death. The other has a monthly storage fee.",
	"who": "Sol  /  systems clerk", "tape": "“They told me the copies wouldn’t dream. Then I heard my dad asking for his glasses.”",
	"cut": "The clerk’s storage bill is cancelled. So is the address where a voice used to live.",
	"lead": "The copies run on the Trunk. It’s using the café to keep them awake."},
	{"name": "House of static", "at": Vector2(12, 22), "pay": 1200, "bonus": 1800, "rep": 15,
	"call": "Every screen in the café is playing the same four seconds. R10T keeps looking right at me.",
	"who": "Ren  /  night guard", "tape": "“I watched him cut his own implant out. Next minute he’s on the screen, waving me through.”",
	"cut": "Your cut arrives from R10T’s account. In the reflection, the guard stands up and walks away.",
	"lead": "Oracle’s final contract can open the bay. R10T knows where the train stops."},
	{"name": "Doors on the left", "at": Vector2(32.4, 17.5), "pay": 2400, "bonus": 3600, "rep": 10,
	"call": "I can see the carriage lights from here. If we break the loop, what happens to the people still on it?",
	"who": "Lio  /  Pix’s sister", "tape": "“Pix, I can see the sunrise from here. Will you tell Mum I got the window seat?”",
	"cut": "The last fare drops into your account. Pix takes off her headphones and sits down on the wet concrete.",
	"lead": "The Trunk is the lock. Bring the key to the end of the walkway."},
]

static func count_voices(state: Node) -> int:
	var count := 0
	for district: String in ORDER:
		if state.line_history.get(district, "") == "V":
			count += 1
	return count


static func next_stop(state: Node) -> int:
	for i in ORDER.size():
		if not state.line_history.has(ORDER[i]):
			return i
	return ORDER.size()


static func block(state: Node, i: int) -> String:
	if i < 0 or i >= ORDER.size():
		return "Unknown station."
	if state.line_history.has(ORDER[i]):
		return "This stop has already broadcast."
	var next := next_stop(state)
	if i != next:
		return "Connect %s first." % GameData.DISTRICTS[ORDER[next]].name
	if i > 0:
		var boss: String = GameData.RIOT_CREW_BY_DISTRICT[ORDER[i-1]]
		if not state.crew_boss_defeated(boss) and not state.game_beaten:
			return "Clear %s in %s first." % [GameData.ENEMIES[boss].name, GameData.DISTRICTS[ORDER[i-1]].name]
	if not state.district_unlocked(ORDER[i]):
		return "Reach %s to travel here." % GameData.STATUS_RANKS[GameData.DISTRICTS[ORDER[i]].status_req].title
	return ""


static func site_block(state: Node, id: String) -> String:
	if not GameData.TARGETS.has(id) or not state.has_computer:
		return "You need a laptop."
	var t: Dictionary = GameData.TARGETS[id]
	if state.reputation < t.rep_req:
		return "Needs %d reputation." % t.rep_req
	if not state.target_unlocked(id):
		return "Find all four city fragments."
	if state.exploited.has(id):
		return "Already connected today."
	if state.cpu < t.cpu_cost:
		return "Needs %d CPU. Rest or upgrade your rig." % t.cpu_cost
	if state.energy < 1:
		return "Eat or sleep for 1 energy."
	return ""


static func ticket(state: Node, i: int) -> Dictionary:
	return {"key": ORDER[i], "index": i, "layout": Circuit.STOPS[i], "flip": 0, "spare": 0, "day": state.day}


static func site(state: Node, id: String) -> Dictionary:
	var t: Dictionary = GameData.TARGETS[id]
	var layout: Array = Circuit.SITES[id]
	if state.legacy_desk_drafts.has(id):
		layout = Circuit.PREVIEW_SITES[clampi(int(t.difficulty)-1,0,Circuit.PREVIEW_SITES.size()-1)]
	var assist := int(state.tide.get("partner","")=="rook")
	if state.target_required_gear(t) != "" and state.target_required_gear_equipped(t):
		assist += 2
	if state.target_wifi_backdoor_modifier(t) > 0:
		assist += 1
	return {"key": id, "index": ORDER.find(t.district), "layout": layout,
		"flip": (state.day + GameData.TARGETS.keys().find(id)) % 8, "spare": assist, "day": state.day}


static func program(info: Dictionary) -> Patch:
	return Patch.new(info.key,info.flip,info.spare)


# Old saves contain numeric taps on a station, desk or early preview layout.
# Only translate on opening that job. Validate the original path before
# carrying its branch and proportion of useful work into the new editor.
static func resume(info: Dictionary, draft: Array) -> Patch:
	var patch := program(info)
	if draft.is_empty(): return patch
	if draft[0] is String:
		patch.restore(draft)
		return patch
	var old := Circuit.new()
	# The original rig may have been taken off. A desk file could have
	# one extra link locally and two from gear. Only the old path can use
	# that ceiling. The new program must fit the current equipment.
	var ceiling := 0
	if info.key in GameData.TARGETS:
		ceiling = 3 if GameData.TARGETS[info.key].has("required_gear") else 1
	old.setup(info.layout,info.flip,ceiling)
	if not old.restore(draft): return patch
	if old.cargo != "": patch.choose(old.cargo)
	var best := patch.completion()
	if old.done():
		for i in best: patch.stage(i)
		patch.run()
	else:
		var path := old.best_route(patch.cargo)
		var total := path.size() if not path.is_empty() else old.budget
		var credit := clampi(roundi(float(best.size()) * old.taps.size() / total),1,best.size()-1)
		for j in credit: patch.stage(best[j])
	return patch


static func quote(state: Node, info: Dictionary, b: Patch) -> Dictionary:
	var is_story: bool = info.key in ORDER
	var paid := b.cargo == "$"
	var raw := 0
	var funds: int
	var bonus: int
	var xp: int
	var rep: int
	var cpu := 0
	if is_story:
		var stop: Dictionary = CHAPTERS[info.index]
		funds = stop.pay
		bonus = stop.bonus
		raw += 15 if paid else 0
		rep = stop.rep
		xp = 25 + int(info.index) * 20
	else:
		var t: Dictionary = GameData.TARGETS[info.key]
		funds = t.payout_min
		bonus = t.payout_max - t.payout_min
		raw += int(t.heat) if paid else ceili(float(t.heat) * 0.45)
		rep = 1 if state.hacked_ever.has(info.key) else 2 + int(t.difficulty) / 2
		xp = int(t.difficulty) * 10
		cpu = t.cpu_cost
	# Apply status, perks and rounding to the whole amount, including the
	# marked command. Quote its marginal cost in the player's actual Heat.
	var heat: int = state.heat_gain(raw)
	var penalty: int = state.heat_gain(raw+8)-heat if b.hot>=0 else 0
	return {"funds": funds + (bonus if paid else 0), "bonus": bonus, "heat": heat + b.alarms * penalty,
		"penalty": penalty, "rep": rep + int(state.background == "face"), "base_rep": rep, "xp": xp, "cpu": cpu}


# Rebuild from authoritative content and replay the program. Never trust a stale
# button, serialized quote or the display's mutable counters when settling.
static func send(state: Node, info: Dictionary, draft: Array) -> Dictionary:
	if state.trace_active or state.day != info.day:
		return {"error": "The signal changed. Reopen this line."}
	var key: String = info.key
	var story := key in ORDER
	var i := ORDER.find(key)
	var reason := block(state, i) if story else site_block(state, key)
	if reason != "":
		return {"error": reason}
	var live := ticket(state, i) if story else site(state, key)
	var b := program(live)
	if not b.restore(draft) or not b.passed:
		return {"error": "Run a matching patch before sending."}
	var q := quote(state, live, b)
	var before_cash: int = state.cash
	var before_level: int = state.level
	var before_xp: int = state.xp
	var before_heat: int = state.heat
	var committed: bool = state.commit_reward(func(next: Node) -> void:
		next.line_drafts.erase(key)
		next.legacy_desk_drafts.erase(key)
		if story:
			next.line_history[key] = b.cargo
			next.line_started = true
			if i == 0:
				q["deck"] = next.grant_gear("rig_script")
			next.add_mastery(key,2)
			next.add_xp(q.xp)
		else:
			var t: Dictionary = GameData.TARGETS[key]
			next.exploited[key] = true
			next.cpu -= int(q.cpu)
			next.energy -= 1
			q["drop"] = next.register_hack(key,t.difficulty)
			if t.has("loot_item"):
				next.add_item(t.loot_item)
				q["loot"] = GameData.ITEMS[t.loot_item].name
		next.add_cash(q.funds)
		next.add_rep(q.base_rep)
		next.add_heat(q.heat,true))
	if not committed:
		return {"error":"Couldn’t save. Your patch is still here. Free some space and try Send again."}
	# Milestones, contract and rank bonuses may all trigger inside one send.
	# Show what reached the account in addition to the agreed amount.
	var gained_xp: int = state.xp - before_xp
	for level in range(before_level, state.level):
		gained_xp += state.xp_needed(level)
	q["bonus_cash"] = state.cash - before_cash - q.funds
	q["bonus_xp"] = gained_xp - q.xp
	q["refill"] = state.level > before_level
	q["heat_added"] = state.heat - before_heat
	q["cargo"] = b.cargo
	return q


static func last_call(state: Node) -> Dictionary:
	if count_voices(state)==0:
		return {"clip":"empty","caption":EMPTY}
	if state.line_history.get("drowned_quarter")!="$":
		return {"clip":"doors","caption":DOORS}
	return {"clip":"waiting","caption":WAITING}


static func ending(state: Node) -> Dictionary:
	var n := count_voices(state)
	if n == 6:
		return {"art": 0, "title": "All stations", "text": "Six voices make it to shore. Mara calls the roll. For once, everybody answers. Lio asks Pix to open a window so she can hear real rain."}
	if n == 0:
		return {"art": 2, "title": "An empty carriage", "text": "There’s more money in your account than there used to be. Pix leaves the radio on until sunrise. Nobody calls."}
	var last := "Lio asks Pix to stay on the line a little longer." if state.line_history.get("drowned_quarter") == "V" else "Pix waits for Lio until the last ferry leaves."
	return {"art": 1, "title": "The night shift", "text": "%d of six voices make it to shore. The rest are just names on damp paper. %s" % [n, last]}
