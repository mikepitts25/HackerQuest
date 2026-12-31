extends SceneTree
## Runs outside the export. Create real saves in one pack, then resume them
## in another. Each pass refuses any profile outside the wrapper's sandbox.
const NAMES := ["Fog","Wick","Anchor"]
const HAIR := ["waves","locs","buns"]
var gs: Node
var work: Script
var line: Script
var stage: String
var release: int
var checks := 0
var failures := 0


func _initialize() -> void:
	var home := OS.get_environment("HQ_UPGRADE_TEST")
	release = OS.get_environment("HQ_UPGRADE_FROM").to_int()
	stage = OS.get_cmdline_user_args()[0] if OS.get_cmdline_user_args().size()==1 else ""
	var sub := "Godot/app_userdata/HackerQuest"
	if stage!="create" and ProjectSettings.get_setting("application/config/use_custom_user_dir",false):
		sub = "HackerQuest-Night-Line-Preview"
	if release not in [5,6,7] or not home.is_absolute_path() or not home.get_file().begins_with("hq-operator-") or OS.get_user_data_dir()!=home.path_join("Library/Application Support/"+sub) or stage not in ["create","resume","reopen"]:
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
	if failures==0: print("UPGRADE PASS ",stage," from build ",release)
	quit(int(failures>0))


func _club(i: int) -> Dictionary:
	if i==1: return {"step":1,"dials":[1,0,1,1],"pinned":true}
	if i==2:
		return {"step":7,"route":"pumps","ending":"broadcast","partner":"paz","together":true,"dials":[],
			"kitchen":{"step":3,"first":"corp_row","day":0,"served":0}}
	return {}


func _letters(i: int) -> Dictionary:
	if i==1:
		var hands: Script = load("res://scripts/nightline/shore/hands.gd")
		var tray: Array = hands.turn("plaza",hands.fresh("plaza",1),1,0)
		return {"plaza":{"step":2,"lead":1,"draft":tray}}
	if i==2:
		return {"plaza":{"step":4,"lead":0,"end":1},"photos":{"low_tide":1},
			"visits":{"market":{"day":2,"choice":1}},"team_day":2}
	return {}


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
	if release==7: gs.shore = _letters(i)
	if release>=6:
		gs.street_seed = 712+i
		gs.street_stories = {"jin":{"day":1,"choice":1}}
		gs.tide = _club(i)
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
	_ok(gs.save_game() and gs.load_game(i),"Legacy checkpoint")
	if release==7:
		_ok(gs.shore==_letters(i) and not gs._read_save(i).has("bus"),"Original letter, encounter and crew album before the bus")
	else: _ok(not gs._read_save(i).has("shore"),"No Return Mail progress in a legacy slot")
	if release==5: _ok(not gs._read_save(i).has("tide"),"Original slots predate Low Tide")
	else: _ok(gs.tide==_club(i),"Retain the club progress")


func _identity(i: int) -> void:
	_ok(gs.active_slot()==i and gs.handle==NAMES[i] and gs.appearance.hair==HAIR[i],"Look and name")
	_ok(gs.reduced_motion==(i==0) and is_equal_approx(gs.voice_vol,[.0,.41,.83][i]),"Preferences")
	_ok(gs.daybreak==(i==2) and gs.owned("hoverboard")==(i==2),"City and board")
	_ok(gs.gear.rig=="rig_script" and gs.owned_gear.has("imp_reflex") and gs.platform_clean and gs.rail_parts.plaza,"Gear, platform and parts")
	_ok(gs.line_history.plaza==("V" if i!=1 else "$"),"Saved passenger decision")
	if release==7: _ok(gs.shore==_letters(i),"Original letters, unspent tram draft, photos and street reward")
	if release>=6:
		# JSON decodes the day and choice as floats. Nested dictionary equality
		# distinguishes 1 from 1.0, even when reloading the original build.
		var meetings: Script = load("res://scripts/nightline/tide/meetings.gd")
		var jin: Dictionary = gs.street_stories.get("jin",{})
		_ok(gs.street_seed==712+i,"Each operator keeps their original draw")
		_ok(meetings.valid(gs.street_stories,gs.day) and gs.street_stories.size()==1 and jin.size()==2 and jin.get("day")==1 and jin.get("choice")==1,"Jin's original encounter")
		_ok(meetings.picked(gs,"jin")==(1 if i==0 else -1),"Only the first operator met Jin today")
		_ok(gs.tide==_club(i),"Keep the old mixer edit, partner and soup kitchens in their own slots")
	var program: RefCounted = line.resume(line.site(gs,"ai_datacenter"),gs.line_drafts.ai_datacenter)
	_ok(program.steps.size()==1,"Desk draft still has the first command")


