extends SceneTree
## Runs outside the export. Create real saves in one pack, then resume them
## in another. Each pass refuses any profile outside the wrapper's sandbox.
const NAMES := ["Fog","Wick","Anchor"]
const HAIR := ["waves","locs","buns"]
var gs: Node
var work: Script
var line: Script
var stage: String
var checks := 0
var failures := 0


func _initialize() -> void:
	var home := OS.get_environment("HQ_UPGRADE_TEST")
	stage = OS.get_cmdline_user_args()[0] if OS.get_cmdline_user_args().size()==1 else ""
	var sub := "Godot/app_userdata/HackerQuest"
	if stage!="create" and ProjectSettings.get_setting("application/config/use_custom_user_dir",false):
		sub = "HackerQuest-Night-Line-Preview"
	if not home.is_absolute_path() or not home.get_file().begins_with("hq-operator-") or OS.get_user_data_dir()!=home.path_join("Library/Application Support/"+sub) or stage not in ["create","resume","reopen"]:
		printerr("ERROR: Run through tools/check_tide_upgrade.py with a fresh temporary profile.")
		quit(2)
		return
	_run.call_deferred()


func _ok(test: bool, label: String) -> bool:
	checks += 1
	if not test:
		failures += 1
		print("FAIL: ",label)
	return test


func _run() -> void:
	gs = root.get_node("GameState")
	work = load("res://scripts/work_system.gd")
	line = load("res://scripts/nightline/line.gd")
	for i in [2,0,1]:
		match stage:
			"create": _create(i)
			"resume": _resume(i)
			"reopen": _reopen(i)
		if failures: break
	root.get_node("Audio").stop_all()
	for i in 4:
		OS.delay_msec(30)
		await process_frame
	print("CHECKS ",checks," FAILURES ",failures)
	if failures==0: print("UPGRADE PASS ",stage)
	quit(int(failures>0))


func _create(i: int) -> void:
	gs.autosave_enabled = false
	if not _ok(gs.reserve_operator(i,false),"Empty slot"): return
	gs.new_game(false)
	gs.handle = NAMES[i]
	gs.appearance.hair = HAIR[i]
	gs.reduced_motion = i==0
	gs.voice_vol = [.0,.41,.83][i]
	gs.cash = 3000
	gs.day = i+1
	gs.reputation = 120
	gs.status_seen = gs.status_index()
	gs.has_computer = true
	gs.max_cpu = 10
	gs.cpu = 10
	gs.line_started = true
	gs.last_district = ["plaza","market","home"][i]
	gs.line_history = {"plaza":"V" if i!=1 else "$"}
	gs.platform_clean = true
	gs.rail_parts = {"plaza":true}
	gs.grant_gear("rig_script",true)
	gs.grant_gear("imp_reflex",true)
	if i==2:
		for stop in line.ORDER: gs.line_history[stop] = "V"
		gs.line_projects = {"drowned_quarter":"wired"}
		gs.daybreak = true
		gs.upgrades.append("hoverboard")
	var program: RefCounted = line.program(line.site(gs,"ai_datacenter"))
	program.choose("$")
	program.stage(program.completion()[0])
	gs.line_drafts["ai_datacenter"] = program.record()
	if not _ok(gs.commit_operator() and gs.load_game(i),"Original build loads its own operator"): return
	if i<2:
		var job: Dictionary = work.offers(gs,["plaza_coffee","market_pawn"][i])[0]
		var uid: String = job.uid
		if not _ok(work.accept(gs,uid) and work.start(gs,uid,1),"Accept and pay once"): return
		var p: Dictionary = work.find(gs,uid).puzzle
		if i==0:
			_ok(work.edit(gs,uid,1,p.revision,p.answer[0]),"Pack one item")
		else:
			_ok(work.hint(gs,uid).contains("Clue:"),"Use implant clue")
			_ok(work.submit(gs,uid,1,p.answer[0],0),"Finish the first record")
	_ok(gs.save_game() and gs.load_game(i),"Build 5 checkpoint")
	_ok(not gs._read_save(i).has("tide"),"Original slots have no side quest data")


