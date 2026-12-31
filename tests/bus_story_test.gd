extends "res://tests/portrait_test.gd"
## Deliver a fresh set of tickets with a radio friend listening. Later,
## check each seat again with a different friend at the terminus.
const Witness := preload("res://scripts/nightline/bus/witnesses.gd")
const Film := Witness.Film


func scenario() -> void:
	var archive := {}
	for who: String in Film.Book.VISITORS:
		for n in 6:
			for keep in [false,true]:
				var text := Witness.words(who,n,keep)
				ok(text!="" and not archive.has(text),who+" has a memory")
				archive[text]=true
	ok(archive.size()==120 and Witness.present(gs)=="","Every voice and fare and a solo start")
	for device: String in SIZES:
		_device = device
		root.size = SIZES[device]
		gs.new_game()
		gs.line_started = true
		gs.reputation = gs.max_reputation()
		gs.last_district = "plaza"
		gs.defeated_crew_bosses.assign(GameData.RIOT_CREW_BY_DISTRICT.values())
		gs.status_seen = gs.status_index()
		gs.reduced_motion = true
		gs.voice_vol = .6
		gs.tide = {"step":7,"route":"pumps","ending":"broadcast","partner":"sena","together":false,"dials":[]}
		ok(gs.save_game() and Witness.present(gs)=="sena","Radio friend heard")
		change_scene_to_file("res://scenes/iso/iso_main.tscn")
		await scene_changed
		main = current_scene
		hud = main.hud
		await wait_n()
		for n in 6:
			if n>0: main.go_to(Line.ORDER[n],"fast_travel")
			await wait_n()
			if not await _ticket(n): return
		await _seats()
		if failures: return
	if not failures: print("NIGHT BUS WITNESSES PASSED")


func _fit(panel: Control) -> void:
	if _device=="tall":
		var frame: MarginContainer = panel._col.get_parent()
		frame.add_theme_constant_override("margin_top",126)
		frame.add_theme_constant_override("margin_bottom",79)
		await wait_n()


func _ticket(n: int) -> bool:
	var keep := (n+int(_device=="tablet"))%2==0
	gs.heat = 0
	main.open_relay(n)
	await wait_n()
	var call := main.get_node_or_null("UILayer/Transmission")
	if not ok(call!=null,"At terminal "+str(n)): return false
	await _fit(call)
	await solve(call,"V" if keep else "$")
	if failures: return false
	await wait_n(4)
	var speaker := Witness.present(gs)
	var panel := call.find_child("CrewReaction",true,false)
	if not ok(panel and panel.get_child(1).text.contains(Witness.words(speaker,n,keep)),"Matched "+speaker+" reaction"): return false
	if not ok(keep or audio.on_air=="","No recording from a lost ticket"): return false
	audit(call,"receipt "+str(n))
	ok(root.get_visible_rect().grow(1.).encloses(call._col.get_global_rect()),"Receipt in bounds")
	if _device=="tall" and n in [0,5]: await snap("night_bus_receipt%d"%n)
	if not await press("Continue",call): return false
	await wait_n()
	if n==0:
		gs.shore.plaza = {"step":4,"lead":0,"end":0}
		if not ok(Film.bring(gs,"bea") and Witness.present(gs)=="bea","A walking friend takes priority"): return false
	return ok(not gs.is_ui_locked(),"Street after receipt")


func _seats() -> void:
	for zone: String in Film.Book.CASES: gs.shore[zone]={"step":4,"lead":0,"end":1}
	gs.game_beaten = true
	gs.line_ending_seen = true
	if not ok(Film.bring(gs,"alma"),"Invite Alma to the last train"): return
	var old: Dictionary = gs.line_history.duplicate(true)
	main._check_ending(true)
	await wait_n()
	var finale := main.get_node_or_null("UILayer/LastTrain")
	if not ok(finale and not button(finale,"AskFriend"),"Start at a closed seat"): return
	await _fit(finale)
	for n in 6:
		if not await press("Seat%d"%(n+1),finale): return
		var keep: bool = old[Line.ORDER[n]]=="V"
		var ticket: String = finale._line.text
		ok(ticket.contains(Line.CHAPTERS[n].tape if keep else Line.CHAPTERS[n].cut),"Original fate on ticket")
		audit(finale,"ticket "+str(n))
		if not await press("AskFriend"): return
		audit(finale,"reply "+str(n))
		if not ok(finale._line.text.contains(Witness.words("alma",n,keep)) and audio.on_air=="","Listen to Alma"): return
		if n==5: await snap("night_bus_nine_"+_device)
		if not await press("AskFriend"): return
		ok(finale._line.text==ticket and (keep or audio.on_air==""),"Only an owned voice may play")
	if not await press("Doors"): return
	if button(finale,"Skip"): await press("Skip",finale)
	await wait_n()
	if not await press("Keep exploring"): return
	ok(not gs.is_ui_locked() and gs.line_history==old,"No rewritten tickets")
