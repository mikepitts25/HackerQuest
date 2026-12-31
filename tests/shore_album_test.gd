extends "res://tests/route_driver.gd"
## Real routes, not teleports to the counter. Verify that a camera can
## neither summon a witness to the book nor stand in for the right visitor.
const Film := preload("res://scripts/nightline/shore/film.gd")
const Book := Film.Book
const Rounds := preload("res://scripts/nightline/shore/rounds.gd")
const Journey := preload("res://scripts/nightline/journey.gd")
const Schema := preload("res://scripts/save_schema.gd")
var nav: Node
var live := false


func scenario() -> void:
	nav = root.get_node("Navigation")
	live = DisplayServer.get_name()!="headless"
	gs.line_started = true
	gs.last_district = "plaza"
	gs.reputation = gs.max_reputation()
	gs.defeated_crew_bosses.assign(GameData.RIOT_CREW_BY_DISTRICT.values())
	gs.status_seen = gs.status_index()
	gs.street_seed = 182
	gs.energy = 0
	gs.upgrades.append("hoverboard")
	var answers := {}
	for i in Book.ZONES.size():
		var zone: String = Book.ZONES[i]
		var visitor := Book.visitor(zone)
		ok(Film.destination(visitor)==zone and Film.home_of(visitor)!=zone,"Distinct visitor "+zone)
		ok(not Film.bring(gs,visitor),"Wait for recruitment")
		for path: Array in Film.PICTURES[zone].answers:
			ok(path.size()==3 and not answers.has(path[2]),"Unique print and caption")
			answers[path[2]] = true
		ok(not Schema.valid({"day":1,"cash":33,"shore":{"photos":{zone:0}}}),"Recruitment required for saved print")
	ok(answers.size()==20,"Two outcomes per scene")
	for z: String in Book.STOPS: gs.line_history[z] = "$" if z=="corp_row" else "V"
	for z: String in Book.CASES: gs.shore[z] = {"step":4,"lead":0,"end":1}
	gs.tide = {"step":7,"route":"pumps","ending":"broadcast","partner":"paz","together":true,"dials":[]}
	var history: Dictionary = gs.line_history.duplicate()
	var wallet := _wallet()
	if not ok(gs.save_game(),"Save album input"): return
	gs.reduced_motion = true
	if live: root.size = Vector2i(393,852)
	change_scene_to_file("res://scenes/iso/iso_main.tscn")
	await scene_changed
	main = current_scene
	hud = main.hud
	await wait_n(9)
	for i in Book.ZONES.size():
		var zone: String = Book.ZONES[i]
		if live and i==3: root.size = Vector2i(360,640)
		if live and i==7: root.size = Vector2i(600,800)
		gs.reduced_motion = i%2==0
		gs.stats_changed.emit()
		await wait_n()
		await _visit(zone,i)
		if failures: return
	if not ok(gs.load_game() and gs.line_history==history,"Manifest intact on reload"): return
	ok(Film.count(gs.shore)==10 and wallet==_wallet() and not gs.shore.has("visits"),"Free album, normal encounters unused")
	var signs := {}
	for pattern in ["VVVVVV","$$$$$$","VV$V$V","V$VVV$"]:
		for n in 6: gs.line_history[Book.STOPS[n]] = pattern[n]
		signs[Film.signoff(gs)] = true
	ok(signs.size()==4 and gs.load_game(),"Pix remembers sold, saved and mixed outcomes")
	for bad in [4,{"nowhere":0},{"market":-1},{"home":1.1},{"underpass":"Moss"}]:
		var data: Dictionary = gs._read_save(0)
		data.shore.photos = bad
		ok(not Schema.valid(data),"Reject "+str(bad))
	ok(Film.count(gs.shore)==10 and not gs.is_ui_locked(),"Street restored with the album")
	if not failures: print("RETURN MAIL ALBUM PASSED")


func _wallet() -> Array:
	return [gs.day,gs.cash,gs.heat,gs.energy,gs.cpu,gs.level,gs.xp,gs.active_jobs.duplicate(true)]


func _page() -> Control:
	return main.get_node_or_null("UILayer/PostOffice")


