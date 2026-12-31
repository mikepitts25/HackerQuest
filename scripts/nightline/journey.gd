extends RefCounted
## One next action, calculated from live state. The map and the HUD share it.
## "key" is a logical destination. The current district owns the physical node.
const Line := preload("res://scripts/nightline/line.gd")
const Work := preload("res://scripts/work_system.gd")
const Catalog := preload("res://scripts/work_catalog.gd")
const CityInteraction := preload("res://scripts/iso/interactable_3d.gd")

static func point(zone: String, key: String, title: String, detail: String) -> Dictionary:
	return {"zone":zone,"key":key,"title":title,"detail":detail}


static func source(id: String) -> Dictionary:
	var contact: Dictionary = Catalog.sources()[id]
	return point(contact.district, id, contact.name, contact.category)


static func _rest(detail: String) -> Dictionary:
	return point("home","bed","Rest at home",detail)


static func _earn(state: Node, title: String) -> Dictionary:
	if state.has_computer:
		return _build_rep(state,title)
	for source_id in ["plaza_repair","plaza_board","plaza_coffee"]:
		for offer in Work.offers(state,source_id):
			if offer.locked == "" and state.energy >= offer.energy_total:
				var contact: Dictionary = Catalog.sources()[source_id]
				return point("plaza",source_id,title,"%s  /  %s" % [contact.name,Work.Dispatch.TRADE[offer.kind]])
	return _rest("New work and full energy tomorrow")


static func recommended_site(state: Node) -> String:
	var pending: String = GameData.CONTRACTS.get(state.active_contract,{}).get("target","")
	if pending != "" and Line.site_block(state,pending) == "":
		return pending
	var pick := ""
	var best := -1
	for id: String in GameData.TARGETS:
		if Line.site_block(state,id) != "":
			continue
		var score := int(GameData.TARGETS[id].difficulty) + (0 if state.hacked_ever.has(id) else 20)
		if score > best:
			pick = id
			best = score
	return pick


static func _build_rep(state: Node, title: String) -> Dictionary:
	var pick := recommended_site(state)
	if pick == "":
		return _rest("Recharge CPU and reopen sites")
	return point("home","desk",title,"Desk  /  Link %s" % display(pick))


static func display(id: String) -> String:
	return id.replace("_"," ").capitalize()


static func _cpu_upgrade(state: Node, req: int) -> Dictionary:
	for item in ["ram_upgrade","workstation","server_rack","quantum_rig"]:
		if not state.owned(item):
			var upgrade: Dictionary = GameData.UPGRADES[item]
			if state.cash < upgrade.price:
				return _earn(state,"Earn $%d for %s" % [int(upgrade.price)-state.cash,upgrade.name])
			return point("market","pawn","Buy %s  /  $%d" % [upgrade.name, upgrade.price],"Pawn shop  /  Build up to %d CPU" % req)
	return _rest("Restore CPU for the contract")


static func _contract(state: Node) -> Dictionary:
	var id: String = state.final_contract_id()
	if state.active_contract != id:
		return point("darknet","contracts","Take Oracle’s last contract","Café  /  Kill the machine")
	var target: String = GameData.CONTRACTS[id].target
	var t: Dictionary = GameData.TARGETS[target]
	if state.reputation < t.rep_req:
		return _build_rep(state,"Build reputation  /  %d of %d" % [state.reputation,t.rep_req])
	if state.max_cpu < t.cpu_cost:
		return _cpu_upgrade(state,t.cpu_cost)
	if state.cpu < t.cpu_cost or state.energy == 0 or state.exploited.has(target):
		return _rest("Recharge for the final contract")
	return point("home","desk","Fulfill Oracle’s contract","Desk  /  Link %s" % display(target))


static func _cafe(state: Node) -> Dictionary:
	var left := preload("res://scripts/nightline/lost_property.gd").remaining(state).size()
	if left == 0:
		return point("darknet","riot","Face R10T","Café  /  Eight echoes recovered")
	if state.energy < left:
		return _rest("You’ll need %d energy at the café" % left)
	if not state.cafe_rig_rented:
		if state.cash < 5:
			return _earn(state,"Earn $5 for a café rig")
		return point("darknet","rig","Rent the café rig  /  $5","Find R10T in eight echoes")
	return point("darknet","rig","Return the lost property","Café  /  %d of 8 echoes before sleep" % (8-left))


