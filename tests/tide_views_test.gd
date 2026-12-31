extends "res://tests/portrait_test.gd"
## Real viewport sizes. The tall case also reserves a synthetic notch and
## home indicator. No hardware/device claim is made by this desktop check.
const Story := preload("res://scripts/nightline/tide/story.gd")


func scenario() -> void:
	gs.line_started = true
	gs.last_district = "plaza"
	# Match the visitor schedule in the street profile. Source and exported
	# screenshots should differ only if the rendered game changes.
	gs.street_seed = 13
	gs.reduced_motion = true
	gs.defeated_crew_bosses.append("byte_bully")
	# This layout fixture visits both alternative leads in succession.
	gs.defeated_crew_bosses.append("packet_jackal")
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
		gs.tide = {}
		main.go_to("plaza","from_low_tide")
		if not await press("MapButton",hud): return
		if not await press("Visit_low_tide",hud): return
		await wait_n()
		if not ok(main.current_district_id=="low_tide","Club on the travel board"): return
		await snap(device+"_tide_club")
		if not await press("ActionButton",hud): return
		var party := main.get_node_or_null("UILayer/Performance")
		if not ok(party and button(party,"Invite")==null,"No early guests"): return
		if device=="tall":
			party._box.add_theme_constant_override("margin_top",126)
			party._box.add_theme_constant_override("margin_bottom",79)
		await view(party,"tide_dance")
		_stage_bounds(party)
		if device=="compact":
			root.size = SIZES.tablet
			await wait_n()
			ok(is_zero_approx(main._street_camera.v_offset),"Resizing keeps the stage lens")
		if not await press("LeaveFloor",party): return
		if device=="compact":
			ok(main._street_camera.size>14.,"Return to a tablet view after a live resize")
			root.size = SIZES.compact
			await wait_n()
			ok(main._street_camera.size<12.5,"Restore compact city framing in place")
		if not await press("MapButton",hud): return
		if not await press("LocalMap",hud): return
		if not await press("MapPeople",hud): return
		var plan := hud.get_node("WalkingMap")
		await view(plan,"tide_people")
		if not await press("StationList",plan): return
		if not await press("Visit_kite_pier",hud): return
		await wait_n()
		if not ok(main.current_district_id=="kite_pier","Roof on the travel board"): return
		await snap(device+"_tide_pier")
		main.go_to("low_tide","fast_travel")
		main.open_tide("tide_rook")
		await wait_n()
		if not await press("AskMore"): return
		await _inspect("talk",true)
		if not await press("StartCase"): return
		await _inspect("mix",true)
		if not await press("TideBack"): return
		if not await press("TideBack"): return
		for instrument: String in ["tape","pumps","kite"]:
			gs.tide={"step":5 if instrument=="kite" else 3,"route":"pumps" if instrument=="pumps" else "tape",
				"dials":Story.Instrument.RESET[instrument].duplicate(),"partner":"rook","pinned":true}
			var task := Story.objective(gs.tide)
			main.go_to(task.zone,"fast_travel")
			if not ok(main.current_district_id==task.zone,"Arrive for "+instrument): return
			main.open_tide(task.key)
			await wait_n()
			if not await press("Operate"): return
			await _inspect(instrument,device=="tablet")
			if not await press("TideBack"): return
			if not await press("TideBack"): return
		gs.tide = {"step":7,"route":"tape","ending":"broadcast","partner":"paz","dials":[]}
		main.open_tide()
		await wait_n()
		if not await press("Recordings"): return
		await _inspect("archive",false)
		if not await press("TideBack"): return
		if not await press("TideCrew"): return
		if not await press("BringAlong"): return
		await _inspect("crew",true)
		if not await press("LocalStory"): return
		if not await press("AskLocal"): return
		await _inspect("aside",true)
		if not await press("EndAside"): return
		if not await press("TideTonight"): return
		await _inspect("tonight",true)
		if not await press("TideBack"): return
		ok(not gs.is_ui_locked(),"Return from journal")
		main.go_to("low_tide","fast_travel")
		await wait_n()
		if not await press("ActionButton",hud): return
		party = main.get_node("UILayer/Performance")
		if device=="tall":
			party._box.add_theme_constant_override("margin_top",126)
			party._box.add_theme_constant_override("margin_bottom",79)
		if not await press("Invite",party): return
		if not await press("Move1",party): return
		await view(party,"tide_trio")
		_stage_bounds(party)
		if not await press("LeaveFloor",party): return
		gs.reputation = gs.max_reputation()
		gs.defeated_crew_bosses.assign(GameData.RIOT_CREW_BY_DISTRICT.values())
		main.go_to("drowned_quarter","fast_travel")
		main.open_tide("tide_teo")
		await wait_n()
		await _inspect("sibling",true)
		if not await press("TideBack"): return
		gs.tide.kitchen = {"step":1,"pinned":true}
		main.go_to("darknet","fast_travel")
		main.open_tide("tide_kettle")
		await wait_n()
		if not await press("MakeBowl"): return
		for key in ["Add00","Add10","Add20","OrderHint"]:
			if not await press(key): return
		await _inspect("bowl",true)
		if not await press("TideBack"): return
		if not await press("TideBack"): return
		gs.tide.kitchen = {"step":3,"first":"corp_row","day":0,"served":0}
		main.go_to("corp_row","fast_travel")
		main.open_tide("tide_aya")
		await wait_n()
		if not await press("MakeBowl"): return
		var ticket := main.get_node("UILayer/Backstage").find_child("Ticket",true,false)
		for order: Array in Story.Kitchen.ORDERS:
			ticket.get_child(1).text = "“"+order[1]+"”"
			await wait_n(3)
			await _inspect("order",false)
		if not await press("TideBack"): return
		if not await press("TideBack"): return
		if failures: return
	if failures==0: print("TIDE VIEWS PASSED")


