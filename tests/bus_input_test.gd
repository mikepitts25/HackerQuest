extends "res://tests/navigation_test.gd"
## Keyboard and joypad through real street, journal, locked travel, a
## permanent choice, two linked punches and boarding while input is held.
const Bus := preload("res://scripts/nightline/bus/service.gd")
const Seats := Bus.Seats


func scenario() -> void:
	nav = root.get_node("Navigation")
	gs.line_started = true
	gs.last_district = "plaza"
	gs.reduced_motion = true
	gs.voice_vol = .76
	audio.apply_volumes()
	change_scene_to_file("res://scenes/iso/iso_main.tscn")
	await scene_changed
	main = current_scene
	hud = main.hud
	await wait_n(10)
	await _journal()
	if failures: return
	await _stop()
	if failures: return
	await _duet()
	if not failures: print("NIGHT BUS INPUT PASSED")


func _page() -> Control:
	return main.get_node_or_null("UILayer/Timetable")


func _focus(id: String) -> bool:
	return ok(_page() and nav.page()==_page() and gs._ui_locks==1 and owner() and owner()==button(_page(),id) and owner().has_focus(true),
			"Only night bus, focus "+id+" got "+str(owner()))


func _seek(id: String) -> bool:
	var scope: Control = nav.page()
	var item := button(scope,id)
	if not ok(item!=null,"Reachable action "+id): return false
	var seen := {}
	while owner()!=item:
		if seen.has(owner()) or not in_page(scope,"Stay on "+str(scope.name)+" looking for "+id): return ok(false,"Cannot cycle to "+id)
		seen[owner()] = true
		await key(KEY_TAB)
	return ok(owner().has_focus(true),"Visible focus on "+id)


func _journal() -> void:
	await key(KEY_TAB)
	if not await _seek("QuestsButton"): return
	await joy(JOY_BUTTON_A)
	if not await _seek("BusJournal"): return
	await key(KEY_ENTER)
	if not _focus("BusStops"): return
	var t := Bus.time(gs)
	var base: Vector3 = main.player.global_position
	await joy(JOY_BUTTON_DPAD_RIGHT)
	if not _focus("BusRiders"): return
	await joy(JOY_BUTTON_A)
	if not _focus("BusRiders"): return
	await joy(JOY_BUTTON_RIGHT_SHOULDER)
	if not _focus("BusCrew"): return
	await joy(JOY_BUTTON_A)
	if not _focus("BusCrew") or not await _seek("Trip_bea"): return
	await key(KEY_ENTER)
	if not _focus("Recruit"): return
	await key(KEY_ESCAPE)
	if not _focus("Trip_bea"): return
	if not await _seek("Weather"): return
	await key(KEY_ENTER)
	if not _focus("SeeRiders"): return
	await joy(JOY_BUTTON_A)
	if not _focus("BusRiders") or not await _seek("Rider_oona"): return
	await joy(JOY_BUTTON_A)
	if not _focus("MeetAt0") or not await _seek("Radio_shelter_oona"): return
	await key(KEY_ENTER)
	if not ok(audio.on_air=="shelter_oona","Audible on demand"): return
	await joy(JOY_BUTTON_B)
	if not _focus("Rider_oona") or not ok(audio.on_air=="","End the call on cancel"): return
	if not await _seek("BusStops"): return
	await joy(JOY_BUTTON_A)
	if not _focus("BusStops"): return
	await key(KEY_TAB,true)
	if not _focus("BusBack"): return
	await joy(JOY_BUTTON_LEFT_SHOULDER)
	if not _focus("Stop_drowned_quarter"): return
	if not await _seek("Stop_darknet"): return
	await joy(JOY_BUTTON_A)
	if not _focus("Stop_darknet"): return
	var reason := Bus.gate(gs,"plaza","darknet")
	ok(reason!="" and _page().report.visible and _page().report.text==reason,"Explain the gate")
	ok(Bus.time(gs)==t and main.current_district_id=="plaza" and main.player.global_position.distance_to(base)<.05,"No travel or motion under the page")
	await joy(JOY_BUTTON_B)
	ok(not _page() and gs._ui_locks==0 and owner()==button(hud,"QuestsButton"),"Return focus to the street")
	await key(KEY_ESCAPE)
	ok(not nav.browsing,"Release the street controls")


