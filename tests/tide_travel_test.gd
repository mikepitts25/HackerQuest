extends "res://tests/route_driver.gd"
## Production street routing, motion and hardware across the after-hours
## locations. This fixture owns an isolated operator and never exports a save.
const SPOTS := ["plaza","market","underpass","corp_row","darknet","drowned_quarter","low_tide","kite_pier"]
const Story := preload("res://scripts/nightline/tide/story.gd")
const Journey := preload("res://scripts/nightline/journey.gd")
const Meet := preload("res://scripts/nightline/tide/meetings.gd")


func scenario() -> void:
	gs.line_started = true
	gs.last_district = "low_tide"
	gs.reputation = gs.max_reputation()
	gs.defeated_crew_bosses.assign(GameData.RIOT_CREW_BY_DISTRICT.values())
	gs.tide = {"step":7,"route":"tape","ending":"private","partner":"paz","dials":[]}
	ok(gs.save_game() and gs.load_game(),"Load an operator in a side stop")
	change_scene_to_file("res://scenes/iso/iso_main.tscn")
	await scene_changed
	main = current_scene
	hud = main.hud
	await wait_n(9)
	if not ok(main.current_district_id=="low_tide" and audio.current_track()=="afterimage","Re-enter club and hear Afterimage"): return
	await _party()
	if failures>0: return
	await _team()
	if failures>0: return
	await _boards()
	if failures>0: return
	await _passages()
	if failures>0: return
	await _lights()
	if failures>0: return
	await _visitors()
	if failures==0: print("TIDE TRAVEL PASSED")


func _party() -> void:
	var venue: Node3D = main.world_container.get_child(0)
	var camera: Camera3D = main.get_node("Player/Camera3D")
	var home := camera.transform
	var last: Vector3 = main.player.global_position
	var board: Node = main.player._board
	var nav := root.get_node("Navigation")
	var snapshot: Dictionary = gs.tide.duplicate(true)
	var crowd: RefCounted = venue._crowd
	var faces := {}
	var floor_layout := []
	for person: Dictionary in crowd._rigs:
		var fan: Node3D = person.body.get_parent()
		faces[fan.get_meta("portrait","")] = true
		floor_layout.append(fan.transform)
	ok(faces.size()==12 and crowd._pieces.size()==5,"Twelve unique looks share five batches")
	_check_crowd(crowd,12)
	if not ok(main.player._current==Journey.find(venue,"tide_floor"),"Arrive inside the dance circle"): return
	if not await press("ActionButton",hud): return
	await wait_n()
	var party := main.get_node_or_null("UILayer/Performance")
	if not ok(party and nav.page()==party and gs._ui_locks==1,"Dance floor owns input"): return
	ok(camera.projection==Camera3D.PROJECTION_PERSPECTIVE and not main.player.visible,"See the stage at eye level")
	ok(party._friends.size()==2 and not party._friends[0].body.is_visible_in_tree(),"Start solo")
	_check_crowd(crowd,2)
	ok(root.gui_get_focus_owner()==button(party,"Move0"),"Focus the current step")
	gs.touch_vector = Vector2.RIGHT
	await snap("floor_solo")
	gs.touch_vector = Vector2.ZERO
	ok(last.is_equal_approx(main.player.global_position),"Street controls locked during a set")
	if not await press("Spin_skywire",party): return
	if not await press("Move1",party): return
	if not await press("Invite",party): return
	ok(audio.current_track()=="skywire" and venue._move==1,"Select record and lights")
	ok(party._friends[1].body.is_visible_in_tree(),"Friends arrive")
	_check_crowd(crowd,0)
	await snap("floor_glide")
	var first: Transform3D = party._hero.body.transform
	party.pose(1.81)
	ok(not first.is_equal_approx(party._hero.body.transform),"Glide changes the actual pose")
	if not await press("Move2",party): return
	await snap("floor_hands")
	if not await press("Invite",party): return
	ok(not party._friends[1].body.is_visible_in_tree(),"Dismiss guests")
	_check_crowd(crowd,2)
	for down in [true,false]:
		var key := InputEventKey.new()
		key.keycode = KEY_ESCAPE
		key.pressed = down
		root.push_input(key,true)
		await process_frame
	await wait_n()
	ok(nav.page()==hud and not gs.is_ui_locked() and hud.modulate.a==1.,"Restore street input")
	ok(camera.projection==Camera3D.PROJECTION_ORTHOGONAL and camera.transform.is_equal_approx(home),"Restore street lens")
	ok(main.player.visible and main.player._board==board and board.is_visible_in_tree(),"Preserve loaner")
	ok(gs.tide==snapshot and audio.current_track()=="skywire","Return to the same partner and keep listening")
	ok(not venue._floor.has_node("Spotlight"),"No duplicate actors")
	_check_crowd(crowd,12)
	for i in floor_layout.size():
		var fan: Node3D = crowd._rigs[i].body.get_parent()
		ok(fan.transform.is_equal_approx(floor_layout[i]),"Restore floor position "+str(i))
	gs.reduced_motion = true
	gs.music_vol = 0.
	gs.tide = {"step":4,"partner":"paz","dials":[],"route":"tape"}
	gs.stats_changed.emit()
	if not await press("ActionButton",hud): return
	party = main.get_node("UILayer/Performance")
	if not await press("Invite",party): return
	_check_crowd(crowd,1)
	ok(party._friends.size()==1 and party._friends[0].body.is_visible_in_tree(),"Only Paz is available")
	await snap("floor_paz")
	if not await press("Spin_afterimage",party): return
	if not await press("Move0",party): return
	var still: Transform3D = party._hero.body.transform
	await wait_n(12)
	ok(party._hero.body.transform==still and not venue.is_processing() and gs.music_vol==0.,"Still poses and silent music retained")
	if not await press("LeaveFloor",party): return
	gs.tide = snapshot
	gs.reduced_motion = false
	gs.music_vol = .8
	gs.stats_changed.emit()
	ok(not gs.is_ui_locked() and nav.page()==hud,"Leave the floor by touch")


