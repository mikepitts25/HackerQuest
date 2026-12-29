extends "res://tests/route_driver.gd"
## Find answers independently of the stored solution, then exercise the
## rendered workbench through the very same buttons that the player uses.
const Catalog := preload("res://scripts/work_catalog.gd")
const Work := preload("res://scripts/work_system.gd")
const Mail := preload("res://scripts/nightline/dispatch.gd")
const KeyPart := preload("res://scripts/nightline/instrument_key.gd")
var work: RefCounted
var scope: Control
var mutations := 0


func _valid(p: Dictionary) -> bool:
	var d: Dictionary = p.instrument
	var result := []
	match p.kind:
		"signal":
			var lane: String = d.lane
			var number: int = d.first
			for i in d.packets.size():
				if p.labels[i]!="%s  #%02d  %s" % d.packets[i]: return false
			for j in (3 if d.packets.size()==4 else 4):
				var candidates := []
				for i in d.packets.size():
					if d.packets[i]==[lane,number,"LIVE"]: candidates.append(i)
				if candidates.size()!=1 or d.accepted[j]!="%s #%02d" % [lane,number]: return false
				result.append(candidates[0])
				number = (number+int(d.stride))%100
				if d.alternate:lane = "B" if lane=="A" else "A"
		"repair":
			var low := []
			var high := []
			for i in d.values.size():
				if d.values[i]<d.low: low.append(i)
				if d.values[i]>d.high: high.append(i)
				if p.labels[i]!="%s    /    %d °C" % [d.parts[i],d.values[i]]: return false
			low.sort_custom(func(a,b):return d.values[a]<d.values[b])
			high.sort_custom(func(a,b):return d.values[a]>d.values[b])
			result = low+high if p.prompts[0].begins_with("Reset") else high+low
		"decrypt":
			var slots := {}
			for rack in d.racks: slots[rack[0]] = rack[1]
			for slot in d.pulls:
				var tag: String = slot if not d.mirrored else slot[0]+("1" if slot[1]=="2" else "2")
				result.append(p.labels.find(slots[tag]))
	return result==p.answer and result.size()==p.prompts.size()


func _check_parts() -> void:
	var types := ["repair","signal","decrypt"]
	for tier in 6:
		for kind in types:
			for seq in 128:
				var p := Catalog.Workbench.make(kind,seq*211-997,tier)
				if not ok(_valid(p),"%s tier %d board %d" % [kind,tier,seq]): return
	var jobs := Catalog.templates()
	ok(jobs.size()==Mail.MAIL.size(),"Every posting has a customer")
	for id in jobs:
		ok(Mail.message(id)!="" and Mail.message(id,true)!="",id+" request and response")
	print("INSTRUMENTS • 2304 independently solved layouts")


func _paid_cable_job() -> void:
	# A started v3 signal job persisted the cable labels and used clues.
	# Simulate a reload and ensure the new console picks up at the same step.
	gs.new_game()
	var offer: Dictionary = Work.offers(gs,"plaza_repair")[0]
	if not ok(Work.accept(gs,offer.uid) and Work.start(gs,offer.uid,1),"Start a paid field job"):return
	var original: Dictionary = gs.active_jobs[0]
	var cost: int = gs.energy
	original.puzzle = {"version":3,"kind":"signal","clues":2,"hints_used":1,"progress":1,"attempts":2,
		"labels":["Bell to Pier","Pier to Rail","Rail to Kite","Fog to Lake"],"answer":[0,1,2],
		"prompts":["A","B","C"],"rule":"Old patch cables","feedback":"Clue: choose Pier to Rail next."}
	if not ok(gs.save_game() and gs.load_game(),"Load an old paid cable board"):return
	var migrated := Work.find(gs,offer.uid)
	var p: Dictionary = migrated.puzzle
	ok(p.version==Catalog.Workbench.PACKETS and p.progress==1 and p.hints_used==1 and p.attempts==2,"Clues, paid steps and attempts kept")
	ok(p.feedback.ends_with(p.labels[p.answer[1]]+" next.") and "LIVE" in p.feedback,"A purchased clue still points to a packet")
	ok(Work.submit(gs,offer.uid,1,p.answer[1],1) and gs.energy==cost,"Next packet never charges again")
	ok(gs.load_game() and gs.active_jobs[0].puzzle.progress==2,"Updated job survives a second reload")


