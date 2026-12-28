extends "res://tests/route_driver.gd"
## Verify the actual radio mixer and in-game access to recordings. Test the
## captions and routes separately from whether the take feels right to a listener.
const Line := preload("res://scripts/nightline/line.gd")


func _check_effects() -> void:
	gs.sfx_vol = 0.
	audio.apply_volumes()
	var bus := AudioServer.get_bus_index("SFX")
	ok(AudioServer.get_bus_volume_db(bus)<=-79.9,"Mute covers all interface sounds")
	audio._click_after = 0
	for key: String in audio.EFFECT_DB:
		var channel: AudioStreamPlayer = audio._sfx_players[audio._next]
		audio.sfx(key,0.)
		var expected := "switch.wav" if key=="click" else key+(".wav" if key in audio.FOLEY else ".mp3")
		ok(channel.stream and channel.stream.resource_path.ends_with("/"+expected),"Loaded "+key)
		ok(channel.bus=="SFX" and absf(channel.volume_db-audio.EFFECT_DB[key])<.05,"Applied trim "+key)
		channel.stop()
	var next: int = audio._next
	audio._click_after = Time.get_ticks_msec()+100
	audio.sfx("click")
	ok(audio._next==next,"Slider moves cannot stack clicks")
	gs.sfx_vol = 1.
	audio.apply_volumes()
	ok(is_zero_approx(AudioServer.get_bus_volume_db(bus)),"Effects restored independently of muted voice")


func scenario() -> void:
	gs.voice_vol = 1.
	gs.reduced_motion = true
	gs.last_district = "plaza"
	gs.line_started = true
	change_scene_to_file("res://scenes/iso/iso_main.tscn")
	await scene_changed
	main = current_scene
	hud = main.hud
	await wait_n()
	for clip: String in ["call","sister","doors","waiting","empty"] + Line.TAPES:
		audio.radio(clip)
		await wait_n(9)
		var track: AudioStream = audio._voice.stream
		var path := "res://assets/audio/voice/"+clip+".mp3"
		if not ok(track and track.resource_path == path and audio.on_air == clip,"Loaded exact audio for "+clip):return
		ok(track.get_length()>2. and not track.loop and audio._voice.playing,"One shot "+clip)
		ok(audio._music.volume_db < -16.9 and absf(audio._voice.volume_db-audio.TRIM_DB[clip])<.1,"Music duck and level for "+clip)
	audio.stop_radio()
	await wait_n(31)
	ok(audio.on_air.is_empty() and not audio._voice.playing and absf(audio._music.volume_db+6.)<.1,"Music returns")
	if not await press("ActionButton"):return
	await wait_n()
	var call: Node = main.get_node("UILayer/Transmission")
	await solve(call,"V")
	ok(audio.on_air=="mara","Receipt plays only the kept voice")
	if not await press("Radio_mara"):return
	ok(audio.on_air.is_empty(),"Stop during playback")
	if not await press("Radio_mara"):return
	ok(audio.on_air=="mara","Replay the saved line")
	if not await press("Back to the street"):return
	ok(audio.on_air.is_empty(),"Leaving the receipt stops playback")
	if not await press("ActionButton"):return
	ok(audio.on_air.is_empty() and main.has_node("UILayer/StationOffice"),"Revisiting a station waits for Listen")
	if not await press("Radio_mara"):return
	ok(audio.on_air=="mara","Listening at the actual relay")
	if not await press("OfficeBack"):return
	ok(audio.on_air.is_empty(),"Closing review stops playback")
	for i in 6:
		gs.line_history[Line.ORDER[i]] = "V" if i%2==0 else "$"
	if not await press("ActionButton"):return
	if not await press("AllStations"):return
	if not await press("Project1"):return
	ok(not button(current_scene,"Radio_jun") and audio.on_air.is_empty(),"Sold voices unavailable at the station office")
	if not await press("OfficeBack"):return
	if not await press("OfficeBack"):return
	if not await press("QuestsButton"):return
	await wait_n()
	await snap("radio_journal")
	for i in 6:
		var clip: String = Line.TAPES[i]
		var key := "Radio_"+clip
		if i%2==0:
			if not await press(key):return
			ok(audio.on_air==clip,"Journal plays "+clip)
		else:
			ok(button(hud,key)==null,"Sold tape is silent "+clip)
	if not await press("Back to city"):return
	ok(audio.on_air.is_empty(),"Closing journal clears the active clip")
	gs.game_beaten = true
	for item: String in ["waiting","doors","empty"]:
		if item=="doors":gs.line_history.drowned_quarter = "V"
		if item=="empty":
			for stop in Line.ORDER: gs.line_history[stop]="$"
		main._check_ending(true)
		await wait_n()
		var cabin_page := main.get_node("UILayer/LastTrain")
		var cabin: Node = cabin_page._cabin
		ok(not cabin.is_processing(),"Reduced motion holds the train still")
		ok(cabin.actors.size()==Line.count_voices(gs),"Reconstruct the physical roster")
		var start: Transform3D = cabin._camera.transform
		for i in 6:
			if not await press("Seat%d" % (i+1),cabin_page): return
			var kept: bool = gs.line_history.get(Line.ORDER[i])=="V"
			ok(cabin.actors.has(i)==kept,"Correct passenger at position %d" % i)
			ok(cabin_page._line.text==(Line.CHAPTERS[i].tape if kept else Line.CHAPTERS[i].cut),"Accurate caption at position %d" % i)
			ok(audio.on_air==(Line.TAPES[i] if kept else ""),"Only preserved voices play")
			ok(cabin._camera.transform==start,"Reduced motion keeps camera still")
		await snap("cabin_"+item)
		if not await press("Doors",cabin_page):return
		ok(cabin_page._cabin==null,"Reduced motion opens the doors directly")
		ok(audio.on_air==item,"Ending uses "+item)
		await snap("signoff_"+item)
		if not await press("Keep exploring"):return
		ok(audio.on_air.is_empty(),"No radio leak")
	gs.voice_vol = 0.
	audio.apply_volumes()
	main._check_ending(true)
	await wait_n()
	if not await press("Doors"):return
	ok(not audio._voice.playing and audio.on_air.is_empty(),"Mute survives replay")
	var ending := main.get_node("UILayer/LastTrain")
	var readable := false
	for line in ending.find_children("*","Label",true,false):
		if line.text==Line.EMPTY and line.is_visible_in_tree(): readable = true
	ok(readable and not button(ending,"Radio_empty"),"Caption is visible with muted radio")
	if not await press("Keep exploring"):return
	_check_effects()
	if failures==0:print("RADIO MIX PASSED")
