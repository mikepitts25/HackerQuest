extends RefCounted
## Authored local work. Positions are dry, accessible city locations, not random stops.

static func sources() -> Dictionary:
	return {
		"plaza_board": {"name": "Community dispatch", "district": "plaza", "pos": [24,12], "category": "Neighborhood errands", "tier": 0},
		"plaza_coffee": {"name": "Wired Coffee dispatch", "district": "plaza", "pos": [43,35], "category": "Deliveries & repairs", "tier": 0},
		"plaza_repair": {"name": "Patch repair kiosk", "district": "plaza", "pos": [50,22], "category": "Repairs, signals & starter stock", "tier": 0},
		"market_pawn": {"name": "Pawn service desk", "district": "market", "pos": [18,15], "category": "Drive services", "tier": 1},
		"market_salvage": {"name": "Sparks salvage dispatch", "district": "market", "pos": [43,25], "category": "Parts & recovery", "tier": 1},
		"market_vex": {"name": "Vex's drop terminal", "district": "market", "pos": [52,9], "category": "Discreet deliveries", "tier": 1},
		"underpass_ozark": {"name": "Ozark work station", "district": "underpass", "pos": [36,20], "category": "Salvage orders", "tier": 2},
		"underpass_courier": {"name": "Night courier drop", "district": "underpass", "pos": [17,27], "category": "Package runs", "tier": 2},
		"underpass_utility": {"name": "Tunnel utility console", "district": "underpass", "pos": [27,9], "category": "Signal & repair", "tier": 2},
		"corp_board": {"name": "AXIOM contractor terminal", "district": "corp_row", "pos": [12,24], "category": "Sanctioned diagnostics", "tier": 3},
		"corp_contact": {"name": "Atrium contact", "district": "corp_row", "pos": [25,27], "category": "Courier & security", "tier": 3},
		"corp_service": {"name": "Service lane console", "district": "corp_row", "pos": [53,39], "category": "Covert data work", "tier": 3},
		"darknet_counter": {"name": "Cafe counter dispatch", "district": "darknet", "pos": [19,28], "category": "Patron errands", "tier": 4},
		"darknet_rig": {"name": "Rig-hall service terminal", "district": "darknet", "pos": [46,29], "category": "Diagnostics & decryption", "tier": 4},
		"darknet_broker": {"name": "Alley broker", "district": "darknet", "pos": [28,37], "category": "Retrieval contracts", "tier": 4},
		"drowned_fathom": {"name": "Fathom recovery station", "district": "drowned_quarter", "pos": [26,19], "category": "Recovery orders", "tier": 5},
		"drowned_relay": {"name": "Spine relay terminal", "district": "drowned_quarter", "pos": [30,13], "category": "Relay restoration", "tier": 5},
		"drowned_drop": {"name": "Deep salvage dead drop", "district": "drowned_quarter", "pos": [37.14,19.72], "category": "Dangerous retrievals", "tier": 5},
	}

const Routes := preload("res://scripts/nightline/job_routes.gd")
const Tasks := preload("res://scripts/nightline/job_tasks.gd")
const Workbench := preload("res://scripts/nightline/workbench.gd")
const BENCH := ["repair","signal","decrypt","splice"]
const RATES := [48,70,115,240,500,850]
static var _templates := {}


# Catalog is read-only. Work.offers copies each offered route before it adds
# the shift's evidence, so a late-game HUD refresh needn't rebuild 36 stories.
static func templates() -> Dictionary:
	if not _templates.is_empty(): return _templates
	var desks := sources()
	_templates = Routes.all()
	for id: String in _templates:
		var t: Dictionary = _templates[id]
		t.source = id.left(id.rfind("_"))
		var tier: int = desks[t.source].tier
		var tech := false
		t.enemy = ""
		t.computer = false
		# Answering a follow-up about a paid repair or recovered record is
		# part of handing it over. A standalone consultation still costs one.
		if t.stages.size()>1 and t.stages.back().kind=="check":
			t.stages.back().energy = 0
		for stage: Dictionary in t.stages:
			if stage.kind in BENCH:
				tech = true
				stage.cpu = clampi(tier+1,1,3) if tier>0 or stage.target=="desk" else 0
				if stage.cpu>0: t.computer = true
			if stage.kind=="combat": t.enemy = stage.target
		t.technical = tech
		var hard: bool = t.difficulty == Routes.HARD
		var medium: bool = t.difficulty == Routes.MEDIUM
		var rate := 1.4 if tech else 1.0
		if medium: rate = 1.65 + .2*(t.stages.size()-1)
		if hard: rate = 2.7 + .28*(t.stages.size()-2)
		if t.enemy != "": rate += .4
		t.cash = roundi(RATES[tier]*rate)
		t.xp = 8+tier*4+(8 if hard else (4 if medium else 0))
		t.rep = 1 if hard else 0
		t.heat = tier*2 if (not t.enemy.is_empty() or t.kind == "contract" or t.source=="market_vex" or (t.kind=="decrypt" and tier>=3)) else 0
	return _templates


static func prepare(stages: Array, seed_value: int, tier: int) -> void:
	for i in stages.size():
		var stage: Dictionary = stages[i]
		var roll := seed_value+i+1
		if stage.kind=="check":
			var rng := RandomNumberGenerator.new()
			rng.seed = roll
			stage.options = Workbench.shuffled(stage.options,rng)
		elif stage.kind in Tasks.TYPES:
			# Show the same order the player will actually fill. For a tape,
			# the witness's recollection is available before going home.
			var puzzle := Tasks.make(stage,roll,tier)
			stage.brief = puzzle.rule
			if i>0 and stage.kind=="splice":
				stages[i-1].evidence = "%s first, %s last. %d seconds." % [puzzle.ends[0],puzzle.ends[1],puzzle.goal]


static func _stop(stage: Dictionary, origin: String) -> String:
	var name := Routes.Contacts.title(stage.target)
	if stage.target!="desk" and stage.district!=origin:
		name += " ("+GameData.DISTRICTS[stage.district].name+")"
	return name


static func route(stages: Array, origin: String) -> String:
	var names: Array[String] = []
	var alternate := ""
	for stage: Dictionary in stages:
		if stage.has("alternate"): alternate = _stop(stage.alternate,origin)
		names.append(_stop(stage,origin))
	if alternate: names[-1] += " or "+alternate
	return " → ".join(names)


# Persist the puzzle, never UI nodes or a second set of instructions.
static func challenge(kind: String, seed_value: int, tier := 0) -> Dictionary:
	var p := Workbench.make(kind,seed_value,tier)
	p.erase("instrument")
	return p
