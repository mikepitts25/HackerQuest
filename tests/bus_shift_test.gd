extends "res://tests/bus_driver.gd"
## Walk from the rider's timetable to all four work sites. The clock
## must hold while walking, even if the actor is on another street.
var seen := {}


func scenario() -> void:
	await late_game(false)
	var old: Dictionary = gs.line_history.duplicate(true)
	var picks := {}
	for z: String in R.STOPS:
		for i in 4:
			for worker: String in R.pair(z,i):
				var talk: Array = Bus.Breaks[worker][i]
				var guest: String = talk[0]
				if not ok(guest in Book.VISITORS and Film.home_of(guest)!=z and talk.size()==3,"A visitor who can come to "+worker+" in "+z): return
				for phrase: String in talk.slice(1):
					ok(not seen.has(phrase) and phrase!="" and phrase.length()<=36,"A line that fits "+phrase)
					seen[phrase]=true
				picks[guest] = true
	if not ok(seen.size()==128 and picks.size()==10,"All shifts and friends"): return
	if not ok(not Bus.visit(gs,"plaza",0,"unknown") and not Bus.visit(gs,"market",0,"kit") and not Bus.visit(gs,"plaza",4,"kit"),"Reject false shift"): return
	for z: String in R.STOPS:
		for n in 4:
			for who: String in R.pair(z,n):
				if not await _drop_in(z,n,who): return
	ok(gs.load_game() and gs.line_history==old and not gs.is_ui_locked(),"No new tickets after the shift")
	if not failures: print("NIGHT BUS SHIFTS PASSED")


func _drop_in(zone: String, n: int, who: String) -> bool:
	var key := "%s %s run %d "%[zone,who,n]
	var quiet := n==1 or n==3
	gs.reduced_motion = quiet
	gs.stats_changed.emit()
	var guest: String = Bus.Breaks[who][n][0]
	if not await open_book() or not await press("BusRiders") or not await press("Rider_"+who): return false
	if snapshots and who=="oona" and n==0: await snap("night_bus_dropin")
	if not await press("Shift"+str(n)): return false
	await wait_n()
	var cap := 1350
	while main.player.route.walking and cap>0:
		await physics_frame
		cap-=1
	await wait_n(9)
	var stop: Node3D = main.bus_stop
	var goal := Journey.find(main.world_container.get_child(0),"shift_"+who)
	if not ok(goal and stop.zone==zone and main.player._current==goal and cap>0 and goal.get_parent().working and Bus.run(gs)==n,key+"reach a working rider at "+str(main.player.global_position)+" and time "+str(Bus.time(gs))): return false
	var gap: Vector3 = main.player.global_position-goal.global_position
	if not ok(absf(gap.dot(main.player.SCREEN_RIGHT))>.797,key+"work clearly visible "+str(gap)): return false
	if not page() and not await press("ActionButton",hud): return false
	if not stage("rider"): return false
	if Film.active(gs)!=guest:
		if not await press("OnBreak"): return false
	await wait_n(4)
	if not ok(Film.active(gs)==guest and button(page(),"WorkStreet"),key+"bring "+guest): return false
	var words: Array = page().body.find_children("*","Label",true,false).map(func(l: Label) -> String: return l.text)
	for line: String in Bus.Breaks[who][n].slice(1):
		if not ok(line in words,key+"both remarks "+line): return false
	if snapshots and n==1 and who=="kit": await snap("night_bus_break")
	if not await press("WorkStreet"): return false
	await wait_n(14)
	var company: Node3D = main.world_container.get_child(0).get_node("Company")
	if not ok(company.visible and company._ally==guest and not gs.is_ui_locked(),key+"working together"): return false
	var settle := 106
	while company._next<company._course.size() and settle>0:
		await physics_frame
		settle -= 1
	var worker: float = absf((company.global_position-goal.global_position).dot(main.player.SCREEN_RIGHT))
	var leader: float = absf((company.global_position-main.player.global_position).dot(main.player.SCREEN_RIGHT))
	ok(settle>0 and minf(worker,leader)>.79,key+"room for "+guest+" to answer "+str(Vector2(worker,leader))+" pos="+str(company.global_position)+" from="+str(main.player.global_position))
	if not quiet:
		stop._hello = 3.43
		await wait_n(3)
		if not ok(stop._words.visible and stop._words.text.ends_with(Bus.Breaks[who][n][2]),key+"a spoken reply from "+guest+" got "+stop._words.text): return false
		if snapshots and ((n==0 and who in ["oona","punch","dot"]) or (n==2 and who in ["kit","walt","fern","dex"])): await snap("night_bus_reply_"+who)
	else:
		if not ok(stop._words.text==who.capitalize()+"\n"+R.JOBS[who],key+"no timed exchange"): return false
	return true
