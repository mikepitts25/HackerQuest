extends "res://tests/route_driver.gd"
const Bus := preload("res://scripts/nightline/bus/service.gd")
const R := Bus.Roster


func scenario() -> void:
	_routes()
	_choices()
	_saves()
	if not failures: print("NIGHT BUS RULES PASSED")


func _routes() -> void:
	var all := {}
	var text := {}
	var keepsakes := {}
	for turn in 4:
		var riding := {}
		for zone: String in R.STOPS:
			var key := R.key(zone,turn)
			if not ok(Bus.Scenes.has(key) and not all.has(key),"One distinct conversation "+key): return
			all[key] = true
			var scene: Dictionary = Bus.Scenes[key]
			ok(scene.talk.size()==4 and scene.offers.size()==2,"Two voices and a choice at "+key)
			ok(not keepsakes.has(scene.prop) and scene.again.size()==2,"A unique object and two outcomes "+key)
			keepsakes[scene.prop]=true
			for story: Array in scene.again:
				ok(story.size()==4 and not story.has("") and story!=scene.talk,"Four more lines "+key)
				for line: String in story: ok(line.length()<=36,"Short enough to overhear "+line)
			for option: Array in scene.offers:
				ok(option.size()==4 and not option.has(""),key+" has an answer and two memories")
				for n in range(1,4):
					ok(not text.has(option[n]),"Distinct reply for "+key)
					text[option[n]] = true
			for who: String in R.pair(zone,turn):
				ok(not riding.has(who),"No double booking")
				riding[who] = zone
				var plan := R.route(who,turn)
				ok(plan.zone==zone and plan.next!=zone and plan.other!=who and plan.duty!="",who+" has a shift")
				ok(plan.next==R.route(who,(turn+1)%4).zone,"Real onward leg")
		ok(riding.size()==16,"Sixteen unique riders")
	ok(all.size()==32 and all.size()==Bus.Scenes.size(),"All conversations live")
	for who: String in R.RIDERS:
		var stops := {}
		var friends := {}
		for n in 4:
			var row := R.route(who,n)
			stops[row.zone] = true
			friends[row.other] = true
		ok(stops.size()==4 and friends.size()==4 and R.JOBS.has(who),who+" has a personal circuit")


func _choices() -> void:
	for pick in 2:
		gs.new_game()
		gs.reputation = gs.max_reputation()
		gs.defeated_crew_bosses.assign(GameData.RIOT_CREW_BY_DISTRICT.values())
		gs.line_started = true
		var seed_day: int = gs.day
		var energy: int = gs.energy
		for shift in 4:
			for z: String in R.STOPS:
				gs.last_district = z
				var pair := R.pair(z,shift)
				var scene: Dictionary = Bus.Scenes[R.key(z,shift)]
				ok(Bus.meet(gs,z,z,shift) and Bus.run(gs)==shift,"Wait without a day change")
				ok(not Bus.reply(gs,z,shift,["wrong","people"],pick) and not Bus.reply(gs,z,shift,pair,2),"Reject stale choice")
				if not ok(Bus.reply(gs,z,shift,pair,pick) and gs.load_game(),"Save "+R.key(z,shift)): return
				ok(not Bus.reply(gs,z,shift,pair,1-pick),"Only one reply survives")
				ok(Bus.lines(gs,R.key(z,shift))==scene.again[pick],"Next lap remembers "+z)
				for side in 2:
					var who: String = pair[side]
					var dest := R.place(who,shift+1)
					if side:
						gs.last_district = z
						Bus.meet(gs,z,z,shift)
					ok(not Bus.ride(gs,z,shift,who,z),"Cannot redirect a rider")
					ok(Bus.ride(gs,z,shift,who,dest) and Bus.run(gs)==(shift+1)%4,"Ride "+who)
					ok(gs.load_game() and gs.last_district==dest,"Checkpoint reaches "+dest)
					var memory := Bus.memory(gs,who,(shift+1)%4)
					ok(memory.line==scene.offers[pick][side+2] and memory.other==pair[1-side] and memory.zone==z,"Remembers their part")
					ok(not Bus.ride(gs,z,shift,who,dest),"Cannot replay an old boarding")
		ok(gs.day==seed_day and gs.energy==energy and gs.bus.chats.size()==32,"No sleep, no charge")
		gs.sleep()
		ok(gs.load_game() and gs.bus.chats.size()==32 and Bus.run(gs)==0,"Remember choices after sleep")


func _saves() -> void:
	for bad in [2,{"clock":NAN},{"clock":-1},{"clock":"4"},{"clock":288},{"chats":7},{"chats":{"oona_luz":.7}},{"chats":{"x":1}}]:
		ok(not Bus.valid(bad),"Reject "+str(bad))
	gs.new_game()
	gs.last_district = "plaza"
	ok(gs.bus.is_empty() and Bus.run(gs)==0,"Legacy empty record")
	ok(not Bus.ride(gs,"plaza",0,"luz","market") and not Bus.meet(gs,"plaza","market",0),"No skipping Byte Bully")
	ok(not Bus.meet(gs,"plaza","corp_row",1) and not Bus.meet(gs,"plaza","home",2),"No locked or private bus stops")
	gs.trace_active = true
	ok(not Bus.ride(gs,"plaza",0,"oona","low_tide") and not Bus.meet(gs,"plaza","plaza",2),"No use as trace escape")
	gs.trace_active = false
	ok(gs.save_game(),"Base save")
	ok(DirAccess.make_dir_absolute(gs.SAVE_PATH+".new")==OK,"Fail a save")
	ok(not Bus.meet(gs,"plaza","plaza",2) and not Bus.reply(gs,"plaza",0,["oona","luz"],1) and not Bus.ride(gs,"plaza",0,"oona","low_tide"),"Failed write returns no action")
	ok(gs.bus.is_empty() and gs.load_game() and gs.bus.is_empty(),"Intact data on disk and in RAM")
	ok(DirAccess.remove_absolute(gs.SAVE_PATH+".new")==OK,"Allow retry")
	for leg in 4:
		for i in 4320: Bus.advance(gs,1./60.)
		if not ok(gs.save_game() and gs.load_game(),"Restore clock"): return
		ok(Bus.run(gs)==(leg+1)%4 and is_equal_approx(Bus.second(gs),Bus.MEET),"Simulation time after a full run")
