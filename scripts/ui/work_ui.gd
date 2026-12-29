extends RefCounted
const Work = preload("res://scripts/work_system.gd")
const Catalog = preload("res://scripts/work_catalog.gd")
const Print := preload("res://scripts/nightline/print.gd")
const Art := preload("res://scripts/ui/signal_art.gd")
const Dispatch := preload("res://scripts/nightline/dispatch.gd")
const Key := preload("res://scripts/nightline/instrument_key.gd")
const Contacts := preload("res://scripts/nightline/job_contacts.gd")
const Tasks := preload("res://scripts/nightline/job_tasks.gd")
const Journey := preload("res://scripts/nightline/journey.gd")
const Tray := preload("res://scripts/ui/job_tray.gd")
const GRADES := {"Easy":UITheme.MINT,"Medium":UITheme.GOLD,"Hard":UITheme.CORAL}
var hud: Control
var modal: Dictionary
var source_id := ""
var _showing := ""

func setup(owner_hud: Control) -> void:
	hud = owner_hud
	modal = hud._make_modal("Local work")
	hud._modals.append(modal)

func _label(text: String, color := UITheme.TEXT) -> void:
	Print.label(modal.rows,text,22,color,UITheme.BODY,true)


func _heading(title: String, right: String, accent := UITheme.MINT) -> void:
	var line := Print.row(modal.rows)
	Print.label(line,title,23,accent,UITheme.HEAD,true)
	Print.label(line,right,23,UITheme.PAPER,UITheme.HEAD)


func _refresh() -> void:
	hud._open_modal(modal)
	if modal.root.visible:
		Navigation.push(modal.root,modal.rows)


func show_source(id: String) -> void:
	if not Catalog.sources().has(id): return
	_showing = ""
	source_id = id
	var source: Dictionary = Catalog.sources()[id]
	hud._clear_rows(modal)
	modal.title.text = source.name
	var patch := id=="plaza_repair"
	var laptop: Dictionary = GameData.UPGRADES.used_laptop
	var ready: bool = patch and not GameState.has_computer and GameState.cash>=laptop.price
	var offers := Work.offers(GameState,id)
	var art := 0 if patch else int(Dispatch.ART[offers[0].kind])
	Art.brackets(Print.image(modal.rows,Print.scene(art,Print.Trades),Vector2(0,164)),UITheme.MINT)
	_heading("%s    /    DAY %d" % [GameData.DISTRICTS[source.district].name.to_upper(),GameState.day],
		"$%d    •    %d/3 JOBS" % [GameState.cash,GameState.active_jobs.size()])
	if ready:
		_starter_shelf()
	elif patch and not GameState.has_computer:
		var gap: int = laptop.price-GameState.cash
		var quick: Dictionary = offers[0]
		var advice := "Earn $%d more for the used laptop." % gap
		if quick.locked=="" and quick.cash>=gap:
			advice += " The first job covers it."
		_label(advice,UITheme.GOLD)
	for offer in offers:
		_ticket(offer,id)
	_label("The fee is yours on completion. New jobs arrive after sleep.",UITheme.MUTED)
	if patch and not ready: _starter_shelf()
	journal(modal)
	_refresh()


func _ticket(offer: Dictionary, id: String) -> void:
	var free: bool = offer.locked==""
	var ink := UITheme.MINT if free else UITheme.MUTED
	var card := Print.column(Print.box(modal.rows,UITheme.GLASS,14,ink),5)
	var ribbon := Print.row(card)
	Print.label(ribbon,offer.name,29,UITheme.PAPER,UITheme.STRONG,true)
	Print.label(ribbon,"$%d" % offer.cash,34,ink,UITheme.DISPLAY)
	var trail := Print.row(card)
	Print.label(trail,offer.difficulty.to_upper(),22,GRADES[offer.difficulty],UITheme.HEAD)
	Print.label(trail,Catalog.route(offer.stages,Catalog.sources()[id].district),22,UITheme.MUTED,UITheme.STRONG,true)
	Print.label(card,offer.request,23,UITheme.TEXT,UITheme.BODY,true)
	var summary := "%s   /   +%d XP" % [Dispatch.TRADE[offer.kind],offer.xp]
	if offer.rep>0: summary += "   +%d REP" % (int(offer.rep)+int(GameState.background=="face"))
	var costs := "%d energy" % offer.energy_total
	if offer.cpu_total: costs += "   •   %d CPU" % offer.cpu_total
	costs += "   •   +%d Heat" % offer.heat if offer.heat else "   •   No Heat"
	var info := Print.row(card,10)
	info.alignment = BoxContainer.ALIGNMENT_CENTER
	var terms := Print.column(info,3)
	Print.label(terms,summary,22,UITheme.MUTED,UITheme.STRONG,true)
	Print.label(terms,costs,22,UITheme.TEXT,UITheme.BODY,true)
	var accept := Print.button(info,"ACCEPT" if free else "UNAVAILABLE",_accept.bind(offer.uid,id))
	accept.name = "Take_"+offer.template
	accept.custom_minimum_size.x = 142.
	accept.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	accept.accessibility_name = ("Accept " if free else "Unavailable ") + offer.name + " for $%d. " % offer.cash + offer.difficulty+". "+costs+". "+offer.locked
	accept.disabled = not free
	if free: Print.paint(accept,UITheme.MINT)
	var credit: Array[String] = []
	for stage: Dictionary in offer.stages:
		if stage.kind=="choice":
			var extra := 1+int(GameState.background=="face" and offer.rep==0)
			credit.append("Your route adds $%d or %d REP." % [Work.route_tip(offer),extra])
	if offer.bonus>0: credit.append("Includes $%d rig bonus." % offer.bonus)
	if offer.heat_saved>0: credit.append("Firewall avoids %d Heat." % offer.heat_saved)
	if credit: Print.label(card," ".join(credit),22,UITheme.MINT,UITheme.BODY,true)
	if offer.kind=="combat":
		Print.label(card,"Guarded case. Losing can cost data or 25% of your cash. Each retry uses energy.",22,UITheme.CORAL,UITheme.BODY,true)
	if not free: Print.label(card,offer.locked,22,UITheme.GOLD,UITheme.STRONG,true)


