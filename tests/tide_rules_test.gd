extends "res://tests/route_driver.gd"
## Solve independently, reject mismatched inputs and checkpoint every step.
const Story := preload("res://scripts/nightline/tide/story.gd")
const Dial := preload("res://scripts/nightline/tide/instrument.gd")
const Line := preload("res://scripts/nightline/line.gd")
const Schema := preload("res://scripts/save_schema.gd")
const Meet := preload("res://scripts/nightline/tide/meetings.gd")
const Kitchen := Story.Kitchen
const SOLVE := {"mix":[1,3], "tape":[0,2,1,3], "pumps":[0,1,0,1], "kite":[0,1,1,1,2,2,2,2]}


func scenario() -> void:
	ok(Schema.valid({"cash":15,"day":1}),"Legacy operator defaults")
	var asides := preload("res://scripts/nightline/tide/asides.gd")
	var streets: Dictionary = load("res://scripts/iso/main_3d.gd").DISTRICT_SCENES
	var lines := {}
	for companion: String in Story.CREW:
		for person: String in Kitchen.PEOPLE:
			var reply: String = asides.REPLIES[person][companion]
			ok(reply!="" and not lines.has(reply),"Kitchen visit with "+companion+" at "+person)
			lines[reply] = true
		for district: String in streets:
			var line: Array = asides.LOCAL[companion][district]
			ok(line.size()==4 and line[3]!="" and not lines.has(line[0]),"A unique local story "+companion+" in "+district)
			lines[line[0]] = true
	for bad in [{"step":-1},{"step":1,"dials":[1,3]},{"step":2,"partner":"paz"},{"step":0.1},
			{"together":true},{"together":"true"},{"step":3,"route":"pumps","dials":[1,1,1]},{"step":3,"route":"tape","dials":[0,0]},{"step":3,"route":"tape"},
			{"step":5,"route":"pumps","dials":[0,0,"0"]},{"step":7,"route":"tape"},{"ending":"private"}]:
		ok(not Schema.valid({"day":1,"cash":15,"tide":bad}),"Reject "+str(bad))
	for kind: String in SOLVE:
		var data: Array = Dial.RESET[kind].duplicate()
		ok(not Dial.issue(kind,data).is_empty(),"First setting is a puzzle")
		for button_index: int in SOLVE[kind]:
			data = Dial.turn(kind,data,button_index)
			ok(Dial.valid(kind,data),"Valid "+kind+" edit")
		ok(Dial.issue(kind,data).is_empty(),"Independent solution for "+kind)
	for choice: String in ["tape","pumps"]:
		for end: String in ["broadcast","private"]:
			gs.new_game()
			ok(gs.tide.is_empty(),"Clean new operator")
			gs.line_started = true
			gs.line_history = {"plaza":"V"}
			gs.last_district = "low_tide"
			var base: int = gs.cash
			ok(not Story.partner(gs,"rook"),"No free perks")
			ok(not Story.invite(gs,"rook",true),"No early invitation")
			ok(not Story.advance(gs,0,"plaza","tide_rook"),"No remote progress")
			for i in 7:
				var task := Story.objective(gs.tide)
				var kind := Story.instrument(gs.tide)
				var option := choice if i==2 else (end if i==6 else "")
				gs.last_district = "home"
				ok(not Story.advance(gs,i,task.zone,task.key,option),"Old contact after travel")
				if kind!="": ok(not Story.edit(gs,kind,0),"Old instrument after travel")
				gs.last_district = task.zone
				if kind!="":
					ok(not Story.advance(gs,i,task.zone,task.key),"Cannot skip "+kind)
					for dial: int in SOLVE[kind]:
						ok(Story.edit(gs,kind,dial),"Operate "+kind)
						var last: Array = gs.tide.dials.duplicate()
						ok(gs.save_game() and gs.load_game() and gs.tide.dials==last,"Resume "+kind)
				ok(Story.advance(gs,i,task.zone,task.key,option),"Commit "+str(i))
				ok(not Story.advance(gs,i,task.zone,task.key,option),"Ignore repeat")
				ok(gs.load_game() and Story.step(gs.tide)==i+1 and gs.line_history=={"plaza":"V"},"Keep main story on reload")
			ok(gs.cash==base+80 and gs.tide.ending==end and gs.tide.route==choice and not gs.tide.pinned,"One payment and both choices")
			ok(Story.partner(gs,"") and gs.combat_stats().charge==0,"Solo")
			var site: String = GameData.TARGETS.keys()[0]
			var slots: int = Line.program(Line.site(gs,site)).limit
			ok(Story.partner(gs,"rook") and Line.program(Line.site(gs,site)).limit==slots+1,"Rook adds a desk slot")
			var offer := Line.site(gs,"ai_datacenter")
			var quiet := Line.program(offer)
			quiet.choose("$")
			for index in quiet.completion(): quiet.stage(index)
			ok(quiet.run() and quiet.steps.size()==5 and not quiet.alarms,"Rook can fit a cooler full-pay program")
			gs.line_drafts.ai_datacenter = quiet.record()
			ok(Story.partner(gs,"paz") and gs.street_speed_multiplier()==1.35 and not gs.owned("hoverboard"),"Loan does not confer ownership")
			ok(gs.load_game(),"Resume after switching partners")
			var over := Line.resume(Line.site(gs,"ai_datacenter"),gs.line_drafts.ai_datacenter)
			ok(over.steps==quiet.steps and not over.passed and not over.run(),"Keep the work but require the fifth slot")
			var editor: Control = load("res://scripts/nightline/transmission.gd").new()
			root.add_child(editor)
			editor.open(Line.site(gs,"ai_datacenter"))
			await wait_n()
			ok(editor._guide.text.contains("call Rook"),"Explain the lost radio slot before a retry")
			editor._test()
			ok(editor._guide.text.contains("call Rook") and not editor.patch.passed,"Show the same advice on retry")
			if choice=="tape" and end=="broadcast": await snap("rook_desk")
			editor._close()
			await wait_n()
			ok(Story.partner(gs,"rook") and Line.resume(Line.site(gs,"ai_datacenter"),gs.line_drafts.ai_datacenter).passed,"Rook restores the verified draft")
			ok(Story.partner(gs,"paz"),"Call the courier back")
			gs.upgrades.append("hoverboard")
			ok(gs.street_speed_multiplier()==1.76,"Paz tunes owned equipment")
			ok(Story.partner(gs,"sena") and gs.combat_stats().charge==1 and gs.street_speed_multiplier()==1.6,"Switching replaces the other perk")
			ok(gs.load_game() and gs.tide.partner=="sena","Radio selection survives")
			gs.line_projects.darknet = true
			var duel := preload("res://scripts/combat/combat_session.gd").new()
			duel.init(gs.combat_stats(),"byte_bully",87)
			ok(duel.charge==2,"A real duel starts with the café repair and Sena’s two charges")
	_encounters()
	_kitchen()
	if failures==0: print("TIDE RULES PASSED")


