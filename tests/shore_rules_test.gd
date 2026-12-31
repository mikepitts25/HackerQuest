extends "res://tests/route_driver.gd"
const Solver := preload("res://tests/shore_solver.gd")
const Mail := preload("res://scripts/nightline/shore/mail.gd")
const Hands := Mail.Hands
const Book := Mail.Book
const Rounds := preload("res://scripts/nightline/shore/rounds.gd")
const Letters := preload("res://scripts/nightline/shore/letters.gd")
const Walks := preload("res://scripts/nightline/shore/walks.gd")
const Journey := preload("res://scripts/nightline/journey.gd")
const Schema := preload("res://scripts/save_schema.gd")
const Story := preload("res://scripts/nightline/tide/story.gd")


func scenario() -> void:
	_cases()
	if failures>0: return
	_machines()
	if failures>0: return
	_rounds()
	if failures>0: return
	_company()
	_migration()
	if failures==0: print("RETURN MAIL RULES PASSED")


func _company() -> void:
	var lines := {}
	for zone: String in Rounds.ASSISTS:
		var who := Book.host(zone)
		if not ok(Walks.TALKS.has(who),"Conversations for "+who): return
		for district: String in Book.ZONES:
			var talk: Array = Walks.TALKS[who].get(district,[])
			if not ok(talk.size()==3 and not talk.has(""),"Complete exchange at "+district): return
			for line in [talk[0],talk[2]]:
				ok(not lines.has(line),"Original line "+line)
				lines[line] = true
	ok(lines.size()==140,"Seventy conversations")


func _fresh() -> void:
	gs.new_game()
	gs.line_started = true
	gs.reputation = gs.max_reputation()
	gs.defeated_crew_bosses.assign(GameData.RIOT_CREW_BY_DISTRICT.values())
	gs.tide = {"step":7,"route":"pumps","ending":"broadcast","partner":"paz","together":true,"dials":[]}


func _cases() -> void:
	ok(Book.STOPS==Journey.Line.ORDER,"Station order matches train")
	for path in 4:
		_fresh()
		var fate := "V" if path<2 else "$"
		var branch := path%2
		for zone: String in Book.CASES:
			ok(not Mail.open_case(gs,zone),"No opening before relay")
		ok(not Mail.invite(gs,"plaza"),"No early friend")
		for zone: String in Book.STOPS: gs.line_history[zone] = fate
		ok(not Mail.pin(gs,"home"),"No final bag before all letters")
		var history: Dictionary = gs.line_history.duplicate(true)
		# Deliberately do the interior before the corresponding street case.
		for zone: String in ["market","plaza","underpass","corp_datacenter","corp_row","darknet","drowned_quarter","home"]:
			var keeper := Book.host(zone)
			var guest := Book.guest(zone)
			gs.last_district = Book.stop(zone)
			if not ok(Mail.open_case(gs,zone) and not Letters.introduction(gs,zone).is_empty(),"Ready "+zone): return
			ok(Mail.kept(gs,zone)==(fate=="V"),"Open on correct side of the glass")
			ok(not Mail.advance(gs,zone,zone,guest,0) and not Mail.advance(gs,zone,zone,keeper,1,1),"Right person, right handoff")
			ok(not Mail.advance(gs,"low_tide",zone,keeper,0),"No remote work")
			ok(Mail.pin(gs,zone),"Track without advancing")
			if zone=="corp_datacenter":
				var lobby := Journey.plan(gs,"corp_row")
				ok(lobby.key=="passage_corp_datacenter" and lobby.zone=="corp_row","Travel ends at public lobby")
				ok(not Mail.advance(gs,"corp_row",zone,keeper,0),"Entrance is not the archive")
			ok(Mail.advance(gs,zone,zone,keeper,0) and not Mail.advance(gs,zone,zone,keeper,0),"Start exactly once")
			ok(Mail.pin(gs,"") and Mail.pin(gs,zone),"Resumable")
			ok(gs.load_game() and Journey.plan(gs,zone).key=="post_"+(guest if zone!="home" else keeper),"Find witness")
			ok(not Mail.advance(gs,zone,zone,guest,1,3),"Reject nonexistent lead")
			if not ok(Mail.advance(gs,zone,zone,guest,1,branch),zone+" choose lead"): return
			ok(not Mail.advance(gs,zone,zone,keeper,2),"No bypass")
			var list := Solver.actions(zone,branch,gs.shore[zone].draft)
			if not ok(not list.is_empty(),zone+" reachable"): return
			for i in list.size():
				ok(Mail.edit(gs,zone,zone,list[i]),"Each stroke changes the world")
				if i==0:
					var scratch: Dictionary = gs.shore.duplicate(true)
					if not ok(gs.save_game() and gs.load_game() and gs.shore==scratch,zone+" reload scratch"): return
			ok(Mail.advance(gs,zone,zone,keeper,2) and gs.load_game(),"Solve in person")
			ok(not Mail.edit(gs,zone,zone,-1) and not Mail.advance(gs,zone,zone,keeper,3),"Require an ending")
			var cash_before: int = gs.cash
			var before: Dictionary = gs.shore.duplicate(true)
			if path==0:
				ok(DirAccess.make_dir_absolute(gs.SAVE_PATH+".new")==OK,"Fail a save")
				ok(not Mail.advance(gs,zone,zone,keeper,3,branch) and gs.shore==before and gs.cash==cash_before,"Failure rolls back")
				ok(DirAccess.remove_absolute(gs.SAVE_PATH+".new")==OK,"Allow retry")
			if not ok(Mail.advance(gs,zone,zone,keeper,3,branch) and gs.load_game(),"Post the letter"): return
			ok(not Mail.advance(gs,zone,zone,keeper,3,1-branch) and not Mail.pin(gs,zone),"No second award")
			ok(gs.cash==cash_before+Book.fee(zone) and gs.line_history==history,"One reward, unchanged train")
			ok(Letters.result(gs.shore,zone).size()==5 and Mail.ending(gs.shore,zone)==branch,"World and letter agree")
			ok(not gs.shore.has("track") and gs.shore[zone].lead==branch,"Release HUD")
			if zone!="home":
				ok(Mail.invite(gs,zone) and gs.load_game(),"Recruit "+keeper)
				ok(gs.tide.partner=="paz" and not gs.tide.together and Mail.walking_with(gs.shore,"plaza" if zone!="plaza" else "home")==keeper,"Flank plus radio")
				ok(Mail.walking_with(gs.shore,zone)=="","No duplicate keeper")
				ok(Story.invite(gs,"paz",true) and not gs.shore.has("friend"),"Trade companions")
		ok(Mail.posted(gs.shore)==6 and Mail.ending(gs.shore,"home")==branch,"Six letters and a seventh reply")