func _commit(change: Callable, markers := true) -> bool:
	# A move, a hint and a payout all become observable at the same instant
	# as the corresponding save. Retries keep the same board and quoted pay.
	if GameState.commit_reward(change):
		if markers: GameState.jobs_changed.emit()
		return true
	var notice: Label = modal.rows.get_node_or_null("WorkWarning")
	if not notice:
		notice = Print.label(modal.rows,"",24,UITheme.CORAL,UITheme.STRONG,true)
		notice.name = "WorkWarning"
		modal.rows.move_child(notice,0)
	notice.text = "Escape the trace first. Nothing spent." if GameState.trace_active else "Couldn’t save. Check free space and retry. Nothing spent."
	modal.scroll.scroll_vertical = 0
	hud._fit_modal_to_viewport(modal)
	hud.get_tree().process_frame.connect(hud._refit_visible_modal.bind(modal),CONNECT_ONE_SHOT)
	return false


func _accept(uid: String, id: String) -> void:
	if not modal.root.visible or source_id!=id: return
	if not _commit(func(next: Node) -> void: Work.accept(next,uid)): return
	if not Work.find(GameState,uid).is_empty():
		_give_job_directions()
		hud._close_modal(modal)
	else: show_source(id)


func _give_job_directions() -> void:
	# A bell hunt otherwise continues to override the selected destination.
	if hud._world.get("trail") and hud._world.trail.tracking():
		hud._world.trail.cancel()


func cargo_list(target: Dictionary) -> bool:
	var carrying := false
	for job: Dictionary in GameState.active_jobs:
		if job.get("cargo","")=="": continue
		if not carrying: hud._quest_section(target.rows,"JOB ITEMS")
		carrying = true
		var tracking: bool = GameState.tracked_job==job.uid
		var label: String = job.name+"   /   "+GameData.DISTRICTS[job.district].name+"\n"+job.objective
		hud._add_row(target,job.cargo,label,"Tracking" if tracking else "Track job",tracking,_track.bind(job.uid,target))
	return carrying


func journal(target: Dictionary) -> void:
	if target != modal and hud._world.has_method("follow") and not GameState.trace_active:
		var bar := Print.row(target.rows)
		Print.label(bar,"PAID JOBS   /   %d OF 3" % GameState.active_jobs.size(),24,UITheme.MINT,UITheme.HEAD,true)
		var browse := Print.button(bar,"Find work",_directory)
		browse.name = "FindJobs"
		Art.button(browse,"work",32,UITheme.MINT)
	elif not GameState.active_jobs.is_empty():
		hud._modal_label(target,"YOUR ACTIVE WORK",UITheme.MINT,22)
	for job in GameState.active_jobs.duplicate(true):
		var local: bool = job.get("local_work",false)
		var source: String = Catalog.sources().get(job.get("source",""),{}).get("name","Legacy job")
		var terms := Work.remaining(job) if local else "%d energy per stop" % job.energy
		var desc := "%s · stage %d/%d\n%s in %s\n%s · agreed $%d" % [source,job.step,job.steps_total,job.objective,GameData.DISTRICTS[job.district].name,terms,job.cash]
		var uid: String = job.uid
		if job.has("target"):
			_job_card(job,target)
			continue
		hud._add_row(target,job.name,desc,"TRACKING" if GameState.tracked_job==uid else "TRACK",false,_track.bind(uid,target))
		hud._add_row(target,"Leave this job?","No pay. Spent resources stay spent. This offer stays taken today.","ABANDON",false,_abandon.bind(uid,target))
	if target != modal and not GameState.work_receipts.is_empty():
		var line := Print.row(target.rows)
		Print.label(line,"Earned from jobs today    $%d" % _earned_today(),23,UITheme.MINT,UITheme.STRONG,true)
		Print.button(line,"Receipts",_receipts).name = "JobReceipts"


