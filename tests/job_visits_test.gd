extends "res://tests/route_driver.gd"
## Walk through the public directory, shared customers and the real home desk.
## Include keyboard, synthetic gamepad and pointer activation. Never use a
## release profile. The driver requires tools/check_night_line.sh isolation.
const Work := preload("res://scripts/work_system.gd")
const Journey := preload("res://scripts/nightline/journey.gd")
const Contacts := preload("res://scripts/iso/job_visits.gd")
var work: RefCounted
var scope: Control
var nav: Node
var uid := ""


func _key(code: int, gamepad := false) -> void:
	for down in [true,false]:
		var event: InputEvent
		if gamepad:
			event = InputEventJoypadButton.new()
			event.button_index = code
		else:
			event = InputEventKey.new()
			event.keycode = code
			event.physical_keycode = code
		event.pressed = down
		root.push_input(event,true)
		await process_frame
	await wait_n(4)


func _walk() -> bool:
	await wait_n(8)
	var guard := 1240
	while main.player.route.walking and guard>0:
		guard-=1
		await physics_frame
	await wait_n(6)
	return ok(guard>0 and not gs.is_ui_locked() and is_instance_valid(main.player._current),
		"Walking ends at a usable location in %s near %s, locked %s, combat %s, ticks left %d, goal %s" %
		[main.current_district_id,main.player.position,gs.is_ui_locked(),main.combat.visible,guard,hud._task.key])


func _fit(label: String, cut := Vector2.ZERO) -> void:
	await wait_n(9)
	var vp := root.get_visible_rect()
	if cut!=Vector2.ZERO:
		hud._size_modal(work.modal,vp.size,cut)
		await wait_n(5)
	var panel: Rect2 = work.modal.inner.get_global_rect()
	var scroller: ScrollContainer = work.modal.scroll
	ok(vp.grow(1.).encloses(panel) and panel.position.y>=cut.x-1 and panel.end.y<=vp.end.y-cut.y+1,"Safe modal "+label+" "+str(panel))
	ok(scroller.get_h_scroll_bar().max_value<=scroller.size.x+1,"No sideways overflow "+label)
	var focus := root.gui_get_focus_owner()
	ok(scope.visible and nav.page()==scope and focus and scope.is_ancestor_of(focus) and not focus.disabled,"Modal contains focus "+label)
	for control: Button in work.modal.rows.find_children("*","Button",true,false):
		if not control.is_visible_in_tree():continue
		ok(control.size.y>=76 and control.size.x>=76 and control.get_global_rect().end.x<=panel.end.x,"Hit area "+control.text)
	await snap("jobs_"+label)


func _take(id: String, screenshot := false) -> bool:
	if not await press("QuestsButton",hud):return false
	if not await press("FindJobs",hud):return false
	if screenshot: await _fit("directory")
	var desk := id.left(id.rfind("_"))
	if not await press("Visit_"+desk,scope):return false
	if not await _walk():return false
	if not ok(main.player._current.get_parent().get_meta("source_id","")==desk,"Arrive at "+desk):return false
	if not await press("ActionButton",hud):return false
	if screenshot: await _fit("dispatch")
	if not await press("Take_"+id,scope):return false
	uid = gs.tracked_job
	var job := Work.find(gs,uid)
	return ok(not job.is_empty() and job.template==id and not scope.visible and hud._task.key==uid,"Track accepted "+id)


func _visit(who: String, photo := "") -> bool:
	if not ok(hud._task.key==uid,"Guide names the selected job "+who+" got "+str(hud._task)):return false
	if not await press("FollowRoute",hud):return false
	if not scope.visible:
		if not await _walk():return false
		var point: Area3D = main.player._current
		if not ok(Contacts.identify(point)==who and uid in point.job_ids,"Reach the real "+who+" got "+point.prompt_text):return false
		if gs.reduced_motion and who!="desk":
			for walker in get_nodes_in_group("commuter"):
				var gap: Vector3 = walker.global_position-main.player.global_position
				if not ok(gap.distance_squared_to(main.player.route.FOREGROUND)>=.438,
					"Frozen pedestrian obscures %s visit at %s from %s" % [who,main.player.global_position,walker.global_position]):return false
		if photo:await snap("jobs_"+photo)
		if not await press("ActionButton",hud):return false
	return ok(scope.visible and work._showing==uid,"Opened "+who)


