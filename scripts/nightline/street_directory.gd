extends RefCounted
## Only public, stationary destinations. The player still finds lost letters,
## fragments, salvage and other secrets on foot. Don't list roaming hostiles.
const Catalog := preload("res://scripts/work_catalog.gd")
const Contacts := preload("res://scripts/nightline/job_contacts.gd")
const CityInteraction := preload("res://scripts/iso/interactable_3d.gd")
const Line := preload("res://scripts/nightline/line.gd")
const DESKS := {
	"plaza_board":"Dispatch", "plaza_coffee":"Coffee jobs", "plaza_repair":"Patch",
	"market_pawn":"Service desk", "market_salvage":"Salvage", "market_vex":"Vex’s drop",
	"underpass_ozark":"Ozark’s desk", "underpass_courier":"Courier", "underpass_utility":"Utility",
	"corp_board":"AXIOM", "corp_contact":"Atrium", "corp_service":"Service lane",
	"darknet_counter":"Café jobs", "darknet_rig":"Rig hall", "darknet_broker":"Broker",
	"drowned_fathom":"Recovery", "drowned_relay":"Spine relay", "drowned_drop":"Dead drop",
}
const AMENITIES := {
	"night_bus": ["Night bus", "Night bus", "Meet the regulars and ride to their next stop."],
	"bed": ["Bed", "Rest at home", "Check tomorrow’s changes before you sleep."],
	"desk": ["Desk", "Signal desk", "Patch files, check payouts and collect income."],
	"repairs": ["Repairs", "Restore Platform 4B", "Check repairs, prices and parts from around the city."],
	"furnish": ["Furnish", "Platform fittings", "Turn salvaged equipment into comforts for your stop."],
	"home_arcade": ["Arcade", "Platform arcade", "Play One Credit at home."],
	"jukebox": ["Jukebox", "Ticket hall jukebox", "Choose a record to play until you leave the platform."],
	"drinks": ["Soda", "Drinks machine", "Restore the signal workshop to restock the machine."],
	"live_set": ["Live set", "Street guitarist", "Request Live Wire or stop the set. Free to listen."],
	"pet_shop": ["Pet shop", "Pet shop", "Meet companions and compare their perks."],
	"pawn": ["Pawn shop", "Pawn shop", "Buy and sell equipment or pick up supplies."],
	"trade": ["Exchange", "Goods exchange", "Check the market for goods to buy and sell."],
	"favors": ["Favors", "Community board", "Help your neighbors to earn reputation."],
	"rig": ["Lost & Found", "Lost & Found", "Match belongings to their owners."],
	"contracts": ["Contracts", "Oracle’s contracts", "Check rewards and pick a contract."],
	"trunk": ["Trunk", "The Trunk", "The end of the line."],
}


static func _add(book: Dictionary, group: String, area: Area3D, key: String, tag: String, title: String, note: String, portrait := "") -> void:
	book[group].append({"area":area,"key":key,"tag":tag,"title":title,"note":note,"face":portrait})