func _encounters() -> void:
	gs.new_game()
	gs.reputation = gs.max_reputation()
	var deck: int = gs.street_seed
	ok(deck>0 and gs.save_game() and gs.load_game() and gs.street_seed==deck,"The operator keeps the same deck")
	ok(not Schema.valid({"day":1,"cash":0,"street_seed":.59}),"Invalid visitor deck")
	var changes := 0
	for invalid in [[],{"jin":{"day":1}},{"rook":{"day":1,"choice":0}},{"orla":{"day":3,"choice":1}},{"buoy":{"day":1,"choice":3}}]:
		ok(not Schema.valid({"day":2,"cash":0,"street_stories":invalid}),"Reject malformed meeting")
	for who: String in Meet.BEATS:
		var seen := []
		var last := ""
		for night in range(1,81):
			if (night-1)%4==0: seen.clear()
			var visit := Meet.roll(who,night,deck)
			if visit!=Meet.roll(who,night,0): changes += 1
			ok(not visit.scene[0] in seen and visit.scene[0]!=last and visit==Meet.at(visit.zone,night,deck),"Unique nightly visit")
			last = visit.scene[0]
			seen.append(last)
	ok(changes>0,"Separate decks for new operators and older saves")
	var cash: int = gs.cash
	var visit := Meet.roll("jin",1,deck)
	ok(not Meet.choose(gs,1,visit.zone,"jin",1),"No payment outside Jin’s district")
	gs.last_district = visit.zone
	ok(not Meet.choose(gs,2,visit.zone,"jin",1),"No early visit")
	gs.energy = 0
	ok(not Meet.choose(gs,1,visit.zone,"jin",1),"Respect fatigue")
	gs.energy = 3
	if not ok(gs.save_game() and DirAccess.make_dir_absolute(gs.SAVE_PATH+".new")==OK,"Block staged write"): return
	ok(not Meet.choose(gs,1,visit.zone,"jin",1) and gs.cash==cash and gs.energy==3 and gs.street_stories.is_empty(),"Failed payment rolls back")
	gs.last_district = "low_tide"
	ok(not Story.advance(gs,0,"low_tide","tide_rook") and gs.tide.is_empty(),"Failed case progress rolls back")
	gs.last_district = visit.zone
	ok(DirAccess.remove_absolute(gs.SAVE_PATH+".new")==OK,"Restore writes")
	ok(Meet.choose(gs,1,visit.zone,"jin",1) and gs.cash==cash+14 and gs.energy==2,"A real choice pays once")
	ok(gs.load_game() and Meet.picked(gs,"jin")==1 and not Meet.choose(gs,1,visit.zone,"jin",0),"Persist choice")
	gs.day = 2
	var other := Meet.roll("jin",2,deck)
	gs.last_district = other.zone
	ok(Meet.picked(gs,"jin")==-1 and not Meet.choose(gs,1,visit.zone,"jin",1),"Old offer expired")
	ok(Meet.choose(gs,2,other.zone,"jin",0) and gs.xp==5 and gs.cash==cash+14,"New free visit")