func _earned_today() -> int:
	var total := 0
	for note: Dictionary in GameState.work_receipts:
		if note.day == GameState.day: total += int(note.pay)
	return total


func _receipts() -> void:
	_showing = ""
	source_id = ""
	hud._clear_rows(modal)
	modal.title.text = "Job receipts"
	_heading("TODAY","$%d EARNED" % _earned_today())
	var day: int = GameState.day
	for note: Dictionary in GameState.work_receipts:
		if day != note.day:
			day = note.day
			_heading("YESTERDAY","")
		var card := Print.column(Print.box(modal.rows,UITheme.GLASS,14,UITheme.MINT),6)
		var line := Print.row(card)
		Print.label(line,note.job,26,UITheme.PAPER,UITheme.STRONG,true)
		Print.label(line,"+$%d" % note.pay,28,UITheme.MINT,UITheme.HEAD)
		if note.reply:
			var body := Print.row(card,14)
			if note.recipient: _portrait(body,note.recipient,98.)
			var words := Print.column(body,3)
			if note.recipient: Print.label(words,Contacts.title(note.recipient),23,UITheme.MINT,UITheme.HEAD,true)
			Print.label(words,"“"+note.reply+"”",23,UITheme.TEXT,UITheme.BODY,true)
		if note.decision: Print.label(card,note.decision,22,UITheme.GOLD,UITheme.STRONG,true)
		Print.label(card,note.rewards,22,UITheme.MUTED,UITheme.BODY,true)
	_refresh()

func _job_card(job: Dictionary, target: Dictionary) -> void:
	var tracking: bool = GameState.tracked_job == job.uid
	var card := Print.column(Print.box(target.rows,UITheme.GLASS,14,UITheme.GOLD if tracking else UITheme.LINE),6)
	var line := Print.row(card)
	var heading := Print.column(line,3)
	Print.label(heading,job.name,27,UITheme.PAPER,UITheme.STRONG,true)
	Print.label(heading,"%s   /   %d of %d   /   $%d" % [job.difficulty,job.step,job.steps_total,job.cash],22,UITheme.MUTED,UITheme.STRONG,true)
	Print.label(heading,Catalog.sources().get(job.source,{}).get("name","Dispatch"),21,UITheme.MUTED,UITheme.BODY,true)
	_portrait(line,job.target,90.)
	Print.label(card,job.objective+"   ·   "+GameData.DISTRICTS[job.district].name,24,UITheme.TEXT,UITheme.STRONG,true)
	if job.cargo: Print.label(card,"Carrying   /   "+job.cargo,22,UITheme.GOLD,UITheme.STRONG,true)
	if job.get("decision",""): Print.label(card,job.decision,22,UITheme.MINT,UITheme.STRONG,true)
	var note := _last_note(job)
	if note: Print.label(card,note,22,UITheme.TEXT,UITheme.BODY,true)
	for question: Dictionary in job.stages[int(job.step)-1].get("questions",[]):
		if question.asked: Print.label(card,question.reply,22,UITheme.TEXT,UITheme.BODY,true)
	Print.label(card,Work.remaining(job),22,UITheme.MUTED,UITheme.BODY,true)
	var actions := Print.row(card)
	var track := Print.button(actions,"Tracking" if tracking else "Track job",_track.bind(job.uid,target))
	track.disabled = tracking
	track.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	Print.button(actions,"Abandon",_abandon.bind(job.uid,target))
	Navigation.horizontal(actions)


func _last_note(job: Dictionary) -> String:
	if job.step==1: return ""
	var prev: Dictionary = job.stages[int(job.step)-2]
	if prev.has("result"): return prev.result
	if prev.has("evidence"): return prev.evidence
	if prev.target=="desk" or prev.kind=="combat": return ""
	return Contacts.title(prev.target)+"   /   “"+prev.line+"”"


