extends "res://tests/portrait_test.gd"
## Walk the same four nights on all ten maps. Each window and its close-up
## must show the same object and remain legible on a compact screen.
const Book := preload("res://scripts/nightline/shore/addresses.gd")
const Rounds := preload("res://scripts/nightline/shore/rounds.gd")
var seen := {}
var page: Control


func scenario() -> void:
	gs.line_started = true
	gs.last_district = "plaza"
	gs.reputation = gs.max_reputation()
	gs.defeated_crew_bosses.assign(GameData.RIOT_CREW_BY_DISTRICT.values())
	gs.status_seen = gs.status_index()
	gs.street_seed = 57
	gs.voice_vol = 0.
	change_scene_to_file("res://scenes/iso/iso_main.tscn")
	await scene_changed
	main = current_scene
	hud = main.hud
	_device = "compact"
	root.size = SIZES[_device]
	for zone: String in Book.ZONES:
		if zone!="plaza": main.go_to(zone,"from_corp" if zone=="corp_datacenter" else "fast_travel")
		await wait_n()
		for day in range(1,5):
			gs.day = day
			gs.reduced_motion = day%2==1
			gs.energy = gs.max_energy
			gs.stats_changed.emit()
			await wait_n()
			await _display(zone)
			if failures: return
	ok(seen.size()==40,"Forty different props")
	if not failures: print("RETURN MAIL WINDOWS PASSED")


func _display(zone: String) -> void:
	var road: Node = main.world_container.get_child(0).get_node("ReturnMail")
	var card := Rounds.card(zone,gs.day,gs.street_seed)
	var prop: String = road.display.item
	if not ok(road._card==card and not seen.has(prop) and road.display.side==-1,"Unique item "+prop): return
	seen[prop] = true
	var who := Book.guest(zone) if zone!="home" else "stamp"
	page = load("res://scripts/nightline/shore/post_office.gd").new()
	main.get_node("UILayer").add_child(page)
	page.open(main,"post_"+who)
	await wait_n()
	if zone=="home" and not await press("CallIda"): return
	await _detail(prop)
	if not failures and card==2: await snap("todays_"+zone)
	var which: int = gs.day%2
	if not await press("Answer%d"%which,page): return
	if not ok(road.display.item==prop and road.display.side==which,"Updated item on the street"): return
	await _detail(prop)
	if zone=="home" and not await press("MailBack",page): return
	if not await press("MailBack",page): return
	ok(not gs.is_ui_locked(),"Street released")


func _detail(prop: String) -> void:
	await wait_n()
	var detail := page.find_child("Tonight",true,false)
	if not ok(detail and detail.prop.item==prop and detail.prop.side==Rounds.picked(gs,main.current_district_id),"Matched close-up "+prop): return
	ok(detail.is_processing()!=gs.reduced_motion,"Motion setting")
	var frame: Control = page.body.get_node("Postcard")
	ok(frame.get_global_rect().grow(1.).encloses(detail.get_global_rect()),"Within card")
	for label: Label in frame.find_children("*","Label",true,false):
		ok(not detail.get_global_rect().intersects(label.get_global_rect()),"Object clears "+label.text)
	audit(page,prop)
	if DisplayServer.get_name()=="headless": return
	await RenderingServer.frame_post_draw
	var image: Image = detail.view.get_texture().get_image()
	var box := image.get_used_rect()
	if not ok(box.size.x>37 and box.size.y>35 and Rect2i(Vector2i.ZERO,image.get_size()).grow(-1).encloses(box),"Silhouette "+prop+" "+str(box)): return
	if OS.get_environment("HQ_WINDOW_PROOF")=="1":
		image.save_png(QA.output("%s_%s.png"%[prop,detail.prop.side]))
