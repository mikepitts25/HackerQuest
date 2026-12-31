extends "res://tests/bus_driver.gd"
## Four nights, every address, both travel teams, rewards and replay.
const Rounds := preload("res://scripts/nightline/shore/rounds.gd")
const Mail := Film.Mail


func scenario() -> void:
	_rewards()
	if failures: return
	gs.new_game()
	await late_game()
	for zone: String in Book.ZONES:
		if zone!="plaza": main.go_to(zone,"from_corp" if zone=="corp_datacenter" else "fast_travel")
		await wait_n()
		for day in range(1,5):
			gs.day = day
			gs.energy = 0
			gs.reduced_motion = day%2==1
			gs.stats_changed.emit()
			await wait_n()
			if not await _at_window(zone): return
	if not failures: print("NIGHT BUS CALLS PASSED")


func _rewards() -> void:
	gs.new_game()
	var all := {}
	var lines := {}
	gs.street_seed = 13
	gs.last_district = "plaza"
	var i := Rounds.card("plaza",1,13)
	ok(not Rounds.choose(gs,"plaza","plaza",1,i,2,Rounds.offer(gs,"plaza")[0]),"No unearned conference")
	crew_profile()
	gs.day = 0 # Deal complete, aligned four-night hands, starting on night one.
	gs.cash = 123
	gs.quest_index = 1
	for zone: String in Book.ZONES:
		for day in 4:
			gs.day+=1
			gs.energy = 0
			gs.xp = 0
			gs.last_district = Book.stop(zone)
			var card := Rounds.card(zone,gs.day,gs.street_seed)
			var call := Rounds.offer(gs,zone)
			var who: String = call[0]
			all[who] = int(all.get(who,0))+1
			if not ok(who in Seats.JOBS and Film.home_of(who)!=zone,"Distinct expert for "+zone): return
			for word in call.slice(1,4):
				ok(not lines.has(word) and word!="","New material for "+zone)
				lines[word] = true
			var gift: Dictionary = call[4]
			var info := Rounds.Tips.quote(zone,card,2)
			ok(Rounds.Tips.payment(zone,card,2)==gift and info!="" and not info.contains("−1"),"Advertised gift and no energy")
			var item: String = gift.get("item","")
			var count: int = gs.inventory.get(item,0)
			var skill: int = gs.mastery.get(zone,0)
			var cash: int = gs.cash
			ok(not Rounds.choose(gs,zone,zone,gs.day,card,2) and not Rounds.choose(gs,zone,zone,gs.day,card,2,"pix"),"Expert must match")
			ok(not Rounds.choose(gs,zone,zone,gs.day,card,2,who+"x") and not Rounds.choose(gs,zone,zone,gs.day,card+1,2,who),"Reject changed card")
			if day==0 and zone=="plaza":
				ok(DirAccess.make_dir_absolute(gs.SAVE_PATH+".new")==OK,"Fail a save")
				ok(not Rounds.choose(gs,zone,zone,gs.day,card,2,who) and Rounds.picked(gs,zone)==-1 and gs.cash==cash,"Failure keeps choice and reward")
				ok(DirAccess.remove_absolute(gs.SAVE_PATH+".new")==OK,"Retry")
			if not ok(Rounds.choose(gs,zone,zone,gs.day,card,2,who) and gs.load_game(),"Save "+zone+" "+str(card)): return
			ok(Rounds.picked(gs,zone)==2 and gs.shore.visits[zone].crew==who and gs.tide.partner=="paz" and Film.active(gs)=="","Caller remembered, partners unchanged")
			ok(gs.xp==gift.get("xp",0) and gs.cash==cash+gift.get("cash",0) and gs.energy==0,"Exact gift "+info)
			ok(gs.mastery.get(zone,0)==skill+gift.get("mastery",0) and gs.inventory.get(item,0)==count+int(item!=""),"Mastery and item "+info)
			ok(not Rounds.choose(gs,zone,zone,gs.day,card,2,who) and not Rounds.choose(gs,zone,zone,gs.day,card,0),"Only one choice")
			var copy: Dictionary = gs.shore.duplicate(true)
			copy.visits[zone].crew = "pix"
			ok(not Mail.valid(copy,gs.line_history,gs.day,gs.tide,gs.street_seed),"Reject forged expert")
	ok(lines.size()==120 and all.size()==10 and all.values().count(4)==10,"Four scenes per friend")
	for who: String in Book.VISITORS:
		gs.day += 1
		gs.last_district = "home"
		gs.heat = 25
		gs.energy = 3
		gs.xp = 0
		var money: int = gs.cash
		ok(Film.bring(gs,who),"Bring "+who)
		var perk := Rounds.assist(gs,"home")
		var n := Rounds.card("home",gs.day,gs.street_seed)
		var caller: String = Rounds.offer(gs,"home")[0]
		ok(perk!="" and Rounds.choose(gs,"home","home",gs.day,n,2,caller) and gs.load_game(),"Accompany "+who)
		var gift := Rounds.Tips.payment("home",n,2)
		ok(Film.active(gs)==who and Rounds.assist(gs,"market")=="" and gs.shore.team_day==gs.day,"Once across town")
		ok(gs.cash-money==gift.get("cash",0)+8*int(perk=="cash") and gs.xp==gift.get("xp",0)+5*int(perk=="xp") and gs.energy==3+int(perk=="energy") and gs.heat==25-4*int(perk=="heat"),"Exact help from "+who)


func _at_window(zone: String) -> bool:
	var caller: String = Rounds.offer(gs,zone)[0]
	var street: Node = main.world_container.get_child(0).get_node("ReturnMail")
	var entry := Book.guest(zone) if zone!="home" else "stamp"
	var screen: Control = load("res://scripts/nightline/shore/post_office.gd").new()
	main.get_node("UILayer").add_child(screen)
	screen.open(main,"post_"+entry)
	await wait_n()
	if zone=="home" and not await press("CallIda"): return false
	var image: bool = snapshots and gs.day==1 and zone in ["plaza","low_tide","corp_datacenter"]
	if image: await snap("night_bus_invite_"+zone)
	if not await press("AskCrew"): return false
	if not ok(screen._page=="call" and Rounds.picked(gs,zone)==-1,"Preview is free"): return false
	if image: await snap("night_bus_assist_"+zone)
	if gs.day==2:
		if not await press("ReturnToGuest"): return false
		if not ok(not button(screen,"Answer1") and button(screen,"Answer0")!=null,"Two energy-free choices"): return false
		if not await press("AskCrew"): return false
	if not await press("Answer2"): return false
	if not ok(screen._page=="encounter" and gs.shore.visits[zone].crew==caller and not button(screen,"Answer0"),"Helped "+zone): return false
	if not ok(street.display.side==2 and screen.find_child("Tonight",true,false).prop.side==2,"Crew trim in both windows"): return false
	if image: await snap("night_bus_help_"+zone)
	if zone=="home" and not await press("MailBack",screen): return false
	if not await press("MailBack",screen): return false
	return ok(not gs.is_ui_locked(),"Back in "+zone)