# Project each eight-beat phrase and the backing pair's longer turn,
# including the hands inside the combined arm meshes, against the stage.
func _stage_bounds(party: Control) -> void:
	var crowd: RefCounted = main.world_container.get_child(0)._crowd
	var camera: Camera3D = party._camera
	var cast := [party._hero]
	if party._together: cast.append_array(party._friends)
	else: cast.append_array(crowd._rigs.slice(0,2))
	var joints: Array[MeshInstance3D] = []
	for person: Dictionary in cast:
		joints.append(person.head)
		joints.append_array(person.arms)
		joints.append_array(person.feet)
	var room := root.get_visible_rect()
	room.position.y = button(party,"LeaveFloor").get_global_rect().end.y
	room.size.y = party._steps[0].get_parent().get_parent().get_parent().get_global_rect().position.y-room.position.y
	var previous: int = party._move
	for move in 3:
		party._move = move
		var bounds := Rect2(room.get_center(),Vector2.ZERO)
		var samples := 256 if not party._together and move==0 else 64
		for i in samples:
			party.pose(i*.125)
			if not party._together: crowd.pose(i*.125)
			for joint in joints:
				var box := joint.get_aabb()
				var pose := joint.global_transform
				for k in 8:
					bounds = bounds.expand(camera.unproject_position(pose*box.get_endpoint(k)))
		print("FRAMING ",_device," crew=",party._together," move=",move," ",bounds," in ",room)
		ok(room.grow(-3.).encloses(bounds),"Dancers clear the frame and controls "+_device+" move "+str(move))
	party._move = previous
	party.pose(1.34)
	crowd.pose(1.34)


func _inspect(key: String, capture: bool) -> void:
	var scope := main.get_node("UILayer/Backstage")
	var frame: MarginContainer = scope._root.get_parent()
	if _device=="tall":
		frame.add_theme_constant_override("margin_top",126)
		frame.add_theme_constant_override("margin_bottom",79)
	await wait_n()
	var required: String = {"archive":"Radio_rook_intro","crew":"BringAlong","aside":"EndAside","tonight":"Find_jin","talk":"StartCase","order":"Serve","bowl":"Serve","sibling":"TakeTin"}.get(key,"CheckSignal")
	if not ok(scope.find_child(required,true,false)!=null,"On the expected page "+key): return
	var content: Rect2 = scope._root.get_global_rect()
	if _device=="tall":
		ok(content.position.y>=126 and content.end.y<=root.get_visible_rect().end.y-78,"Clear simulated cutout "+key)
	audit(scope,key)
	var scroll: ScrollContainer = scope._body.get_parent()
	ok(scroll.get_h_scroll_bar().max_value<=scroll.size.x+1.,"No horizontal scroll "+key)
	if key in ["pumps","tape","kite","mix"]:
		ok(scroll.get_v_scroll_bar().max_value<=scroll.size.y+1.,"All controls fit "+key)
		var primary := button(scope,"CheckSignal")
		ok(content.encloses(primary.get_global_rect()),"Primary action fits "+key)
	if key in ["order","bowl"]:
		ok(scroll.get_v_scroll_bar().max_value<=scroll.size.y+1.,"Ticket and controls fit "+key)
		ok(content.encloses(scope.find_child("Serve",true,false).get_global_rect()),"Full cook button "+key)
	if capture: await snap(_device+"_tide_"+key)
	if key=="talk":
		# Deliberately lengthen the caption and reply and force a reflow.
		var action := button(scope,"StartCase")
		action.text += "  ·  I want to hear what was on each channel first."
		for l: Label in scope._body.find_children("*","Label",true,false):
			if l.text.length()>75: l.text += "  "+l.text.left(42)
		await wait_n()
		scroll.ensure_control_visible(action)
		await wait_n()
		ok(scroll.get_global_rect().grow(1.).encloses(action.get_global_rect()),"Expanded dialogue stays reachable")
		audit(scope,"expanded")
