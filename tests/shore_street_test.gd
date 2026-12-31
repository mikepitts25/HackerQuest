extends "res://tests/route_driver.gd"
## Give every counter a real projected pointer, trigger its on-screen
## action and inspect the recording or complete the local encounter.
const Book := preload("res://scripts/nightline/shore/addresses.gd")
const Mail := preload("res://scripts/nightline/shore/mail.gd")
const Rounds := preload("res://scripts/nightline/shore/rounds.gd")
const Journey := preload("res://scripts/nightline/journey.gd")
var snapshots := false


func scenario() -> void:
	snapshots = DisplayServer.get_name()!="headless"
	gs.line_started = true
	gs.last_district = "plaza"
	gs.reputation = gs.max_reputation()
	gs.street_seed = 13
	gs.day = 3
	gs.energy = gs.max_energy
	gs.reduced_motion = true
	gs.defeated_crew_bosses.assign(GameData.RIOT_CREW_BY_DISTRICT.values())
	gs.status_seen = gs.status_index()
	gs.tide = {"step":7,"route":"pumps","ending":"broadcast","partner":"paz","together":false,"dials":[]}
	for z in Book.STOPS: gs.line_history[z]="$" if Book.STOPS.find(z)%2 else "V"
	for z in Book.CASES: gs.shore[z]={"step":4,"end":Book.CASES.find(z)%2,"lead":0}
	gs.shore.photos = {}
	for z in Book.ZONES: gs.shore.photos[z] = 1
	gs.voice_vol = .68
	gs.music_vol = .58
	audio.apply_volumes()
	if not ok(gs.save_game(),"Late game save"): return
	change_scene_to_file("res://scenes/iso/iso_main.tscn")
	await scene_changed
	main = current_scene
	hud = main.hud
	if snapshots: root.size=Vector2i(700,1260)
	var positions := 0
	for zone: String in Book.ZONES:
		if zone != "plaza": main.go_to(zone,"from_corp" if zone=="corp_datacenter" else "fast_travel")
		await wait_n(9)
		var d: Node3D = main.world_container.get_child(0)
		var stands := d.get_node_or_null("ReturnMail")
		if not ok(stands!=null and not stands.is_processing(),zone+" reduced motion"): return
		if zone=="home":
			var photos := stands.get_node_or_null("Exhibit/Cutaway/Landmark/PhotoRack")
			ok(photos and photos.get_meta("prints")==10 and photos.has_node("Prints1"),"Both sheets on the line at home")
		for point: Area3D in [stands.counter,stands.tap]:
			if not point: continue
			positions += 1
			var key: String = point.get_parent().get_meta("waypoint").trim_prefix("post_")
			var path: PackedVector3Array = main.player.route.preview(main.player.global_position,point.global_position,point)
			if not ok(path.size()>0 and Journey.find(d,"post_"+key)==point,key+" on the walking map"): return
			main.player.global_position = path[-1]+.06*Vector3.UP
			main.player.reset_proximity()
			await wait_n(12)
			ok(main.player._current==point,key+" actually in range")
			if snapshots: await snap("neighbours_"+key)
			var lens := main.player.get_node("Camera3D") as Camera3D
			var focus := point.global_position+Vector3.UP
			var at := lens.unproject_position(focus)
			var eye := lens.project_ray_origin(at)
			ok(is_finite(point.tap_depth(eye,eye+lens.project_ray_normal(at)*lens.far)),key+" pick volume")
			main.player.route.stop()
			await tap(at)
			if not ok(main.player.route.focus==point or main.player.route.walking,key+" responds to tap "+str(at)): return
			for i in 45:
				if not main.player.route.walking: break
				await physics_frame
			if not ok(main.player._current==point,key+" selected after tap"): return
			if not await press("ActionButton",hud): return
			if not ok(_page() and _page().entry==key,"Local interaction "+key): return
			if point==stands.counter:
				await _radio(zone)
				if zone=="home":
					if not await press("Watch"): return
					var show := _page().find_child("Showcase",true,false)
					ok(show._island.has_node("Prints0") and show._island.has_node("Prints1"),"All eleven prints on stage")
					if snapshots: await snap("neighbours_wall")
					if not await press("MailBack") or not await press("CallIda"): return
					await _night(zone,null)
			else:
				await _night(zone,stands.visitor)
			if failures>0 or not await press("MailBack"): return
			await wait_n()
			ok(not _page() and not gs.is_ui_locked() and audio.on_air=="","Leave the conversation")
		gs.reduced_motion = false
		gs.stats_changed.emit()
		await wait_n(4)
		ok(stands.is_processing(),zone+" street motion resumes")
		gs.reduced_motion = true
		gs.stats_changed.emit()
		ok(not stands.is_processing(),"Pause the motion again")
	ok(positions==17 and gs.load_game() and gs.shore.visits.size()==10,"All local guests in the save")
	if not failures: print("RETURN MAIL STREET PASSED")


func _page() -> Control:
	return main.get_node_or_null("UILayer/PostOffice")


func _radio(zone: String) -> void:
	var who := Book.narrator(zone)
	var recording := who+"_find"
	if not await press("OpenBook") or not await press("Letter_"+zone): return
	if not await press("Radio_"+recording): return
	if not ok(audio.on_air==recording and audio._voice.playing and not audio._voice.stream.loop and audio._voice.stream.get_length()>5.,"Hear "+who): return
	if snapshots and zone in ["underpass","home","market"]: await snap("neighbours_replay_"+zone)
	if not await press("Radio_"+recording): return
	ok(audio.on_air=="","Stop "+who)
	if not await press("Radio_"+recording): return
	if zone!="home":
		var id: String = Journey.Line.TAPES[Book.STOPS.find(Book.stop(zone))]
		if Mail.kept(gs,zone):
			if not await press("Radio_"+id): return
			ok(audio.on_air==id,"One channel for both recordings")
		else:
			ok(not _page().find_child("Radio_"+id,true,false),"Selling a fare never returns the tape")
	if not await press("MailBack"): return
	ok(audio.on_air=="","Close the page to stop playback")
	if not await press("MailBack"): return
	ok(_page()._page=="counter","At the keeper again")


func _night(zone: String, visitor: RefCounted) -> void:
	if visitor: ok(visitor._badge.visible,"Envelope available")
	if not ok(_page()._page=="encounter","Today’s encounter in "+zone): return
	var choice := Book.ZONES.find(zone)%2
	var cash: int = gs.cash
	if not await press("Answer%d"%choice): return
	var gift: Dictionary = Rounds.Tips.GIFTS[zone][_page()._card][choice]
	ok(Rounds.picked(gs,zone)==choice and gs.cash==cash+gift.get("cash",0),"One payment")
	ok(not button(_page(),"Answer0") and not button(_page(),"Answer1"),"No replay payout")
	if visitor: ok(not visitor._badge.visible,"Envelope sealed")
	if zone=="home" and not await press("MailBack"): return