func _directory() -> void:
	_showing = ""
	source_id = ""
	hud._clear_rows(modal)
	modal.title.text = "Find work"
	_label("Visit a desk to read the full offer. You can take three jobs at a time.")
	var here: String = hud._here()
	var places := GameData.DISTRICTS.keys()
	if here in places:
		places.erase(here)
		places.push_front(here)
	var sources := Catalog.sources()
	for zone: String in places:
		if zone=="home" or not GameState.district_unlocked(zone): continue
		var blocked: bool = hud._world.has_method("crew_boss_blocks_transit") and hud._world.crew_boss_blocks_transit(here,zone,GameState.defeated_crew_bosses)
		var heading := "HERE" if zone==here else ""
		if blocked: heading = "Past "+GameData.ENEMIES[GameData.RIOT_CREW_BY_DISTRICT[here]].name
		_heading(GameData.DISTRICTS[zone].name.to_upper(),heading)
		for id: String in sources:
			if sources[id].district!=zone: continue
			var desk_row := Print.row(Print.box(modal.rows,UITheme.GLASS,14),12)
			var body := Print.column(desk_row,4)
			Print.label(body,sources[id].name,25,UITheme.PAPER,UITheme.STRONG,true)
			for offer: Dictionary in Work.offers(GameState,id):
				var fee := "$%d" % offer.cash if offer.locked=="" else str(offer.locked)
				var line := Print.row(body,8)
				Print.label(line,offer.difficulty,21,GRADES[offer.difficulty],UITheme.HEAD)
				Print.label(line,offer.name+"   ·   "+fee,21,UITheme.TEXT if offer.locked=="" else UITheme.MUTED,UITheme.BODY,true)
			var travel := Print.button(desk_row,"Walk" if zone==here else "Travel",_visit.bind(modal,id))
			travel.name = "Visit_"+id
			travel.custom_minimum_size.x = 116.
			travel.size_flags_vertical = Control.SIZE_SHRINK_CENTER
			travel.accessibility_name = travel.text+" to "+sources[id].name+" in "+GameData.DISTRICTS[zone].name
	_refresh()


func select_job(uid: String) -> bool:
	if not GameState.commit_reward(func(next: Node) -> void: Work.track(next,uid)): return false
	if GameState.tracked_job!=uid: return false
	_give_job_directions()
	GameState.jobs_changed.emit()
	return true


func _track(uid: String, target: Dictionary) -> void:
	if select_job(uid): _refresh_journal(target)


func _abandon(uid: String, target: Dictionary) -> void:
	hud._close_modal(target)
	hud.show_confirm_dialog(["Abandon this job? You receive no pay, and spent resources stay spent. The offer stays taken today."],"Abandon","Keep job",func() -> void:
		if GameState.commit_reward(func(next: Node) -> void: Work.abandon(next,uid)):
			GameState.jobs_changed.emit()
		_refresh_journal(target))


func _refresh_journal(target: Dictionary) -> void:
	if target == modal: show_source(source_id)
	elif target == hud._bag_modal: hud._refresh_bag()
	else: hud._refresh_quests()

func map_sources(target: Dictionary) -> void:
	# Rebuild only the directory; retain the map canvas itself.
	for child in target.rows.get_children():
		if child != hud._city_map:
			target.rows.remove_child(child)
			child.queue_free()
	hud._quest_section(target.rows,"LOCAL SPECIALISTS")
	for id in Catalog.sources():
		var source: Dictionary = Catalog.sources()[id]
		if not GameState.district_unlocked(source.district): continue
		var here: bool = source.district == hud._here()
		var label := "Walk" if here else "Travel"
		hud._add_row(target,source.name,"%s  /  %s" % [GameData.DISTRICTS[source.district].name,source.category],
				label if hud._world.has_method("follow") else "",false,_visit.bind(target,id))


func _visit(target: Dictionary,id: String) -> void:
	hud._close_modal(target)
	hud._world.follow(Journey.source(id))


# Walking to a person is only a preview. The current reach volume must still
# match at confirmation. Shared customers and the desk keep their normal action.
func visit(area: Area3D) -> void:
	if area.job_ids.is_empty() or not hud._world.player.in_reach(area): return
	if GameState.trace_active:
		GameState.notify("Lose the patrol before taking a job.",GameState.COL_WARN)
		return
	show_stage(area.job_ids.front())


func _contact(uid: String) -> Area3D:
	if not is_instance_valid(hud._world) or not hud._world.has_method("follow"): return null
	var place := Journey.find(hud._world.world_container.get_child(0),uid)
	if is_instance_valid(place) and uid in place.job_ids and hud._world.player.in_reach(place):
		return place
	return null


func _current(uid: String, step: int) -> Dictionary:
	if not modal.root.visible or _showing!=uid: return {}
	var job := Work.find(GameState,uid)
	if job.is_empty() or job.step!=step: return {}
	if job.has("target") and not _contact(uid): return {}
	return job


func _portrait(row: Control, target: String, side: float) -> void:
	var face := Print.tile(Print.Platform,GameState.platform_stage(),2) if target=="desk" else Print.face(target)
	var image := Print.image(row,face,Vector2(side,side))
	image.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	Art.brackets(image,UITheme.MINT,4.)


