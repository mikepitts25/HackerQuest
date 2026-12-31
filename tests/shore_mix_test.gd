extends "res://tests/route_driver.gd"
## Real-time game mix on the dummy driver. One complete discovery per
## address, including a natural score wrap, radio fade and recovery.
const Book := preload("res://scripts/nightline/shore/addresses.gd")
const BPM := [120,112,136,124,160,96,84,132,120,128]
var master := AudioEffectCapture.new()
var stems := AudioEffectCapture.new()
var heard := {}


func scenario() -> void:
	gs.reputation = gs.max_reputation()
	gs.defeated_crew_bosses.assign(GameData.RIOT_CREW_BY_DISTRICT.values())
	gs.line_started = true
	gs.last_district = "plaza"
	gs.status_seen = gs.status_index()
	gs.music_vol = .8
	gs.voice_vol = 1.
	gs.sfx_vol = .9
	audio.apply_volumes()
	change_scene_to_file("res://scenes/iso/iso_main.tscn")
	await scene_changed
	main = current_scene
	var music := AudioServer.get_bus_index("Music")
	stems.buffer_length = 22.
	master.buffer_length = 22.
	var slot := AudioServer.get_bus_effect_count(music)
	var out := AudioServer.get_bus_effect_count(0)
	AudioServer.add_bus_effect(music,stems)
	AudioServer.add_bus_effect(0,master)
	for zone: String in Book.ZONES:
		if zone!="plaza": main.go_to(zone,"from_corp" if zone=="corp_datacenter" else "fast_travel")
		await _play(zone)
		if failures: break
	AudioServer.remove_bus_effect(music,slot)
	if not failures: await _mute()
	AudioServer.remove_bus_effect(0,out)
	if not failures: print("RETURN MAIL MIX PASSED")


func _mute() -> void:
	ok(heard.size()==10,"Music on every map")
	gs.music_vol = 0.
	gs.voice_vol = 0.
	gs.sfx_vol = 0.
	audio.apply_volumes()
	audio.radio("bea_find")
	await _seconds(.19)
	master.clear_buffer()
	await _seconds(.34)
	var silence := master.get_buffer(master.get_frames_available())
	var peak := _meter(silence).x
	ok(audio.on_air=="" and not silence.is_empty() and peak<.0004,"Mute at peak %.6f over %d frames"%[peak,silence.size()])
	print("MUTE ",silence.size()," frames, peak ",peak)


func _play(zone: String) -> void:
	await _seconds(.69)
	var player: AudioStreamPlayer = audio._music
	var song: String = audio.current_track()
	if not ok(player.playing and player.stream is AudioStreamOggVorbis and song==main.DISTRICT_MUSIC[zone] and not heard.has(song),"Record "+zone): return
	heard[song] = true
	var record := player.stream as AudioStreamOggVorbis
	var bpm: int = BPM[Book.ZONES.find(zone)]
	var length := record.get_length()
	var beats := roundi(length*bpm/60.)
	if not ok(record.loop and record.bpm==bpm and absf(audio.SCORES[song]-bpm)<.01 and record.beat_count==beats,"Loop metadata on "+song+" "+str([length,bpm,record.bpm,record.beat_count])): return
	ok(not audio._outgoing.playing and is_equal_approx(player.volume_db,-6.),"Only the new record is playing")
	player.seek(length-.84)
	await _seconds(.174)
	var last: float = audio.record_beat()
	var deadline := Time.get_ticks_msec()+3000
	var loops := 0
	master.clear_buffer()
	stems.clear_buffer()
	while Time.get_ticks_msec()<deadline and loops==0:
		await process_frame
		var beat: float = audio.record_beat()
		if beat<last-.5: loops+=1
		last = beat
	if not ok(loops==1 and last<2. and player.playing,"Natural wrap for "+zone): return
	await _seconds(.649)
	if zone in Book.CASES:
		var clip := Book.narrator(zone)+"_find"
		audio.radio(clip)
		await _seconds(.25)
		ok(audio.on_air==clip and audio.radio_time(clip)>.05,"Playing "+clip)
		ok(is_equal_approx(player.volume_db,-18.),"Ducked "+song)
		if audio._weather.playing: ok(is_equal_approx(audio._weather.volume_db,audio._rain_base-7.),"Rain below the voice")
		deadline = Time.get_ticks_msec()+17000
		while audio.on_air!="" and Time.get_ticks_msec()<deadline: await process_frame
		ok(not audio._voice.playing and audio.on_air=="","End of "+clip)
		await _seconds(.724)
		ok(is_equal_approx(player.volume_db,-6.),"Radio releases music")
		if audio._weather.playing: ok(is_equal_approx(audio._weather.volume_db,audio._rain_base),"Radio releases rain")
	ok(master.get_discarded_frames()==0 and stems.get_discarded_frames()==0,"No capture overrun")
	var samples := master.get_buffer(master.get_frames_available())
	var isolated := stems.get_buffer(stems.get_frames_available())
	var levels := _meter(samples)
	var song_level := _meter(isolated)
	print("MIX ",zone," ",song," ",beats," beats, peak ",snappedf(levels.x,.0001)," RMS ",snappedf(levels.y,.0001)," music ",snappedf(song_level.y,.0001))
	ok(levels.x<1. and levels.y>.005 and song_level.y>.002,"Clean output "+zone)
	var hop := roundi(AudioServer.get_mix_rate()*.105)
	for start in range(0,isolated.size()-hop,hop):
		if not ok(_meter(isolated.slice(start,start+hop)).x>.0001,"No gap "+song+" at frame "+str(start)): return
	if "--listen" in OS.get_cmdline_user_args(): _take(samples,zone)


func _seconds(t: float) -> void:
	var deadline := Time.get_ticks_usec()+roundi(t*1000000)
	while Time.get_ticks_usec()<deadline: await process_frame


func _meter(samples: PackedVector2Array) -> Vector2:
	var peak := 0.
	var power := 0.
	for frame in samples:
		peak = maxf(peak,maxf(absf(frame.x),absf(frame.y)))
		power += frame.length_squared()
	return Vector2(peak,sqrt(power/maxi(2*samples.size(),1)))


func _take(data: PackedVector2Array, zone: String) -> void:
	var buf := PackedByteArray()
	buf.resize(4*data.size())
	for i in data.size():
		buf.encode_s16(i*4,roundi(clampf(data[i].x,-1.,1.)*32767.))
		buf.encode_s16(i*4+2,roundi(clampf(data[i].y,-1.,1.)*32767.))
	var clip := AudioStreamWAV.new()
	clip.stereo = true
	clip.format = AudioStreamWAV.FORMAT_16_BITS
	clip.mix_rate = roundi(AudioServer.get_mix_rate())
	clip.data = buf
	ok(clip.save_to_wav(QA.output("mix_"+zone+".wav"))==OK,"Listen file "+zone)