func _check_crowd(crowd: RefCounted, count: int) -> void:
	var visible := 0
	for rig: Dictionary in crowd._rigs:
		if rig.body.is_visible_in_tree(): visible += 1
	ok(visible==count and crowd._count==count,"Dancers in shot "+str(count))
	for parts in crowd._pieces:
		var shown: int = parts.batch.visible_instance_count
		if shown<0: shown = parts.batch.instance_count
		var expected := 0
		for joint: int in parts.joints:
			if joint<4*count: expected += 1
		ok(shown==expected and parts.count==expected,"Match accessories to the people on stage")
		if shown==0 or DisplayServer.get_name()=="headless": continue
		var joint: int = parts.joints[shown-1]
		var actual: Transform3D = parts.batch.get_instance_transform(shown-1)
		var pose: Transform3D = crowd._frames[joint]*parts.offsets[shown-1]
		ok(actual.is_equal_approx(pose),"Last piece follows its animated joint")


func _team() -> void:
	var venue: Node3D = main.world_container.get_child(0)
	if not ok(not venue.get_node("Company").visible,"Opt in before bringing an ally"): return
	main.open_tide()
	await wait_n()
	if not await press("TideCrew"): return
	if not await press("BringAlong"): return
	if not await press("LocalStory"): return
	if not await press("AskLocal"): return
	await snap("companion_talk")
	if not await press("EndAside"): return
	ok(root.gui_get_focus_owner()==button(main,"LocalStory"),"Focus returns from a local story")
	if not await press("TideBack"): return
	await wait_n()
	var friend: Node3D = venue.get_node("Company")
	if not ok(friend.visible and friend._ally=="paz" and friend._board.model=="paz","Paz rides a second board"): return
	if not await press("ActionButton",hud): return
	ok(not friend.visible,"Hide the street actor during a performance")
	if not await press("LeaveFloor"): return
	await wait_n(10)
	ok(friend.visible,"Meet again after leaving the floor")
	ok(gs.load_game() and gs.tide.together and not Story.invite(gs,"sena",true),"Remember the invitation and reject stale changes")
	gs.owned_pets.append("cat")
	gs.active_pet = "cat"
	gs.stats_changed.emit()
	main.go_to("plaza","from_low_tide")
	await wait_n()
	friend = main.world_container.get_child(0).get_node("Company")
	ok(not friend.visible and not friend._rig,"Paz is at the charging rack")
	ok(Story.partner(gs,"rook"),"Call Rook on foot")
	await wait_n(9)
	ok(friend.visible and not friend._board and main.player._pet,"On foot with the cat")
	if not await _walk("tide_paz"): return
	await wait_n(55)
	await snap("companion_station")
	var gap := friend.global_position.distance_to(main.player.global_position)
	ok(gap>1. and gap<3.,"Room to talk at the charging rack")
	var offset: Vector3 = friend.global_position-main.player._current.global_position
	ok(absf(offset.dot(main.player.SCREEN_RIGHT))>1.13,"Rook gives Paz room on camera")
	ok(Story.partner(gs,"paz"),"Paz takes the next stretch")
	main.go_to("underpass","fast_travel")
	await wait_n(10)
	friend = main.world_container.get_child(0).get_node("Company")
	if not ok(friend.visible and friend._board,"Meet on the other platform"): return
	var target := Journey.find(main.world_container.get_child(0),"tide_otis")
	if not ok(main.player.walk_to(target),"Set a route while following"): return
	var guard := 830
	var moving := false
	var furthest := 0.
	while main.player.route.walking and guard>0:
		guard -= 1
		await physics_frame
		var rider: Node3D = friend._board
		furthest = maxf(furthest,friend.global_position.distance_to(main.player.global_position))
		if not moving and rider._points.size()>8:
			moving = true
			await snap("companion_ride")
	# Keep the follower's detour around the operator and contact in view.
	# Then allow the last wake samples to decay at their normal lifetime.
	for i in 115:
		await physics_frame
		if i>=19 and friend._next>=friend._course.size() and friend._board._points.is_empty(): break
	ok(friend._next>=friend._course.size(),"Finish the detour at the pumps")
	ok(friend._board._points.is_empty() and gs.active_pet=="cat","Both settle without losing the pet")
	await snap("companion_pumps")
	ok(moving and guard>0 and main.player._current==target,"The companion does not steal the guide or the final action")
	ok(furthest<6.9,"Stay with the operator around corners")
	gs.reduced_motion = true
	gs.stats_changed.emit()
	gs.touch_vector = Vector2.LEFT
	for i in 16: await physics_frame
	gs.touch_vector = Vector2.ZERO
	ok(friend._board._points.is_empty() and friend._board._bank==0.,"Companion also honors reduced motion")
	ok(Story.partner(gs,"sena"),"Hand over to Sena")
	main.go_to("kite_pier","fast_travel")
	await wait_n()
	ok(not main.world_container.get_child(0).get_node("Company").visible,"Sena is already at the pier")
	main.go_to("market","fast_travel")
	await wait_n()
	friend = main.world_container.get_child(0).get_node("Company")
	ok(friend.visible and friend._ally=="sena","Sena comes along")
	main.open_tide()
	await wait_n()
	if not await press("TideCrew"): return
	if not await press("BringAlong"): return
	if not await press("TideBack"): return
	ok(not friend.visible and gs.combat_stats().charge==1,"Radio still helps")
	gs.reduced_motion = false
	gs.active_pet = ""
	gs.owned_pets.clear()
	ok(Story.partner(gs,"paz"),"Keep Paz on air")


