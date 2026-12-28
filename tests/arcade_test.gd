extends "res://tests/portrait_test.gd"
## Play through all three entrances, compare the live hand to a JSON replay,
## force failed writes at the prize counter, and check a loss after a win.
const Run := preload("res://scripts/nightline/one_credit.gd")
const SAMPLES := 250
var winning_deck := -1


func _key(play: Run, policy := 2, choices := "") -> String:
	if play.choosing():
		if choices: return choices[play.wins-1]
		if play.hp <= Run.MAX_HP-Run.PATCH: return "h"
		return "a" if play.wins<=2 else "d"
	var s := play.duel
	if policy == 0 or s.strike >= s.enemy_hp: return "s"
	if s.charge == s.FULL: return "x"
	if policy == 2 and s.can_catch() and (s.hijack() or s.siphon() or s.draining() or s.faded or s.intent=="ddos" or s.critical or s.charge==2 or s._enemy_guard or s.incoming>=s.player_hp):
		return "c"
	return "s"


func _sweep() -> void:
	var clears := []
	for style: Array in [[0,""],[1,""],[2,"aaaaa"],[2,"ddddd"],[2,"hhhhh"],[2,""]]:
		var victories := 0
		for i in SAMPLES:
			var r := Run.new()
			r.start(i)
			while not r.finished():
				if not r.act(_key(r,style[0],style[1])):
					ok(false,"Every choice is legal")
					return
			ok(r.tape.length()<Run.MAX_TAPE and not r.act("s"),"Every deck terminates naturally")
			if r.won(): victories += 1
			if style==[2,""] and r.won() and winning_deck<0: winning_deck=i
			if i%13==0:
				var twin := Run.new()
				ok(twin.restore(JSON.parse_string(JSON.stringify(r.snapshot()))) and twin.score()==r.score() and twin.splits==r.splits,"Replay every split")
		clears.append(victories)
	print("ONE CREDIT   /   ",SAMPLES," decks each   strike, surge, power, armor, heals, adapted  ",clears)
	ok(clears[0]==0 and clears[1]<SAMPLES/5,"Mindless taps are expensive")
	ok(clears[5]>clears[2] and clears[5]>clears[3] and clears[5]>clears[4] and clears[5]>.8*SAMPLES,"Mixed choices have an edge")


func _state() -> Array:
	return [gs.cash,gs.xp,gs.energy,gs.day,gs.cpu,gs.reputation,gs.inventory,gs.owned_gear,gs.gear,gs.line_history,gs.line_projects,gs.defeated_crew_bosses].duplicate(true)


func _journal() -> Node:
	await press("QuestsButton",hud)
	await press("PlayArcade",hud)
	await wait_n()
	return main.get_node_or_null("UILayer/OneCredit")


func _dirty(block: bool) -> void:
	if block:
		ok(DirAccess.make_dir_absolute(gs.SAVE_PATH+".new")==OK,"Block staged write")
	else:
		ok(DirAccess.remove_absolute(gs.SAVE_PATH+".new")==OK,"Unblock staged write")


