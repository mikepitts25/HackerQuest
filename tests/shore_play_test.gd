extends "res://tests/route_driver.gd"
## Walk every letter using the journal, HUD, physical door and real buttons.
## A route can bring the player into reach. It cannot pick up a letter itself.
const Mail := preload("res://scripts/nightline/shore/mail.gd")
const Rounds := preload("res://scripts/nightline/shore/rounds.gd")
const Journey := preload("res://scripts/nightline/journey.gd")
const Book := Mail.Book
const Solver := preload("res://tests/shore_solver.gd")
const ORDER := ["plaza","market","underpass","corp_datacenter","corp_row","darknet","drowned_quarter","home"]
var nav: Node


func scenario() -> void:
	nav = root.get_node("Navigation")
	gs.line_started = true
	gs.last_district = "plaza"
	gs.reputation = gs.max_reputation()
	gs.defeated_crew_bosses.assign(GameData.RIOT_CREW_BY_DISTRICT.values())
	gs.tide = {"step":7,"route":"pumps","ending":"broadcast","partner":"paz","together":true,"dials":[]}
	gs.street_seed = 182
	gs.reduced_motion = true
	gs.music_vol = 0.
	gs.voice_vol = 0.
	for i in Book.STOPS.size(): gs.line_history[Book.STOPS[i]] = "$" if i%2 else "V"
	var history: Dictionary = gs.line_history.duplicate()
	if not ok(gs.save_game(),"Prior progress saved"): return
	await _load()
	main.open_mail("post_min")
	ok(not _page(),"A remote name cannot start a conversation")
	for z: String in ORDER:
		print("PLAY ",z)
		await _play(z,ORDER.find(z)%2)
		if failures: return
	if not ok(gs.load_game() and gs.line_history==history,"Train manifest intact on reload"): return
	ok(Mail.posted(gs.shore)==6 and Mail.step(gs.shore,"home")==4 and Mail.step(gs.shore,"corp_datacenter")==4,"Eight sent letters")
	ok(not gs.shore.has("track") and not hud._task.key.begins_with("post_"),"Guide returned to original story")
	ok(gs.tide.partner=="paz" and not gs.tide.together and gs.shore.friend=="drowned_quarter","Walking with Alma and listening to Paz")
	ok(gs._ui_locks==0 and nav.page()!=null,"Street restored after all deliveries")
	if not failures: print("RETURN MAIL ROUTE PASSED")


func _load() -> void:
	change_scene_to_file("res://scenes/iso/iso_main.tscn")
	await scene_changed
	main = current_scene
	hud = main.hud
	await wait_n(9)


func _page() -> Control:
	return main.get_node_or_null("UILayer/PostOffice")


func _arrive(key: String) -> bool:
	await wait_n(6)
	var guard := 1240
	while main.player.route.walking and guard>0:
		guard -= 1
		await physics_frame
	await wait_n()
	var dest := Journey.find(main.world_container.get_child(0),key)
	if not ok(not gs.is_ui_locked() and dest and dest==main.player._current,"Arrive at "+key+" in "+main.current_district_id+" near "+str(main.player.global_position)): return false
	if not await press("ActionButton",hud): return false
	if key=="passage_corp_datacenter":
		await wait_n(10)
		return ok(not _page() and main.current_district_id=="corp_datacenter" and gs.last_district=="corp_row","Actual Axiom doorway")
	return ok(_page() and nav.page()==_page() and gs._ui_locks==1,"Single modal at "+key)