func _boards() -> void:
	main.go_to("plaza","from_low_tide")
	await wait_n(7)
	var player: CharacterBody3D = main.player
	var last_pitch := .0
	ok(player._board and player._board.model=="loan","Loaner is visible")
	for deck: String in ["loan","hoverboard","maglev_board"]:
		if deck!="loan": gs.upgrades.append(deck)
		player.global_position = Vector3(24.03,0.,30.24)
		await wait_n(4)
		if not ok(player._board.model==deck,"Update visible board "+deck): return
		gs.touch_vector = Vector2.RIGHT
		for i in 12: await physics_frame
		gs.touch_vector = Vector2(.76,-.639)
		await snap("ride_"+deck)
		gs.touch_vector = Vector2.ZERO
		var board: Node3D = player._board
		if not ok(audio._motor and audio._motor.playing and audio._motor.bus=="SFX","One player motor "+deck): return
		var hum := audio._motor.stream as AudioStreamWAV
		ok(hum and hum.loop_mode==AudioStreamWAV.LOOP_FORWARD and hum.loop_end>110000,"Continuous hover effect")
		ok(audio._motor.pitch_scale>last_pitch,"Faster board raises pitch "+deck)
		last_pitch = audio._motor.pitch_scale
		ok(board._points.size()>2 and board._points.size()<=board.MAX_SAMPLES and board._path.get_surface_count()==1,"Bounded wake "+deck)
		ok(player._visual.position.y>.22,"Feet lifted above deck")
		for i in 33: await physics_frame
		ok(board._points.is_empty() and not board._jet.visible,"Coast to rest")
		ok(not audio._motor.playing and audio._throttle==0.,"Quiet at rest "+deck)
		if deck=="loan":
			audio.board_speed(6.75,.2)
			var under: float = audio._motor.volume_db
			audio.radio("paz_board")
			audio.board_speed(6.75,.1)
			ok(is_equal_approx(audio._motor.volume_db,under-12.),"Motor gives dialogue room")
			audio.stop_radio()
			var original: float = gs.sfx_vol
			gs.sfx_vol = 0.
			audio.apply_volumes()
			ok(not audio._motor.playing,"Effects mute cancels a running motor")
			gs.sfx_vol = original
			audio.apply_volumes()
			ok(Story.partner(gs,"rook"),"Change partner")
			await wait_n(3)
			ok(not board.visible and is_zero_approx(player._visual.position.y),"Return loaner on handover")
			ok(Story.partner(gs,"paz"),"Borrow again")
	gs.touch_vector = Vector2.LEFT
	for i in 13: await physics_frame
	gs.touch_vector = Vector2.ZERO
	ok(main.player._board._points.size()>1,"Moving before travel")
	main.go_to("low_tide","fast_travel")
	await wait_n()
	ok(not audio._motor.playing,"No motor across travel")
	ok(player._board._path.get_surface_count()==0 and player._board._points.is_empty(),"No cross-town streak")
	gs.reduced_motion = true
	var effects: float = gs.sfx_vol
	gs.sfx_vol = 0.
	audio.apply_volumes()
	gs.stats_changed.emit()
	gs.touch_vector = Vector2(.442,.67)
	for i in 12: await physics_frame
	gs.touch_vector = Vector2.ZERO
	ok(not player._board._jet.visible and player._board._points.is_empty() and is_zero_approx(player._visual.rotation.z),"Still mode keeps the deck without streaks or banking")
	ok(not audio._motor.playing,"No motor while effects are muted")
	gs.sfx_vol = effects
	audio.apply_volumes()
	gs.upgrades.erase("maglev_board")
	gs.upgrades.erase("hoverboard")
	Story.partner(gs,"sena")
	gs.reduced_motion = false
	gs.stats_changed.emit()
	await wait_n(4)


