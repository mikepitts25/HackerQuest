extends "res://tests/route_driver.gd"
## Verify moving residents separately from on-foot route coverage. Include
## quiet areas, muted audio, forced camera changes, and reduced motion.
const DATA := preload("res://scripts/game_data.gd")
const PLAN := preload("res://scripts/nightline/journey.gd")
const ORDER := ["plaza","market","underpass","corp_row","corp_datacenter","darknet","drowned_quarter"]
const TRACKS := ["turnstiles","red_envelopes","undertow","carbon_copy","cold_storage","phosphor","float_lights"]
const ROOMS := ["bazaar","bazaar","seep","rectifier","rectifier","bazaar","seep"]
const DETAILS := {
	"plaza":[Vector2(33.27,27.56),Vector2(28.08,44.22),Vector2(25.71,42.28),Vector2(16.21,16.75)],
	"market":[Vector2(34.15,13.43),Vector2(14.86,13.49),Vector2(16.31,25.69),Vector2(23.41,18.43)],
	"underpass":[Vector2(20.37,23.12),Vector2(26.9,14.68),Vector2(21.54,16.44)],
	"corp_row":[Vector2(28.59,22.94),Vector2(43.86,20.89),Vector2(39.19,7.96)],
	"corp_datacenter":[Vector2(14.9,24.21),Vector2(34.56,6.46),Vector2(4.57,8.875)],
	"darknet":[Vector2(27.27,16.12),Vector2(25.41,24.48)],
	"drowned_quarter":[Vector2(24.61,20.07),Vector2(11.34,13.18)],
}


func scenario() -> void:
	gs.line_started = true
	gs.last_district = "plaza"
	gs.reputation = 113
	gs.status_seen = gs.status_index()
	gs.defeated_crew_bosses.assign(DATA.RIOT_CREW_BY_DISTRICT.values())
	change_scene_to_file("res://scenes/iso/iso_main.tscn")
	await scene_changed
	main = current_scene
	hud = main.hud
	var still := DisplayServer.get_name()=="headless"
	for i in ORDER.size():
		var zone: String = ORDER[i]
		main._travels_since_combat = -32
		main.go_to(zone,"fast_travel")
		await wait_n(9)
		var world: Node3D = main.world_container.get_child(0)
		ok(main.current_district_id==zone,zone+" mounted")
		ok(audio.current_track()==TRACKS[i] and audio._music.playing,zone+" music")
		ok(audio._room_name==ROOMS[i] and audio._room.playing,zone+" ambience")
		ok(audio._room.stream.loop and audio._room.bus=="SFX",zone+" independent loop")
		ok(audio._music.stream.loop and audio._music.stream.get_length()>48.,zone+" looped score")
		ok(audio._music.stream.bpm==audio.SCORES[TRACKS[i]],zone+" music and light tempo match")
		ok(absf(audio._music.stream.get_length()*audio._music.stream.bpm/60.-audio._music.stream.beat_count)<.05,zone+" whole beats")
		ok(world.has_node("StreetCorners"),zone+" scenery present")
		var public_street := zone not in ["corp_datacenter","drowned_quarter"]
		var walkers := get_nodes_in_group("commuter")
		if not public_street:
			ok(walkers.is_empty(),zone+" no pedestrians")
		else:
			if not ok(walkers.size()>=4,zone+" commuters present"):return
			var origin: Vector3 = walkers[0].global_position
			var count := 0
			for c in walkers:
				for stop: Vector3 in c._itinerary:
					ok(c._map.grid==walkers[0]._map.grid and c._map.grid!=main.player.route.grid and stop.is_finite(),"Residents share a grid with separate approach space")
					count += 1
			print("STREET ",zone," people=",walkers.size()," stops=",count)
			var crowd: Node = world.get_node("StreetCorners")
			ok(not crowd._idle.is_empty(),"Residents on "+zone)
			gs.reduced_motion = true
			gs.stats_changed.emit()
			await wait_n(12)
			ok(walkers[0].global_position==origin,"Still pedestrians")
			for clip in crowd._idle: ok(clip.speed_scale==0.,"Still bystanders")
			gs.reduced_motion = false
			gs.stats_changed.emit()
			for clip in crowd._idle: ok(clip.speed_scale==1.,"Active bystanders")
			if still:
				await wait_n(163)
				ok(walkers[0].global_position.distance_to(origin)>.095,"Walking again")
		var cabinets := get_nodes_in_group("street_cabinet")
		ok(cabinets.size()==world.get_node("StreetCorners").SHOPS.get(zone,[]).size(),zone+" cabinet count")
		for kid in cabinets:
			var found := false
			for action in kid.get_children():
				if action is Area3D:
					var path: PackedVector3Array = main.player.route.preview(main.player.position,action.global_position,action)
					found = not path.is_empty()
			ok(found,"Cabinet reachable in %s at %s" % [zone,kid.position])
		await snap("arrival_"+zone)
		if zone!="corp_datacenter":
			var stall: Node3D = world.get_node("Neighbors/Storefront")
			var camera: Camera3D = main.player.get_node("Camera3D")
			var old_position: Vector3 = main.player.position
			main.player.position = main.player.route.landing(stall.to_global(Vector3(0,0,3.8)))
			main.player.reset_proximity()
			await wait_n(4)
			var counter := PLAN.find(world,"salvage_"+zone)
			await tap(camera.unproject_position(stall.to_global(Vector3(1.46,1.26,.215))))
			ok(main.player.route.focus==counter and not gs.is_ui_locked(),"Tap a shop window in "+zone)
			main.player.position = old_position
			main.player.reset_proximity()
			await wait_n(4)
		if zone in ["plaza","darknet"]:
			if not await _request_set(world,zone): return
		if zone=="underpass": await _freight(world)
		if zone=="plaza": _null_location(world)
		if not still:
			for n in DETAILS[zone].size():
				var point: Vector2 = DETAILS[zone][n]
				main.player.position = Vector3(point.x,0,point.y)
				await snap("corner_"+zone+"_"+str(n))
		if public_street: await _landmarks(world,zone)
		if zone=="market": await _greet(walkers[0])
	main.go_to("home","start")
	await wait_n()
	ok(get_nodes_in_group("commuter").is_empty(),"No crowd in the station")
	ok(audio.current_track()=="postmark" and audio._music.stream.loop and audio._room_name=="seep","Station leaks")
	audio.radio("mara")
	await wait_n(10)
	ok(absf(audio._room.volume_db-(audio.AMBIENCE.seep-9.))<.1,"Lower ambience behind a saved voice")
	audio.music("conduit")
	audio.ambience("rectifier")
	await wait_n(32)
	ok(audio.on_air=="mara" and absf(audio._music.volume_db+18.)<.1 and not audio._outgoing.playing,"No double music under dialogue")
	ok(absf(audio._room.volume_db-(audio.AMBIENCE.rectifier-9.))<.1,"New bed stays quiet")
	audio.stop_radio()
	await wait_n(28)
	ok(absf(audio._room.volume_db-audio.AMBIENCE.rectifier)<.1,"Return ambience to normal")
	var channel: int = audio._next
	audio._vehicle_after = 0
	audio.passing_vehicle()
	audio.passing_vehicle()
	ok(audio._next==(channel+1)%audio.POOL,"One flyby in a convoy")
	gs.sfx_vol = 0.
	audio.apply_volumes()
	ok(AudioServer.get_bus_volume_db(AudioServer.get_bus_index(audio._room.bus))<=-79.9,"Mute atmospheres independently")
	audio.music("title")
	ok(not audio._room.playing and audio._room_name.is_empty(),"No ambience on title")
	if failures==0:print("STREET LIFE PASSED")


