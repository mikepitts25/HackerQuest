extends "res://tests/bus_driver.gd"
## Play all ten crew stories through the actual journal and street doors.
## The two votes are also exercised independently by bus_seats_test.


func scenario() -> void:
	await late_game(false)
	var before: Dictionary = gs.line_history.duplicate(true)
	var i := 0
	for who: String in Seats.JOBS:
		print("TRIP ",who)
		if i==1:
			gs.reduced_motion = true
			gs.stats_changed.emit()
		if not await _trip(who,i): return
		i += 1
		if i==3 or i==10:
			if not await press("Vote") or not stage("vote"): return
			if i==3:
				if snapshots: await snap("night_bus_vote")
				if not await press("Mandate1"): return
			if snapshots: await snap("night_bus_ten" if i==10 else "night_bus_bells")
			if not await press("Express") or not stage("express"): return
			var n := Bus.run(gs)
			if not await press("NextExpress"): return
			if snapshots and i==3: await snap("night_bus_express")
			if not await press("Direct_market") or not await _land("market"): return
			if not ok(Bus.run(gs)==(n+2)%4,"Chosen express run"): return
			if not await press("OffTheBus"): return
		else:
			if not await press("StepOff"): return
		if not ok(not gs.is_ui_locked() and not page(),"Back on street for "+who): return
		if snapshots and i in [3,10]: await snap("night_bus_roof%d"%i)
	if not ok(gs.load_game() and gs.line_history==before and Seats.done(gs.bus)==10,"Passenger choices survive every crew trip"): return
	await load_city()
	if not await open_book() or not await press("BusCrew") or not await press("Trip_alma"): return
	if not ok(not button(page(),"FinishPass0") and button(page(),"StepOff")!=null,"Keepsake on its own page"): return
	if not await press("StepOff"): return
	if not failures: print("NIGHT BUS CREW PASSED")


func _land(zone: String) -> bool:
	for i in 210:
		if page() and page().page=="arrived": break
		await process_frame
	await wait_n()
	return stage("arrived") and ok(main.current_district_id==zone and main.player.in_reach(main.bus_stop.target),"Land at "+zone)


func _trip(who: String, index: int) -> bool:
	if not await open_book() or not await press("BusCrew") or not stage("crew"): return false
	if snapshots and index==0: await snap("night_bus_crew")
	if not await press("Trip_"+who) or not stage("trip"): return false
	if snapshots and index==1: await snap("night_bus_call")
	if not await press("JoinTrip"): return false
	if button(page(),"MeetTrip"):
		if not await press("MeetTrip"): return false
		if not page() and not await walk_over(): return false
		if page() and page().page=="meeting":
			if not await press("Local_"+who): return false
	if not stage("trip"): return false
	if not ok(Film.active(gs)==who and main.current_district_id==Seats.origin(who).zone and page().at_stop(),"At departure together with "+who): return false
	if snapshots and index in [0,5,8]: await snap("night_bus_case_"+who)
	var record: String = audio.current_track()
	if not await press("StartPass") or not stage("work"): return false
	if not ok(audio.current_track()=="night_bus" and audio._music.stream.loop and audio._music.stream.bpm==126 and audio._music.stream.beat_count==160,"Ticket music"): return false
	if index==0:
		if snapshots: await snap("night_bus_strip")
		if not await press("PunchHint"): return false
		if snapshots: await snap("night_bus_hint")
		var dir := Punch.hint(who,Punch.start(who))
		if not await press("Punch%d"%dir) or not await press("PunchUndo") or not await press("Punch%d"%dir): return false
		if not await press("BusBack") or not stage("plan"): return false
		if not ok(audio.current_track()==record and Seats.moves(gs.bus,who)==Punch.ARROWS[dir],"Pause the ticket, keep the move and restore district score"): return false
		if not await press("ContinuePass") or not await press("PunchReset"): return false
	if snapshots and index in [3,4,7,9]: await snap("night_bus_punch_"+who)
	for n in 14:
		if Seats.stage(gs.bus,who)==Seats.BOARD: break
		var path := Seats.moves(gs.bus,who)
		var dir := Punch.hint(who,Punch.replay(who,path))
		if not await press("Punch%d"%dir): return false
	if not stage("trip") or not ok(Seats.stage(gs.bus,who)==Seats.BOARD,"Stamp with "+who): return false
	if snapshots and index==5: await snap("night_bus_pass")
	var dest := Seats.arrival(who)
	if not await press("RideTogether") or not await _land(dest.zone): return false
	if not ok(Film.active(gs)==who and Seats.stage(gs.bus,who)==Seats.ARRIVE and Bus.run(gs)==dest.run,"Together at "+dest.zone): return false
	if snapshots and index==0: await snap("night_bus_pair")
	if not await press("Local_"+who) or not stage("trip"): return false
	if snapshots and index in [0,8]: await snap("night_bus_choose_"+who)
	if not await press("FinishPass%d"%(index%2)): return false
	if not ok(Seats.done(gs.bus)==index+1 and Seats.mark(gs.bus,who)==index%2,"Decision by "+who): return false
	if snapshots and index in [0,5,8,9]: await snap("night_bus_keepsake_"+who)
	return true