func _kitchen() -> void:
	gs.new_game()
	gs.last_district = "drowned_quarter"
	ok(not Kitchen.advance(gs,0,"drowned_quarter","teo"),"Wait until the case ends")
	gs.tide = {"step":7,"route":"pumps","ending":"broadcast","partner":"sena","dials":[]}
	for bad in [2,{"step":-1},{"step":0,"pinned":42},{"step":2,"first":"corp_row"},{"step":3,"first":"home"},
			{"step":3,"first":"corp_row","day":20,"served":1},{"step":3,"first":"corp_row","day":1,"served":2},
			{"step":3,"first":"corp_row","day":1,"served":1,"pinned":true},{"step":3,"first":"drowned_quarter","served":1.5}]:
		var data: Dictionary = gs.tide.duplicate()
		data.kitchen = bad
		ok(not Schema.valid({"day":1,"cash":0,"tide":data}),"Reject malformed kitchen")
	ok(not Kitchen.pin(gs,true) and not Kitchen.advance(gs,0,"drowned_quarter","teo"),"Respect the Drowned Quarter rank")
	for first: String in Kitchen.PLACES:
		gs.new_game()
		gs.reputation = gs.max_reputation()
		gs.tide = {"step":7,"route":"tape","ending":"private","partner":"sena","dials":[]}
		ok(Kitchen.pin(gs,true) and Kitchen.pin(gs,false),"Optional tracking")
		gs.last_district = "corp_row"
		ok(not Kitchen.advance(gs,0,"drowned_quarter","teo"),"No remote pickup")
		gs.last_district = "drowned_quarter"
		ok(Kitchen.advance(gs,0,"drowned_quarter","teo") and Kitchen.progress(gs.tide)==1,"Accept the tin")
		gs.last_district = "darknet"
		ok(not Kitchen.advance(gs,1,"darknet","kettle",[1,0,1]),"No recipe bypass")
		ok(Kitchen.advance(gs,1,"darknet","kettle",[0,0,0]),"Match the meal")
		gs.last_district = "corp_row"
		ok(not Kitchen.advance(gs,2,"corp_row","aya",[],"plaza"),"Pick a real counter")
		ok(Kitchen.advance(gs,2,"corp_row","aya",[],first) and gs.load_game(),"First stove saved")
		var other := "corp_row" if first=="drowned_quarter" else "drowned_quarter"
		ok(Kitchen.operating(gs.tide,first) and not Kitchen.operating(gs.tide,other),"Stove at chosen address")
		var guests := []
		for i in Kitchen.ORDERS.size():
			var dish := Kitchen.order(gs.tide)
			ok(not dish[2] in guests,"All nine orders before repeats")
			guests.append(dish[2])
			if i==1:
				gs.day+=2
				ok(Kitchen.order(gs.tide)==dish,"Sleeping never loses a waiting ticket")
			gs.last_district = other
			if i<3: ok(not Kitchen.advance(gs,3,other,Kitchen.PLACES[other],dish[2]),"Closed until three shifts")
			var zone := first if i<3 else other
			gs.last_district = zone
			if i==0:
				ok(DirAccess.make_dir_absolute(gs.SAVE_PATH+".new")==OK,"Fail a kitchen save")
				var before: Dictionary = gs.tide.duplicate(true)
				ok(not Kitchen.advance(gs,3,zone,Kitchen.PLACES[zone],dish[2]) and gs.tide==before,"Keep the open ticket on failed write")
				ok(DirAccess.remove_absolute(gs.SAVE_PATH+".new")==OK,"Restore writes")
			gs.energy = 9 if i%2 else 1
			var cash: int = gs.cash
			var stamina: int = gs.energy
			ok(Kitchen.advance(gs,3,zone,Kitchen.PLACES[zone],dish[2]) and gs.load_game(),"Serve and reload")
			ok(gs.cash==cash+12 and gs.energy==mini(stamina+2,gs.max_energy) and gs.tide.partner=="sena","Actual tip and capped energy")
			ok(Kitchen.served(gs) and Kitchen.objective(gs,zone).is_empty() and not gs.tide.kitchen.pinned,"One ticket per shift")
			ok(Kitchen.operating(gs.tide,other)==(i>=2),"Both open after third customer")
			gs.last_district = first
			ok(not Kitchen.advance(gs,3,first,Kitchen.PLACES[first],Kitchen.order(gs.tide)[2]),"No double tips across districts")
			gs.day+=1
