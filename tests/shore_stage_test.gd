extends "res://tests/portrait_test.gd"
## Play all eight exhibits in a still and a moving mode. The miniature has
## a separate world and its own input, including a non-drag rotation control.
const Book := preload("res://scripts/nightline/shore/addresses.gd")
const Mail := preload("res://scripts/nightline/shore/mail.gd")
var nav: Node
var page: Control


func scenario() -> void:
	gs.line_started = true
	gs.last_district = "plaza"
	gs.reputation = gs.max_reputation()
	gs.street_seed = 13
	gs.status_seen = gs.status_index()
	gs.defeated_crew_bosses.assign(GameData.RIOT_CREW_BY_DISTRICT.values())
	for z in Book.STOPS: gs.line_history[z]="V"
	nav = root.get_node("Navigation")
	change_scene_to_file("res://scenes/iso/iso_main.tscn")
	await scene_changed
	main = current_scene
	hud = main.hud
	var titles := {}
	for z: String in Book.ZONES:
		var record: String = main.DISTRICT_MUSIC[z]
		ok(not titles.has(record) and audio.SCORES.has(record),"Unique original record for "+z)
		titles[record] = true
	for device: String in SIZES:
		_device = device
		root.size = SIZES[device]
		gs.reduced_motion = device!="tablet"
		gs.music_vol = 0. if device=="tall" else .62
		audio.apply_volumes()
		await wait_n()
		for zone: String in Book.CASES:
			var j := Book.CASES.find(zone)
			if device=="compact": gs.shore[zone]={"step":4,"lead":0,"end":j%2}
			if device=="tall": gs.shore[zone]={"step":4,"lead":1,"end":1-j%2}
			if device=="tablet": gs.shore.clear()
			main.go_to(zone,"from_corp" if zone=="corp_datacenter" else "fast_travel")
			await wait_n()
			await _stage(zone)
			if failures: return
	if failures==0: print("RETURN MAIL SHOWS PASSED")


func _stage(zone: String) -> void:
	var record: String = main.DISTRICT_MUSIC[zone]
	if not ok(record==audio.current_track(),"Local music "+zone): return
	var first: Vector3 = main.player.global_position
	var lens: Transform3D = main._street_camera.transform
	var stored: Dictionary = gs.shore.duplicate(true)
	page = load("res://scripts/nightline/shore/post_office.gd").new()
	main.get_node("UILayer").add_child(page)
	page.open(main,"post_"+Book.host(zone))
	await wait_n()
	if not await press("Watch",page): return
	var show := page.find_child("Showcase",true,false)
	if not ok(show and button(page,"Encore")!=null and show.model.side==Mail.ending(gs.shore,zone),"Actual outcome on stage "+zone): return
	if _device=="tall":
		var frame: MarginContainer = page.root_col.get_parent()
		frame.add_theme_constant_override("margin_top",126)
		frame.add_theme_constant_override("margin_bottom",79)
		await wait_n()
	var area: Rect2 = page.root_col.get_global_rect()
	ok(root.get_visible_rect().grow(1.).encloses(area),"Fits window "+_device)
	if _device=="tall": ok(area.position.y>=126 and area.end.y<=root.get_visible_rect().end.y-78,"Synthetic cutout")
	audit(page,"close-up "+zone)
	var stage_area: Rect2 = show.get_global_rect()
	ok(stage_area.size.y>=400. and not stage_area.intersects(button(page,"Turn0").get_global_rect()),"Uncovered stage "+zone)
	ok(show.is_processing()!=gs.reduced_motion,"Motion setting "+zone)
	if gs.reduced_motion:
		var at: Vector3 = show._train.position if show._train else Vector3.ZERO
		await wait_n(3)
		ok(not show._train or show._train.position==at,"Frozen railway "+zone)
	ok(show._view.own_world_3d and show._view.find_world_3d()!=root.find_world_3d(),"No city objects in showcase")
	ok(root.gui_get_focus_owner()==button(page,"Encore"),"First focus on the show")
	if _device=="compact": await snap("mail_show_"+zone)
	if not await press("Turn2",page): return
	ok(show.spin>.26,"Turn with a single press")
	if not await press("Turn1",page): return
	ok(is_zero_approx(show.spin),"Centre the show")
	await _drag(show)
	ok(show.spin>.26,"Turn with a drag")
	if not await press("Encore",page): return
	await wait_n(9)
	ok(show.up and show._lift>0. and show._cloud.visible,"Effects on "+zone)
	if _device=="compact" or (_device=="tall" and zone=="home") or (_device=="tablet" and zone=="drowned_quarter"):
		await snap(_device+"_encore_"+zone)
	if not await press("Track1",page): return
	ok(audio.current_track()==show._mixes[1] and show._score.text.contains(show._mixes[1].capitalize().to_upper()),"Second record on air "+zone)
	ok(show._score.text.contains("MUTED")==(_device=="tall"),"Respect mute")
	if not await press("Track0",page): return
	ok(audio.current_track()==record,"First record returns")
	if not await press("Encore",page): return
	ok(not show.up,"Effects off")
	if not await press("MailBack",page) or not await press("MailBack",page): return
	ok(not gs.is_ui_locked() and not is_instance_valid(show),"No hidden active stage")
	ok(first.distance_to(main.player.global_position)<.091 and main._street_camera.transform.is_equal_approx(lens),"Camera and street restored "+zone)
	ok(gs.shore==stored,"Free play never rewrites an outcome")


func _drag(show: Control) -> void:
	var p := show.get_global_rect().get_center()
	for down in [true,false]:
		var click := InputEventMouseButton.new()
		click.button_index = MOUSE_BUTTON_LEFT
		click.pressed = down
		click.position = p
		click.global_position = p
		root.push_input(click,true)
		await process_frame
		if down:
			var motion := InputEventMouseMotion.new()
			motion.button_mask = MOUSE_BUTTON_MASK_LEFT
			motion.relative = Vector2(69,0)
			p += motion.relative
			motion.position = p
			motion.global_position = p
			root.push_input(motion,true)
			await process_frame
	await wait_n(3)