func _identity(i: int) -> void:
	_ok(gs.active_slot()==i and gs.handle==NAMES[i] and gs.appearance.hair==HAIR[i],"Look and name")
	_ok(gs.reduced_motion==(i==0) and is_equal_approx(gs.voice_vol,[.0,.41,.83][i]),"Preferences")
	_ok(gs.daybreak==(i==2) and gs.owned("hoverboard")==(i==2),"City and board")
	_ok(gs.gear.rig=="rig_script" and gs.owned_gear.has("imp_reflex") and gs.platform_clean and gs.rail_parts.plaza,"Gear, platform and parts")
	_ok(gs.line_history.plaza==("V" if i!=1 else "$"),"Saved passenger decision")
	var program: RefCounted = line.resume(line.site(gs,"ai_datacenter"),gs.line_drafts.ai_datacenter)
	_ok(program.steps.size()==1,"Desk draft still has the first command")


func _resume(i: int) -> void:
	var before: Dictionary = gs._read_save(i)
	if not _ok(gs.load_game(i),"Update reads build 5 file"): return
	_identity(i)
	_ok(gs.tide.is_empty() and gs.street_stories.is_empty() and gs.street_seed==0,"No side state from another operator")
	if not _ok(gs.save_game(),"Round trip legacy data"): return
	var after: Dictionary = gs._read_save(i)
	for key in before:
		if key!="revision": _ok(after.has(key) and after[key]==before[key],"Preserve "+str(key))
	if i==2:
		var story: Script = load("res://scripts/nightline/tide/story.gd")
		gs.last_district = "low_tide"
		if not _ok(story.advance(gs,0,"low_tide","tide_rook"),"Join the club"): return
		_ok(story.edit(gs,"mix",1) and gs.save_game(),"Save a new mixer draft")
		return
	var uid: String = gs.tracked_job
	var job: Dictionary = work.find(gs,uid)
	if not _ok(not job.is_empty() and job.started,"Resume a paid job"): return
	var paid := [gs.cpu,gs.energy,gs.cash]
	_ok(work.start(gs,uid,1) and [gs.cpu,gs.energy,gs.cash]==paid,"Resume without repaying")
	var p: Dictionary = job.puzzle
	if i==0:
		_ok(p.tray==[p.answer[0]],"One item in the tray")
		for item in p.answer.slice(1):
			_ok(work.edit(gs,uid,1,work.find(gs,uid).puzzle.revision,item),"Finish the cups")
		_ok(work.verify(gs,uid,1,work.find(gs,uid).puzzle.revision),"Package ready")
		_ok(work.respond(gs,uid,2,0) and not work.respond(gs,uid,2,0),"Hand over once")
	else:
		_ok(p.progress==1 and p.hints_used==1,"Paid clue and first answer retained")
		for pos in range(1,p.answer.size()):
			_ok(work.submit(gs,uid,1,p.answer[pos],pos),"Next record "+str(pos))
		_ok(not work.submit(gs,uid,1,p.answer.back()),"No duplicate payment")
	_ok(gs.active_jobs.is_empty() and gs.cash==paid[2]+job.cash and gs.work_receipts.size()==1,"Single original payout")
	_ok(gs.save_game(),"Save updated slot")


func _reopen(i: int) -> void:
	if not _ok(gs.load_game(i),"Cold start updated operator"): return
	_identity(i)
	if i==2:
		_ok(gs.last_district=="low_tide" and gs.tide.step==1 and gs.tide.dials==[1,0,1,1],"New side stop and saved edit")
	else:
		_ok(gs.tide.is_empty() and gs.active_jobs.is_empty() and gs.work_receipts.size()==1,"One receipt, no borrowed club progress")
		_ok(gs.work_receipts[0].template==["plaza_coffee_0","market_pawn_0"][i],"Each receipt in its original slot")