func _blocked(key: String) -> void:
	var checkpoint: PackedByteArray = FileAccess.get_file_as_bytes(gs.SAVE_PATH)
	var old := [gs.cash,gs.energy,gs.cpu,gs.active_jobs.duplicate(true),gs.work_receipts.duplicate(true)]
	if not ok(DirAccess.make_dir_absolute(gs.SAVE_PATH+".new")==OK,"Block staged write"):return
	await press(key,scope)
	ok(DirAccess.remove_absolute(gs.SAVE_PATH+".new")==OK,"Restore writes")
	ok(checkpoint==FileAccess.get_file_as_bytes(gs.SAVE_PATH) and old==[gs.cash,gs.energy,gs.cpu,gs.active_jobs,gs.work_receipts],"Keep both states on failed "+key)
	ok(work.modal.rows.has_node("WorkWarning") and scope.visible,"Offer a safe retry")


func _holds(person: Node3D, type: String) -> bool:
	var item := person.find_child("WorkParcel",true,false) as Node3D
	return item!=null and item.is_visible_in_tree() and item.get_meta("parcel")==type


func _pick_neighbor_job(selected: String) -> void:
	var before: String = gs.tracked_job
	if not await press("MapButton",hud) or not await press("LocalMap",hud):return
	var local := hud.get_node("WalkingMap")
	var tags := {}
	var pick := -1
	for i in local._book.Work.size():
		var item: Dictionary = local._book.Work[i]
		if Contacts.identify(item.area)=="nia": tags[item.tag]=true
		if item.key==selected: pick=i
	if not ok(tags.size()==2 and pick>=0,"Separate map labels for Nia’s two jobs"):return
	if not await press("Pin%d"%pick,local):return
	ok(gs.tracked_job==before and local._current.key==selected,"Preview only")
	if not await press("StartWalk",local) or not await _walk():return
	ok(gs.tracked_job==selected,"Walk selects the intended job")
	if not await press("ActionButton",hud):return
	ok(work._showing==selected,"Arrival opens the chosen shared contact")