func _choose_address(zone: String) -> bool:
	if not await press("QuestsButton",hud) or not await press("MailJournal",hud): return false
	if not ok(_page() and nav.page()==_page() and gs._ui_locks==1,"Return Mail in Quests"): return false
	if not await press("Letter_"+zone): return false
	var stop := Book.stop(zone)
	if zone!="home":
		var replay := _page().find_child("Radio_"+Journey.Line.TAPES[Book.STOPS.find(stop)],true,false)
		ok(bool(replay!=null)==(gs.line_history[stop]=="V"),"Playback only for an original saved voice")
	if not await press("TrackMail"): return false
	var task := Mail.objective(gs,zone,main.current_district_id)
	if not ok(gs.shore.track==zone and hud._task.key==task.key,"Track "+zone): return false
	if not await press("TrackMail"): return false
	ok(not gs.shore.has("track"),"Pause tracking")
	if not await press("TrackMail") or not await press("VisitAddress"): return false
	if zone=="corp_datacenter":
		if not await _arrive("passage_corp_datacenter"): return false
		if not ok(hud._task.key=="post_moss","Inside the datacenter"): return false
		if not await press("FollowRoute",hud): return false
	return await _arrive("post_"+Book.host(zone))


func _play(zone: String, lead: int) -> void:
	if not await _choose_address(zone): return
	if not ok(main.current_district_id==zone and Mail.step(gs.shore,zone)==0,"Visit before accepting"): return
	if not await press("AskMore") or not await press("ResumeStory"): return
	if not await press("AcceptLetter"): return
	if not ok(Mail.step(gs.shore,zone)==1 and hud._task.key==Mail.objective(gs,zone,zone).key,"First handoff"): return
	if not await press("ToWitness"): return
	if zone!="home" and not await _arrive("post_"+Book.guest(zone)): return
	if not await press("StreetStory"): return
	var energy: int = gs.energy
	if not await press("Answer%d"%lead): return
	if not ok(Rounds.picked(gs,zone)==lead and not button(_page(),"Answer0"),"A side conversation can only pay once"): return
	ok(gs.energy>=energy-lead and Mail.step(gs.shore,zone)==1,"Helping leaves the case intact")
	if not await press("ToStory") or not await press("Lead%d"%lead): return
	if not ok(Mail.step(gs.shore,zone)==2 and gs.shore[zone].lead==lead,"Lead accepted"): return
	if zone!="home":
		if not await press("ToKeeper") or not await _arrive("post_"+Book.host(zone)): return
	if not await press("Operate"): return
	if not await press("ReadClue") or not await press("ResetDraft"): return
	var plan := Solver.actions(zone,lead,gs.shore[zone].draft)
	if not ok(not plan.is_empty() and not button(_page(),"ReadFinding"),"No early handoff"): return
	if zone=="market":
		if not await press("Adjust%d"%plan.pop_front()): return
		var copy: Array = gs.shore[zone].draft.duplicate()
		if not await press("MailBack") or not await press("MailBack"): return
		await wait_n()
		if not ok(gs.load_game() and gs.shore[zone].draft==copy and not copy.is_empty(),"Reopen saved slides"): return
		await _load()
		if not await press("FollowRoute",hud) or not await _arrive("post_min"): return
		if not await press("Operate"): return
	for move in plan:
		if not await press("Adjust%d"%move): return
	if not await press("ReadFinding"): return
	if not ok(Mail.step(gs.shore,zone)==3,"Read the finding"): return
	if not await press("ReadChoices") or not await press("Reply%d"%lead) or not await press("NotYet"): return
	if not ok(Mail.step(gs.shore,zone)==3,"Preview backs out without writing"): return
	var cash: int = gs.cash
	if not await press("Reply%d"%(1-lead)) or not await press("SendLetter"): return
	if not ok(gs.cash==cash+Book.fee(zone) and Mail.ending(gs.shore,zone)==1-lead,"One payment with chosen outcome"): return
	var street: Node = main.world_container.get_child(0).get_node("ReturnMail")
	ok(street.landmark.side==1-lead,"Live landmark changed")
	if zone!="home":
		if not await press("JoinCrew"): return
		ok(gs.shore.friend==zone and gs.tide.partner=="paz","Crew change keeps radio")
	if not await press("MailBack") or not await press("Practice2"): return
	for move in Solver.actions(zone,2,Mail.Hands.fresh(zone,2)):
		if not await press("Adjust%d"%move): return
	if not await press("ReadFinding") or not await press("MailBack"): return
	ok(not gs.is_ui_locked() and gs.cash==cash+Book.fee(zone) and Mail.ending(gs.shore,zone)==1-lead,"No practice payout or overwrite")
