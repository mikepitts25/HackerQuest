extends "res://tests/bus_driver.gd"
## Follow the sign painter through four changes and go back to meet a
## person on the other route. Use real presses, movement and boarding.


func scenario() -> void:
	await late_game(false)
	main.open_bus(main.bus_stop.target)
	ok(not page(),"No cross-town conversation")
	if not await open_book(): return
	var t := Bus.time(gs)
	if snapshots: await snap("night_bus_now")
	if not await press("NextRun") or not await press("BusRiders"): return
	if not stage("riders") or not await press("Rider_oona"): return
	if not stage("rider"): return
	if snapshots: await snap("night_bus_oona")
	ok(Bus.time(gs)==t,"Clock holds during a preview")
	if not await press("MeetAt0") or not await walk_over(): return
	var before: Dictionary = gs.line_history.duplicate()
	for leg in 4:
		if not stage("meeting"): return
		var zone := R.place("oona",leg)
		var dest := R.place("oona",leg+1)
		if not ok(main.current_district_id==zone and main.bus_stop.riders[0].who=="oona","Meet Oona in "+zone): return
		if not ok(page().body.get_parent().scroll_vertical==0,"Start with both faces "+zone): return
		if snapshots and leg==0: await snap("night_bus_meet")
		if not await press("Reply%d"%(leg%2)) or not stage("meeting"): return
		if not ok(Bus.chosen(gs,zone,leg)==leg%2 and not button(page(),"Reply0"),"Keep one answer"): return
		if snapshots and leg==0: await snap("night_bus_reply")
		if not await press("Departures") or not stage("departures"): return
		if snapshots and leg==0: await snap("night_bus_board")
		if not await press("BusBack") or not stage("meeting"): return
		var words := Bus.lines(gs,R.key(zone,leg))
		for line: String in words:
			ok(page().body.find_children("*","Label",true,false).any(func(l: Label) -> bool: return l.text==line),"Follow-up for "+zone)
		if snapshots and leg==1: await snap("night_bus_again")
		if not await press("Departures"): return
		if not await aboard("oona",dest): return
		if not ok(not Bus.memory(gs,"oona",Bus.run(gs)).is_empty(),"Memory arrives with rider"): return
		if snapshots and leg==0: await snap("night_bus_land")
		if leg==3: break
		if leg==1:
			gs.reduced_motion = true
			gs.stats_changed.emit()
		if not await press("Wait"): return
	if not await press("OffTheBus"): return
	if not ok(not gs.is_ui_locked() and gs.load_game() and gs.bus.chats.size()==4 and gs.line_history==before,"Journal intact after four rides"): return
	await load_city()
	if not await open_book() or not await press("NextRun") or not await press("Stop_market"): return
	if not await walk_over() or not stage("meeting"): return
	ok(main.current_district_id=="market" and Bus.run(gs)==1 and main.bus_stop.riders[1].who=="luz","Other itinerary")
	if not await press("Schedule_luz"): return
	if not ok(Bus.memory(gs,"luz",1).line!=Bus.Scenes.oona_luz.offers[0][2],"Her own memory"): return
	if not await press("BusBack") or not await press("BusBack"): return
	ok(not gs.is_ui_locked() and not page(),"Back to street")
	# At home the operator can spend a while changing outfits or fixing
	# the platform. Keep the same people at the stop they just left.
	var saved: Dictionary = gs.bus.duplicate(true)
	for zone in ["home","corp_datacenter"]:
		main.go_to(zone,"start" if zone=="home" else "from_corp")
		await wait_n(24)
		if not ok(main.current_district_id==zone and not main.bus_stop and not gs.is_ui_locked() and gs.bus==saved,"Private stop holds the run in "+zone): return
	main.go_to("market",Bus.KEY)
	await wait_n(16)
	ok(Bus.time(gs)>float(saved.clock) and Bus.run(gs)==1 and main.bus_stop.riders[1].who=="luz","Street time resumes with Luz")
	if not failures: print("NIGHT BUS JOURNEY PASSED")