func _introduction(job: Dictionary, stage: Dictionary) -> void:
	var desk: bool = job.target=="desk"
	var who := Contacts.title(job.target)
	var card := Print.column(Print.box(modal.rows,UITheme.GLASS,16,UITheme.MINT),12)
	var band := Print.row(card,16)
	_portrait(band,job.target,142.)
	var words := Print.column(band,6)
	Print.label(words,who,30,UITheme.MINT,UITheme.HEAD,true)
	Print.label(words,stage.line if desk or stage.kind=="combat" else "“"+stage.line+"”",26,UITheme.PAPER,UITheme.BODY,true)
	if stage.has("evidence"):
		Print.label(card,"Evidence   /   "+stage.evidence,23,UITheme.GOLD,UITheme.STRONG,true)
	if stage.has("brief"): Print.label(card,stage.brief,23,UITheme.TEXT,UITheme.STRONG,true)
	if job.cargo: Print.label(card,"Carrying   /   "+job.cargo,23,UITheme.GOLD,UITheme.STRONG,true)
	if stage.kind=="check" or (job.step>1 and job.stages[int(job.step)-2].has("result")):
		# Carry the original instruction across travel, sleep and a reload.
		var note := _last_note(job) if job.step>1 else str(job.request)
		if note: Print.label(card,note,23,UITheme.TEXT,UITheme.BODY,true).name = "PriorNote"
	if job.get("decision",""): Print.label(card,job.decision,22,UITheme.MINT,UITheme.STRONG,true)
	if stage.kind=="combat":
		_label("Losing can cost data or 25% of your cash. Each retry costs energy. The guard holds the case. Your client pays on delivery.",UITheme.CORAL)
	elif stage.kind not in Work.CONVERSATION:
		_label("One charge. Retry or resume for free.",UITheme.MUTED)
	var ready: bool = GameState.energy>=job.energy and GameState.cpu>=job.cpu
	var price := "%d energy" % job.energy
	var balance := "%d energy" % GameState.energy
	if job.cpu:
		price += "   ·   %d CPU" % job.cpu
		balance += "   ·   %d CPU" % GameState.cpu
	var terms := "Cost   /   "+price+"      You have   /   "+balance
	if job.energy==0 and job.cpu==0:
		price = "No further cost"
		terms = "No further cost. Collect $%d on delivery." % job.cash
	Print.label(modal.rows,terms,22,UITheme.TEXT if ready else UITheme.CORAL,UITheme.STRONG,true)
	if not ready: _label("Rest at home first. The job will wait.",UITheme.GOLD)
	if stage.kind in Work.CONVERSATION:
		if stage.has("questions"):
			_questions(job,stage)
			if not Work.has_lead(stage): return
		var answers: Array = stage.get("options",[stage.action])
		if stage.kind=="check":
			var feedback := Print.label(modal.rows,"Choose a response. A mismatch costs nothing.",22,UITheme.MUTED,UITheme.BODY,true)
			feedback.name = "JobFeedback"
			feedback.custom_minimum_size.y = 56
		for i in answers.size():
			var label: String = answers[i]
			if stage.kind=="choice":
				var extra := 1+int(GameState.background=="face" and job.rep==0)
				label += "    +$%d" % Work.route_tip(job) if i==0 else "    +%d REP" % extra
			var answer := Print.button(modal.rows,label,_respond.bind(job.uid,int(job.step),i),answers.size()==1,84)
			answer.name = "Reply%d" % i
			answer.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			answer.disabled = not ready
			answer.accessibility_name = label+". "+price
	else:
		var launch := Print.button(modal.rows,stage.action,_launch.bind(job.uid,int(job.step)),true,88)
		launch.name = "START"
		launch.accessibility_name = stage.action+". "+price
		launch.disabled = not ready


func _questions(job: Dictionary, stage: Dictionary) -> void:
	_label("Ask for a lead. Questions are free." if not Work.has_lead(stage) else "Your notes",UITheme.MINT)
	for i in stage.questions.size():
		var question: Dictionary = stage.questions[i]
		if question.asked:
			var note := Print.box(modal.rows,UITheme.GLASS,12,UITheme.GOLD)
			Print.label(note,"“"+question.reply+"”",23,UITheme.PAPER,UITheme.BODY,true)
		else:
			var ask := Print.button(modal.rows,question.prompt,_ask.bind(job.uid,int(job.step),i))
			ask.name = "Ask%d" % i
			ask.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART


func _ask(uid: String, step: int, i: int) -> void:
	if _current(uid,step).is_empty(): return
	if _commit(func(next: Node) -> void: Work.ask(next,uid,step,i),false):
		show_stage(uid)


func _alternatives(area: Area3D, job: Dictionary) -> void:
	for id: String in area.job_ids:
		if id == job.uid: continue
		var other := Work.find(GameState,id)
		if not other.is_empty():
			var switch := Print.button(modal.rows,"Other job    /    "+other.name,show_stage.bind(id))
			switch.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	if area.action.is_valid():
		var title := "Open signal desk" if job.target=="desk" else "Talk about something else"
		Print.button(modal.rows,title,_ordinary.bind(job.uid)).name = "RegularVisit"


func _ordinary(uid: String) -> void:
	var area := _contact(uid)
	if not area or _showing!=uid or not modal.root.visible or not area.action.is_valid(): return
	hud._close_modal(modal)
	area.action.call()


