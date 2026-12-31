extends "res://tests/route_driver.gd"
## Real-time bus check. Run with the dummy audio driver at normal speed.
## The score stays audible on Master while the four new strips get metered
## in isolation on Music. No device input or output is needed.
const EXPECTED := "11111111"+"10111101"+"10101001"
const PERIOD := 60./128.


func scenario() -> void:
	gs.last_district = "low_tide"
	gs.tide = {"step":1,"dials":[1,1,1,1]}
	gs.music_vol = 1.
	gs.sfx_vol = 0.
	audio.apply_volumes()
	audio.music("afterimage")
	audio._music.bus = "Master"
	var desk: Control = load("res://scripts/nightline/tide/console.gd").new()
	root.add_child(desk)
	desk.mount("mix")
	await wait_n()
	var music := AudioServer.get_bus_index("Music")
	var meter := AudioEffectCapture.new()
	meter.buffer_length = 16.
	var slot := AudioServer.get_bus_effect_count(music)
	AudioServer.add_bus_effect(music,meter)
	desk._listen()
	var deck: AudioStreamPlayer = desk._deck
	var last := -1
	var seen := ""
	var end := Time.get_ticks_msec()+20000
	var round_index := 0
	var last_beat := 0.
	var rewinds := 0
	while Time.get_ticks_msec()<end and deck.playing:
		await process_frame
		var clock := deck.get_playback_position()
		var beat: float = audio.record_beat()
		if beat<last_beat: rewinds += 1
		last_beat = beat
		if clock>4.22 and round_index==0:
			desk._turn(1)
			round_index = 1
		if clock>7.96 and round_index==1:
			desk._turn(3)
			round_index = 2
		if last!=desk._beat:
			last = desk._beat
			if last>=0: seen += str(last)
	await wait_n()
	ok(not deck.playing and desk._play.text=="Play the break" and desk._beat==-1,"Reset at natural end")
	ok(round_index==2 and gs.tide.dials==[1,0,1,0],"Changed both channels during playback")
	ok(seen=="012345670123456701234567","Three passes across the lamps "+seen)
	ok(rewinds==0 and last_beat>102.,"Stage follows the break without reversing")
	ok(meter.get_discarded_frames()==0,"No capture overrun")
	var samples := meter.get_buffer(meter.get_frames_available())
	AudioServer.remove_bus_effect(music,slot)
	audio._music.bus = "Music"
	desk.queue_free()
	var rate := AudioServer.get_mix_rate()
	var first := 0
	while first<samples.size() and absf(samples[first].x)<.02: first+=1
	print("MIX ",samples.size()," frames at ",rate," Hz, first strike ",first," lamps ",seen)
	if not ok(first+roundi(23.34*PERIOD*rate)<samples.size(),"Complete dry take"):return
	# Strike-to-strike peaks tolerate a mix block of initial latency.
	var hits := ""
	for j in 24:
		var centre := first+roundi(j*PERIOD*rate)
		var peak := 0.
		for i in range(maxi(0,centre-roundi(.093*rate)),centre+roundi(.154*rate)):
			peak = maxf(peak,absf(samples[i].x))
		hits += "1" if peak>.035 else "0"
		ok((peak>.035 and peak<.85) if EXPECTED[j]=="1" else peak<.001,"Beat %d peaks at %.5f"%[j+1,peak])
	print("DRUMS ",hits)
	if failures==0:print("LIVE MIX PASSED")
