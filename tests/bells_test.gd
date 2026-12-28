extends "res://tests/route_driver.gd"
## An old character, a different pet, a newly answered line and six real
## searches. The city fixture has the crew gone to isolate street navigation.
const Line := preload("res://scripts/nightline/line.gd")
const Journey := preload("res://scripts/nightline/journey.gd")

func scenario() -> void:
	ok(not gs.recover_bell("plaza") and not gs.buy_cosmetic("hat_conductor"),"Bells and cap cannot be bought or collected early")
	gs.line_started = true
	gs.reputation = 124
	gs.status_seen = gs.status_index()
	gs.last_district = "plaza"
	gs.owned_pets.append("dog")
	gs.active_pet = "dog"
	gs.equipped.outfit = "raincoat"
	for id: String in GameData.RIOT_CREW_BY_DISTRICT.values():
		gs.defeated_crew_bosses.append(id)
	change_scene_to_file("res://scenes/iso/iso_main.tscn")
	await scene_changed
	main = current_scene
	hud = main.hud
	await wait_n()
	var hunt: Node = main.trail
	ok(not is_instance_valid(hunt._area),"Mail waits until a signal has been sent")
	gs.line_history.plaza = "V"
	gs.stats_changed.emit()
	await wait_n()
	ok(is_instance_valid(hunt._area),"Plaza letter appeared without travel")
	if not await press("QuestsButton"):return
	if not await press("BellSearch"):return
	await snap("bells_one")
	if not await press("Bell_plaza"):return
	ok(hunt.tracking() and not gs.is_ui_locked(),"Tracking in the starting district")
	await snap("bell_compass")
	if not await press("QuestsButton"):return
	if not await press("Pause search"):return
	ok(not hunt.tracking() and hud._task.key != "bell","Resumed main quest")
	if not await press("Back to city"):return
	# Mix both histories, including all six letters. Visiting a bell has no
	# effect on the original choices, money, or the successful end flag.
	var original: int = gs.cash
	for i in 6: gs.line_history[Line.ORDER[i]] = "V" if i%2==0 else "$"
	var choices: Dictionary = gs.line_history.duplicate(true)
	gs.game_beaten = true
	gs.r10t_finale_won = true
	gs.cafe_riot_beaten = true
	gs.line_ending_seen = true
	gs.stats_changed.emit()
	gs.quest_changed.emit()
	await wait_n()
	for i in 6:
		var zone: String = Line.ORDER[i]
		if not ok(hud._task.key == "bells","After hours objective "+zone+" got "+str(hud._task)):return
		if not await press("FollowRoute"):return
		await wait_n()
		if i==0:await snap("bells_open")
		if not await press("Bell_"+zone):return
		await wait_n()
		if not ok(hunt.tracking() and main.current_district_id == zone and hud._task.key=="bell","Active hunt at "+zone):return
		ok(not main.player.route.walking,"Listening is not auto-walking")
		if i==1:
			gs.reduced_motion = true
			gs.sfx_vol = 0.
			gs.stats_changed.emit()
			await snap("bell_quiet")
		var item := Journey.find(main.world_container.get_child(0),"bell")
		if not ok(item != null and item == hunt._area,"A visible bell in "+zone):return
		var runner: Node = main.player
		if not ok(runner.walk_to(item),"Route to bell in "+zone):return
		for j in 1450:
			if not runner.route.walking or gs.is_ui_locked():break
			await physics_frame
		await wait_n(4)
		if not ok(hunt.reached() and hud._guide.text == "Pick up","Reachable bell in "+zone+" at "+str(runner.global_position)):return
		if i in [0,2,4,5]:await snap("bell_site_"+zone)
		if not await press("FollowRoute"):return
		await wait_n()
		var album := main.get_node_or_null("UILayer/BellBook")
		if not ok(is_instance_valid(album) and gs.night_bells.size()==i+1 and not hunt.tracking(),"Read letter "+zone):return
		ok(not gs.recover_bell(zone) and not hunt._area,"No replay grant for "+zone)
		if i<2: ok(not gs.owns_pet("cat"),"Null not yet unlocked")
		if i==2:
			ok(gs.owns_pet("cat") and gs.active_pet=="dog","Null available without displacing Byte")
			await snap("bell_cat")
			if not await press("Wear_cat",album):return
			await wait_n()
			ok(gs.active_pet=="cat" and gs.pet_stat("stealth")==1 and runner._pet._cat != null,"Real companion and stealth bonus")
			gs.reduced_motion = false
			gs.sfx_vol = .9
			gs.stats_changed.emit()
		if i==5:
			ok(gs.owns_cosmetic("hat_conductor") and not gs.is_wearing("hat_conductor"),"Unlocked, no automatic outfit change")
			await snap("bell_final")
			if not await press("Wear_hat_conductor",album):return
			if not await press("See all bells",album):return
			await snap("bell_complete")
			if not await press("Bell_market",album):return
			ok(gs.night_bells.size()==6,"Can re-read without a second reward")
		if not await press("Back to the street",album):return
		await wait_n()
		ok(not gs.is_ui_locked(),"Bell album releases input")
		ok(hud._interact_label.text != "Pick up bell", "Postbox prompt clears after collection")
	await snap("conductor")
	ok(gs.line_history==choices and gs.cash==original and gs.game_beaten,"Side story keeps every fare and voice")
	ok(hud._task.key == "projects","The last optional objective is available")
	if not await press("QuestsButton"):return
	if not await press("Replay the last train"):return
	await wait_n()
	ok(main.has_node("UILayer/LastTrain"),"The final broadcast stays available")
	if not await press("Doors"):return
	if button(main,"Doors") and not await press("Doors"):return
	await wait_n(44)
	if not await press("Keep exploring"):return
	ok(gs.line_history==choices and not gs.is_ui_locked(),"Replaying leaves the city intact")
	gs.new_game(false)
	ok(gs.night_bells.is_empty(),"New operator has a clean album")
	gs.load_game()
	ok(gs.active_pet=="cat" and gs.night_bells.size()==6 and gs.is_wearing("hat_conductor") and gs.line_history==choices,"Album, companion and costume persist")
	gs.night_bells = {}
	gs.active_pet = "dog"
	for k in ["plaza","darknet","market"]:gs.recover_bell(k)
	ok(gs.owned_pets.count("cat")==1 and gs.active_pet=="dog","Existing owners keep a single Null without forced activation")
	if failures == 0: print("BELL TRAIL PASSED")