func _respond(uid: String, step: int, index: int) -> void:
	var job := _current(uid,step)
	if job.is_empty(): return
	var stage: Dictionary = job.stages[step-1]
	if index<0 or index>=stage.get("options",[stage.action]).size(): return
	if stage.kind=="check" and stage.options[index]!=stage.action:
		var note: Label = modal.rows.get_node("JobFeedback")
		note.text = stage.correction
		note.add_theme_color_override("font_color",UITheme.CORAL)
		Audio.sfx("hack_fail")
		hud._fit_modal_to_viewport(modal)
		return
	if not _commit(func(next: Node) -> void: Work.respond(next,uid,step,index)): return
	if _current(uid,step).is_empty():
		hud._close_modal(modal)
		Audio.sfx("link")


func show_stage(uid: String) -> void:
	var job := Work.find(GameState,uid)
	if job.is_empty(): return
	var area: Area3D
	if job.has("target"):
		area = _contact(uid)
		if not area: return
	source_id = ""
	_showing = uid
	hud._clear_rows(modal)
	modal.title.text = job.name
	var stage: Dictionary = job.stages[int(job.step)-1]
	var kind: String = stage.kind
	if area:
		var label: String = Dispatch.TRADE[kind]
		if stage.target=="desk": label = "4B laptop   /   "+label
		_heading("%s   /   %d OF %d" % [label.to_upper(),job.step,job.steps_total],"$%d FEE" % job.cash)
		if not job.started:
			_introduction(job,stage)
		elif kind in Tasks.TYPES:
			Tray.draw(modal.rows,job,_edit,_verify,_hint)
		elif not job.puzzle.is_empty():
			_draw_puzzle(job)
		else:
			Print.button(modal.rows,"Resume guard fight",_launch.bind(uid,int(job.step)),true)
		_alternatives(area,job)
	else:
		_saved_stop(job,kind,uid)
	_refresh()


# Existing players keep the original prompt, instrument and price.
func _saved_stop(job: Dictionary, kind: String, uid: String) -> void:
	if not job.started:
		var frame: int = Dispatch.ART.get(kind,1)
		Art.brackets(Print.image(modal.rows,Print.scene(frame,Print.Trades),Vector2(0,218)),UITheme.MINT)
	_heading("%s    /    STOP %d OF %d" % [Dispatch.TRADE.get(kind,"JOB").to_upper(),job.step,job.steps_total],
		"$%d ON COMPLETION" % job.cash)
	if not job.started:
		var body := Print.column(Print.box(modal.rows,UITheme.GLASS,18,UITheme.MINT),6)
		Print.label(body,job.objective,31,UITheme.PAPER,UITheme.STRONG,true)
		var message := Dispatch.message(job.template)
		if message: Print.label(body,"“"+message+"”",24,UITheme.TEXT,UITheme.BODY,true)
		if kind=="combat":
			Print.label(body,"Defeat %s. Losing can cost data or 25%% of your cash. Each retry spends this stop’s resources again." % GameData.ENEMIES[job.enemy].name,23,UITheme.CORAL,UITheme.STRONG,true)
		elif kind!="errand": Print.label(body,"You can leave and resume for free.",22,UITheme.MUTED,UITheme.BODY,true)
		var ready: bool = GameState.energy >= int(job.energy) and GameState.cpu >= int(job.cpu)
		var terms := Print.row(modal.rows)
		var balance := Print.column(terms,2)
		Print.label(balance,"Cost    /    %d energy    %d CPU" % [job.energy,job.cpu],26,UITheme.PAPER,UITheme.STRONG,true)
		Print.label(balance,"You have %d energy and %d CPU." % [GameState.energy,GameState.cpu],23,UITheme.TEXT,UITheme.BODY,true)
		var launch := Print.button(terms,"START",_launch.bind(uid,int(job.step)),true,88)
		launch.custom_minimum_size.x = 174.
		launch.disabled = not ready
		launch.accessibility_name = "Start stop %d for %d energy and %d CPU." % [job.step,job.energy,job.cpu]
		if not ready: _label("Rest at home first.",UITheme.GOLD)
	elif not job.puzzle.is_empty():
		_draw_puzzle(job)
	else:
		hud._add_row(modal,"Resume guarded retrieval","Resume your paid attempt.","CONTINUE",false,_launch.bind(uid,int(job.step)))