func _stop() -> void:
	gs.reputation = gs.max_reputation()
	gs.defeated_crew_bosses.assign(GameData.RIOT_CREW_BY_DISTRICT.values())
	gs.status_seen = gs.status_index()
	gs.bus.clock = Bus.MEET
	main.go_to("plaza",Bus.KEY)
	await wait_n(12)
	main.open_bus(main.bus_stop.target)
	await wait_n()
	if not _focus("Reply0"): return
	await joy(JOY_BUTTON_DPAD_DOWN)
	if not _focus("Reply1"): return
	await joy(JOY_BUTTON_A)
	if not _focus("Departures"): return
	var t := Bus.time(gs)
	await key(KEY_ENTER)
	if not _focus("Board_oona"): return
	await key(KEY_ESCAPE)
	if not _focus("Departures"): return
	ok(Bus.time(gs)==t and Bus.chosen(gs,"plaza",0)==1,"No duplicate decision")
	await key(KEY_ENTER)
	gs.reduced_motion = false
	gs.stats_changed.emit()
	await joy(JOY_BUTTON_A)
	ok(main.get_node_or_null("UILayer/NightRide")!=null and not _page() and gs._ui_locks==1,"Board safely")
	await key(KEY_ESCAPE)
	await joy(JOY_BUTTON_A)
	await tap(button(hud,"QuestsButton").get_global_rect().get_center())
	await key(KEY_TAB)
	await joy(JOY_BUTTON_A)
	ok(nav.page()==main.get_node_or_null("UILayer/NightRide") and not owner() and gs._ui_locks==1,"No HUD input underneath a moving bus")
	for i in 205:
		if _page(): break
		await process_frame
	await wait_n()
	if not _focus("OffTheBus"): return
	if not ok(main.current_district_id=="low_tide" and not main.player.crossing,"Keys cannot interrupt a crossing"): return
	await joy(JOY_BUTTON_B)
	ok(not _page() and not gs.is_ui_locked(),"Leave the bus")


func _duet() -> void:
	gs.reduced_motion = true
	gs.line_history.plaza="V"
	gs.shore.plaza={"step":4,"lead":0,"end":0}
	if not ok(Bus.Film.bring(gs,"bea"),"Bring Bea"): return
	gs.bus.clock = Bus.MEET
	gs.stats_changed.emit()
	await wait_n(4)
	main.open_bus(main.bus_stop.target)
	await wait_n()
	if not _focus("Local_bea"): return
	await key(KEY_ENTER)
	if not _focus("StartPass"): return
	var score: String = audio.current_track()
	await joy(JOY_BUTTON_A)
	if not ok(owner() and owner().has_meta("aim") and audio.current_track()=="night_bus","Focus a legal punch"): return
	var first := owner()
	await joy(JOY_BUTTON_DPAD_RIGHT)
	if not ok(owner() and owner().has_meta("aim") and not owner().disabled and owner()!=first,"Move between legal punches"): return
	await key(KEY_ENTER)
	if not ok(Seats.moves(gs.bus,"bea").length()==1,"A single punch"): return
	if not await _seek("PunchUndo"): return
	await joy(JOY_BUTTON_A)
	if not ok(Seats.moves(gs.bus,"bea")=="" and owner() and owner().has_meta("aim"),"Leave the disabled undo control"): return
	if not await _seek("PunchHint"): return
	await joy(JOY_BUTTON_A)
	if not _focus("PunchHint"): return
	await snap("night_bus_focus")
	await joy(JOY_BUTTON_B)
	if not _focus("ContinuePass"): return
	await joy(JOY_BUTTON_B)
	if not _focus("Local_bea"): return
	await key(KEY_ESCAPE)
	ok(not gs.is_ui_locked() and audio.current_track()==score and not _page(),"Return to the club score")
