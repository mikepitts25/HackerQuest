extends "res://tests/route_driver.gd"
## Walk the same local routes the player gets on the street and at home.
const DATA := preload("res://scripts/game_data.gd")
const PLAN := preload("res://scripts/nightline/journey.gd")


func scenario() -> void:
	gs.line_started = true
	gs.last_district = "home"
	gs.has_computer = true
	gs.quest_index = 2  # This operator already bought a laptop.
	gs.reputation = 86
	gs.status_seen = gs.status_index()
	gs.cash = 30000
	change_scene_to_file("res://scenes/iso/iso_main.tscn")
	await scene_changed
	await wait_n(24)
	main = current_scene
	hud = main.hud
	ok(_world().has_node("Platform4B/Leak") and _world().deck==null,"Bucket before drainage")
	gs.reduced_motion = true
	await wait_n()
	var drip: Node3D = _world().get_node("Platform4B/Leak")
	var height: float = drip._drop.position.y
	await wait_n()
	ok(drip._drop.position.y==height and not drip._ripple.visible,"No animated drip when motion is off")
	gs.reduced_motion = false
	await snap("stop0")
	main.open_apartments()
	await wait_n()
	await snap("repairs")
	if not await press("Sweep"): return
	await snap("swept")
	gs.owned_furniture.assign(DATA.FURNITURE.keys())
	gs.platform_changed.emit()
	await wait_n()
	await walk("bed")
	for stage in DATA.PLATFORM_STAGES:
		if stage != "apt_4b":
			ok(gs.buy_apartment(stage),"Restore "+stage)
		main.player.position = _world().spawn_point("start")
		await wait_n()
		await snap("stop"+str(1+gs.platform_stage()))
		for key in ["bed","desk","furnish","repairs","home_arcade"]:
			await walk(key)
		if not await walk("drinks"): return
		if gs.platform_stage()<2:
			ok(main.player._current.prompt_text=="Check drinks machine","Restocking needs workshop power")
		else:
			var cash: int = gs.cash
			gs.energy = gs.max_energy-1
			main.player.try_interact()
			await wait_n()
			ok(gs.energy==gs.max_energy and gs.cash==cash-5,"Peach soda with workshop power")
			if gs.platform_stage()==2: await snap("drinks")
			main.player.try_interact()
			await wait_n()
			ok(gs.cash==cash-5,"Full energy never charges for soda")
		if gs.platform_stage()>0:
			ok(not _world().has_node("Platform4B/Leak"),"Drained platform")
			if not await walk("jukebox"):return
			var deck: Node3D = _world().deck
			ok(deck.get_node("Cabinet").visible,"Machine stays in sight from %s at %s" % [main.player.position,deck.position])
			await snap("jukebox_"+str(gs.platform_stage()))
			var score: String = audio.current_track()
			var played := {}
			for j in audio.SCORES.size():
				var cue: String = deck._next
				ok(main.player._current.prompt_text=="Play "+cue.capitalize(),"Upcoming record")
				main.player.try_interact()
				await wait_n(3)
				ok(audio.current_track()==cue and audio._music.stream.loop and audio._music.playing,"Play "+cue)
				played[cue]=true
			ok(audio.current_track()==score and played.size()==20,"All twenty records and back to the original")
			for title in ["night_bus","live_wire","afterimage","skywire","sticker_bomb","conduit","orchid","third_rail"]+audio.CLASSICS+main.DISTRICT_MUSIC.values():
				ok(played.has(title),"Jukebox retains "+title)
			gs.reduced_motion = true
			var needle: float = deck._disc.rotation.z
			await wait_n(6)
			ok(is_equal_approx(needle,deck._disc.rotation.z) and audio._music.playing,"Motion off keeps audio")
			gs.reduced_motion = false
			if gs.platform_stage()==3:
				await walk("desk")
				main.player.global_position = Vector3(16.46,0,4.76)
				await wait_n(10)
				await snap("garden")
	gs.defeated_crew_bosses.assign(DATA.RIOT_CREW_BY_DISTRICT.values())
	for pair in [["home","plaza"],["plaza","underpass"],["plaza","market"],
			["market","corp_row"],["corp_row","corp_datacenter"],["corp_row","darknet"],
			["darknet","drowned_quarter"]]:
		for visit in 2:
			var zone: String = pair[visit]
			var other: String = pair[1-visit]
			main._travels_since_combat = -40
			main.go_to(zone,"fast_travel")
			await wait_n()
			var key := "passage_"+other
			var target := PLAN.find(_world(),key)
			if not ok(target!=null,"Passage in "+zone+" to "+other): continue
			main.player.position = target.global_position+target.get_parent().global_basis.z*2.355
			await wait_n(6)
			await snap("door_"+zone+"_"+other)
			# Tap the painted frame or the far tread, well away from
			# the narrow proximity area used by the action button.
			var spot := Vector3(-1.25,1.51,.303)
			if other=="home": spot = Vector3(-.6,.01,-2.61)
			var camera: Camera3D = main.player.get_node("Camera3D")
			if zone=="home":
				# The near edge of this frame is behind the soda machine.
				await tap(camera.unproject_position(target.to_global(spot)))
				ok(main.player.route.focus==PLAN.find(_world(),"drinks"),"Cabinet in front of the handrail")
				main.player.route.stop()
				spot = Vector3(1.19,2.465,-.328) # far end of the PLAZA sign
			await tap(camera.unproject_position(target.to_global(spot)))
			ok(main.player.route.focus==target,"Tap on the entrance to "+other+" from "+zone)
			if not await walk(key): continue
			ok(main.current_district_id==zone,"Approaching a passage is safe")
			if zone=="plaza" and other=="home": await snap("street_stairs")
			main.player.try_interact()
			ok(main.player.crossing and gs.is_ui_locked(),"Lock player while crossing")
			main.player.try_interact()
			await wait_n(32)
			if zone=="plaza" and other=="home":
				ok(main.player.position.y<-.42 and main.player.crossing,"Follow the stairs below the street before fading")
			if zone=="home" and other=="plaza":
				ok(main.player.position.y>.42 and main.player.crossing,"Climb the flight into the Plaza")
			if zone=="plaza" and other=="home" and DisplayServer.get_name()!="headless":
				await RenderingServer.frame_post_draw
				ok(root.get_texture().get_image().save_png(QA.output("downstairs.png"))==OK,"Descending")
			for i in 48:
				if main.current_district_id==other: break
				await process_frame
			ok(main.player.crossing and gs.is_ui_locked(),"Arrival holds input through the matching doorway")
			var threshold: Dictionary = _world().passage_to(zone)
			ok(not threshold.is_empty() and main.player.position.distance_to(threshold.door.position)<1.32,
					"Step out at the other end of the passage in "+other)
			await wait_n(44)
			ok(main.current_district_id==other and is_zero_approx(main.player.position.y),"Arrived on foot at "+other)
			ok(not main.player.crossing and not gs.is_ui_locked() and not main.has_node("UILayer/Doorway"),"Crossing restores input")
			if other=="home": await snap("from_plaza")
	await locked_door()
	if failures == 0: print("UNDERCITY PASSED")


