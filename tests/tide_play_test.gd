extends "res://tests/route_driver.gd"
## Play the optional case by opening the journal, walking and touching the
## street contacts. Reload the mixer midway and back out before the last cut.
const Story := preload("res://scripts/nightline/tide/story.gd")
const Journey := preload("res://scripts/nightline/journey.gd")
const SOLVE := {"mix":[1,3],"tape":[0,2,1,3],"pumps":[0,1,0,1],"kite":[0,1,1,1,2,2,2,2]}
var nav: Node
var route_name := "tape"


func scenario() -> void:
	nav = root.get_node("Navigation")
	await _first_exit()
	if failures: return
	for path: String in ["tape","pumps"]:
		route_name = path
		gs.new_game()
		gs.line_started = true
		gs.last_district = "plaza"
		gs.line_history = {"plaza":"V" if path=="tape" else "$"}
		gs.defeated_crew_bosses.append("byte_bully")
		if path=="pumps":
			gs.reduced_motion = true
			gs.music_vol = 0.
			gs.voice_vol = 0.
		else:
			gs.reduced_motion = false
			gs.voice_vol = .8
		audio.apply_volumes()
		var before: Dictionary = gs.line_history.duplicate()
		var cash: int = gs.cash
		if not ok(gs.save_game(),"Save on the Plaza"): return
		await _load()
		await _play()
		if failures: return
		var ending := "broadcast" if path=="tape" else "private"
		if not ok(gs.load_game() and gs.tide.ending==ending and gs.line_history==before,"Independent ending on reload "+path): return
		ok(gs.cash==cash+80 and gs.xp==24 and not gs.tide.pinned,"One payment, no lost main progress")
		ok(not hud._task.key.begins_with("tide_") and not gs.is_ui_locked(),"Return to campaign")
	if failures==0: print("B-SIDE PASSED")


func _first_exit() -> void:
	# A fresh operator can meet Rook before buying a computer. The club and
	# roof are connected to the Plaza, including its onward travel rule.
	gs.new_game()
	gs.line_started = true
	gs.last_district = "plaza"
	gs.tide = {"step":3,"route":"tape","dials":[],"pinned":true,"partner":"rook"}
	gs.reduced_motion = true
	await _load()
	for zone: String in ["low_tide","kite_pier"]:
		if not await press("MapButton",hud): return
		if not await press("Visit_"+zone,hud): return
		await wait_n()
		if not ok(main.current_district_id==zone and hud._task.key=="tide_dove","Free branch access"): return
		ok(hud._guide.text=="Rival" and hud._subline.text.contains("0 of 3 REP"),"Blocked exit explains progress")
		if zone=="low_tide":
			if not await press("QuestsButton",hud): return
			if not await press("TideJournal",hud): return
			if not await press("Recordings"): return
			ok(_page().find_children("Radio_*","Button",true,false).size()==3,"No future recordings")
			if not await press("TideBack"): return
			await snap("case_checkpoint")
			if not await press("TideGo"): return
		else:
			if not await press("FollowRoute",hud): return
		var rival := main.get_node_or_null("UILayer/Showdown")
		if not ok(rival and rival._key=="byte_bully" and not button(rival,"Challenge"),"Review without confrontation"): return
		if not await press("Back to city",rival): return
		ok(gs._ui_locks==0 and main.current_district_id==zone and gs.tide.step==3,"Decline retains the lead")
	var work := preload("res://scripts/work_system.gd")
	var uid: String = work.offers(gs,"plaza_board")[0].uid
	if not ok(work.accept(gs,uid),"Take an errand with the case pinned"): return
	ok(Journey.plan(gs,"kite_pier").key==uid and gs.tide.pinned,"An active delivery keeps the guide")
	gs.start_trace("street")
	ok(Journey.plan(gs,"kite_pier").key=="escape","A patrol takes priority over both")
	main.open_tide()
	ok(not _page(),"A chase cannot be paused from the case")
	gs.escape_trace()