func _numbered_relay() -> void:
	# The first release predates instrument versions and used three taps
	# throughout the game. Do not silently add a fourth at the flooded relay.
	gs.new_game()
	gs.reputation=120
	gs.status_seen=gs.status_index()
	gs.has_computer=true
	# A level-up refills both resources and would hide a repeat charge.
	gs.level=5
	gs.max_cpu=12
	gs.cpu=12
	var offer: Dictionary = Work.offers(gs,"drowned_relay")[0]
	if not ok(Work.accept(gs,offer.uid) and Work.start(gs,offer.uid,1),"Paid final-district call"):return
	gs.active_jobs[0].puzzle={"kind":"signal","clues":2,"hints_used":1,"progress":2,"attempts":3,
		"labels":["Relay 4","Relay 6","Relay 5","Relay 7"],"answer":[0,2,1],
		"rule":"Connect three relays in order", "feedback":"Clue: choose Relay 6 next."}
	var balance: Array = [gs.energy,gs.cpu,gs.cash]
	if not ok(gs.save_game() and gs.load_game(),"Load original numbered relays"):return
	var resumed := Work.find(gs,offer.uid)
	var p: Dictionary = resumed.puzzle
	if not ok(p.get("version")==Catalog.Workbench.PACKETS and p.progress==2 and p.answer.size()==3,"Exactly one packet remains"):return
	ok(p.hints_used==1 and p.feedback.contains(p.labels[p.answer[2]]),"Keep the last revealed clue")
	ok(not gs.active_jobs[0].puzzle.has("version"),"Inspection does not rewrite a job")
	var missed := -1
	for i in p.labels.size():
		if p.labels[i].ends_with("ECHO"): missed=i
	if not ok(missed>=0 and not Work.submit(gs,offer.uid,1,missed,2) and gs.load_game(),"Checkpoint a missed packet"):return
	var again := Work.find(gs,offer.uid)
	ok([gs.energy,gs.cpu,gs.cash]==balance,"Retry and reload leave paid balances alone")
	ok(again.puzzle.progress==2 and again.puzzle.attempts==4 and not Catalog.Workbench.instrument(again,5).is_empty(),"Three-packet monitor survives reload")
	ok(Work.submit(gs,offer.uid,1,p.answer[2],2) and gs.active_jobs.is_empty(),"Finish the original job")
	var actual := [gs.energy,gs.cpu,gs.cash]
	var expected := [balance[0],balance[1],balance[2]+offer.cash]
	ok(actual==expected,"Just one payout for the numbered call, got %s expected %s" % [actual,expected])
	ok(gs.load_game() and gs.active_jobs.is_empty() and [gs.energy,gs.cpu,gs.cash]==expected,"One settlement on disk")
	gs.new_game()


func _fingerprint() -> Dictionary:
	var record := {}
	for key: String in gs.PERSISTED: record[key]=gs.get(key)
	return record.duplicate(true)


func _blocked(key: String) -> bool:
	if not ok(gs.save_game(),"Checkpoint before failing "+key): return false
	var snapshot := _fingerprint()
	var bytes := FileAccess.get_file_as_bytes(gs.SAVE_PATH)
	var n := mutations
	if not ok(DirAccess.make_dir_absolute(gs.SAVE_PATH+".new")==OK,"Block staging"): return false
	var tapped := await press(key,scope)
	ok(DirAccess.remove_absolute(gs.SAVE_PATH+".new")==OK,"Restore writes")
	if not tapped:return false
	ok(snapshot==_fingerprint() and mutations==n,"No live job or balance change on write failure for "+key)
	ok(bytes==FileAccess.get_file_as_bytes(gs.SAVE_PATH),"No save mutation for "+key)
	var alert: Label = work.modal.rows.get_node_or_null("WorkWarning")
	ok(alert!=null and alert.is_visible_in_tree() and alert.text.contains("save"),"Keep "+key+" open and show retry")
	return scope.visible