func locked_door() -> void:
	gs.reputation = 0
	main.go_to("market","fast_travel")
	await wait_n()
	var passage := PLAN.find(_world(),"passage_corp_row")
	if not ok(passage!=null,"Market bridge"):return
	main.player.position = passage.global_position+passage.get_parent().global_basis.z*2.355
	await wait_n()
	if not await walk("passage_corp_row"):return
	ok(passage.prompt_text.contains("Locked") and passage.prompt_text.contains("15 REP"),"Rank on the closed bridge")
	main.player.try_interact()
	ok(not main.player.crossing and main.current_district_id=="market","Locked threshold")
	await snap("locked_bridge")
	gs.reputation = 86
	gs.stats_changed.emit()
	await wait_n()
	ok(passage==main.player._current and not passage.prompt_text.contains("Locked"),"Opens without travel")
	gs.reduced_motion = true
	main.player.try_interact()
	ok(main.current_district_id=="corp_row" and not main.player.crossing and not gs.is_ui_locked(),"Immediate crossing with reduced motion")


func _world() -> Node3D:
	return main.world_container.get_child(0)


func walk(key: String) -> bool:
	var target := PLAN.find(_world(),key)
	if not ok(target != null,"Found "+key): return false
	var player: Node3D = main.player
	var start := player.position
	var route: PackedVector3Array = player.route.preview(start,target.global_position,target)
	player.walk_to(target)
	for i in 1800:
		if not player.route.walking: break
		await physics_frame
	await wait_n(4)
	if not ok(player._current==target and not player.route.walking,"Reached "+key):
		print("Route ",start," -> ",target.global_position," stops ",route," pos ",player.position,
			" current ",player._current.prompt_text if player._current else "none")
		return false
	return true