func _draw_puzzle(job: Dictionary) -> void:
	var p: Dictionary = job.puzzle
	var n := int(p.progress)
	var tier := int(Catalog.sources().get(job.source,{"tier":0}).tier)
	var spec := Catalog.Workbench.instrument(job,tier)
	var steps: Array = p.get("prompts",[])
	var body := Print.column(Print.box(modal.rows,UITheme.GLASS,13,UITheme.MINT),5)
	var rule: String = p.rule
	if not spec.is_empty() and p.kind=="decrypt":
		rule = "Back view. Swap slots 1 and 2 in each row." if spec.mirrored else "Find each slot in the rack. Tap its matching tape."
	Print.label(body,rule,24,UITheme.TEXT,UITheme.BODY,true)
	if n<steps.size():
		Print.label(body,"%d / %d    %s" % [n+1,p.answer.size(),steps[n]],26,UITheme.PAPER,UITheme.STRONG,true)
	var incorrect: bool = p.feedback.begins_with("Try") or p.feedback.begins_with("Dropped")
	var reveal: bool = p.feedback.begins_with("Clue")
	var note: String = p.feedback
	if note=="": note = "Progress saved. You can leave and resume for free."
	# Reserve a stable two-line readout. A wrong answer never shifts a
	# neighbouring key underneath a player's next tap.
	var feedback := Print.label(body,note,22,UITheme.CORAL if incorrect else (UITheme.GOLD if reveal else UITheme.MINT),UITheme.BODY,true)
	feedback.name = "WorkFeedback"
	feedback.custom_minimum_size.y = 56
	if spec.is_empty():
		_legacy(job,p,n)
	else:
		if p.kind=="signal": _packet_queue(spec.accepted,n)
		if p.kind=="decrypt":
			_strip(spec.pulls,n)
			_draw_racks(spec,n)
		var keys: Array[Button] = []
		var row: HBoxContainer
		for i in p.labels.size():
			if i%2==0: row = Print.row(modal.rows,12)
			var key := Key.new()
			key.setup(p,spec,i,reveal and i==int(p.answer[n]),_choose.bind(job.uid,int(job.step),i,n))
			row.add_child(key)
			keys.append(key)
		_link_keys(keys)
	if int(p.clues)>0:
		var left := int(p.clues)-int(p.hints_used)
		var hint_row := Print.row(modal.rows)
		Print.label(hint_row,"Implant clues    /    %d left" % left,23,UITheme.MUTED,UITheme.STRONG,true)
		var hint := Print.button(hint_row,"REVEAL",_hint.bind(job.uid,int(job.step),n))
		hint.custom_minimum_size.x = 162.
		hint.disabled = left<=0 or reveal


func _packet_queue(packets: Array, current: int) -> void:
	var line := Print.row(Print.box(modal.rows,UITheme.WELL,9),7)
	line.name = "WorkStrip"
	Print.label(line,"> RX",23,UITheme.MINT,UITheme.mono_font())
	for i in packets.size():
		var ink := UITheme.GOLD if i==current else (UITheme.MINT if i<current else UITheme.MUTED)
		var cell := Print.box(line,UITheme.CAUTION if i==current else UITheme.GLASS,7)
		cell.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		var text: String = packets[i] if i<current else ("_" if i==current else "···")
		var slot := Print.label(cell,text,22,ink,UITheme.mono_font())
		slot.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER


func _strip(labels: Array, current: int) -> void:
	var line := Print.row(modal.rows,6)
	line.name = "WorkStrip"
	for i in labels.size():
		var ink := UITheme.GOLD if i==current else (UITheme.MINT if i<current else UITheme.MUTED)
		var fill := UITheme.KEY if i!=current else UITheme.CAUTION
		var slot := Print.box(line,fill,8)
		slot.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		var text: String = labels[i]
		var l := Print.label(slot,text,25,ink,UITheme.HEAD)
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		if i<labels.size()-1: Print.label(line,"→",20,UITheme.MUTED,UITheme.STRONG)


func _draw_racks(spec: Dictionary, n: int) -> void:
	var panel := Print.column(Print.box(modal.rows,UITheme.GLASS,10),2)
	for j in range(0,spec.racks.size(),2):
		var line := Print.row(panel,10)
		for index in [j,j+1]:
			var pair: Array = spec.racks[index]
			var holder := Print.box(line,UITheme.INK,5)
			holder.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			var part := Print.row(holder,18)
			Print.label(part,pair[0],23,UITheme.GOLD if pair[0]==spec.pulls[n] and not spec.mirrored else UITheme.MUTED,UITheme.HEAD)
			Print.label(part,pair[1],24,UITheme.PAPER,UITheme.STRONG)


func _link_keys(keys: Array[Button]) -> void:
	for i in keys.size():
		var item := keys[i]
		if item.disabled: continue
		var side := keys[i ^ 1]
		if side.disabled: side = item
		item.focus_neighbor_left = item.get_path_to(side if i%2==1 else item)
		item.focus_neighbor_right = item.get_path_to(side if i%2==0 else item)
		for dir in [-2,2]:
			var near: int = i+dir
			while near>=0 and near<keys.size():
				var next := keys[near] if not keys[near].disabled else keys[near ^ 1]
				if not next.disabled:
					if dir<0: item.focus_neighbor_top = item.get_path_to(next)
					else: item.focus_neighbor_bottom = item.get_path_to(next)
					break
				near += dir


