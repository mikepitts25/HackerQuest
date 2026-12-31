extends "res://tests/bus_driver.gd"
## Every possible source of a clue, then a full four-interview walk
## through the real city. Include a failed write and both loan locations.
const Case := Bus.Weather
const LINKS := [
	["handle","punch","kit","kiko"],
	["line","zia","basil","paz"],
	["stitch","nils","fern","rook"],
	["sky","luz","remy","sena"],
]


func scenario() -> void:
	_truth()
	if failures: return
	gs.new_game()
	await late_game(false)
	gs.voice_vol = .8
	audio.apply_volumes()
	var old: Dictionary = gs.line_history.duplicate(true)
	var sites := {}
	var energy: int = gs.energy
	if not await open_book() or not await press("BusRiders") or not await press("Weather"): return
	if not stage("weather"): return
	if snapshots: await snap("night_bus_weather")
	for plan: Array in LINKS:
		if not await _lead(plan): return
		sites[main.current_district_id]=true
		if not await press("NextLead"): return
		if plan==LINKS[1]:
			gs.reduced_motion = true
			gs.stats_changed.emit()
	ok(gs.line_history==old and gs.energy==energy and sites.size()==4,"Four locations, no new fares or time spent")
	await _shelter()
	if not failures: print("NIGHT BUS WEATHER PASSED")


func _truth() -> void:
	crew_profile()
	var heard := {}
	var files := 0
	ok(not Case.available({}) and Case.available({"underpass":"V"}) and Case.available({"underpass":"$"}),"Both paths")
	for who: String in R.RIDERS:
		var id := Case.part(who)
		var clip := "res://assets/audio/voice/shelter_"+who+".mp3"
		if not ok(id!="" and not heard.has(Case.TELL[who]),who+" gives a lead"): return
		heard[Case.TELL[who]]=true
		if who in Case.NOTES:
			ok(not ResourceLoader.exists(clip),who+" has a written note")
		else:
			var record: AudioStreamMP3 = load(clip)
			ok(not record.loop and record.get_length()>6.5 and record.get_length()<13.,who+" recording")
			files+=1
		var facts: Dictionary = Case.STORIES[id]
		ok([0,1,2,3].any(func(n: int) -> bool: return Case.site(who,R.place(who,n))),"At least one site per rider")
		for a in facts.options[0].size():
			for b in facts.options[1].size():
				ok((Case.test(id,[a,b])=="")==([a,b]==facts.answer),"Only one pair fits "+who)
		for ally: String in Book.VISITORS:
			gs.shore.erase("friend")
			gs.tide.together = ally in Film.Story.CREW
			if gs.tide.together: gs.tide.partner = ally
			else: gs.shore.friend = Film.home_of(ally)
			for n in 4:
				var zone := R.place(who,n)
				gs.bus = {"clock":n*Bus.BEAT+Bus.MEET}
				gs.last_district = zone
				var others := Case.links(who)
				for next: String in others:
					var item := {"weather":{id:[who,next,ally,zone]}}
					if not Case.site(who,zone):
						ok(not Case.evidence(gs,zone,n,who,next,ally) and not Bus.valid(item,gs.shore,gs.tide,gs.line_history),"Other stops are not evidence")
						continue
					ok(Case.evidence(gs,zone,n,who,next,ally) and Bus.valid(item,gs.shore,gs.tide,gs.line_history),who+" with "+next+" and "+ally)
					ok(not Case.evidence(gs,zone,(n+1)%4,who,next,ally) and not Case.evidence(gs,zone,n,who,next,"pix"),"Stale scene")
					ok(not Bus.valid(item,{},{},gs.line_history) and not Bus.valid(item,gs.shore,gs.tide,{}),"Nothing without recruitment and chapter")
				ok(not Case.evidence(gs,zone,n,who,who,ally) and not Case.evidence(gs,"home",n,who,others[0],ally),"Distinct clue on site")
				ok(not Case.solve(gs,zone,n,who,others[0],ally,[0,0]),"No wrong answer")
	ok(heard.size()==16 and files==14 and not Case.loan(gs,"underpass",1),"Full testimony and no early ending")
	for bad in [2,{"sky":["oona"]},{"bad":[]},{"line":["del","del","paz","market"]},{"sky":["han","luz","paz","home"]},{"sky":[1,2,3,4]}]:
		ok(not Bus.valid({"weather":bad},gs.shore,gs.tide,gs.line_history),"Bad evidence "+str(bad))
	ok(not Bus.valid({"loan":0},gs.shore,gs.tide,gs.line_history),"Cannot manufacture an umbrella")


