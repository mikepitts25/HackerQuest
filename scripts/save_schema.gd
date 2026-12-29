extends RefCounted
## Validate nested structures that are dereferenced by the city and the UI.
## New optional keys are welcome. Never repair by discarding a paid job or
## silently replacing an operator's inventory, home, or story progress.


static func integer(n: Variant, minimum := 0) -> bool:
	return (n is int or n is float) and is_finite(float(n)) and n>=minimum and n<9.0e15 and n==int(n)


static func _fields(record: Dictionary, keys: Array, kind: int) -> bool:
	for key in keys:
		if typeof(record.get(key)) != kind: return false
	return true


static func _counts(data: Dictionary, keys: Array) -> bool:
	for key in keys:
		if not integer(data.get(key)): return false
	return true


static func _point(pos: Variant) -> bool:
	return pos is Array and pos.size()==2 and (pos[0] is int or pos[0] is float) \
		and (pos[1] is int or pos[1] is float) and is_finite(pos[0]) and is_finite(pos[1])


static func _puzzle(p: Dictionary) -> bool:
	if not _fields(p,["rule","feedback"],TYPE_STRING) or not _fields(p,["labels","answer"],TYPE_ARRAY): return false
	if not _counts(p,["progress","attempts","hints_used","clues"]): return false
	if p.answer.is_empty() or p.progress>=p.answer.size(): return false
	for label in p.labels:
		if not label is String: return false
	for desired in p.answer:
		if not integer(desired) or desired>=p.labels.size(): return false
	if not p.get("prompts",[]) is Array: return false
	for prompt in p.get("prompts",[]):
		if not prompt is String: return false
	return true


static func _job(job: Variant) -> bool:
	if job is String: return GameData.JOBS.has(job)
	if not job is Dictionary or not job.get("uid") is String or job.uid.is_empty(): return false
	if not job.get("local_work",false) is bool: return false
	if not job.get("local_work",false):
		# Old board jobs can lack most fields. GameState normalizes them from
		# the original template after all validation succeeds.
		var template: Variant = job.get("template",job.uid)
		if template=="": template=job.uid
		if not GameData.JOBS.has(template): return false
		if job.has("pos") and not _point(job.pos): return false
		for k in ["energy","cpu","cash","heat","step","steps_total","rep_chance","risk"]:
			if job.has(k) and not (job[k] is int or job[k] is float): return false
		return true
	if not _fields(job,["template","name","kind","source","enemy","archetype","district","objective","prompt"],TYPE_STRING):
		return false
	if not _counts(job,["cash","xp","rep","heat","energy","cpu","bonus","step","steps_total"]): return false
	if not integer(job.get("seed"),-4294967296) or not _point(job.get("pos")): return false
	if not job.get("started") is bool or not job.get("stages") is Array or not job.get("puzzle") is Dictionary: return false
	if job.stages.size()!=job.steps_total or job.step<1 or job.step>job.steps_total: return false
	for stage in job.stages:
		if not stage is Dictionary or not _fields(stage,["district","objective","kind"],TYPE_STRING): return false
		if not GameData.DISTRICTS.has(stage.district) or not _point(stage.get("pos")): return false
		if not _counts(stage,["energy","cpu"]): return false
		if stage.kind not in ["errand","repair","signal","decrypt","combat"]: return false
		if stage.kind=="combat" and not GameData.ENEMIES.has(job.enemy): return false
	var active: Dictionary = job.stages[int(job.step)-1]
	if active.district!=job.district: return false
	if job.started and active.kind in ["repair","signal","decrypt"]: return _puzzle(job.puzzle)
	return job.puzzle.is_empty()


static func _equipment(loadout: Dictionary, catalog: Dictionary) -> bool:
	for slot in loadout:
		var id: Variant = loadout[slot]
		if id == "": continue
		if not id is String or not catalog.has(id) or catalog[id].slot!=slot: return false
	return true


static func valid(data: Dictionary) -> bool:
	if not integer(data.day,1) or not integer(data.get("level",1),1) or not integer(data.get("max_energy",1),1): return false
	for k in ["cash","cpu","xp","max_cpu","quest_index","energy","heat","skill_points","wired_cpu","botnet_size","status_seen","arcade_best"]:
		if data.has(k) and not integer(data[k]): return false
	for k in ["skills","inventory","wifi_backdoors","goods","mastery"]:
		if data.has(k) and not _counts(data[k],data[k].keys()): return false
	if not GameData.APARTMENTS.has(data.get("apartment","apt_4b")): return false
	if not data.get("rail_parts",{}) is Dictionary or not data.get("platform_clean",false) is bool: return false
	for zone in data.get("rail_parts",{}):
		if not preload("res://scripts/nightline/rail_salvage.gd").NEIGHBORS.has(zone):
			return false
		if not data.rail_parts[zone] is bool or not data.rail_parts[zone]:
			return false
	if data.get("active_pet","")!="" and not GameData.PETS.has(data.active_pet): return false
	var catalogs := {"owned_pets":GameData.PETS,"owned_furniture":GameData.FURNITURE,
		"owned_cosmetics":GameData.COSMETICS,"owned_gear":GameData.GEAR}
	for k in catalogs:
		for id in data.get(k,[]):
			if not id is String or not catalogs[k].has(id): return false
	if not _equipment(data.get("equipped",{}),GameData.COSMETICS) or not _equipment(data.get("gear",{}),GameData.GEAR): return false
	for w in data.get("ambient",[]):
		if not w is Dictionary or not _fields(w,["name","district","color"],TYPE_STRING): return false
	for net in data.get("known_networks",[]):
		if not net is Dictionary or not net.get("ssid") is String or not integer(net.get("enc")): return false
		if net.enc>=GameData.WIFI_ENCRYPTION.size() or not net.get("district","") is String: return false
	for job in data.get("active_jobs",[]):
		if not _job(job): return false
	return true