func _load() -> void:
	change_scene_to_file("res://scenes/iso/iso_main.tscn")
	await scene_changed
	main = current_scene
	hud = main.hud
	await wait_n(9)


func _page() -> Control:
	return main.get_node_or_null("UILayer/Backstage")


func _key(code: Key) -> void:
	for down in [true,false]:
		var k := InputEventKey.new()
		k.keycode = code
		k.physical_keycode = code
		k.pressed = down
		root.push_input(k,true)
		await process_frame
	await wait_n(3)


func _pad(id: JoyButton) -> void:
	for down in [true,false]:
		var joy := InputEventJoypadButton.new()
		joy.button_index = id
		joy.pressed = down
		root.push_input(joy,true)
		await process_frame
	await wait_n(3)


func _has_focus(key: String) -> bool:
	return ok(nav.page()==_page() and root.gui_get_focus_owner()==button(_page(),key),"Focus belongs to "+key+" got "+str(root.gui_get_focus_owner()))


func _arrive(key: String) -> bool:
	await wait_n(6)
	var guard := 770
	while main.player.route.walking and guard>0:
		guard -= 1
		await physics_frame
	await wait_n(5)
	var dest := Journey.find(main.world_container.get_child(0),key)
	if not ok(not gs.is_ui_locked() and dest and dest==main.player._current,"Arrive at "+key): return false
	if not await press("ActionButton",hud): return false
	return ok(_page() and nav.page()==_page() and gs._ui_locks==1,"Single modal at "+key)


func _shot(id: String) -> void:
	if route_name=="tape" or id in ["pumps","private","muted"]: await snap("case_"+id)


func _voice(clip: String) -> void:
	var playback := _page().find_child("Radio_"+clip,true,false) as Button
	if not ok(playback!=null,"Replay control for "+clip): return
	if route_name=="pumps":
		ok(audio.on_air=="" and playback.disabled and playback.text=="Muted","Silent transcript for "+clip)
	else:
		ok(audio.on_air==clip and not playback.disabled and playback.text=="Stop audio","Voice starts for "+clip)
		ok(not audio._voice.stream.loop and audio._voice.stream.get_length()>=7.,"One complete performance "+clip)