func _walk(key: String) -> bool:
	var place := Journey.find(main.world_container.get_child(0),key)
	if not ok(place!=null,"Address "+key): return false
	if not ok(main.player.walk_to(place),"Route "+key): return false
	var guard := 830
	while main.player.route.walking and guard>0:
		guard -= 1
		await physics_frame
	await wait_n(6)
	if main.player._current!=place:
		print("REACH ",key," ",place.global_position," player ",main.player.global_position)
	return ok(main.player._current==place and main.player.in_reach(place),"Physical reach "+key)


func _through(target: String) -> bool:
	if not await _walk("passage_"+target): return false
	if not await press("ActionButton"): return false
	var guard := 170
	while (main.player.crossing or main.current_district_id!=target) and guard>0:
		guard -= 1
		await physics_frame
	await wait_n()
	return ok(main.current_district_id==target and gs.last_district==target and not gs.is_ui_locked(),"Cross to "+target)


func _passages() -> void:
	main.go_to("plaza","from_low_tide")
	await wait_n(6)
	if not await _through("low_tide"): return
	if not await _walk("tide_rook"): return
	var club: Node3D = main.world_container.get_child(0)
	ok(club._keepsake.visible and club._keepsake.get_child_count()>0,"Private release leaves a ray")
	ok(main.rain.strength==0 and not audio._weather.playing,"No outdoor rain in club")
	await snap("booth_private")
	if not await _through("kite_pier"): return
	ok(audio.current_track()=="skywire" and main.rain.strength>0. and audio._weather.playing,"Skywire and open sky")
	if not await _walk("tide_array"): return
	if not await _walk("tide_sena"): return
	gs.reduced_motion = true
	gs.stats_changed.emit()
	if not await _through("low_tide"): return
	if not await _through("plaza"): return