func _resume(i: int) -> void:
	var before: Dictionary = gs._read_save(i)
	if not _ok(gs.load_game(i),"Update reads build %d file"%release): return
	_identity(i)
	_ok(gs.bus.is_empty(),"No bus progress from another operator")
	if release!=7: _ok(gs.shore.is_empty(),"No letters from another operator")
	if release==5: _ok(gs.tide.is_empty() and gs.street_stories.is_empty() and gs.street_seed==0,"No side state from another operator")
	if not _ok(gs.save_game(),"Round trip legacy data"): return
	var after: Dictionary = gs._read_save(i)
	for key in before:
		if key!="revision": _ok(after.has(key) and after[key]==before[key],"Preserve "+str(key))
	if i==2:
		if release==7:
			var bus: Script = load("res://scripts/nightline/bus/service.gd")
			var seats: Script = load("res://scripts/nightline/bus/seats.gd")
			gs.last_district = "low_tide"
			if not _ok(bus.meet(gs,"low_tide","low_tide",1) and bus.reply(gs,"low_tide",1,["oona","dex"],0),"Meet Oona and Dex"): return
			if not _ok(seats.start(gs,"low_tide",1,"paz"),"Paz still walks with her operator"): return
			_ok(seats.tap(gs,"low_tide",1,"paz","",0) and gs.save_game(),"Punch one hole with Paz")
			return
		if release==6:
			var mail: Script = load("res://scripts/nightline/shore/mail.gd")
			gs.last_district = "plaza"
			if not _ok(mail.advance(gs,"plaza","plaza","bea",0),"Take Bea’s letter"): return
			if not _ok(mail.advance(gs,"plaza","plaza","gus",1,1),"Hear Gus’s second clue"): return
			_ok(mail.edit(gs,"plaza","plaza",0) and gs.save_game(),"Save the first tram load")
			return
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
	if release!=7 and (i!=2 or release==5): _ok(gs.shore.is_empty(),"No borrowed letters")
	if i!=2 or release!=7: _ok(gs.bus.is_empty(),"No borrowed bus decisions")
	if i==2:
		if release==7:
			var bus: Script = load("res://scripts/nightline/bus/service.gd")
			var seats: Script = load("res://scripts/nightline/bus/seats.gd")
			_ok(gs.last_district=="low_tide" and bus.run(gs)==1 and bus.chosen(gs,"low_tide",1)==0 and seats.moves(gs.bus,"paz")=="U","Return to the same crew, meeting and half-finished pass")
			return
		if release==6:
			var hands: Script = load("res://scripts/nightline/shore/hands.gd")
			var draft: Array = hands.turn("plaza",hands.fresh("plaza",1),1,0)
			_ok(gs.last_district=="plaza" and gs.shore=={"track":"plaza","plaza":{"step":2,"lead":1,"draft":draft}},"New route, clue and tram load")
			return
		_ok(gs.last_district=="low_tide" and gs.tide.step==1 and gs.tide.dials==[1,0,1,1],"New side stop and saved edit")
	else:
		if release==5: _ok(gs.tide.is_empty(),"No borrowed club progress")
		_ok(gs.active_jobs.is_empty() and gs.work_receipts.size()==1,"One receipt")
		_ok(gs.work_receipts[0].template==["plaza_coffee_0","market_pawn_0"][i],"Each receipt in its original slot")