static func gather(district: Node3D, zone: String) -> Dictionary:
	var book := {"Line":[],"Work":[],"Places":[],"People":[]}
	var sources := Catalog.sources()
	for entry: Node in district.get_tree().get_nodes_in_group("interactable"):
		if not entry is CityInteraction or not district.is_ancestor_of(entry) or not entry.is_visible_in_tree() or entry.is_queued_for_deletion(): continue
		var place: Node = entry.get_parent()
		if place.is_queued_for_deletion() or place.get_meta("street_fleeing",false): continue
		var marker: String = place.get_meta("waypoint","")
		var enemy: String = place.get_meta("enemy_id","")
		# A person can still be found under People while carrying a job.
		var tickets: Array = entry.job_ids.duplicate()
		tickets.sort()
		for uid: String in tickets:
			for work: Dictionary in GameState.active_jobs:
				if work.uid != uid: continue
				var face: String = "" if work.target == "desk" else work.target
				var who := "Guard" if Contacts.GUARDS.has(work.target) else Contacts.title(work.target)
				if tickets.size()>1: who += " %d" % (tickets.find(uid)+1)
				_add(book,"Work",entry,uid,who,work.name,work.objective,face)
		if place.is_in_group("night_relay"):
			var done := GameState.line_history.has(zone)
			var stop := Line.ORDER.find(zone)
			var caption: String = "Station office" if done else Line.CHAPTERS[stop].name
			var note := "Station repairs and recordings." if done else Line.block(GameState,stop)
			if note.is_empty(): note = "An incoming call from Train Nine."
			_add(book,"Line",entry,"relay","Station" if done else "Relay",caption,note)
		elif place.has_meta("passage"):
			var target: String = place.get_meta("passage")
			var title: String = place.get_meta("destination")
			var tag := "Home" if target=="home" else title.trim_suffix(" Quarter").trim_suffix(" Cafe")
			_add(book,"Places",entry,marker,tag,title,entry.prompt_text)
		elif place.has_meta("tide_entry") or place.has_meta("mail_entry"):
			var entry_data: Dictionary = place.get_meta("tide_entry" if place.has_meta("tide_entry") else "mail_entry")
			_add(book,"Places" if entry_data.face=="" else "People",entry,marker,entry_data.tag,entry_data.title,entry_data.note,entry_data.face)
		elif place.has_meta("supplier"):
			var salvage := preload("res://scripts/nightline/rail_salvage.gd")
			var person: Dictionary = salvage.NEIGHBORS[zone]
			var tip: String = person.role
			if not GameState.rail_parts.has(zone) and not salvage.installed(GameState,zone):
				tip += "  /  %s for Platform 4B" % person.part
			_add(book,"People",entry,marker,person.name,person.name,tip,person.id)
		elif place.has_meta("resident_id"):
			var id: String = place.get_meta("resident_id")
			var resident: Dictionary = GameData.NPCS[id]
			var role: String = "Your radio contact" if id == "pix" else str(resident.role).capitalize()
			if GameState.npc_district(id)!=resident.district: role += "   /   Visiting today"
			_add(book,"People",entry,"contact_"+id,resident.name,resident.name,role,id)
		elif place.has_meta("job_id"):
			var id: String = place.get_meta("job_id")
			for work: Dictionary in GameState.active_jobs:
				if work.get("uid","") == id:
					_add(book,"Work",entry,id,"Job %d" % work.step,work.name,work.get("objective","Your next job stop"))
		elif place.has_meta("source_id"):
			var id: String = place.get_meta("source_id")
			var desk: Dictionary = sources[id]
			_add(book,"Work",entry,id,DESKS.get(id,desk.name),desk.name,desk.category)
		elif place.has_meta("meal"):
			var meal: Array = place.get_meta("meal")
			var gain := mini(int(meal[2]), maxi(GameState.max_energy-GameState.energy,0))
			var note := "$%d   /   +%d energy now" % [meal[1],gain] if gain else "Energy full   /   Up to +%d for $%d" % [meal[2],meal[1]]
			var tag: String = meal[0].trim_prefix("Synth-").trim_suffix(" Counter")
			_add(book,"Places",entry,"meal_"+meal[0],tag,meal[0],note)
		elif AMENITIES.has(marker):
			var item: Array = AMENITIES[marker]
			var hint: String = item[2]
			if marker=="desk" and not GameState.has_computer: hint = "Pick up a used laptop at Patch in the Plaza first."
			if marker=="trunk": hint = entry.prompt_text
			if marker=="drinks" and GameState.platform_stage()>=2: hint = entry.prompt_text
			_add(book,"Line" if marker in ["rig","contracts","trunk"] else "Places",entry,marker,item[0],item[1],hint,"trunk" if marker=="trunk" else "")
		elif (enemy in GameData.RIOT_CREW_BY_DISTRICT.values() and not GameState.crew_boss_defeated(enemy)) \
				or (enemy=="riot" and not GameState.cafe_riot_beaten) or (enemy=="r10t_final" and not GameState.r10t_finale_won):
			var title: String = GameData.ENEMIES[enemy].name
			_add(book,"Line",entry,enemy,title,title,"Preview the duel before challenging.",enemy)
	for section: String in book.keys():
		if book[section].is_empty(): book.erase(section)
	return book