func _greet(walker: Node3D) -> void:
	var player: Node3D = main.player
	var camera: Camera3D = player.get_node("Camera3D")
	player.position = player.route.landing(walker.global_position+Vector3(1.847,0,1.463))
	player.reset_proximity()
	await wait_n()
	await tap(camera.unproject_position(walker.global_position+Vector3.UP*.87))
	var customer: Area3D = player.route.focus
	if not ok(customer!=null and customer.get_parent()==walker,"Select a moving pedestrian"): return
	var held := walker.global_position
	await wait_n(77)
	if not ok(player._current==customer and walker.global_position==held,"Pedestrian waits for the greeting"): return
	ok(walker.global_basis.z.dot(held.direction_to(player.position))>.91,"Speaker turns round")
	if not await press("ActionButton"): return
	if not ok(hud._dialog_panel.visible and gs.is_ui_locked(),"Hear local gossip"): return
	for i in 2:
		if not hud._dialog_panel.visible: break
		await tap(hud._dialog_ok_btn.get_global_rect().get_center())
	if not ok(not gs.is_ui_locked(),"Leave the conversation"): return
	# A player walking through the crowd should never pin an actor in place.
	player.reset_proximity()
	player.position = held
	var point: Vector2i = walker._map._cell(held)
	var clear: bool = walker._map._free(point)
	await wait_n(46)
	ok(walker.global_position.distance_to(held)>.724,"Make room for a passing player")
	ok(walker._map._free(point)==clear and not walker._greeting,"Pedestrian route available again")