func _arrive(key: String) -> bool:
	await wait_n(8)
	var guard := 1320
	while main.player.route.walking and guard>0:
		guard -= 1
		await physics_frame
	await wait_n()
	var dest := Journey.find(main.world_container.get_child(0),key)
	if not ok(dest!=null and not gs.is_ui_locked() and main.player._current==dest,"Arrive at "+key+" in "+main.current_district_id+" near "+str(main.player.global_position)): return false
	if not await press("ActionButton",hud): return false
	for tick in 90:
		if not main.player.crossing: break
		await physics_frame
	await wait_n()
	return true


func _visit(zone: String, i: int) -> void:
	var visitor := Book.visitor(zone)
	var guest := Book.guest(zone)
	print("PRINT ",zone," ",visitor," + ",guest)
	if not await press("QuestsButton",hud) or not await press("MailJournal",hud): return
	if not await press("MailCrew" if i%2==0 else "MailTonight"): return
	if not await press("PhotoAlbum"): return
	if not ok(nav.page()==_page() and gs._ui_locks==1,"One modal"): return
	if live and i in [0,4,8]: await snap("album_list_"+zone)
	if not await press("Photo_"+zone): return
	if not ok(not _page().can_take_photo(zone),"A book is not a street visit"): return
	if live and i in [0,4,8]: await snap("album_plan_"+zone)
	if not await press("BringFriend"): return
	if not ok(Film.active(gs)==visitor,"Bring "+visitor): return
	if not await press("VisitPair"): return
	if zone=="corp_datacenter":
		if not await _arrive("passage_corp_datacenter"): return
		if not ok(main.current_district_id==zone,"Into the archive"): return
		if not await press("QuestsButton",hud) or not await press("MailJournal",hud): return
		if not await press("MailTonight") or not await press("Knock_hex"): return
	if not await _arrive("post_"+("stamp" if zone=="home" else guest)): return
	if not ok(_page() and _page().can_take_photo(zone) and Film.together(gs,zone),"Two people in "+zone): return
	var companion: Node = main.world_container.get_child(0).get_node("Company")
	ok(companion._ally==visitor and companion._rig!=null,"Walking model present")
	if live and i in [1,6,9]: await snap("album_invite_"+zone)
	if not await press("MeetPair"): return
	for bad in [[zone,"wrong",visitor,0],[zone,guest,"wrong",1],[zone,guest,visitor,-1],["other",guest,visitor,0]]:
		ok(not Film.take(gs,bad[0],zone,bad[1],bad[2],bad[3]),"Stale scene blocked")
	if live and i in [0,4,8]: await snap("album_meet_"+zone)
	if i==0:
		var old := _wallet()
		var failed: String = ProjectSettings.globalize_path(gs.SAVE_PATH+".new")
		if not ok(DirAccess.make_dir_absolute(failed)==OK,"Set up failed save"): return
		var attempted := await press("Moment1")
		ok(DirAccess.remove_absolute(failed)==OK,"Release failed save")
		if not ok(attempted and _page()._status.visible and Film.count(gs.shore)==0 and _wallet()==old,"No print on write failure"): return
		if live: await snap("album_save_error")
	if not await press("Moment%d"%(i%2)): return
	if not ok(Film.choice(gs.shore,zone)==i%2 and Film.count(gs.shore)==i+1 and Rounds.picked(gs,zone)==-1,"One picture, no side effects"): return
	var image := _page().find_child("Exposure",true,false) as TextureRect
	if not ok(image and image.texture and image.texture.get_size().aspect()>1.4,"Landscape art"): return
	if gs.reduced_motion: ok(image.modulate==Color.WHITE,"Still print")
	await wait_n(32)
	ok(image.modulate==Color.WHITE,"Developed print")
	ok(not Film.take(gs,zone,zone,guest,visitor,1-i%2),"No overwrite")
	if live: await snap("album_print_"+zone)
	if i==9:
		if not await press("PixPhoto"): return
		if live: await snap("album_bonus")
		if not await press("ClosePrint") or not await press("Photo_market") or not await press("NextPrint"): return
		if not await press("ClosePrint") or not await press("MailBack"): return
	else:
		if not await press("ClosePrint"): return
	if not ok(not button(_page(),"MeetPair"),"Meeting is complete"): return
	if not await press("MailBack"): return
	await wait_n()
	ok(not gs.is_ui_locked() and not _page(),"Back to street")
