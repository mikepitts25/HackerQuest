extends "res://tests/portrait_test.gd"
## Audit the real modal at each supported aspect. This uses synthetic insets
## and a desktop render. Walking to each prop is covered in shore_play_test.
const Mail := preload("res://scripts/nightline/shore/mail.gd")
const Book := Mail.Book
const Solver := preload("res://tests/shore_solver.gd")
var nav: Node
var page: Control


func scenario() -> void:
	nav = root.get_node("Navigation")
	gs.line_started = true
	gs.last_district = "plaza"
	gs.reputation = gs.max_reputation()
	gs.defeated_crew_bosses.assign(GameData.RIOT_CREW_BY_DISTRICT.values())
	gs.reduced_motion = true
	gs.street_seed = 13
	gs.status_seen = gs.status_index()
	gs.voice_vol = 0.
	change_scene_to_file("res://scenes/iso/iso_main.tscn")
	await scene_changed
	main = current_scene
	hud = main.hud
	await wait_n()
	for device: String in SIZES:
		_device = device
		root.size = SIZES[device]
		await wait_n()
		var rect := root.get_visible_rect()
		if not ok(absf(rect.size.aspect()-Vector2(SIZES[device]).aspect())<.015, "Aspect ratio "+device): return
		gs.shore = {}
		gs.line_history = {}
		gs.energy = gs.max_energy
		main.go_to("plaza","night_line")
		await wait_n()
		gs.line_history["plaza"] = "V"
		await _open("")
		await _look("book")
		if not await press("Letter_plaza"): return
		await _look("notes")
		if not await press("MailBack") or not await press("MailTonight"): return
		await _look("tonight")
		if not await press("MailCrew"): return
		await _look("crew")
		if not await press("MailBack"): return
		if not ok(not gs.is_ui_locked(),"Book released"): return
		for i in Book.STOPS.size():
			gs.line_history[Book.STOPS[i]] = "$" if i%2 else "V"
		await _open("post_bea")
		await _look("talk")
		await _expanded()
		if not await press("AskMore"): return
		await _look("aside",device=="tall")
		if not await press("ResumeStory") or not await press("AcceptLetter"): return
		await _look("task",device=="compact")
		if not await press("MailBack"): return
		gs.energy = 0
		await _open("post_gus")
		await _look("witness")
		if not await press("StreetStory"): return
		await _look("short")
		ok(page.find_child("Answer1",true,false).disabled and button(page,"Answer0")!=null,"One free choice at zero energy")
		if not await press("Answer0"): return
		await _look("thanks",device=="compact")
		if not await press("ToStory") or not await press("Lead0"): return
		await _look("clue",device=="tablet")
		if not await press("MailBack"): return
		for i in Book.CASES.size():
			var zone: String = Book.CASES[i]
			var lead := i%2
			gs.shore[zone] = {"step":2,"lead":lead,"draft":Mail.Hands.fresh(zone,lead)}
			gs.shore.track = zone
			main.go_to(zone,"from_corp" if zone=="corp_datacenter" else "fast_travel")
			await wait_n(3)
			await _open("post_"+Book.host(zone))
			if not await press("Operate"): return
			await _look(zone,device=="compact" or zone in ["drowned_quarter","home","market"])
			if not await press("ReadClue"): return
			await _look("hint",device=="tall" and zone=="corp_row")
			if zone=="home":
				if not await press("Adjust3"): return
				ok(page.find_child("Readout",true,false).text.contains("try again"),"Miss leaves the next letter in the bag")
				await _look("wrong")
			for act in Solver.actions(zone,lead,gs.shore[zone].draft):
				if not await press("Adjust%d"%act): return
			await _look("won_"+zone,device=="compact")
			if not await press("ReadFinding"): return
			var clip := "Radio_"+Book.narrator(zone)+"_find"
			ok(audio.on_air=="" and page.find_child(clip,true,false).disabled,"Muted caption only")
			await _look("discovery_"+zone,zone=="underpass" or device=="tall" and zone=="home")
			if not await press("ReadChoices"): return
			await _look("preview_"+zone,device=="compact" and zone=="plaza")
			if not await press("Reply%d"%lead): return
			ok(root.gui_get_focus_owner()==button(page,"NotYet"),"Safe default before the permanent choice")
			await _look("confirm_"+zone,zone=="home")
			if not await press("SendLetter"): return
			await _look("sent_"+zone,zone in ["corp_row","plaza","home"])
			if not await press("ToStreet"): return
			if not ok(not gs.is_ui_locked(),"Return from "+zone): return
		await _open("")
		if not await press("MailCrew") or not await press("Invite_min"): return
		await _look("joined",device=="tall")
		if not await press("TalkAlong") or not await press("AskAlong"): return
		await _look("friend")
		if not await press("EndWalk") or not await press("PhotoAlbum"): return
		await _look("album")
		if not await press("Photo_plaza"): return
		await _look("pair",device=="tall")
		for j in 3:
			if not await press("MailBack"): return
		await _end()
		if failures: return
	if not failures: print("RETURN MAIL VIEWS PASSED")


