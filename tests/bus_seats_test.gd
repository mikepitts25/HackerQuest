extends "res://tests/bus_driver.gd"

func scenario() -> void:
	ok(not Bus.valid({"trips":2}) and not Bus.valid({"trips":{"bea":{"step":2}}}),"Reject unearned crew")
	ok(not Bus.valid({"mandate":0}) and not Bus.valid({"trips":{"pix":{}}}),"No forged express or crew")
	for option in 2:
		gs.new_game()
		crew_profile()
		if option:
			gs.tide.ending = "private"
			for zone: String in Book.CASES: gs.shore[zone].end = 1-gs.shore[zone].end
			for zone: String in Book.STOPS: gs.line_history[zone] = "V" if gs.line_history[zone]=="$" else "$"
		var before: Dictionary = gs.line_history.duplicate(true)
		var visited := {}
		var heard := {}
		var resources := [gs.day,gs.energy,gs.cash,gs.reputation]
		ok(not Bus.express(gs,"plaza",0,"market",1,"luz"),"Earn first express")
		ok(not Seats.decide(gs,"plaza",option),"Not enough signatures")
		for who: String in Seats.JOBS:
			if not ok(who in Book.VISITORS and Film.can_join(gs,who),"Available "+who): return
			var entry := Seats.origin(who)
			var end := Seats.arrival(who)
			if not ok(entry.next==end.zone and Film.home_of(who) not in [entry.zone,end.zone],"Personal route for "+who): return
			visited[entry.zone] = 1
			var actor: String = entry.who
			ok(not heard.has(actor) and Seats.thread(gs,who)!="","Distinct riders and past for "+who)
			heard[actor] = 1
			gs.last_district = entry.zone
			ok(Bus.meet(gs,entry.zone,entry.zone,entry.run),"Wait here")
			ok(not Seats.start(gs,entry.zone,entry.run,who),"Must bring "+who)
			ok(Film.bring(gs,who) and Film.active(gs)==who,"Walk with "+who)
			ok(not Seats.start(gs,end.zone,entry.run,who) and not Seats.start(gs,entry.zone,(entry.run+1)%4,who),"Local and current")
			if not ok(Seats.start(gs,entry.zone,entry.run,who) and gs.load_game(),"Start "+who): return
			ok(not Seats.start(gs,entry.zone,entry.run,who) and not Seats.finish(gs,entry.zone,entry.run,who,0),"No skip")
			for bad in [{"step":1},{"step":1,"path":"X"},{"step":1,"path":3},{"step":1,"path":"R".repeat(97)},{"step":4,"end":2},{"step":4},{"step":3,"path":""},{"step":3,"end":0},{"step":2.4}]:
				var copy: Dictionary = gs.bus.duplicate(true)
				copy.trips[who] = bad
				ok(not Bus.valid(copy,gs.shore,gs.tide,before),"Bad stamp for "+who)
			if not _play(who,entry): return
			ok(Seats.aboard(gs,entry.zone,entry.run,entry.other)=="" and Seats.aboard(gs,entry.zone,entry.run,actor)==who,"Specific rider for "+who)
			if who=="bea":
				ok(Bus.ride(gs,entry.zone,entry.run,entry.other,R.place(entry.other,entry.run+1)) and Seats.stage(gs.bus,who)==Seats.BOARD,"Wrong bus leaves the ticket intact")
				gs.last_district = entry.zone
				Bus.meet(gs,entry.zone,entry.zone,entry.run)
				ok(DirAccess.make_dir_absolute(gs.SAVE_PATH+".new")==OK,"Fail a save")
				ok(not Bus.ride(gs,entry.zone,entry.run,actor,end.zone) and gs.last_district==entry.zone and Seats.stage(gs.bus,who)==Seats.BOARD,"Failed crossing held")
				ok(DirAccess.remove_absolute(gs.SAVE_PATH+".new")==OK,"Retry")
			if not ok(Bus.ride(gs,entry.zone,entry.run,actor,end.zone) and gs.load_game(),"Depart with "+actor): return
			ok(gs.last_district==end.zone and Bus.run(gs)==end.run and Seats.stage(gs.bus,who)==Seats.ARRIVE,"Landed with crew")
			ok(not Seats.finish(gs,entry.zone,entry.run,who,option) and not Seats.finish(gs,end.zone,end.run,who,2),"Choice validated")
			if not ok(Seats.finish(gs,end.zone,end.run,who,option) and gs.load_game(),"Keep fitting on bus"): return
			ok(Seats.rider_memory(gs.bus,actor)==Seats.JOBS[who].ends[option][1] and not Seats.finish(gs,end.zone,end.run,who,1-option),"Completed once")
			if Seats.done(gs.bus)==3:
				var partial := before.duplicate()
				partial.erase("market")
				ok(not Seats.ready(gs.bus,partial),"Original line matters")
				ok(Seats.decide(gs,end.zone,option) and gs.load_game() and not Seats.decide(gs,end.zone,1-option),"First vote sticks")
		ok(visited.size()==8 and heard.size()==10 and Seats.done(gs.bus)==10,"All eight stops and ten friends")
		ok(gs.line_history==before and resources==[gs.day,gs.energy,gs.cash,gs.reputation],"Original roll and budget intact")
		var n := Bus.run(gs)
		var zone := "low_tide"
		var who: String = R.pair(zone,n)[0]
		ok(not Bus.express(gs,"plaza",n,zone,n,"wrong"),"Express for a real person")
		if option==0:
			ok(not Bus.express(gs,"plaza",n,zone,n,who),"Stay on timetable")
			ok(Bus.express(gs,"plaza",n,zone,(n+1)%4,R.pair(zone,(n+1)%4)[0]),"Scheduled express")
		else:
			ok(Bus.express(gs,"plaza",n,zone,n,who),"Requested express")
		ok(gs.load_game() and gs.last_district==zone and Seats.mandate(gs.bus)==option,"Remember the route")
	if not failures: print("NIGHT BUS SEATS PASSED")


func _play(who: String, entry: Dictionary) -> bool:
	var steps := 0
	var z: String = entry.zone
	var n: int = entry.run
	while Seats.stage(gs.bus,who)==Seats.WORK:
		var path := Seats.moves(gs.bus,who)
		var pos := Punch.replay(who,path)
		var dir := Punch.hint(who,pos)
		if not ok(dir>=0 and steps<17,"Solution for "+who): return false
		if steps==0:
			ok(Seats.tap(gs,z,n,who,path,dir) and gs.save_game() and gs.load_game(),"Keep draft")
			ok(not Seats.tap(gs,z,n,who,path,dir) and not Seats.tap(gs,z,n,who,Punch.ARROWS[dir],8),"Reject stale touch")
			ok(Seats.tap(gs,z,n,who,Punch.ARROWS[dir],-1) and Seats.moves(gs.bus,who)=="","Undo")
		if who=="bea" and Punch.slide(who,pos,dir)==Punch.goal(who):
			ok(DirAccess.make_dir_absolute(gs.SAVE_PATH+".new")==OK,"Hold a failed write")
			ok(not Seats.tap(gs,z,n,who,path,dir) and Seats.moves(gs.bus,who)==path,"Keep draft after storage failure")
			ok(DirAccess.remove_absolute(gs.SAVE_PATH+".new")==OK,"Release")
		if not ok(Seats.tap(gs,z,n,who,path,dir),"Punch "+who): return false
		steps+=1
	return ok(steps>=4 and steps<=10 and gs.load_game() and Seats.stage(gs.bus,who)==Seats.BOARD,who+" ready after "+str(steps)+" moves")