func _lead(plan: Array) -> bool:
	var id: String = plan[0]
	var who: String = plan[1]
	var guest: String = plan[2]
	var friend: String = plan[3]
	if not stage("weather") or not await press("Lead_"+id): return false
	if not stage("lead") or not await press("Find_"+who): return false
	if not page() and not await walk_over(): return false
	if id!="handle" and (not stage("ask") or not await press("SwapCaller")): return false
	if not stage("callers") or not await press("Bring_"+friend): return false
	if not stage("ask"): return false
	if snapshots and id=="sky": await snap("night_bus_note")
	if not await press("Call_"+guest) or not stage("compare"): return false
	var facts: Dictionary = Case.STORIES[id]
	var good: Array = facts.answer
	for witness: String in [who,guest]:
		var audio_key := "shelter_"+witness
		var b := button(page(),"Radio_"+audio_key)
		if witness in Case.NOTES:
			ok(not b,"No disabled substitute for "+witness)
			continue
		if not b or not await press("Radio_"+audio_key): return ok(false,"Audio for "+witness)
		ok(audio.on_air==audio_key and b.text=="Stop audio","Voice switch to "+witness)
	if not ok(not button(page(),"UseClues"),"No empty guess"): return false
	if not await press("Part0_%d"%((good[0]+1)%facts.options[0].size())) or not await press("Part1_%d"%good[1]): return false
	if not await press("UseClues") or not stage("compare"): return false
	ok(page().report.visible and page().report.text==facts.wrong[0] and not Case.done(gs.bus,id),"Helpful error")
	if snapshots and id=="handle": await snap("night_bus_clues")
	if not await press("Part0_%d"%good[0]): return false
	if id=="handle":
		ok(DirAccess.make_dir_absolute(gs.SAVE_PATH+".new")==OK,"Fail a save")
		await press("UseClues")
		ok(page().report.visible and not Case.done(gs.bus,id) and page().page=="compare","Retry the same pair on write failure")
		ok(DirAccess.remove_absolute(gs.SAVE_PATH+".new")==OK,"Enable writes")
	if not await press("UseClues") or not stage("scene"): return false
	ok(audio.on_air=="","End interview recording "+audio.on_air)
	ok(Case.done(gs.bus,id) and gs.bus.weather[id]==[who,guest,friend,main.current_district_id],"Case credits "+str(gs.bus.weather.get(id)))
	ok(not Case.solve(gs,main.current_district_id,Bus.run(gs),who,guest,friend,good),"No repeat")
	if snapshots: await snap("night_bus_proof_"+id)
	return true


func _shelter() -> void:
	if not stage("shelter"): return
	if main.current_district_id!="underpass":
		if not await press("GoToShelter") or not await walk_over() or not stage("shelter"): return
	if snapshots: await snap("night_bus_shelter")
	if not await press("Loan0") or not await press("RainStreet"): return
	if not ok(main.bus_stop._canopy.visible and gs.load_game() and gs.bus.loan==0,"Hang at the Underpass"): return
	if snapshots: await snap("night_bus_hook")
	if not await press("ActionButton",hud) or not stage("meeting") or not await press("Weather"): return
	if not stage("shelter") or not await press("Loan1") or not await press("RainStreet"): return
	if not ok(not main.bus_stop._canopy.visible and gs.load_game() and gs.bus.loan==1,"Give it to the crew"): return
	if not ok(not Case.loan(gs,"plaza",0) and not Case.loan(gs,"underpass",3) and not Case.loan(gs,"underpass",1),"Location and loan checks"): return
	main.go_to("plaza","fast_travel")
	await wait_n(24)
	var companion: Node3D = main.world_container.get_child(0).get_node("Company")
	if not ok(companion.visible and companion._shelter.visible and companion._ally=="sena","Walk with Sena"): return
	if snapshots: await snap("night_bus_rain")
	ok(Film.bring(gs,"kiko"),"Change friend")
	await wait_n(20)
	ok(companion.visible and companion._shelter.visible and companion._ally=="kiko" and companion.find_children("BorrowedWeather","",true,false).size()==1,"Single loan")
	gs.daybreak = true
	gs.stats_changed.emit()
	await wait_n()
	ok(not companion._shelter.visible,"Put it down at daybreak")
	gs.daybreak = false
	gs.stats_changed.emit()
	main.go_to("low_tide","fast_travel")
	await wait_n(12)
	companion = main.world_container.get_child(0).get_node("Company")
	ok(companion._ally=="kiko" and not companion._shelter,"No umbrella indoors")
	ok(gs.load_game() and gs.bus.loan==1 and gs.bus.weather.size()==4 and Film.active(gs)=="kiko","Case remembered after travel")