func _open(key: String) -> void:
	page = load("res://scripts/nightline/shore/post_office.gd").new()
	main.get_node("UILayer").add_child(page)
	page.open(main,key)
	await wait_n()
	if _device=="tall":
		var frame: MarginContainer = page.root_col.get_parent()
		frame.add_theme_constant_override("margin_top",126)
		frame.add_theme_constant_override("margin_bottom",79)
		await wait_n()


func _look(id: String, capture := true) -> void:
	await wait_n(5)
	var scroll: ScrollContainer = page.body.get_parent()
	var area: Rect2 = page.root_col.get_global_rect()
	if _device=="tall": ok(area.position.y>=126 and area.end.y<=root.get_visible_rect().end.y-78,"Clear cutouts "+id)
	ok(root.get_visible_rect().grow(1.).encloses(area),"Inside window "+id)
	ok(scroll.get_h_scroll_bar().max_value<=scroll.size.x+1.,"No horizontal scroll "+id)
	ok(nav.page()==page and page.is_ancestor_of(root.gui_get_focus_owner()),"Modal focus "+id)
	if id in Book.CASES or id.begins_with("won_") or id=="hint":
		ok(scroll.get_v_scroll_bar().max_value<=scroll.size.y+1.,"Instrument fits "+_device+" "+id+" content "+str(scroll.get_v_scroll_bar().max_value)+" in "+str(scroll.size.y))
	audit(page,id)
	if capture and DisplayServer.get_name()!="headless": await snap(_device+"_mail_"+id)


func _expanded() -> void:
	var start := button(page,"AcceptLetter")
	start.text += "   /   Ask the people at the station about the missing ticket"
	for l: Label in page.body.find_children("*","Label",true,false):
		if l.text.length()>75: l.text += "  "+l.text.left(64)
	await wait_n(6)
	var scroll: ScrollContainer = page.body.get_parent()
	scroll.ensure_control_visible(start)
	await wait_n(4)
	ok(scroll.get_global_rect().grow(1.).encloses(start.get_global_rect()),"Long response reachable")
	audit(page,"expanded")


func _end() -> void:
	main._check_ending(true)
	if not main.has_node("UILayer/LastTrain"):
		gs.game_beaten = true
		gs.line_ending_seen = true
		main._check_ending(true)
	var finale := main.get_node_or_null("UILayer/LastTrain")
	if not ok(finale!=null,"End of line"): return
	await wait_n()
	for i in 6:
		if not await press("Seat%d"%(i+1),finale): return
		audit(finale,"seat "+str(i))
		ok(finale._line.text.count("\n")==1,"One reply with the passenger")
		if i==5: await snap(_device+"_mail_train")
	if not await press("Doors",finale): return
	await wait_n()
	if button(finale,"Skip"): await press("Skip",finale)
	await wait_n()
	audit(finale,"signoff")
	if not await press("Keep exploring",finale): return
	gs.game_beaten = false
	gs.line_ending_seen = false