func _shelter() -> void:
	if not await _take("plaza_board_0"):return
	var other := uid
	if not await _take("plaza_repair_1",true):return
	var base: int = gs.cash
	var rep: int = gs.reputation
	var offer := Work.find(gs,uid)
	work.show_stage(uid)
	ok(not scope.visible,"No remote handoff")
	if not await press("MapButton",hud) or not await press("LocalMap",hud):return
	var map := hud.get_node("WalkingMap")
	ok(map._current.key==uid and map._group=="Work" and Contacts.identify(map._current.area)=="pix","Walking map selects Pix")
	await snap("jobs_map")
	if not await press("StationList",map) or not await press("Back to city",hud):return
	if not await _visit("pix","pix_street"):return
	await _fit("choice")
	var variant := button(scope,"Reply1")
	var original := variant.text
	var title: Label = work.modal.title
	var short_title := title.text
	variant.text="Give the shelter directions to Nia for the midnight radio broadcast across the whole district"
	title.text="A room for the night at the shelter on the far side of the footbridge"
	await _fit("expanded",Vector2(112,60))
	ok(variant.size.y>=variant.get_combined_minimum_size().y and title.get_line_count()>1,"Long text wraps and expands")
	variant.text=original
	title.text=short_title
	hud._fit_modal_to_viewport(work.modal)
	await wait_n()
	if not ok(root.gui_get_focus_owner()==button(scope,"Reply0"),"First choice is focused"):return
	var pos: Vector3 = main.player.global_position
	await _key(JOY_BUTTON_DPAD_DOWN,true)
	ok(root.gui_get_focus_owner()==button(scope,"Reply1") and root.gui_get_focus_owner().has_focus(true),"D-pad shows second choice")
	ok(main.player.global_position.distance_to(pos)<.001 and gs.is_ui_locked(),"No movement through the conversation")
	await _key(JOY_BUTTON_A,true)
	if not ok(not scope.visible and Work.find(gs,uid).target=="desk" and Work.find(gs,uid).stages.back().target=="nia","Broadcast goes to Nia via the laptop"):return
	ok(gs.cash==base and gs.reputation==rep and main.player._delivery.visible,"Keep both payments pending")
	if not await press("BagButton",hud):return
	ok(button(hud._bag_modal.root,"Track job")!=null,"Other carried kit can be tracked from the bag")
	await snap("jobs_bag")
	if not await press("Track job",hud._bag_modal.root):return
	ok(gs.tracked_job==other and _holds(main.player,"device"),"Switch to Nia's kit in the bag")
	if not await press("Track job",hud._bag_modal.root):return
	ok(gs.tracked_job==uid and _holds(main.player,"bag"),"Switch back to the shelter fragments")
	if not await press("Back to city",hud):return
	if not await press("QuestsButton",hud):return
	await snap("jobs_notes")
	if not await press("Back to city",hud):return
	if not await _visit("desk","desk_street"):return
	await _fit("desk")
	if not await press("RegularVisit",scope):return
	ok(main.terminal.visible and not scope.visible and gs._ui_locks==1,"Usual desk remains available")
	main.terminal.close_terminal()
	await wait_n(4)
	if not await press("ActionButton",hud):return
	if not await press("START",scope):return
	var job := Work.find(gs,uid)
	var p: Dictionary = job.puzzle
	if not ok(p.get("kind")=="splice","The workstation opens an editable tape"):return
	var paid := [gs.energy,gs.cpu]
	await _fit("tape")
	ok(button(scope,"TestOrder")==null and button(scope,"UndoPick")==null,"Empty editor disables undo and test")
	if not await press("TrayClue",scope):return
	ok(Work.find(gs,uid).puzzle.hints_used==1,"Use one implant clue")
	if not await press("Pick%d"%p.answer[0],scope):return
	if not await press("UndoPick",scope):return
	var wrong := 0
	while p.edges[wrong][0]==p.ends[0]:wrong+=1
	var attempt := [wrong]
	for i in p.labels.size():
		if i not in attempt and attempt.size()<p.answer.size():attempt.append(i)
	for pick in attempt:
		if not await press("Pick%d"%pick,scope):return
	if not await press("TestOrder",scope):return
	ok(Work.find(gs,uid).puzzle.feedback.contains("Clip 1"),"Mismatch tells which join needs fixing")
	await _fit("tape_error")
	for pick in attempt:
		if not await press("UndoPick",scope):return
	if not await press("Pick%d"%p.answer[0],scope):return
	await _key(KEY_ESCAPE)
	ok(not scope.visible and not gs.is_ui_locked(),"Escape frees the player")
	if not ok(gs.load_game(),"Load an unfinished edit"):return
	if not await press("ActionButton",hud):return
	job=Work.find(gs,uid)
	ok(job.puzzle.tray==[p.answer[0]] and [gs.energy,gs.cpu]==paid,"Resume tape without a second charge")
	for pick in p.answer.slice(1):
		if not await press("Pick%d"%pick,scope):return
	var restored: String = job.stages[1].result
	ok(scope.find_child("Transcript",true,false).text==restored,"Edited words form actual shelter directions")
	await _fit("edit_complete")
	await _blocked("TestOrder")
	if not await press("TestOrder",scope):return
	ok(gs.cash==base and Work.find(gs,uid).cargo=="Shelter directions","Take the edited recording to its recipient")
	if not await _visit("nia","delivery_street"):return
	ok(scope.find_child("PriorNote",true,false).text==restored,"Nia receives the same message you edited")
	if not await press("Back to city",scope):return
	await _pick_neighbor_job(other)
	if not await press("Back to city",scope):return
	await _pick_neighbor_job(uid)
	var peer: String = "Other job    /    "+Work.find(gs,other).name
	if not await press(peer,scope):return
	ok(work._showing==other,"Customer handles two jobs")
	if not await press("Other job    /    "+offer.name,scope):return
	await _fit("delivery")
	if not await press("RegularVisit",scope):return
	ok(not scope.visible and gs.is_ui_locked() and gs.active_jobs.size()==2,"Use Nia’s regular service while she has two deliveries")
	hud.close_blocking_ui()
	await wait_n()
	if not await press("ActionButton",hud):return
	await _blocked("Reply0")
	var nia: Node3D = main.player._current.get_parent()
	ok(_holds(main.player,"tape") and not _holds(nia,"tape"),"No physical transfer if the save fails")
	if not await press("Reply0",scope):return
	ok(gs.cash==base+offer.cash and gs.reputation==rep+offer.rep+1 and gs.tracked_job==other,"Nia pays once, then the guide returns to her charger")
	ok(_holds(nia,"tape") and _holds(main.player,"device"),"Nia keeps the tape while the player holds her kit")
	await snap("jobs_paid")
	if not await press("ActionButton",hud):return
	var plug: Dictionary = Work.find(gs,other).stages[0]
	var answer: int = plug.options.find(plug.action)
	if not await press("Reply%d"%((answer+1)%3),scope):return
	ok(work.modal.rows.get_node("JobFeedback").text==plug.correction,"A wrong fit gives a useful clue")
	if not await press("Reply%d"%answer,scope):return
	ok(gs.active_jobs.is_empty() and main.player._current.job_ids.is_empty() and not main.player._delivery.visible,"Remove case and restore Nia's real prompt")
	ok(_holds(nia,"device") and nia.find_children("WorkParcel","Node3D",true,false).size()==1,"Only the newest delivery stays in hand")
	if not await press("ActionButton",hud):return
	ok(not scope.visible and gs.is_ui_locked(),"Ordinary contact available after completing work")
	hud.close_blocking_ui()
	await wait_n(6)


