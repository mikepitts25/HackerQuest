extends "res://tests/tide_play_test.gd"
## Walk the continuation from the journal to all three late neighborhoods.
## Exercise both counter choices, sleep, the shared shift and the second stove.
const Kitchen := Story.Kitchen


func scenario() -> void:
	nav = root.get_node("Navigation")
	for first: String in ["corp_row","drowned_quarter"]:
		gs.new_game()
		gs.line_started = true
		gs.last_district = "low_tide"
		gs.reputation = gs.max_reputation()
		gs.status_seen = gs.status_index()
		gs.defeated_crew_bosses.assign(GameData.RIOT_CREW_BY_DISTRICT.values())
		gs.tide = {"step":7,"route":"tape","ending":"private" if first=="corp_row" else "broadcast","partner":"paz","dials":[]}
		gs.tide.together = first=="corp_row"
		gs.reduced_motion = first=="drowned_quarter"
		if not ok(gs.save_game(),"Late case setup"): return
		await _load()
		await _dinner(first)
		if failures: return
	if failures==0: print("SECOND HELPINGS PASSED")


func _stop(who: String, shot: String) -> bool:
	await wait_n()
	var end := 1000
	while main.player.route.walking and end>0:
		end -= 1
		await physics_frame
	await wait_n(4)
	var block: Node3D = main.world_container.get_child(0)
	var contact := Journey.find(block,"tide_"+who)
	if not ok(contact and main.current_district_id==Kitchen.PEOPLE[who] and contact==main.player._current,"Walk up to "+who): return false
	var scene: Node3D = block.get_node("NightKitchen")
	var before: Transform3D = scene._moving.transform
	if who=="teo":
		var hull := scene._moving.get_child(0) as MeshInstance3D
		var bounds := hull.global_transform*hull.get_aabb()
		ok(bounds.position.x>22. and bounds.end.x<28.9 and bounds.end.z<12.,"Hull clears the pier and tunnel wall")
		if gs.tide.together:
			var friend: Node3D = block.get_node("Company")
			await wait_n(72)
			var projected := absf((friend.global_position-contact.global_position).dot(main.player.SCREEN_RIGHT))
			ok(friend.visible and friend._ally=="paz" and projected>1.12,"See both siblings on the pier")
			ok(not friend._behind_fixture(friend.global_position),"Paz stands clear of the Spine terminal")
	if shot!="": await snap(shot)
	else: await wait_n(4)
	ok(scene._moving.transform.is_equal_approx(before)==gs.reduced_motion,"Hardware follows reduced motion "+who)
	if not await press("ActionButton",hud): return false
	if not ok(_page() and nav.page()==_page() and gs._ui_locks==1,"Single page "+who): return false
	var reply := _page().find_child("CrewReply",true,false)
	return ok((reply!=null)==(gs.tide.together and Kitchen.progress(gs.tide)<3),"Local crew reply at "+who)


func _dinner(first: String) -> void:
	var all := first=="corp_row"
	if not await press("QuestsButton",hud): return
	if not await press("TideJournal",hud): return
	if not await press("SupperPin"): return
	ok(hud._task.key=="tide_teo","HUD points to the galley")
	if all: await snap("galley_journal")
	if not await press("SupperGo"): return
	if not await _stop("teo","galley_ferry" if all else ""): return
	if not await press("AboutTin"): return
	await snap("galley_teo" if all else "galley_other")
	if not await press("TakeTin"): return
	if not await press("NextBowl"): return
	if not await _stop("kettle","galley_kettle" if all else ""): return
	if not await press("MakeBowl"): return
	if not _has_focus("Add00"): return
	await _pad(JOY_BUTTON_DPAD_RIGHT)
	if not _has_focus("Add01"): return
	await _pad(JOY_BUTTON_A)
	ok(_page().find_child("Serve",true,false).disabled,"No partial servings")
	if not await press("Add12"): return
	if not await press("Add21"): return
	if not await press("Serve"): return
	if all: await snap("galley_wrong")
	ok(Kitchen.progress(gs.tide)==1 and _page().find_child("OrderNote",true,false).text.contains("broth"),"Wrong choice without losing progress")
	if not await press("OrderHint"): return
	if not await _plate([0,0,0],"galley_recipe" if all else ""): return
	if not await press("Serve"): return
	ok(gs.tide.kitchen.step==2 and gs.tide.kitchen.pinned,"Find the window crew")
	if not await press("NextBowl"): return
	if not await _stop("aya","galley_lift" if all else ""): return
	if not await press("ChooseBay"): return
	if not _has_focus("NotYet"): return
	await _key(KEY_ENTER)
	ok(gs.tide.kitchen.step==2,"Don't commit on double submit")
	if not await press("ChooseRow" if all else "ChooseBay"): return
	if not await press("ConfirmStove"): return
	if not ok(gs.tide.kitchen.first==first and gs.tide.kitchen.pinned,"Choose location"): return
	if not await press("NextBowl"): return
	if not all and not await _stop("teo","galley_pier_open"): return
	var kitchen: Node = main.world_container.get_child(0).get_node("NightKitchen")
	if not ok(kitchen._counter.visible and not kitchen._closed.visible,"Stove replaces crates"): return
	if not await press("TideBack"): return
	if not ok(gs.load_game() and gs.tide.kitchen.first==first,"Reload kitchen"): return
	await _load()
	for i in 3:
		if i>0:
			gs.sleep()
			main.go_to(first,"fast_travel")
			await wait_n(6)
		gs.energy = 3
		var cash: int = gs.cash
		main.follow(Kitchen.objective(gs,first))
		if not await _stop(Kitchen.PLACES[first],"galley_row_open" if i==0 and all else ""): return
		if not await press("MakeBowl"): return
		var dish := Kitchen.order(gs.tide)
		if not await _plate(dish[2],("galley_order_%d" % i) if all else ""): return
		if not await press("Serve"): return
		ok(gs.cash==cash+12 and gs.energy==5 and gs.tide.kitchen.served==i+1,"One meal and tip")
		if i==2 and all: await snap("galley_second")
		if not await press("SupperDone"): return
		ok(not gs.is_ui_locked() and not hud._task.key.begins_with("tide_"),"Release the guide after cooking")
	var other := "drowned_quarter" if all else "corp_row"
	main.go_to(other,"fast_travel")
	await wait_n()
	kitchen = main.world_container.get_child(0).get_node("NightKitchen")
	ok(kitchen._counter.visible and not kitchen._closed.visible,"Other stove opens on the third shift")
	main.open_tide("tide_"+Kitchen.PLACES[other])
	ok(button(main,"MakeBowl")==null and Kitchen.served(gs),"Other stove shares today's ticket")
	if not await press("TideBack"): return
	ok(gs.load_game() and gs.tide.kitchen.served==3 and gs.tide.partner=="paz","Both stoves survive reload")
	if all:
		gs.sleep()
		main.go_to(other,"fast_travel")
		main.follow(Kitchen.objective(gs,other))
		if not await _stop("teo",""): return
		var sibling := false
		for label: Label in _page().find_children("*","Label",true,false):
			if label.text.contains("teaspoon"): sibling = true
		ok(sibling,"Teo greets his sister on the return visit")
		if not await press("TideBack"): return


func _plate(dish: Array, shot: String) -> bool:
	for i in 3:
		if not await press("Add%d%d" % [i,dish[i]]): return false
	if shot!="": await snap(shot)
	return ok(button(_page(),"Serve")!=null,"Order ready")
