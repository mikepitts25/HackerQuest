extends "res://tests/route_driver.gd"
## Find the bell before and after the letter. Drive the route, action
## and camera on the actual map. No extra saved flag is needed.
const PS := preload("res://scripts/nightline/shore/postscript.gd")
const Mail := PS.Mail
const Book := Mail.Book
const Journey := preload("res://scripts/nightline/journey.gd")
const SIZES := [Vector2i(360,640),Vector2i(393,852),Vector2i(600,800)]
var _images := false
var _nav: Node
var _lens: Camera3D


func scenario() -> void:
	_images = DisplayServer.get_name()!="headless"
	_nav = root.get_node("Navigation")
	for edition in 2:
		gs.new_game()
		gs.line_started = true
		gs.is_new_game = false
		gs.last_district = "plaza"
		gs.reputation = gs.max_reputation()
		gs.street_seed = 13
		gs.day = 3
		gs.energy = 0
		gs.reduced_motion = edition==1
		gs.defeated_crew_bosses.assign(GameData.RIOT_CREW_BY_DISTRICT.values())
		gs.status_seen = gs.status_index()
		for z in Book.STOPS: gs.line_history[z]="$" if (Book.STOPS.find(z)+edition)%2 else "V"
		for z in PS.TITLES: gs.shore[z]={"step":3,"lead":edition}
		if not ok(gs.save_game(),"Late save"): return
		change_scene_to_file("res://scenes/iso/iso_main.tscn")
		await scene_changed
		main = current_scene
		hud = main.hud
		hud.close_blocking_ui()
		_lens = main.player.get_node("Camera3D")
		for zone: String in PS.TITLES:
			if main.current_district_id!=zone:
				main.go_to(zone,"from_corp" if zone=="corp_datacenter" else "fast_travel")
			await wait_n(9)
			if not await _deliver(zone,edition): return
			if not await _walk(zone,edition): return
		if not ok(gs.load_game() and gs.night_bells.size()==6 and gs.owns_pet("cat") and gs.owns_cosmetic("hat_conductor"),"Six original rewards persist"): return
		for z in PS.TITLES: ok(PS.ready(gs,z),"Replays after load "+z)
		current_scene.queue_free()
		await wait_n(9)
	print("POSTSCRIPTS PASSED")


func _deliver(zone: String, edition: int) -> bool:
	var district: Node3D = main.world_container.get_child(0)
	var life: Node3D = district.get_node("ReturnMail")
	var dc := zone=="corp_datacenter"
	if not ok(not life.perch and not PS.ready(gs,zone),zone+" dormant"): return false
	if not dc and edition:
		if not ok(gs.recover_bell(zone) and not life.perch,"Bell first "+zone): return false
	if not ok(Mail.advance(gs,zone,zone,Book.host(zone),3,edition),"Reply "+zone): return false
	if not dc and edition==0:
		if not ok(not life.perch,"Letter first "+zone): return false
		if zone=="plaza":
			main.open_mail()
			await wait_n()
			if not await press("Letter_plaza") or not await press("FindBell"): return false
			if not ok(button(main,"Bell_plaza")!=null,"Missing bell opens the trail"): return false
			if not await press("Back to the street"): return false
		if not ok(gs.recover_bell(zone),"Original bell "+zone): return false
	await wait_n(5)
	if not ok(PS.ready(gs,zone) and life.perch and life.perch.toy.side==edition,zone+" edition"): return false
	var spot: Area3D = Journey.find(district,"postscript")
	if not ok(spot and spot==life.perch.port and life.perch.is_processing()!=gs.reduced_motion,zone+" one physical venue"): return false
	life.perch.perform()
	if not ok(not gs.is_ui_locked(),zone+" cannot open at distance"): return false
	return true


func _walk(zone: String, edition: int) -> bool:
	var evidence: Array = [gs.shore.duplicate(true),gs.line_history.duplicate(true),gs.energy,gs.day,gs.cash]
	var district: Node3D = main.world_container.get_child(0)
	var spot: Area3D = Journey.find(district,"postscript")
	main.open_mail()
	await wait_n()
	if not await press("Letter_"+zone) or not await press("SeePS"): return false
	var guard := 1320
	while main.player.route.walking and guard>0:
		await physics_frame
		guard -= 1
	await wait_n(8)
	if not ok(main.player._current==spot and guard>0,"Walk "+zone+" at "+str(main.player.global_position)): return false
	if _images and edition==1: await snap("perch_"+zone)
	var before := [_lens.transform,_lens.size,_lens.v_offset,hud.modulate]
	if not await press("ActionButton",hud): return false
	await wait_n(8)
	var page: Control = main.get_node_or_null("UILayer/Postscript")
	if not ok(page and _nav.page()==page and gs._ui_locks==1,zone+" one scope"): return false
	var runner: Vector3 = main.player.global_position
	if not ok(root.gui_get_focus_owner()==button(page,"Cue"),zone+" focused"): return false
	ok(page.is_processing()!=gs.reduced_motion and page._toy.focused,"Motion preference")
	for cue in 3:
		if _images:
			root.size = SIZES[(cue+int(edition>0))%3]
			await wait_n(10)
			if root.size==SIZES[1]:
				var m := page.get_child(0) as MarginContainer
				m.add_theme_constant_override("margin_top",126)
				m.add_theme_constant_override("margin_bottom",79)
		await wait_n(27)
		var stage: Node3D = page._toy.primary
		var pose := stage.transform
		await wait_n(6)
		ok(page._toy.cue==cue and page._line.text==PS.CUES[zone][edition][cue][1],"Choice caption")
		if gs.reduced_motion: ok(pose==stage.transform and not page.is_processing(),zone+" holds")
		ok(_lens.has_meta("music_box") and page._window.size.y>215.,zone+" room for the stage")
		for node: Control in [page._name,page._line,page._cue,button(page,"LeaveShow")]:
			ok(root.get_visible_rect().grow(1).encloses(node.get_global_rect()),"Safe "+zone+" "+str(node))
			if node is Button: ok(node.size.y>=78.,"Tap height")
		if _images and cue==2: await snap("postscript%d_"%edition+zone)
		if not await press("Cue",page): return false
	if not ok(page._toy.cue==0 and runner.is_equal_approx(main.player.global_position),"Replay in place"): return false
	if edition:
		for down in [true,false]:
			var k := InputEventKey.new()
			k.keycode = KEY_ESCAPE
			k.pressed = down
			root.push_input(k,true)
			await process_frame
	else:
		if not await press("LeaveShow",page): return false
	await wait_n(12)
	ok(not _lens.has_meta("music_box") and _lens.transform.is_equal_approx(before[0]) and is_equal_approx(_lens.size,before[1]) and is_equal_approx(_lens.v_offset,before[2]),"Previous camera "+zone)
	ok(hud.modulate==before[3] and not gs.is_ui_locked() and not main.player.route.walking,"Back in street "+zone)
	return ok(evidence==[gs.shore,gs.line_history,gs.energy,gs.day,gs.cash],"Free with no history changes "+zone)