func _landmarks(world: Node3D, zone: String) -> void:
	var sculpture: Node3D = world.get_node_or_null("Monument")
	if not ok(sculpture!=null,"Local monument in "+zone): return
	var camera: Camera3D = main.player.get_node("Camera3D")
	var player := main.player as Node3D
	player.position = main.player.route.landing(sculpture.to_global(Vector3(1.418,0,2.073)))
	main.player.reset_proximity()
	# Stage the camera as if we had arrived on foot. Give passing actors a
	# moment to clear the new position before capturing the square.
	await wait_n(39)
	await snap("monument_"+zone)
	ok(sculpture.visible,"See "+zone+" monument from the square")
	if zone=="corp_row": return
	var cart: Node3D = world.get_node_or_null("noodle_cart")
	if not ok(cart!=null and cart.has_meta("meal"),"Street cook in "+zone): return
	var art: Node3D = cart.get_node("NoodleBar")
	# Keep the bowl below the pinned quest strip even on rotated stalls.
	player.position = main.player.route.landing(cart.to_global(Vector3(.136,0,1.976)))
	main.player.reset_proximity()
	await snap("cart_"+zone)
	var cash: int = gs.cash
	var energy: int = gs.energy
	var p := camera.unproject_position(cart.to_global(Vector3(.354,2.517,.09)))
	ok(root.get_visible_rect().has_point(p) and p.y>236.,"Rooftop visible in "+zone+" at "+str(p))
	await tap(p)
	var service: Area3D = main.player.route.focus
	if not ok(service!=null and service.get_parent()==cart,"Tap the rooftop bowl in "+zone): return
	for tick in 180:
		if not main.player.route.walking: break
		await physics_frame
	await wait_n()
	ok(main.player._current==service and art.visible,"Approach the serving counter in "+zone)
	ok(cash==gs.cash and energy==gs.energy,"Meal selection still requires a separate action")
	player.position = cart.global_position-Vector3(1.431,0,1.431)
	main.player.reset_proximity()
	await wait_n()
	ok(not art.visible and service.is_visible_in_tree(),"Occluded cart keeps its service in "+zone)


func _null_location(world: Node3D) -> void:
	var perch: Node3D = world.get_node("Neighbors/Storefront/MovingParts")
	ok(perch.visible,"Null at the radio shop")
	gs.line_history.plaza = "V"
	gs.stats_changed.emit()
	ok(not perch.visible and main.trail._cat.visible,"Null moves to the letter")
	gs.night_bells.plaza = true
	gs.active_pet = "cat"
	gs.stats_changed.emit()
	ok(not perch.visible and main.trail._cat==null,"No second Null while she's with you")
	gs.line_history.erase("plaza")
	gs.night_bells.erase("plaza")
	gs.active_pet = ""
	gs.stats_changed.emit()
	ok(perch.visible,"Shop perch restored")


func _freight(world: Node3D) -> void:
	var line: Node3D = world.get_node("FreightSiding")
	var trolley: Node3D = line.get_node("ScrapTrolley")
	var home: Vector3 = main.player.global_position
	main.player.position = main.player.route.landing(Vector3(45.44,0,16.75))
	var listener: Vector3 = line.to_local(main.player.global_position)
	gs.reduced_motion = true
	trolley.position.z = listener.z-6.4
	line._heard = false
	audio._vehicle_after = 0
	var cue: int = audio._next
	var start := trolley.position
	await wait_n(9)
	ok(trolley.position==start and not line._heard,"Park freight cart for reduced motion")
	gs.reduced_motion = false
	await wait_n(4)
	ok(line._heard and audio._next==(cue+1)%audio.POOL and
			audio._sfx_players[cue].stream.resource_path.ends_with("trolley.wav"),"Hear one passing cart")
	ok(trolley.global_position.x>world.area_size.x+1. and trolley.position.z>start.z,"Moving freight stays off the street")
	await wait_n(96)
	await snap("freight")
	main.player.position = home
	main.player.reset_proximity()


func _request_set(world: Node3D, zone: String) -> bool:
	var stage := PLAN.find(world,"live_set")
	var song: String = audio.current_track()
	var money: int = gs.cash
	var stamina: int = gs.energy
	if not ok(stage!=null and main.player.walk_to(stage),"Route to guitarist in "+zone): return false
	for tick in 1050:
		if not main.player.route.walking: break
		await physics_frame
	await wait_n()
	if not ok(main.player._current==stage and audio.current_track()==song,"Approach never starts a set"): return false
	if not await press("ActionButton"): return false
	if not await press("Later"): return false
	ok(audio.current_track()==song and not gs.is_ui_locked(),"Decline song")
	if not await press("ActionButton"): return false
	await snap("request_"+zone)
	if not await press("Play Live Wire"): return false
	await wait_n(27)
	ok(audio.current_track()=="live_wire" and audio._music.stream.loop and audio._music.playing,"Requested street performance")
	ok(absf(audio._music.stream.get_length()-48.)<.04 and audio.record_beat()>0.,"Street set length and clock")
	ok(stage.prompt_text=="Stop live set" and not gs.is_ui_locked(),"Return control during live set")
	var messages := 0
	for row: Label in hud._chat_rows.get_children():
		if row.text.contains("Live Wire"): messages += 1
	ok(messages==1,"One now-playing notice for "+zone)
	await snap("gig_"+zone)
	gs.reduced_motion = true
	gs.stats_changed.emit()
	var musician: Node3D = world.get_node("StreetCorners")._musicians[0]
	var tilt := musician.rotation
	await wait_n(9)
	ok(musician.rotation==tilt and audio._music.playing,"Still player keeps playing the song")
	if not await press("ActionButton"): return false
	gs.reduced_motion = false
	gs.stats_changed.emit()
	ok(audio.current_track()==song and gs.cash==money and gs.energy==stamina,"Free stop restores "+zone)
	ok(hud._chat_rows.get_children().all(func(row: Label) -> bool: return not row.has_meta("record")),
			"Stopped song is gone from the feed")
	return true