func _lights() -> void:
	gs.tide.ending = "broadcast"
	main.go_to("low_tide","fast_travel")
	var club: Node3D = main.world_container.get_child(0)
	await wait_n()
	var pose: Basis = club._rook.get_node("Body/Head").basis
	var stationary: float = club._shaders[0].get_shader_parameter("beat")
	await wait_n(9)
	ok(not club._keepsake.visible and not club.is_processing(),"Other ending keeps booth clear, reduced motion fixed")
	ok(pose==club._rook.get_node("Body/Head").basis and club._shaders[0].get_shader_parameter("beat")==stationary,"Lighting and performer held still")
	gs.reduced_motion = false
	gs.stats_changed.emit()
	await snap("tide_floor")
	ok(club.is_processing() and club._shaders[0].get_shader_parameter("beat")!=stationary,"Moving set follows playback")
	main.go_to("kite_pier","fast_travel")
	await wait_n(4)
	var roof: Node3D = main.world_container.get_child(0)
	ok(roof._shared and roof._bulbs.instance_count==32,"Broadcast lights both rails")
	_check_flowers(roof)
	var early: float = main.rain.strength
	gs.energy = 4
	gs.stats_changed.emit()
	await snap("tide_rooftop")
	ok(main.rain.strength>early and roof._shade.get_shader_parameter("rainfall")>0.,"Stronger shower on the pier")
	gs.reduced_motion = true
	gs.stats_changed.emit()
	var kite := roof._manta.global_transform as Transform3D
	await wait_n()
	ok(kite==roof._manta.global_transform and not roof.is_processing() and not main.rain._field.visible and roof._shade.get_shader_parameter("rainfall")==0.,"No reduced-motion sway, falling drops or rings")
	gs.daybreak = true
	gs.line_history.drowned_quarter = "V"
	gs.line_projects.drowned_quarter = "wired"
	gs.stats_changed.emit()
	await snap("tide_daybreak")
	ok(not audio._weather.playing and main.rain.strength==0 and roof._shade.get_shader_parameter("morning"),"Daybreak remains available")
	gs.daybreak = false
	gs.energy = gs.max_energy
	gs.stats_changed.emit()


func _check_flowers(roof: Node3D) -> void:
	var shapes := {}
	var count := 0
	var cached := preload("res://scripts/nightline/scenery.gd")._primitives
	for part: MultiMeshInstance3D in roof.find_children("*","MultiMeshInstance3D",true,false):
		var batch := part.multimesh
		if batch.mesh!=cached[4] and batch.mesh!=cached[5]: continue
		count += batch.instance_count
		if shapes.has(batch.mesh): continue
		shapes[batch.mesh] = true
		var data := batch.mesh.surface_get_arrays(0)
		var pos: PackedVector3Array = data[Mesh.ARRAY_VERTEX]
		var idx: PackedInt32Array = data[Mesh.ARRAY_INDEX]
		if not ok(pos.size()==12 and idx.size()==60,"Small garden mesh budget"): return
		var outward := true
		for i in range(0,idx.size(),3):
			var a := pos[idx[i]]
			outward = outward and (pos[idx[i+2]]-a).cross(pos[idx[i+1]]-a).dot(a)>.01
		ok(outward,"Every petal face has area and faces outward")
	ok(count>1800 and shapes.size()==2,"Full planting shares two flower meshes")


func _visitors() -> void:
	var day_one: int = gs.day
	for zone: String in SPOTS:
		for i in range(day_one,day_one+4):
			if not Meet.at(zone,i,gs.street_seed).is_empty():
				gs.day = i
				break
		main.go_to(zone,"fast_travel")
		await wait_n(5)
		var visit := Meet.at(zone,gs.day,gs.street_seed)
		var district: Node3D = main.world_container.get_child(0)
		var local: Dictionary = load("res://scripts/nightline/street_directory.gd").gather(district,zone)
		var found := false
		for point: Dictionary in local.get("People",[]):
			if point.key==visit.key: found = true
		if not ok(found,"Listed in "+zone): return
		if not await _walk(visit.key): return
		if not await press("ActionButton"): return
		if not await press("Help0"): return
		if not ok(Meet.picked(gs,visit.who)==0,"Street encounter "+visit.who): return
		if not await press("TideDone"): return
		gs.street_stories.clear()
		gs.day = day_one
		if zone in ["plaza","market","underpass"]:
			var who: String = {"plaza":"paz","market":"dove","underpass":"otis"}[zone]
			if not await _walk("tide_"+who): return