func _coffee() -> void:
	gs.reduced_motion=true
	root.size=Vector2i(393,852)
	await wait_n()
	if not await _take("plaza_coffee_0"):return
	if not await _visit("pix"):return
	if not await press("START",scope):return
	await _fit("coffee",Vector2(122,70))
	ok(scope.modulate.a==1.0,"No delayed opening under reduced motion")
	var job := Work.find(gs,uid)
	if not ok(job.puzzle.get("kind")=="pack","Coffee order"):return
	var p: Dictionary = job.puzzle
	await _key(JOY_BUTTON_DPAD_RIGHT,true)
	ok(root.gui_get_focus_owner()==button(scope,"Pick1"),"Horizontal focus across the order")
	await _key(KEY_ENTER)
	ok(Work.find(gs,uid).puzzle.tray==[1],"Submit an item by keyboard")
	if not await press("Pick1",scope):return
	for pick in p.answer:
		if not await press("Pick%d"%pick,scope):return
	await _fit("order")
	if not await press("TestOrder",scope):return
	ok(Work.find(gs,uid).cargo=="Marlowe’s coffee","Split the order")
	if not await _visit("marlowe","courier"):return
	await _fit("marlowe",Vector2(122,70))
	ok(_holds(main.player,"coffee"),"Carry Marlowe’s order")
	if not await press("Reply0",scope):return
	ok(Work.find(gs,uid).is_empty() and _holds(main.player._current.get_parent(),"coffee"),"Customer signs off and takes the cups")
	await snap("jobs_coffee_paid")