func _legacy(job: Dictionary, p: Dictionary, n: int) -> void:
	for i in p.labels.size():
		var b := Print.button(modal.rows,p.labels[i],_choose.bind(job.uid,int(job.step),i,n))
		if i in p.answer.slice(0,n):
			b.disabled = true
			b.text += "    /    Done"


func _launch(uid: String, step: int) -> void:
	var before := _current(uid,step)
	if before.is_empty(): return
	if not _commit(func(next: Node) -> void: Work.start(next,uid,step)): return
	var job := Work.find(GameState,uid)
	if job.is_empty() or int(job.step)!=step:
		hud._close_modal(modal)
		return
	var stage: Dictionary = job.stages[step-1]
	if job.started and stage.kind=="combat":
		hud._close_modal(modal)
		GameState.work_battle = uid
		var main: Node = hud.get_tree().current_scene
		main.start_combat(job.enemy)
	else: show_stage(uid)


func _choose(uid: String, step: int, choice: int, progress: int) -> void:
	var prior := _current(uid,step)
	if prior.is_empty(): return
	var p: Dictionary = prior.puzzle
	if p.is_empty() or int(p.progress)!=progress or choice in p.answer.slice(0,progress): return
	var right := int(p.answer[progress])==choice
	var complete: bool = right and progress+1==p.answer.size()
	var change := func(next: Node) -> void: Work.submit(next,uid,step,choice,progress)
	if not _commit(change,complete): return
	var job := Work.find(GameState,uid)
	if job.is_empty() or int(job.step)!=step:
		hud._close_modal(modal)
	else:
		Audio.sfx("link" if right else ("hack_fail" if p.get("kind")=="signal" else "click"))
		show_stage(uid)


func _edit(uid: String, step: int, revision: int, index: int) -> void:
	var job := _current(uid,step)
	if job.is_empty() or job.puzzle.get("revision")!=revision: return
	if not _commit(func(next: Node) -> void: Work.edit(next,uid,step,revision,index),false): return
	show_stage(uid)
	var target: Button = modal.rows.find_child("Pick%d" % index,true,false) if index>=0 else modal.rows.find_child("UndoPick",true,false)
	if target and not target.disabled: target.grab_focus()


func _verify(uid: String, step: int, revision: int) -> void:
	var job := _current(uid,step)
	if job.is_empty() or job.puzzle.get("revision")!=revision: return
	var valid := Tasks.check(job.puzzle)==""
	if not _commit(func(next: Node) -> void: Work.verify(next,uid,step,revision),valid): return
	if valid:
		Audio.sfx("link")
		hud._close_modal(modal)
	else:
		Audio.sfx("hack_fail")
		show_stage(uid)


func _hint(uid: String, step: int, progress: int) -> void:
	var prior := _current(uid,step)
	if prior.is_empty() or prior.puzzle.is_empty(): return
	if int(prior.puzzle.get("revision",prior.puzzle.progress))!=progress or prior.puzzle.feedback.begins_with("Clue"): return
	if not _commit(func(next: Node) -> void: Work.hint(next,uid),false): return
	show_stage(uid)


func _starter_shelf() -> void:
	_heading("STARTER GEAR","PATCH    /    PLAZA",UITheme.GOLD)
	var laptop: Dictionary = GameData.UPGRADES.used_laptop
	var owns_laptop: bool = GameState.owned("used_laptop")
	hud._add_row(modal,laptop.name,laptop.desc,"OWNED" if owns_laptop else "$%d" % laptop.price,owns_laptop or GameState.cash<int(laptop.price),_buy_starter.bind("upgrade","used_laptop"),"used_laptop")
	for id in ["rig_script","fw_foam","imp_reflex"]:
		var item: Dictionary = GameData.GEAR[id]
		var owned: bool = GameState.owns_gear(id)
		var selected: bool = GameState.gear.get(item.slot,"")==id
		hud._add_row(modal,item.name,Work.equipment_text(id,GameState),("EQUIPPED" if selected else "EQUIP") if owned else "$%d" % item.price,selected or (not owned and GameState.cash<int(item.price)),_buy_starter.bind("gear",id),id)
	for id in ["logic_bomb","patch_kit"]:
		var item: Dictionary = GameData.CONSUMABLES[id]
		hud._add_row(modal,item.name,"%s · owned %d" % [item.desc,GameState.inventory.get(id,0)],"$%d" % item.price,GameState.cash<int(item.price),_buy_starter.bind("supply",id),id)

func _buy_starter(kind: String, id: String) -> void:
	if not modal.root.visible or source_id!="plaza_repair": return
	var buy := func(next: Node) -> void:
		if kind=="upgrade": next.buy_upgrade(id)
		elif kind=="gear":
			if next.owns_gear(id): next.equip_gear(id)
			else: next.buy_gear(id)
		else: next.buy_consumable(id)
	if not _commit(buy,false): return
	if kind=="upgrade" and GameState.has_computer:
		hud._close_modal(modal)
	else:
		show_source("plaza_repair")