func _focused() -> bool:
	var target := root.gui_get_focus_owner()
	return target!=null and scope.is_ancestor_of(target) and not (target is Button and target.disabled)


func _press_key(code: Key) -> void:
	for down in [true,false]:
		var event := InputEventKey.new()
		event.keycode=code
		event.pressed=down
		root.push_input(event,true)
		await process_frame
	await wait_n(3)


func _check_board(name: String) -> void:
	await wait_n(8)
	var scroller: ScrollContainer = work.modal.scroll
	ok(root.get_visible_rect().encloses(work.modal.inner.get_global_rect()),"Fitted to viewport "+name)
	ok(scroller.get_h_scroll_bar().max_value<=scroller.size.x+1,"No sideways overflow "+name)
	ok(_focused(),"Active focus in "+name)
	var count := 0
	for k in scope.find_children("Part*","Button",true,false):
		if not k is KeyPart: continue
		count+=1
		ok(k.size.x>=240 and k.size.y>=90,"Part has room for label and touch")
		ok(scroller.get_global_rect().grow(1).encloses(k.get_global_rect()),"All tools visible "+name+" "+str(k.get_global_rect()))
	ok(count>=4,name+" renders the instrument")
	await snap("work_"+name)


func _first_job() -> void:
	work.show_source("plaza_repair")
	await wait_n()
	ok(root.gui_get_focus_owner()==button(scope,"ACCEPT"),"First available job has focus")
	await snap("work_customer")
	if not await _blocked("ACCEPT"):return
	if not await press("ACCEPT",scope):return
	var id: String = gs.tracked_job
	var start: int = gs.energy
	var pay: int = gs.active_jobs[0].cash
	var old_cash: int = gs.cash
	work.show_stage(id)
	ok(not scope.visible,"Cannot open Nia’s work from the dispatch desk")
	await follow()
	ok(main.player._current.get_parent().get_meta("supplier","")=="plaza","Walked to the actual radio shop")
	await wait_n()
	await snap("work_quote")
	if not await _blocked("START"):return
	if not await press("START",scope):return
	await _check_board("packets")
	ok(gs.energy==start-2,"One charge for a paid step")
	var initial: Dictionary = Work.find(gs,id)
	if not ok(initial.started,"Accepted job opens a board"):return
	ok(root.gui_get_focus_owner()==button(scope,"Part0"),"First packet focused")
	await _press_key(KEY_RIGHT)
	ok(root.gui_get_focus_owner()==button(scope,"Part1"),"Right packet")
	await _press_key(KEY_DOWN)
	ok(root.gui_get_focus_owner()==button(scope,"Part3"),"Lower packet")
	var wrong: int = (int(initial.puzzle.answer[0])+1)%4
	if not await press("Part%d" % wrong,scope):return
	ok(_focused(),"Wrong packet does not lose focus")
	ok(Work.find(gs,id).puzzle.feedback.begins_with("Dropped."),"Packet mismatch is visible")
	await snap("work_miss")
	if not await _blocked("REVEAL"):return
	if not await press("REVEAL",scope):return
	var first := "Part%d" % initial.puzzle.answer[0]
	ok(button(scope,"REVEAL")==null and button(scope,first).highlight,"Clue lights one real control and cannot be wasted twice")
	if not await _blocked(first):return
	if not await press(first,scope):return
	ok(_focused(),"Next packet has focus")
	await _press_key(KEY_ESCAPE)
	ok(not scope.visible and not gs.is_ui_locked(),"Cancel releases street input")
	if not ok(gs.load_game(),"Resume job from disk"):return
	work.show_stage(id)
	await wait_n(7)
	var job := Work.find(gs,id)
	if not ok(job.puzzle.progress==1 and gs.energy==start-2 and job.puzzle.hints_used==1,"Paid turn and clue survived reload"):return
	if not ok(scope.find_child(first,true,false) is KeyPart and scope.find_child(first,true,false).disabled,"Applied packet remains buffered"):return
	await snap("work_resume")
	var next := "Part%d" % initial.puzzle.answer[1]
	if not await press(next,scope):return
	var final := "Part%d" % initial.puzzle.answer[2]
	if not await _blocked(final):return
	await snap("work_retry")
	if not await press(final,scope):return
	ok(gs.cash==old_cash+pay and gs.active_jobs.is_empty() and not scope.visible,"Final retry paid exactly once")
	ok(hud._reward_detail.text.contains("gulls"),"The customer answers in the reward")
	await snap("work_reply")
	work._choose(id,1,initial.puzzle.answer[2],2)
	ok(gs.cash==old_cash+pay and gs.load_game() and gs.cash==old_cash+pay,"No second payment live or after reload")
	work.show_source("plaza_repair")
	await wait_n(6)
	await snap("work_shop")
	var item := button(scope,"$100")
	ok(root.gui_get_focus_owner()==item and work.modal.scroll.get_global_rect().encloses(item.get_global_rect()),"The laptop is on screen and has focus without scrolling")
	if not await _blocked("$100"):return
	if not await press("$100",scope):return
	ok(gs.has_computer and gs.load_game() and gs.has_computer and gs.cash==old_cash+pay-100,"Retry laptop purchase once")