func _pier() -> void:
	root.size=Vector2i(600,800)
	gs.energy=gs.max_energy
	gs.cpu=gs.max_cpu
	gs.stats_changed.emit()
	await wait_n()
	if not await _take("corp_service_1"):return
	if not await _visit("cipher"):return
	await _fit("question")
	ok(button(scope,"Reply0")==null,"Investigate before choosing a claim")
	var before: int = gs.energy
	if not await press("Ask0",scope):return
	if not await press("Ask1",scope):return
	await _fit("testimony")
	await _key(JOY_BUTTON_B,true)
	ok(not gs.is_ui_locked(),"Leave the interview")
	if not await press("ActionButton",hud):return
	ok(button(scope,"Ask0")==null and button(scope,"Ask1")==null and gs.energy==before,"Remember both free answers")
	var job := Work.find(gs,uid)
	var stage: Dictionary = job.stages[0]
	if not await press("Reply%d"%stage.options.find(stage.action),scope):return
	if not await _visit("contract_sentry","guard"):return
	ok(_holds(main.player._current.get_parent(),"payroll"),"Case is visible even on a combined citizen rig")
	await _fit("guard_offer")
	var wallet: int = gs.cash
	if not await press("START",scope):return
	await wait_n(14)
	if not ok(main.combat.visible and gs.work_battle==uid,"Challenge the actual case guard"):return
	var fight = main.combat._session
	for turn in 18:
		if fight.outcome!="ongoing":break
		if not await press("Surge" if fight.charge==3 else "Strike",main.combat):return
		await wait_n(5)
	if not ok(fight.outcome=="win","Win the payroll case"):return
	ok(gs.cash==wallet and Work.find(gs,uid).cargo=="Payroll case","Duel only releases the case")
	if not await press("Continue",main.combat):return
	await wait_n(25)
	if not await _visit("fin","fin"):return
	ok(_holds(main.player,"payroll"),"Player carries the very same case")
	if not await press("Reply0",scope):return
	ok(gs.cash==wallet+job.cash and gs.active_jobs.is_empty() and not gs.is_ui_locked(),"Deliver the case and collect the fee")
	ok(_holds(main.player._current.get_parent(),"payroll"),"Fin takes the case")
	await snap("jobs_fin_paid")


func _records() -> void:
	if not await press("QuestsButton",hud) or not await press("JobReceipts",hud):return
	await _fit("receipts")
	ok(gs.work_receipts.size()==4 and work._earned_today()==gs.cash-15,"Job income matches the actual wallet")
	if not await press("Back to city",scope):return
	ok(not gs.is_ui_locked(),"Ledger returns to the street")


func _long_tape() -> void:
	root.size=Vector2i(360,640)
	await wait_n()
	if not await _take("corp_contact_1"):return
	if not await _visit("fin"):return
	if not await press("START",scope):return
	for index in Work.find(gs,uid).puzzle.answer:
		if not await press("Part%d"%index,scope):return
	if not await _visit("desk"):return
	# Enter from a real focused street button and return to it exactly.
	await _key(KEY_ESCAPE)
	await _key(KEY_TAB)
	var open := button(hud,"ActionButton")
	open.grab_focus()
	await _key(KEY_ENTER)
	if not ok(scope.visible and root.gui_get_focus_owner()==button(scope,"START"),"Keyboard opens the selected job"):return
	await _key(KEY_ESCAPE)
	ok(root.gui_get_focus_owner()==open and not gs.is_ui_locked(),"Restore the street action on cancel")
	if not await press("ActionButton",hud) or not await press("START",scope):return
	var p: Dictionary = Work.find(gs,uid).puzzle
	if not ok(p.answer.size()==4 and p.labels.size()==7,"Full four-clip board"):return
	for pick in p.answer:
		if not await press("Pick%d"%pick,scope):return
	await _fit("four_clips")
	root.size=Vector2i(393,852)
	await _fit("four_tall",Vector2(122,74))
	await _key(JOY_BUTTON_RIGHT_SHOULDER,true)
	ok(scope.is_ancestor_of(root.gui_get_focus_owner()),"Cycle stays on the tape")
	if not await press("TestOrder",scope):return
	if not await _visit("cipher"):return
	var supplier: Node3D = main.world_container.get_child(0).get_node("Neighbors/Fin")
	ok(_holds(supplier,"payroll"),"Fin still has the case on returning from home")
	if not await press("Reply0",scope):return
	ok(gs.active_jobs.is_empty() and gs.work_receipts.size()==5 and not gs.is_ui_locked(),"A second instrument can lead to the same laptop")


