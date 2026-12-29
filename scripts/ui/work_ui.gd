extends RefCounted
const Work = preload("res://scripts/work_system.gd")
const Catalog = preload("res://scripts/work_catalog.gd")
const Print := preload("res://scripts/nightline/print.gd")
const Dispatch := preload("res://scripts/nightline/dispatch.gd")
const Key := preload("res://scripts/nightline/instrument_key.gd")
var hud: Control
var modal: Dictionary
var source_id := ""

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
	source_id = id
	var source: Dictionary = Catalog.sources()[id]
	hud._clear_rows(modal)
	modal.title.text = source.name
	var patch := id=="plaza_repair"
	var laptop: Dictionary = GameData.UPGRADES.used_laptop
	var ready: bool = patch and not GameState.has_computer and GameState.cash>=laptop.price
	var offers := Work.offers(GameState,id)
	var art := 0 if patch else int(Dispatch.ART[offers[0].kind])
	Print.image(modal.rows,Print.scene(art,Print.Trades),Vector2(0,164))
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
	_label("Pay is fixed when you accept. New work arrives after sleep.",UITheme.MUTED)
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
	var request := Dispatch.message(offer.template)
	if request: Print.label(card,"“"+request+"”",23,UITheme.TEXT,UITheme.BODY,true)
	var count: int = offer.stages.size()
	var type: String = Dispatch.TRADE[offer.kind]
	var summary := "%s    /    %d stop%s    /    +%d XP" % [type,count,"s" if count!=1 else "",offer.xp]
	if offer.rep>0: summary += "   +%d REP" % offer.rep
	var costs := "%d energy" % offer.energy_total
	if offer.cpu_total: costs += "   •   %d CPU" % offer.cpu_total
	costs += "   •   +%d Heat" % offer.heat if offer.heat else "   •   No Heat"
	var info := Print.row(card,10)
	info.alignment = BoxContainer.ALIGNMENT_CENTER
	var terms := Print.column(info,3)
	Print.label(terms,summary,22,UITheme.MUTED,UITheme.STRONG,true)
	Print.label(terms,costs,22,UITheme.TEXT,UITheme.BODY,true)
	var accept := Print.button(info,"ACCEPT" if free else "UNAVAILABLE",_accept.bind(offer.uid,id))
	accept.custom_minimum_size.x = 142.
	accept.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	accept.accessibility_name = ("Accept " if free else "Unavailable ") + offer.name + " for $%d. " % offer.cash + costs
	accept.disabled = not free
	if free: Print.paint(accept,UITheme.MINT)
	var credit: Array[String] = []
	if offer.bonus>0: credit.append("Includes $%d rig bonus." % offer.bonus)
	if offer.heat_saved>0: credit.append("Firewall avoids %d Heat." % offer.heat_saved)
	if credit: Print.label(card," ".join(credit),22,UITheme.MINT,UITheme.BODY,true)
	if offer.kind=="combat":
		Print.label(card,"Guard at the last stop. Losing can cost data or 25% of your cash. Each retry uses energy.",22,UITheme.CORAL,UITheme.BODY,true)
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
	if not Work.find(GameState,uid).is_empty(): hud._close_modal(modal)
	else: show_source(id)


func journal(target: Dictionary) -> void:
	if GameState.active_jobs.is_empty(): return
	hud._modal_label(target,"YOUR ACTIVE WORK",Color("8af0d8"),17)
	for job in GameState.active_jobs.duplicate(true):
		var local: bool = job.get("local_work",false)
		var source: String = Catalog.sources().get(job.get("source",""),{}).get("name","Legacy job")
		var terms := Work.remaining(job) if local else "%d energy per stop" % job.energy
		var desc := "%s · stage %d/%d\n%s in %s\n%s · agreed $%d" % [source,job.step,job.steps_total,job.objective,GameData.DISTRICTS[job.district].name,terms,job.cash]
		var uid: String = job.uid
		hud._add_row(target,job.name,desc,"TRACKING" if GameState.tracked_job==uid else "TRACK",false,_track.bind(uid,target))
		hud._add_row(target,"Leave this job?","No pay. Spent resources stay spent. This offer stays taken today.","ABANDON",false,_abandon.bind(uid,target))

func _track(uid: String, target: Dictionary) -> void:
	Work.track(GameState,uid)
	_refresh_journal(target)
func _abandon(uid: String, target: Dictionary) -> void:
	hud._close_modal(target)
	hud.show_confirm_dialog(["Abandon this job? You receive no pay, and spent resources stay spent. The offer stays taken today."],"Abandon","Keep job",func() -> void:
		Work.abandon(GameState,uid)
		_refresh_journal(target))
func _refresh_journal(target: Dictionary) -> void:
	if target == modal: show_source(source_id)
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
	hud._world.follow(preload("res://scripts/nightline/journey.gd").source(id))


func show_stage(uid: String) -> void:
	var job := Work.find(GameState,uid)
	if job.is_empty(): return
	source_id = ""
	hud._clear_rows(modal)
	modal.title.text = job.name
	var stage: Dictionary = job.stages[int(job.step)-1]
	var kind: String = stage.kind
	if not job.started:
		var frame: int = Dispatch.ART.get(kind,1)
		Print.image(modal.rows,Print.scene(frame,Print.Trades),Vector2(0,218))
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
	_refresh()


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
		var hint := Print.button(hint_row,"REVEAL",_hint.bind(job.uid,n))
		hint.custom_minimum_size.x = 162.
		hint.disabled = left<=0 or reveal


func _packet_queue(packets: Array, current: int) -> void:
	var line := Print.row(Print.box(modal.rows,Color("071923"),9),7)
	line.name = "WorkStrip"
	Print.label(line,"> RX",23,UITheme.MINT,UITheme.mono_font())
	for i in packets.size():
		var ink := UITheme.GOLD if i==current else (UITheme.MINT if i<current else UITheme.MUTED)
		var cell := Print.box(line,Color("47371c") if i==current else UITheme.GLASS,7)
		cell.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		var text: String = packets[i] if i<current else ("_" if i==current else "···")
		var slot := Print.label(cell,text,22,ink,UITheme.mono_font())
		slot.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER


func _strip(labels: Array, current: int) -> void:
	var line := Print.row(modal.rows,6)
	line.name = "WorkStrip"
	for i in labels.size():
		var ink := UITheme.GOLD if i==current else (UITheme.MINT if i<current else UITheme.MUTED)
		var fill := Color("244752") if i!=current else Color("503e22")
		var slot := Print.box(line,fill,8)
		slot.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		var text: String = labels[i]
		var l := Print.label(slot,text,25,ink,UITheme.HEAD)
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		if i<labels.size()-1: Print.label(line,"→",20,UITheme.MUTED,UITheme.STRONG)


func _draw_racks(spec: Dictionary, n: int) -> void:
	var panel := Print.column(Print.box(modal.rows,Color("193845"),10),2)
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
	var before := Work.find(GameState,uid)
	if not modal.root.visible or before.is_empty() or int(before.step)!=step: return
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
	var prior := Work.find(GameState,uid)
	if not modal.root.visible or prior.is_empty() or int(prior.step)!=step: return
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


func _hint(uid: String, progress: int) -> void:
	var prior := Work.find(GameState,uid)
	if not modal.root.visible or prior.is_empty() or prior.puzzle.is_empty(): return
	if int(prior.puzzle.progress)!=progress or prior.puzzle.feedback.begins_with("Clue"): return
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