func scenario() -> void:
	var headless := DisplayServer.get_name()=="headless"
	if headless: _sweep()
	else:
		for i in SAMPLES:
			var probe := Run.new()
			probe.start(i)
			while not probe.finished(): probe.act(_key(probe))
			if probe.won():
				winning_deck = i
				break
	if not ok(winning_deck>=0,"Winning tape found"): return
	var r := Run.new()
	r.start(winning_deck)
	ok(not r.act("x") and not r.act("h") and r.tape.is_empty(),"No early Surge or heals")
	for bad in ["?","h","x","s".repeat(300)]:
		var record := r.snapshot()
		record.tape=bad
		ok(not Run.new().restore(record),"Malformed tape rejected")
	ok(not gs.buy_cosmetic(Run.JACKET),"Prize is earned")
	_device="compact"
	root.size=SIZES[_device]
	gs.line_started=true
	gs.last_district="darknet"
	gs.reputation=124
	gs.status_seen=gs.status_index()
	gs.reduced_motion=true
	gs.cash=60000
	for i in 5:
		var id: String = Line.ORDER[i]
		gs.line_history[id]="V"
		gs.defeated_crew_bosses.append(GameData.RIOT_CREW_BY_DISTRICT[id])
	change_scene_to_file("res://scenes/iso/iso_main.tscn")
	await scene_changed
	main=current_scene
	hud=main.hud
	await wait_n()
	main.open_arcade()
	ok(not main.has_node("UILayer/OneCredit"),"Cabinet is closed until construction")
	main.open_projects(4)
	await wait_n()
	if not await press("ReviewBill"): return
	if not await press("PayBill"): return
	await wait_n()
	await view(main.get_node("UILayer/StationOffice"),"arcade_open")
	if not await press("Cabinet"): return
	await wait_n()
	var game := main.get_node_or_null("UILayer/OneCredit")
	if not ok(game!=null and gs.is_ui_locked(),"Open from receipt, lock held"):return
	var original := _state()
	await view(game,"arcade")
	ok(root.gui_get_focus_owner()==button(game,"StartRun"),"Initial focus")
	if not await press("StartRun",game):return
	if not await press("Strike",game):return
	ok(not game._portrait.is_processing(),"Reduced motion disables the swing")
	var draft: Dictionary = gs.arcade_draft.duplicate()
	if not await press("LeaveArcade",game):return
	ok(not gs.is_ui_locked() and gs.load_game() and gs.arcade_draft==draft,"Save & exit")
	game=await _journal()
	if not ok(game!=null and game._run.snapshot()==draft,"Exact tape from journal"):return
	if not await press("LeaveArcade",game):return
	gs.arcade_draft = r.snapshot()
	gs.reduced_motion=false
	var cabinet := main.find_child("Cabinets",true,false)
	if not ok(cabinet!=null,"Cabinets appear on the platform"):return
	cabinet.get_child(0).interact()
	await wait_n()
	game=main.get_node("UILayer/OneCredit")
	await view(game,"cabinet_fight")
	var shots := 0
	while not r.finished():
		var action := _key(r)
		var stage := r.wins
		if r.choosing():
			if stage==1:
				await view(game,"cabinet_chip")
				if not await press("LeaveArcade",game):return
				if not ok(gs.load_game(),"Load an upgrade"):return
				game=await _journal()
				if not ok(game and game._run.choosing(),"Unspent chip retained"):return
			elif stage==2:
				_device="tall"
				root.size=SIZES[_device]
				await view(game,"cabinet_chip")
			elif stage==4:
				_device="tablet"
				root.size=SIZES[_device]
				await view(game,"cabinet_chip")
		elif stage==shots:
			await view(game,"cabinet_round"+str(stage+1))
			shots+=1
		if not ok(game._run.snapshot()==r.snapshot(),"UI hand follows the trace"):return
		if not ok(r.act(action),"Valid input"):return
		var final_turn := r.finished()
		if final_turn: _dirty(true)
		var accepted := await press({"s":"Strike","x":"Surge","c":"Catch"}.get(action,"Upgrade_"+action),game)
		if final_turn: _dirty(false)
		if not accepted:return
		if not final_turn: audit(game,"hand "+r.tape)
	ok(gs.arcade_best==0 and not gs.owns_cosmetic(Run.JACKET) and not gs.arcade_draft.is_empty(),"Write failure retains completed tape without prize")
	await view(game,"arcade_pending")
	if not await press("RetrySave",game):return
	await view(game,"arcade_clear")
	ok(gs.arcade_best==r.score() and r.won() and gs.arcade_record==r.snapshot(),"Winning replay banked")
	if not await press("WearPrize",game):return
	ok(gs.is_wearing(Run.JACKET) and gs.owned_cosmetics.count(Run.JACKET)==1,"Jacket granted exactly once")
	if not await press("LeaveArcade",game):return
	ok(gs.load_game() and gs.owns_cosmetic(Run.JACKET) and gs.is_wearing(Run.JACKET),"Reload prize")
	_device="compact"
	root.size = SIZES[_device]
	main.open_projects(4)
	await wait_n()
	if not await press("Cabinet"):return
	game=main.get_node("UILayer/OneCredit")
	if not await press("RaceBest",game):return
	if not ok(game._run.deck==winning_deck,"Race same deck"):return
	while not game._run.finished():
		if game._run.choosing(): await view(game,"arcade_split")
		if not await press("Upgrade_a" if game._run.choosing() else "Strike",game):return
	await view(game,"arcade_loss")
	ok(not game._run.won() and gs.arcade_record==r.snapshot() and gs.arcade_best==r.score(),"Loss retains record")
	if not await press("RetryDeck",game):return
	ok(game._run.tape.is_empty() and game._run.deck==winning_deck,"Repeat the opening")
	for down in [true,false]:
		var event := InputEventKey.new()
		event.keycode=KEY_ESCAPE
		event.pressed=down
		root.push_input(event,true)
		await process_frame
	await wait_n()
	ok(not gs.is_ui_locked() and gs.arcade_draft.has("deck"),"Escape saves the run")
	ok(_state()==original,"Economy, loadout and campaign untouched")
	gs.new_game()
	ok(gs.arcade_best==0 and gs.arcade_draft.is_empty() and gs.arcade_record.is_empty() and not gs.owns_cosmetic(Run.JACKET),"New operator starts fresh")
	if failures==0:print("ARCADE PASSED")