func _evacuation() -> void:
	# Follow one investigation into tomorrow. Work from the text the player
	# sees on the first shift, even after the books at dispatch have changed.
	if not await _take("underpass_courier_1"):return
	if not await _visit("bram"):return
	if not await press("Take the punched ticket",scope):return
	var ticket := Work.find(gs,uid)
	ok(ticket.cargo=="Rabbit ticket #23" and ticket.district=="market","Ticket in hand points to the cook")
	if not await _visit("bao"):return
	if not await press("Ask0",scope) or not await press("Ask1",scope):return
	await _fit("meal_note")
	if not await press("Copy the green book",scope):return
	var accepted := Work.find(gs,uid)
	if not ok(hud._task.key=="bed" and accepted.target=="desk","Spent the shift interviewing witnesses. Rest before the archive"):return
	await follow()
	if not await press("NextDay"):return
	if not ok(gs.day==2 and gs.load_game() and gs.tracked_job==uid,"Wake and reload with the accepted job"):return
	var next := Work.find(gs,uid)
	var fresh: Dictionary = Work.offers(gs,"underpass_courier")[1]
	ok(next.cash==accepted.cash and next.cargo=="Family ledger" and next.stages[1].questions[1].asked,"Keep testimony, book and original terms")
	ok(next.stages.back().action!=fresh.stages.back().action,"A new ticket today has a different passenger")
	if not await _visit("desk"):return
	if not await press("START",scope):return
	for index in Work.find(gs,uid).puzzle.answer:
		if not await press("Part%d"%index,scope):return
	if not await _visit("bram"):return
	var list: Label = scope.find_child("PriorNote",true,false)
	if not ok(list and list.text.contains("23   Inez + Leni"),"Repaired family list answers Bram’s question"):return
	await _fit("family_list")
	var before: int = gs.cash
	if not await press("Add Sol",scope):return
	ok(gs.cash==before and _holds(main.player,"papers"),"Wrong passenger keeps list and pay pending")
	if not await press("Add Leni",scope):return
	ok(gs.cash==before+accepted.cash and _holds(main.player._current.get_parent(),"papers"),"Return the correct name and the physical list to Bram")
	ok(work._earned_today()==accepted.cash and gs.work_receipts.size()==6,"Only this morning’s payment is in today’s total")


func scenario() -> void:
	root.size=Vector2i(360,640)
	gs.line_started=true
	gs.last_district="plaza"
	gs.reputation=120
	gs.status_seen=gs.status_index()
	gs.has_computer=true
	gs.max_cpu=12
	gs.cpu=12
	gs.level=10
	gs.upgrades.append("used_laptop")
	gs.owned_gear.assign(["imp_ghost","rig_zeroday"])
	gs.gear={"implant":"imp_ghost","rig":"rig_zeroday"}
	gs.inventory={"patch_kit":3,"logic_bomb":2,"stolen_data":7}
	change_scene_to_file("res://scenes/iso/iso_main.tscn")
	await scene_changed
	main=current_scene
	# Campaign runs cover random street fights. Here the one intended duel is
	# the payroll sentry. Start with the protected Plaza, fix the street roll
	# for later visits, then open the transit gates.
	gs.defeated_crew_bosses.assign(GameData.RIOT_CREW_BY_DISTRICT.values())
	main._enc_rng.seed=91
	hud=main.hud
	work=hud.work_ui
	scope=work.modal.root
	nav=root.get_node("Navigation")
	await wait_n(10)
	await _shelter()
	if failures:return
	await _coffee()
	if failures:return
	await _pier()
	if failures:return
	await _records()
	if failures:return
	await _long_tape()
	if failures:return
	await _evacuation()
	if not failures:print("JOB VISITS PASSED")