func _play() -> void:
	if not await press("QuestsButton",hud): return
	if not await press("TideJournal",hud): return
	ok(_page() and gs._ui_locks==1,"Journal lock")
	await _shot("journal")
	if not await press("TidePin"): return
	ok(gs.tide.pinned and hud._task.key=="tide_rook","HUD opt-in")
	if not await press("TidePin"): return
	ok(not gs.tide.pinned and not hud._task.key.begins_with("tide_"),"HUD opt-out")
	if not await press("TideGo"): return
	if not await _arrive("tide_rook"): return
	_voice("rook_intro")
	var old: Vector3 = main.player.global_position
	await _shot("rook")
	if not _has_focus("AskMore"): return
	# Pointer entry has a silent initial focus. Switch to keyboard focus
	# before sending controller input and check both traversal directions.
	await _key(KEY_TAB)
	if not _has_focus("StartCase"): return
	await _pad(JOY_BUTTON_LEFT_SHOULDER)
	if not _has_focus("AskMore"): return
	await _pad(JOY_BUTTON_A)
	if not _has_focus("StartCase"): return
	ok(audio.on_air=="","The next question interrupts cleanly")
	await _key(KEY_ENTER)
	if not _has_focus("Channel0"): return
	await _pad(JOY_BUTTON_DPAD_DOWN)
	if not _has_focus("Channel1"): return
	await _pad(JOY_BUTTON_A)
	ok(gs.tide.dials==[1,0,1,1] and main.player.global_position==old,"Controller changes the channel without moving")
	await _key(KEY_ESCAPE)
	if not _has_focus("AskMore"): return
	await _key(KEY_ESCAPE)
	ok(nav.page()==hud and not gs.is_ui_locked(),"Cancel restores the street")
	if not ok(gs.load_game() and gs.tide.dials==[1,0,1,1],"Recover partial mixer draft"): return
	await _load()
	if not ok(main.current_district_id=="low_tide","Reload in Low Tide"): return
	if not await press("FollowRoute",hud): return
	if not await _arrive("tide_rook"): return
	if not await press("Operate"): return
	var preview: AudioStreamPlayer
	if route_name=="tape":
		if not await press("CueBreak"): return
		ok(audio.current_track()=="afterimage" and audio._music.get_playback_position()>=36.,"Actual break cued")
		preview = _page().find_child("MixPreview",true,false)
		if not ok(preview and preview.playing and preview.bus=="Music","Live mix uses the music bus"): return
		var layers := preview.stream as AudioStreamSynchronized
		if not ok(layers and layers.stream_count==4,"Four isolated channels"): return
		for i in 4:
			var hit: AudioStreamWAV = preview.HITS[i]
			var row := layers.get_sync_stream(i) as AudioStreamWAV
			ok(hit.format==AudioStreamWAV.FORMAT_16_BITS and not hit.stereo and hit.mix_rate==24000 and hit.get_length()<.46875,"Uncompressed sample fits beat "+str(i))
			ok(is_equal_approx(row.get_length(),11.95),"Three rounds at 128 BPM "+str(i))
			var pcm := row.data
			var silent := PackedByteArray()
			silent.resize(hit.data.size())
			silent.fill(0)
			for j in 24:
				var pos := 33600+22500*j
				var expected := hit.data if Story.Instrument.STRIPS[i][j%8]=="1" else silent
				ok(pcm.slice(pos,pos+expected.size())==expected,"Lamp matches drum %d/%d"%[i,j])
			ok(layers.get_sync_stream_volume(i)==(-80. if i==1 else 0.),"Preview uses saved switch "+str(i))
		if not await press("Channel3"): return
		ok(layers.get_sync_stream_volume(3)==-80. and layers.get_sync_stream_volume(2)==0.,"Mute rain while keeping door audible")
		if not await press("CueBreak"): return
		ok(not preview.playing and _page().find_child("CueBreak",true,false).text=="Play the break","Stop and rewind")
		if not await press("CueBreak"): return
	else:
		ok(_page().find_child("CueBreak",true,false).disabled,"No override of mute")
		ok(not _page().find_child("MixPreview",true,false),"Muted play allocates no preview")
		await _shot("muted")
	if not await _instrument("mix"): return
	ok(not is_instance_valid(preview) or not preview.playing,"Leave the desk without audio bleed")
	_voice("rook_mix")
	ok(gs.tide.partner=="rook" and gs.tide.step==2,"Rook on the radio")
	await _shot("rook_join")
	if not await press("NextLead"): return
	ok(audio.on_air=="","Close the channel before going to the Plaza")
	if not await _arrive("tide_paz"): return
	_voice("paz_board")
	if not await press("AskMore"): return
	await _shot("courier")
	if not await press("LeadTape" if route_name=="tape" else "LeadPumps"): return
	if not await press("TideGo"): return
	if not await _arrive("tide_dove" if route_name=="tape" else "tide_otis"): return
	if route_name=="pumps": _levels([4,2,0])
	if not await press("Operate"): return
	if route_name=="pumps":
		if not await press("Channel0"): return
		if not ok(DirAccess.make_dir_absolute(gs.SAVE_PATH+".new")==OK,"Fail a draft save"): return
		var left := await press("TideBack")
		ok(DirAccess.remove_absolute(gs.SAVE_PATH+".new")==OK,"Restore draft writes")
		if not ok(left and _page()._status.visible and gs.tide.dials==[3,3,0],"Show local unsaved state"): return
		_levels([3,3,0])
		if not await press("Operate"): return
	if not await _instrument(route_name): return
	if route_name=="pumps": _levels([2,2,2])
	if not await press("ChooseCrew"): return
	if not await press("Radio_paz"): return
	if not ok(gs.tide.partner=="paz" and main.player._board.model=="loan","Paz hands over a real board"): return
	if not await press("TideCase"): return
	if not await press("TideGo"): return
	if not await _arrive("tide_sena"): return
	_voice("sena_string")
	if not await press("AskMore"): return
	_voice("sena_ray")
	await _shot("garden")
	if not await press("TryArray"): return
	if not await press("NextLead"): return
	if not await _arrive("tide_array"): return
	if not await press("Operate"): return
	if not await _instrument("kite"): return
	_voice("paz_reply")
	if not await press("NextLead"): return
	if not await _arrive("tide_rook"): return
	if not await press("PlayPublic"): return
	if not _has_focus("NotYet"): return
	await _key(KEY_ENTER)
	ok(gs.tide.step==6 and gs.cash==15,"Double submit never commits")
	if not await press("PlayPublic" if route_name=="tape" else "PlayPrivate"): return
	await _shot("finale")
	if not await press("ConfirmRecord"): return
	await _shot("broadcast" if route_name=="tape" else "private")
	if not await press("ChooseCrew"): return
	if not await press("Radio_sena"): return
	await _shot("crew")
	ok(gs.tide.partner=="sena" and gs.combat_stats().charge==1,"Crew handover to Sena")
	if not await press("TideTonight"): return
	await _shot("tonight")
	if not await press("TideCase"): return
	if not await press("Recordings"): return
	ok(_page().find_children("Radio_*","Button",true,false).size()==6,"Six unlocked recordings")
	ok(audio.on_air=="","Archive stays quiet until requested")
	if route_name=="tape":
		if not await press("Radio_sena_ray"): return
		_voice("sena_ray")
		if not await press("Radio_paz_reply"): return
		_voice("paz_reply")
		await _shot("archive")
		if not await press("Radio_paz_reply"): return
		ok(audio.on_air=="","Replay can be stopped")
		if not await press("Radio_rook_mix"): return
	if not await press("TideBack"): return
	ok(audio.on_air=="","Recording stops on exit")
	if not _has_focus("Recordings"): return
	if not await press("TideBack"): return
	if not await press("TideBack"): return


