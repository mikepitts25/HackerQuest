extends "res://tests/portrait_test.gd"
## Follow live Visit buttons, talk to each supplier, spend at the bench,
## and reload the resulting save. Use an isolated profile, as in route_driver.
const DATA := preload("res://scripts/game_data.gd")
const PLAN := preload("res://scripts/nightline/journey.gd")


func scenario() -> void:
	gs.line_started = true
	gs.last_district = "home"
	gs.has_computer = true
	gs.quest_index = 2
	gs.cash = 30000
	ok(not gs.collect_rail_part("drowned_quarter") and gs.rail_parts.is_empty(),"No parts from locked areas")
	ok(not gs.buy_apartment("studio_loft"),"Rank requirement")
	gs.reputation = 86
	gs.status_seen = gs.status_index()
	gs.defeated_crew_bosses.assign(DATA.RIOT_CREW_BY_DISTRICT.values())
	ok(not gs.buy_apartment("safehouse"),"No skipping a repair")
	gs.cash = 0
	ok(not gs.buy_apartment("studio_loft"),"No credit")
	gs.cash = 30000
	change_scene_to_file("res://scenes/iso/iso_main.tscn")
	await scene_changed
	await wait_n(24)
	main = current_scene
	hud = main.hud
	var before: int = gs.cash
	var cap: int = gs.max_energy
	var staged: String = gs.SAVE_PATH+".new"
	if not ok(DirAccess.make_dir_absolute(staged)==OK,"Block staged write"):return
	ok(not gs.clean_platform() and not gs.platform_clean,"Failed clean rolls back")
	ok(not gs.collect_rail_part("plaza") and gs.rail_parts.is_empty(),"Failed salvage rolls back")
	ok(not gs.buy_apartment("studio_loft") and gs.platform_stage()==0,"Failed repair rolls back")
	ok(not gs.buy_furniture("smart_bed") and not gs.owns_furniture("smart_bed"),"Failed fitting rolls back")
	ok(before==gs.cash and cap==gs.max_energy,"Failed writes cost no cash or energy")
	if not ok(DirAccess.remove_absolute(staged)==OK,"Restore staging"): return
	for device: String in SIZES:
		root.size = SIZES[device]
		_device = device
		await wait_n()
		main.open_apartments()
		await view(hud._apt_modal.root,"repairs")
		if device=="tall": await check_insets(hud._apt_modal,"workshop")
		hud._close_modal(hud._apt_modal)
		main.open_furnish()
		await view(hud._furnish_modal.root,"fittings")
		if device=="tall": await check_insets(hud._furnish_modal,"fittings")
		hud._close_modal(hud._furnish_modal)
	root.size = Vector2i(720,1280)
	await wait_n()
	# Save errors from the blocked write have faded by the time the
	# operator chooses a new transaction. A successful sweep stands alone.
	hud._feed_age = 5.
	await wait_n()
	ok(not hud._chat_feed.visible,"Old save failure faded")
	main.open_apartments()
	await wait_n()
	if not await press("Sweep"): return
	ok(hud._chat_feed.visible and hud._chat_rows.get_child_count()==1 and
			hud._chat_rows.get_child(0).text.contains("Junk cleared"),"Sweep never revives a stale save error")
	ok(gs.platform_clean and gs.cash==before and not gs.clean_platform(),"Sweep is free and unique")
	ok(audio._music_track=="third_rail" and audio._room_name=="seep","Sweeping leaves the leaks")
	for i in 3:
		var stage: String = DATA.PLATFORM_STAGES[i+1]
		var cooldown: int = gs.heat_cooldown_per_day()
		if i==2:
			gs.reputation = 60
			main.open_apartments()
			await wait_n()
			var trip: Button = hud._apt_modal.root.find_child("Visit_drowned_quarter",true,false)
			ok(trip and trip.disabled and trip.text=="85 REP","Sula's district displays the later unlock")
			ok(button(hud,"Repair")!=null,"Garden can be completed without Sula")
			await snap("seed_jar")
			hud._close_modal(hud._apt_modal)
			gs.reputation = 86
		for step in 2:
			var zone: String = Line.ORDER[i*2+step]
			main._travels_since_combat = -40
			main.go_to("home","start")
			await wait_n()
			main.open_apartments()
			await wait_n()
			if not await press("Visit_"+zone): return
			await wait_n(6)
			if not ok(main.current_district_id==zone,"Travel for "+zone): return
			await settle()
			var vendor := PLAN.find(main.world_container.get_child(0),"salvage_"+zone)
			if not ok(vendor!=null and main.player._current==vendor,"Arrived at "+zone+" counter"):return
			ok(main.world_container.get_child(0).get_node("Neighbors/Storefront").visible,"Visible shop while speaking to "+zone)
			await snap("shop_"+zone)
			if not await press("ActionButton"): return
			await wait_n(6)
			if not ok(hud._speaker_image.visible and hud._dialog_cancel_btn.visible,"Offer with a portrait"): return
			if i==0 and step==0:
				await snap("offer")
				if not await press("Later"): return
				ok(not gs.rail_parts.has(zone) and not gs.is_ui_locked(),"Decline leaves offer intact")
				if not await press("ActionButton"): return
			if not await press("Send home"): return
			ok(gs.rail_parts.has(zone) and not gs.collect_rail_part(zone),"One part from "+zone)
			var savings: int = [350,900,2700][i]*(step+1)
			ok(gs.platform_quote(stage).price==DATA.APARTMENTS[stage].price-savings,"Price after "+zone)
		main.go_to("home","start")
		await wait_n()
		main.open_apartments()
		await wait_n()
		if i==0: await snap("bill")
		var pos: Vector3 = main.player.global_position
		var cash: int = gs.cash
		if not await press("Repair"): return
		await wait_n()
		ok(gs.platform_stage()==i+1,"Complete stage "+stage)
		ok(cash-gs.cash==[200,1200,3600][i],"Paid agreed quote")
		ok(gs.max_energy==cap+DATA.APARTMENTS[stage].max_energy,"Correct energy delta")
		ok(gs.heat_cooldown_per_day()==cooldown+2,"Extra overnight cooling")
		gs.shift_worked = true
		ok(gs.overnight().income==DATA.APARTMENTS[stage].income,"Income for a productive shift")
		ok(main.player.global_position.is_equal_approx(pos) and not gs.is_ui_locked(),"Refit in place")
		ok(audio._room_name=="rectifier" and audio._music_track==("orchid" if i>=1 else "third_rail"),"Power replaces leaks")
		await snap("platform_"+str(i+1))
		ok(not gs.buy_apartment(stage) and gs.cash==cash-[200,1200,3600][i],"No double payment for "+stage)
	main.open_furnish()
	await wait_n()
	await snap("fittings")
	if not await press("Install_smart_bed"):return
	ok(gs.max_energy==cap+8 and gs.owns_furniture("smart_bed"),"Sleeper bunk stacks with station")
	ok(not gs.buy_apartment("studio_loft"),"No downgrade")
	ok(gs.load_game() and gs.platform_stage()==3 and gs.platform_clean and gs.rail_parts.size()==6,
			"Restored garden and parts survived reload")
	ok(gs.owns_furniture("smart_bed") and gs.max_energy==cap+8,"Fitting survives reload")
	if failures==0:print("PLATFORM REPAIRS PASSED")