func _machines() -> void:
	for zone: String in Book.CASES:
		for lead in 4:
			var draft := Hands.fresh(zone,lead)
			ok(Hands.valid(zone,draft,lead) and not Hands.solved(zone,draft,lead),"Fresh challenge")
			var moves := Solver.actions(zone,lead,draft)
			if not ok(not moves.is_empty(),zone+" solve variation "+str(lead)): return
			for i in moves:
				ok(Hands.clue(zone,draft,lead)!="" and Hands.brief(zone,lead)!="" and Hands.report(zone,draft,lead)!="","Clues")
				draft = Hands.turn(zone,draft,lead,i)
				ok(Hands.valid(zone,draft,lead),"Every move recoverable")
			ok(Hands.solved(zone,draft,lead) and Hands.turn(zone,draft,lead,-1)==Hands.fresh(zone,lead),"Practice can reset")
	for lead in 4:
		for pos in 20:
			for count in 4:
				var a := [pos,count]
				var zone := "drowned_quarter"
				if not Hands.valid(zone,a,lead): continue
				for leg in 3:
					if Hands.solved(zone,a,lead): break
					var course := Hands._bearing(a,lead)
					for txt in course.split(" · "):
						a = Hands.turn(zone,a,lead,Hands.STEER.find(txt))
				ok(Hands.solved(zone,a,lead),"Sail back from "+str([lead,pos,count]))


func _rounds() -> void:
	_fresh()
	gs.tide.together = false # Isolate the card from Paz’s new walking bonus.
	var titles := {}
	for zone: String in Book.ZONES:
		for scene: Array in Rounds.Scenes[zone]:
			ok(scene.size()==6 and not titles.has(scene[0]) and scene[3]!=scene[5],"Distinct local scene")
			titles[scene[0]] = true
		for deck in [0,1,100372,2147483646]:
			var seen := {}
			var last := -1
			for day in range(1,21):
				var i := Rounds.card(zone,day,deck)
				ok(i>=0 and i<=3 and last!=i and not seen.has(i),"No redraw")
				seen[i] = true
				last = i
				if day%4==0: seen.clear()
	ok(titles.size()==40,"All ten districts")
	seed(8325)
	var expected := randi()
	seed(8325)
	for zone: String in Book.ZONES: Rounds.card(zone,85,gs.street_seed)
	ok(randi()==expected,"Isolated encounter random stream")
	for zone: String in Book.ZONES:
		gs.last_district = Book.stop(zone)
		gs.energy = 0
		var i := Rounds.card(zone,gs.day,gs.street_seed)
		ok(not Rounds.choose(gs,zone,zone,gs.day,i,1),"No overdraft")
		gs.energy = 5
		ok(not Rounds.choose(gs,zone,zone,gs.day+1,i,0) and not Rounds.choose(gs,zone,zone,gs.day,i+1,0),"No stale prompt")
		var cash: int = gs.cash
		ok(Rounds.choose(gs,zone,zone,gs.day,i,1) and gs.load_game(),"Take shift & save")
		var gift: Dictionary = Rounds.Tips.GIFTS[zone][i][1]
		ok(Rounds.picked(gs,zone)==1 and gs.cash==cash+gift.get("cash",0) and gs.energy==4,"Pay and energy")
		ok(not Rounds.choose(gs,zone,zone,gs.day,i,0),"No farming")
	gs.day += 1
	gs.tide.together = false
	for zone: String in Rounds.ASSISTS:
		gs.line_history[Book.stop(zone)] = "V"
		gs.shore[zone] = {"step":4,"lead":1,"end":0}
		gs.last_district = "kite_pier"
		gs.energy = 3
		gs.heat = 20
		gs.xp = 0 # Measure the perk separately from a full refill on levelling.
		gs.day += 1
		var cash: int = gs.cash
		ok(Mail.invite(gs,zone),"Invite before an assist")
		var perk := Rounds.assist(gs,"kite_pier")
		ok(perk!="" and Rounds.choose(gs,"kite_pier","kite_pier",gs.day,Rounds.card("kite_pier",gs.day,gs.street_seed),0),"First help")
		ok(gs.load_game() and Rounds.assist(gs,"home")=="" and gs.shore.team_day==gs.day,"Shared limit after reload")
		ok(gs.cash==cash+(8 if perk=="cash" else 0) and gs.energy==(4 if perk=="energy" else 3) and gs.heat==(16 if perk=="heat" else 20),"Team effects %s %s money %s energy %s heat %s XP %s level %s"%[zone,perk,gs.cash-cash,gs.energy,gs.heat,gs.xp,gs.level])
	_all_gifts()