func _levels(expected: Array) -> void:
	var place := Journey.find(main.world_container.get_child(0),"tide_otis")
	var lamps: MultiMesh = place.get_parent().get_node("Stall/Gauges").multimesh
	ok(lamps.get_meta("pressure")==expected and lamps.instance_count==6,"Live pump state "+str(expected))
	# The headless rendering backend returns identity transforms for all
	# MultiMesh instances. Check the actual instances on the rendered pass.
	if DisplayServer.get_name()=="headless": return
	var found := [0,0,0]
	for i in lamps.instance_count:
		found[1+roundi(lamps.get_instance_transform(i).origin.x/1.129)] += 1
	ok(found==expected,"Street gauges "+str(found)+" expected "+str(expected))


func _instrument(kind: String) -> bool:
	var start := Story.step(gs.tide)
	if not await press("DialReset"): return false
	if not await press("CheckSignal"): return false
	var note: Label = _page().find_child("DialNote",true,false)
	if not ok(note.text==Story.Instrument.issue(kind,gs.tide.dials) and gs.tide.step==start,"Local explanation on wrong "+kind): return false
	if not await press("DialHint"): return false
	await _shot(kind)
	for i in SOLVE[kind]:
		if not await press("Channel"+str(i)): return false
	if kind=="mix" and route_name=="tape":
		var previous: Dictionary = gs.tide.duplicate(true)
		if not ok(DirAccess.make_dir_absolute(gs.SAVE_PATH+".new")==OK,"Fail a save safely"): return false
		var attempted := await press("CheckSignal")
		ok(DirAccess.remove_absolute(gs.SAVE_PATH+".new")==OK,"Restore writes")
		if not ok(attempted and gs.tide==previous and _page()._status.visible,"Failed write keeps solved mixer intact"): return false
		await _shot("retry")
	if not await press("CheckSignal"): return false
	return ok(Story.step(gs.tide)==start+1,"Settle "+kind)