func check_insets(sheet: Dictionary, key: String) -> void:
	# Exercise the real wrapping, margin and scroll code with a simulated
	# top cutout and home indicator. No display overrides or device files.
	var screen := root.get_visible_rect()
	var safe := screen.grow_individual(-12.,-121.,-12.,-73.)
	for label: Label in sheet.rows.find_children("*","Label",true,false):
		if label.autowrap_mode!=TextServer.AUTOWRAP_OFF and label.text.length()>22:
			label.text += " "+label.text.left(ceili(label.text.length()*.38))
	await wait_n()
	hud._size_modal(sheet,screen.size,Vector2(121.,73.))
	await wait_n()
	ok(safe.encloses(sheet.inner.get_global_rect()),"Safe margins on %s   %s within %s" % [key,sheet.inner.get_global_rect(),safe])
	audit(sheet.root,"expanded "+key)
	sheet.scroll.scroll_vertical = int(sheet.scroll.get_v_scroll_bar().max_value)
	await wait_n()
	audit(sheet.root,"end of expanded "+key)
	ok(sheet.scroll.get_global_rect().end.y>=sheet.rows.get_global_rect().end.y-2.,"Reach last row in "+key)


func settle() -> void:
	for i in 1500:
		if not main.player.route.walking:break
		await physics_frame
	await wait_n()