static func plan(state: Node, here: String) -> Dictionary:
	if state.trace_active:
		return point("home" if here != "home" else "plaza","escape","Lose the patrol","Travel now   /   Keep %d Heat" % mini(state.heat,state.trace_escape_heat()))
	if not state.active_jobs.is_empty():
		var job: Dictionary = state.active_jobs[0]
		for task in state.active_jobs:
			if task.get("uid","") == state.tracked_job:
				job = task
				break
		if not job.get("started",false):
			if int(job.get("cpu",0)) > state.max_cpu and state.has_computer:
				return _cpu_upgrade(state,job.cpu)
			if int(job.get("cpu",0)) > state.cpu or int(job.get("energy",0)) > state.energy:
				return _rest("Your work is saved. Refill energy and CPU.")
		var district: String = GameData.DISTRICTS[job.district].name
		var detail := "%s  /  %d of %d" % [district,job.step,job.steps_total]
		if job.get("cargo","") != "": detail += "  /  "+job.cargo
		return point(job.district,job.uid,job.get("objective",job.name),detail)
	if state.shore.has("track"):
		var reply := preload("res://scripts/nightline/shore/mail.gd").objective(state,state.shore.track,here)
		if not reply.is_empty(): return reply
	if state.tide.get("pinned",false):
		return preload("res://scripts/nightline/tide/story.gd").objective(state.tide)
	if state.tide.get("kitchen",{}).get("pinned",false):
		var dinner := preload("res://scripts/nightline/tide/kitchen.gd").objective(state,here)
		if not dinner.is_empty(): return dinner
	var goal := Work.goal_info(state)
	if not goal.is_empty():
		var text := "%s  $%d / $%d" % [goal.name,state.cash,goal.price]
		if goal.shortfall > 0:
			return _earn(state,text)
		if goal.location.begins_with("Plaza"):
			return point("plaza","plaza_repair",text,"Ready  /  Plaza Patch kiosk")
		return point("market","pawn",text,"Ready  /  Market pawn shop")
	var index := Line.next_stop(state)
	if index == 0:
		return point("plaza","relay","01   The last fare","Answer the jellyfish relay in the Plaza")
	if state.game_beaten and index == 6:
		if state.line_ending_seen and state.night_bells.size()<6:
			return point(here,"bells","After hours   /   Null’s trail","Find the six brass bells   ·   %d of 6" % state.night_bells.size())
		if state.line_ending_seen and state.line_projects.size()<6:
			return point(here,"projects","After hours   /   Reopen the line","Restore the stations   ·   %d of 6" % state.line_projects.size())
		return point(here,"ending","The last train","Replay the ending  /  Keep exploring")
	if not state.has_computer and not state.game_beaten:
		if state.cash < 100:
			return _earn(state,"First laptop   $%d / $100" % state.cash)
		return point("plaza","plaza_repair","Buy the used laptop  /  $100","Patch repair kiosk  /  Plaza")
	if not state.game_beaten and state.gear.get("rig","") == "" and state.owns_gear("rig_script"):
		return point(here,"loadout","Equip your Script Deck","Loadout  /  +3 attack")
	var prev: String = Line.ORDER[index-1]
	var boss: String = GameData.RIOT_CREW_BY_DISTRICT[prev]
	if not state.game_beaten and index <= 5 and not state.crew_boss_defeated(boss):
		var need: int = GameData.STATUS_RANKS[GameData.RIOT_CREW_CHALLENGE_REQ[boss]].rep
		if state.reputation < need:
			return _build_rep(state,"Build reputation  /  %d of %d" % [state.reputation,need])
		var label: String = GameData.ENEMIES[boss].name
		return point(prev,boss,"Challenge %s" % label,"%s  /  Open the next station" % GameData.DISTRICTS[prev].name)
	if index >= 5 and not state.game_beaten:
		if not state.final_contract_complete():
			return _contract(state)
		if not state.cafe_riot_beaten:
			return _cafe(state)
	if index < 6:
		var next: String = Line.ORDER[index]
		if not state.district_unlocked(next):
			var need: int = GameData.STATUS_RANKS[GameData.DISTRICTS[next].status_req].rep
			return _build_rep(state,"Build reputation  /  %d of %d" % [state.reputation,need])
		return point(next,"relay","%02d   %s" % [index+1,Line.CHAPTERS[index].name],"Answer the relay  /  %s" % GameData.DISTRICTS[next].name)
	if not state.r10t_finale_won:
		return point("drowned_quarter","r10t_final","Catch up with R10T","Drowned Quarter  /  The walkway")
	return point("drowned_quarter","trunk","Open the Trunk","End of the walkway  /  Drowned Quarter")


# A guide button can open a decision. A legacy drop, direct payment or
# other irreversible interaction still requires the separate action control.
static func opens_menu(key: String, dest: Area3D) -> bool:
	if not is_instance_valid(dest): return false
	var host := dest.get_parent()
	return dest.has_meta("bus_rider") or key.begins_with("post_") or key.begins_with("tide_") or key in ["night_bus","relay","desk","contracts","pawn","rig","riot","r10t_final","trunk","bed","postscript"] \
		or key in GameData.RIOT_CREW_BY_DISTRICT.values() or host.is_in_group("work_source") \
		or host.get_meta("local_work",false)==true or (dest is CityInteraction and key in dest.job_ids)


static func find(world: Node3D, key: String) -> Area3D:
	for item: Node in world.get_tree().get_nodes_in_group("interactable"):
		if not item is CityInteraction: continue
		if not world.is_ancestor_of(item) or not item.is_visible_in_tree() or item.is_queued_for_deletion():
			continue
		var container := item.get_parent()
		if container.is_queued_for_deletion():
			continue
		if key in item.job_ids: return item
		if key == "relay" and container.is_in_group("night_relay"):
			return item
		for meta in ["waypoint","source_id","job_id","enemy_id"]:
			if container.has_meta(meta) and container.get_meta(meta) == key:
				return item
	return null
