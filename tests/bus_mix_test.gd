extends "res://tests/shore_mix_test.gd"
## Real-time game mix on the dummy driver. Read the actual radio control
## and the game music buses, including the seam of the new record.
const Bus := preload("res://scripts/nightline/bus/service.gd")
const Driver := preload("res://tests/bus_driver.gd")
var voices := AudioEffectCapture.new()


func scenario() -> void:
	Driver.populate(gs)
	gs.music_vol = .8
	gs.voice_vol = 1.
	gs.sfx_vol = .9
	gs.bus.clock = Bus.MEET
	audio.apply_volumes()
	change_scene_to_file("res://scenes/iso/iso_main.tscn")
	await scene_changed
	main = current_scene
	await wait_n()
	var ports := [0,AudioServer.get_bus_index("Music"),AudioServer.get_bus_index("Radio")]
	var captured := [master,stems,voices]
	var slots := []
	for i in 3:
		slots.append(AudioServer.get_bus_effect_count(ports[i]))
		captured[i].buffer_length = 20.
		AudioServer.add_bus_effect(ports[i],captured[i])
	await _record()
	if not failures: await _witnesses()
	if not failures: await _silent()
	for i in 3: AudioServer.remove_bus_effect(ports[i],slots[i])
	if not failures: print("NIGHT BUS MIX PASSED")


func _record() -> void:
	main.go_to("low_tide",Bus.KEY)
	gs.bus.clock = Bus.MEET
	await _seconds(.74)
	if not ok(Bus.Film.bring(gs,"bea"),"Bring Bea on board"): return
	var old: String = audio.current_track()
	main.open_bus(main.bus_stop.target)
	await wait_n(4)
	if not await press("Local_bea") or not await press("StartPass"): return
	await _seconds(.68)
	var player: AudioStreamPlayer = audio._music
	if not ok(audio.current_track()=="night_bus" and player.playing and not audio._outgoing.playing,"New score on the ticket desk"): return
	var score := player.stream as AudioStreamOggVorbis
	var length := score.get_length()
	ok(score.loop and score.bpm==126 and score.beat_count==160 and absf(length-160.*60./126.)<.012,"Loop metadata")
	player.seek(length-1.6)
	await _seconds(.32)
	var previous: float = audio.record_beat()
	var deadline := Time.get_ticks_msec()+3600
	var loops := 0
	master.clear_buffer()
	stems.clear_buffer()
	while Time.get_ticks_msec()<deadline and loops==0:
		await process_frame
		var beat: float = audio.record_beat()
		if beat<previous-.5: loops+=1
		previous = beat
	if not ok(loops==1 and previous<2. and player.playing,"Natural wrap for the ticket theme"): return
	await _seconds(1.6)
	var samples := master.get_buffer(master.get_frames_available())
	var isolated := stems.get_buffer(stems.get_frames_available())
	var levels := _meter(samples)
	var song_level := _meter(isolated)
	var hop := roundi(AudioServer.get_mix_rate()*.04)
	print("MIX night_bus ",score.beat_count," beats, peak ",snappedf(levels.x,.0001)," RMS ",snappedf(levels.y,.0001)," music ",snappedf(song_level.y,.0001))
	if not ok(levels.x<1. and levels.y>.01 and song_level.y>.005 and isolated.size()>2*AudioServer.get_mix_rate(),"Clean output on the bus"): return
	for start in range(0,isolated.size()-hop,hop):
		if not ok(_meter(isolated.slice(start,start+hop)).x>.0001,"No gap at frame "+str(start)): return
	if "--listen" in OS.get_cmdline_user_args(): _take(samples,"night_bus")
	if not await press("BusBack") or not await press("BusBack") or not await press("BusBack"): return
	await _seconds(.65)
	ok(not gs.is_ui_locked() and audio.current_track()==old and not audio._outgoing.playing,"Return to club music")


func _witnesses() -> void:
	# Two riders per job stop on the first run. Use the complete takes over
	# all eight mixes, including rooms and streets with and without rain.
	for zone: String in Bus.STOPS:
		main.go_to(zone,Bus.KEY)
		await _seconds(.65)
		main.open_bus()
		await wait_n()
		if not await press("BusRiders"): return
		for who: String in Bus.Roster.pair(zone,0):
			if not await press("Rider_"+who): return
			var key := "shelter_"+who
			if who in Bus.Weather.NOTES:
				ok(not button(main,"Radio_"+key) and audio.on_air=="","Silent letter from "+who)
			else:
				await _radio(zone,key)
				if failures: return
			if not await press("BusBack"): return
		if not await press("BusBack"): return
	ok(heard.size()==14,"All fourteen interviews")


func _radio(zone: String, clip: String) -> void:
	var record: AudioStreamPlayer = audio._music
	master.clear_buffer()
	stems.clear_buffer()
	voices.clear_buffer()
	if not await press("Radio_"+clip): return
	await _seconds(.24)
	var deadline := Time.get_ticks_msec()+15500
	ok(not heard.has(clip) and audio.radio_time(clip)>.05 and audio.on_air==clip and record.playing and is_equal_approx(record.volume_db,-18.),"Speech over music "+clip)
	heard[clip]=true
	if audio._weather.playing: ok(is_equal_approx(audio._weather.volume_db,audio._rain_base-7.),"Soft rain "+clip)
	while audio.on_air!="" and Time.get_ticks_msec()<deadline: await process_frame
	ok(audio.on_air=="" and not audio._voice.playing and button(main,"Radio_"+clip).text=="Listen","Natural end "+clip)
	await _seconds(.65)
	ok(is_equal_approx(record.volume_db,-6.),"Restored score "+clip)
	if audio._weather.playing: ok(is_equal_approx(audio._weather.volume_db,audio._rain_base),"Restored rain "+clip)
	var out := master.get_buffer(master.get_frames_available())
	var main_levels := _meter(out)
	var bed := _meter(stems.get_buffer(stems.get_frames_available()))
	var actor := _meter(voices.get_buffer(voices.get_frames_available()))
	print("MIX ",zone," ",clip," peak ",snappedf(main_levels.x,.0001)," RMS ",snappedf(main_levels.y,.0001)," voice ",snappedf(actor.y,.0001)," music ",snappedf(bed.y,.0001))
	ok(master.get_discarded_frames()==0 and stems.get_discarded_frames()==0 and voices.get_discarded_frames()==0,"No capture overrun")
	ok(main_levels.x<1. and actor.x<1. and actor.y>.018 and bed.y>.001 and actor.y>bed.y*1.6,"Clean, distinct speech "+clip)
	if "--listen" in OS.get_cmdline_user_args(): _take(out,clip)


func _silent() -> void:
	gs.music_vol = 0.
	gs.voice_vol = 0.
	gs.sfx_vol = 0.
	audio.apply_volumes()
	audio.radio("shelter_kit")
	await _seconds(.24)
	master.clear_buffer()
	await _seconds(.4)
	var silence := master.get_buffer(master.get_frames_available())
	var peak := _meter(silence).x
	print("MUTE ",silence.size()," frames, peak ",peak)
	ok(audio.on_air=="" and not silence.is_empty() and peak<.0004,"Silent when muted")