func _late_jobs() -> void:
	gs.defeated_crew_bosses.assign(GameData.RIOT_CREW_BY_DISTRICT.values())
	gs.reputation=120
	gs.status_seen=gs.status_index()
	gs.energy=24
	gs.max_energy=24
	gs.max_cpu=30
	gs.cpu=30
	gs.reduced_motion=true
	gs.day=12345
	gs.cash=12345678
	for info in [["darknet_counter",1,"dial"],["drowned_relay",0,"rollover"],["drowned_relay",1,"rack"]]:
		root.size = Vector2i(360,640)
		await wait_n()
		var offer: Dictionary = Work.offers(gs,info[0])[info[1]]
		if not ok(Work.accept(gs,offer.uid),"Late "+info[2]):return
		await follow()
		await wait_n()
		if not await press("START",scope):return
		var initial := Work.find(gs,offer.uid)
		if not ok(initial.puzzle.labels.size()==6,"Six tools at tier 4+"):return
		await _check_board(info[2])
		if info[2] in ["rollover","rack"]:
			for size in [Vector2i(392,852),Vector2i(600,800)]:
				root.size=size
				await _check_board(info[2]+str(size.x))
		for k in initial.puzzle.answer:
			if not await press("Part%d"%k,scope):return
		ok(Work.find(gs,offer.uid).is_empty() and not scope.visible,"Complete "+info[2])


func scenario() -> void:
	_check_parts()
	_paid_cable_job()
	_numbered_relay()
	if failures: return
	root.size=Vector2i(360,640)
	gs.line_started=true
	gs.last_district="plaza"
	gs.cash=57
	gs.owned_gear.append("imp_ghost")
	gs.gear.implant="imp_ghost"
	change_scene_to_file("res://scenes/iso/iso_main.tscn")
	await scene_changed
	main=current_scene
	hud=main.hud
	work=hud.work_ui
	scope=work.modal.root
	await wait_n(8)
	gs.jobs_changed.connect(func(): mutations+=1)
	gs.stats_changed.connect(func(): mutations+=1)
	await _first_job()
	if failures>0 or not gs.has_computer:return
	await _late_jobs()
	if failures==0:print("WORKBENCH PASSED")
