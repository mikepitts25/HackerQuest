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


static func _strings(items: Variant, count: int) -> bool:
	if not items is Array or items.size()!=count: return false
	for item in items:
		if not item is String or item.is_empty(): return false
	return true


static func _tray(p: Dictionary) -> bool:
	if not _counts(p,["goal","revision"]) or not p.get("unit") is String: return false
	if p.progress!=0 or p.goal==0 or p.hints_used>p.clues: return false
	var count: int = p.labels.size()
	if not p.get("values") is Array or p.values.size()!=count: return false
	for value in p.values:
		if not integer(value,1): return false
	if not p.get("tray") is Array or p.tray.size()>p.answer.size(): return false
	for indices in [p.tray,p.answer]:
		var used := {}
		for pick in indices:
			if not integer(pick) or pick>=count or used.has(int(pick)): return false
			used[int(pick)] = true
	if p.kind=="pack":
		if count not in [4,6] or p.has("captions") or p.answer.size()!=2 or not _strings(p.get("types"),count): return false
	else:
		if p.answer.size() not in [3,4] or count!=p.answer.size()+3 or not _strings(p.get("ends"),2): return false
		if p.has("captions") and not _strings(p.captions,count): return false
		if not p.get("edges") is Array or p.edges.size()!=count: return false
		for edge in p.edges:
			if not _strings(edge,2): return false
	# Test the stored solution without touching the player's unfinished work.
	var solved := p.duplicate()
	solved.tray = p.answer
	return preload("res://scripts/nightline/job_tasks.gd").check(solved)==""


static func _visit(stage: Dictionary, enemy: String, pending: bool) -> bool:
	const Contacts := preload("res://scripts/nightline/job_contacts.gd")
	if not _fields(stage,["target","district","kind","objective","line","action","output"],TYPE_STRING): return false
	if Contacts.zone(stage.target)!=stage.district or not GameData.DISTRICTS.has(stage.district): return false
	if not _counts(stage,["energy","cpu"]): return false
	for key in ["reply","brief","evidence","result"]:
		if stage.has(key) and not stage[key] is String: return false
	if stage.has("captions") and stage.kind!="splice": return false
	if stage.has("options") and stage.kind not in ["choice","check"]: return false
	if stage.has("questions"):
		if stage.kind!="check" or not stage.questions is Array or stage.questions.size()!=2: return false
		for question in stage.questions:
			if not question is Dictionary or not _fields(question,["prompt","reply"],TYPE_STRING) or not question.get("asked") is bool: return false
	if (stage.kind=="combat") != Contacts.GUARDS.has(stage.target): return false
	match stage.kind:
		"combat": return stage.target==enemy
		"choice":
			if not _strings(stage.get("options"),2): return false
			if not pending: return not stage.has("alternate")
			var alt: Variant = stage.get("alternate")
			return alt is Dictionary and alt.get("kind")=="handoff" and _visit(alt,enemy,true)
		"check":
			return _strings(stage.get("options"),3) and stage.action in stage.options and stage.get("correction") is String
		"pack": return _strings(stage.get("spec"),3)
		"splice":
			return _strings(stage.get("spec"),6) and stage.target=="desk" and \
				(not stage.has("captions") or _strings(stage.captions,6) or _strings(stage.captions,7))
		"talk","handoff","repair","signal","decrypt": return true
	return false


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
	if not integer(job.get("seed"),-4294967296): return false
	var routed: bool = job.has("target")
	if routed:
		if not _fields(job,["target","cargo","request","reply","difficulty"],TYPE_STRING): return false
		if not job.get("decision","") is String or not integer(job.get("tip",0)): return false
	elif not _point(job.get("pos")): return false
	if not job.get("started") is bool or not job.get("stages") is Array or not job.get("puzzle") is Dictionary: return false
	if job.stages.size()!=job.steps_total or job.step<1 or job.step>job.steps_total: return false
	for i in job.stages.size():
		var stage: Variant = job.stages[i]
		if not stage is Dictionary or not _fields(stage,["district","objective","kind"],TYPE_STRING): return false
		if routed:
			if not _visit(stage,job.enemy,i+1>=job.step): return false
			if i+1==job.step and i>0 and job.stages[i-1].output!=job.cargo: return false
			continue
		if stage.has("target") or not GameData.DISTRICTS.has(stage.district) or not _point(stage.get("pos")): return false
		if not _counts(stage,["energy","cpu"]): return false
		if stage.kind not in ["errand","repair","signal","decrypt","combat"]: return false
		if stage.kind=="combat" and not GameData.ENEMIES.has(job.enemy): return false
	var active: Dictionary = job.stages[int(job.step)-1]
	if active.district!=job.district: return false
	if routed:
		if job.target!=active.target or job.cpu!=active.cpu or job.energy!=active.energy: return false
		if active.kind=="handoff" and job.cargo=="": return false
		if job.started and active.kind in ["choice","check","talk","handoff"]: return false
		if job.started and active.kind!="combat" and job.puzzle.get("kind")!=active.kind: return false
		if job.started and active.kind in ["splice","pack"]:
			return _puzzle(job.puzzle) and _tray(job.puzzle)
	if job.puzzle.get("kind") in ["splice","pack"]: return false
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
	if not preload("res://scripts/nightline/tide/story.gd").valid(data.get("tide",{}),int(data.day)): return false
	if not preload("res://scripts/nightline/tide/meetings.gd").valid(data.get("street_stories",{}),int(data.day)): return false
	if not integer(data.get("street_seed",0)) or data.get("street_seed",0)>2147483646: return false
	if not preload("res://scripts/nightline/shore/mail.gd").valid(data.get("shore",{}),data.get("line_history",{}),int(data.day),data.get("tide",{}),int(data.get("street_seed",0))): return false
	if not preload("res://scripts/nightline/bus/service.gd").valid(data.get("bus",{}),data.get("shore",{}),data.get("tide",{}),data.get("line_history",{})): return false
	if data.get("shore",{}).has("friend") and data.get("tide",{}).get("together",false): return false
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
	if not data.get("work_receipts",[]) is Array: return false
	for note in data.get("work_receipts",[]):
		if not note is Dictionary or not _counts(note,["day","pay"]): return false
		if not note.get("template","") is String: return false
		if not _fields(note,["job","rewards","recipient","reply","decision"],TYPE_STRING): return false
	return true