func _all_gifts() -> void:
	_fresh()
	gs.tide.together = false
	var totals := {}
	var milestones := 0
	for zone: String in Book.ZONES:
		for reply in 2:
			for i in 4:
				gs.day += 1
				var n := Rounds.card(zone,gs.day,gs.street_seed)
				var gift: Dictionary = Rounds.Tips.GIFTS[zone][n][reply]
				gs.last_district = Book.stop(zone)
				gs.energy = reply
				gs.xp = 0
				var money: int = gs.cash
				var skill: int = gs.mastery.get(zone,0)
				var tag: String = gift.get("item","")
				var count: int = gs.inventory.get(tag,0)
				var label := Rounds.Tips.quote(zone,n,reply)
				totals[label] = true
				if not ok(Rounds.choose(gs,zone,zone,gs.day,n,reply) and gs.load_game(),"Save award "+label): return
				ok(not gift.is_empty() and gs.energy==0 and label.contains("energy")==bool(reply),"Correct cost")
				# This long walk also earns the first laptop savings objective.
				var threshold: bool = money<100 and gs.cash>=100
				if threshold: milestones += 1
				var xp: int = gift.get("xp",0)+(20 if threshold else 0)
				ok(gs.cash-money==gift.get("cash",0) and gs.xp==xp,"Quoted pay and XP "+zone+" "+label)
				ok(gs.mastery.get(zone,0)-skill==gift.get("mastery",0),"Mastery for "+zone)
				if tag!="":
					ok(gs.inventory[tag]==count+1 and not gs.is_key_item(tag),"Bag item received")
					if gs.is_consumable(tag): ok(gs.use_consumable(tag),"Food or drink works")
				ok(not Rounds.choose(gs,zone,zone,gs.day,n,1-reply),"No second award")
	ok(totals.size()>=20,"Varied outcomes")
	ok(milestones==1 and gs.quest_index==1,"The laptop objective still pays once")


func _migration() -> void:
	ok(Schema.valid({"cash":17,"day":3}),"Before return mail")
	gs.new_game()
	ok(gs.shore=={},"New slot is empty")
	gs.last_district = "plaza"
	gs.line_history = {"plaza":"$"}
	ok(Mail.pin(gs,"plaza") and Story.pin(gs,true) and not gs.shore.has("track"),"Switch stories")
	ok(Mail.pin(gs,"plaza") and not gs.tide.pinned,"One visible case")
	ok(gs.save_game(),"Create migration input")
	var bytes := FileAccess.get_file_as_bytes(gs.SAVE_PATH)
	var old: Dictionary = JSON.parse_string(bytes.get_string_from_utf8())
	old.erase("shore")
	var f := FileAccess.open(gs.SAVE_PATH,FileAccess.WRITE)
	f.store_string(JSON.stringify(old))
	f.close()
	ok(gs.load_game() and gs.shore=={} and gs.line_history.plaza=="$","Missing field never inherits another operator")
	for bad in [2,{"ghost":{}},{"plaza":false},{"market":{"step":4,"lead":0,"end":1}},{"plaza":{"step":"2"}},
			{"plaza":{"step":1,"lead":1}},{"plaza":{"step":2,"lead":0,"draft":[0,0]}},{"plaza":{"step":2,"lead":3,"draft":[]}},
			{"plaza":{"step":2,"lead":0,"draft":[0.5]}},{"plaza":{"step":3,"lead":0,"end":1}},
			{"home":{"step":1}},{"plaza":{"step":4,"lead":0,"end":7}},{"team_day":5},{"visits":{"market":{"day":1,"choice":4}}},
			{"friend":"plaza"},{"track":1},{"track":"market"}]:
		ok(not Schema.valid({"day":1,"cash":3,"shore":bad,"line_history":{"plaza":"V"}}),"Reject "+str(bad))
