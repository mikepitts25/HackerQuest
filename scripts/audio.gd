extends Node
## Central mixer. Music and street effects keep separate levels. Radio
## narration dips the music channel temporarily. None of the sound variation
## consumes the gameplay RNG used for loot or encounters.

const SFX_DIR := "res://assets/audio/sfx/"
const MUSIC_DIR := "res://assets/audio/music/"
const POOL := 8
# Jukebox order and measured beats per minute. Street performers and the
# station meter follow the same playback clock, including after a loop.
const SCORES := {"third_rail":84., "orchid":90., "sticker_bomb":112., "conduit":96., "live_wire":120.,
	"afterimage":128., "skywire":120.,
	"postmark":84., "turnstiles":120., "red_envelopes":112., "undertow":136., "carbon_copy":124.,
	"cold_storage":132., "phosphor":160., "float_lights":96., "night_bus":126.,
	"city":160., "corp":120., "darknet":120., "drowned":120.}
# The first four district recordings remain playable in the original format.
const CLASSICS := ["city","corp","darknet","drowned"]
const AMBIENCE := {"seep":-4., "rectifier":-12., "bazaar":-14.}
# Source levels differ by over 50 dB. Give alarms and rival entrances room
# to overlap rewards, radio or dialogue without drowning the rest of the mix.
const EFFECT_DB := {
	"alarm": -12., "bust": -7., "carriage": -7., "cash": -4., "click": -8.,
	"collar": -5., "crew_down": -11., "crew_sting": -14., "escape": -7.,
	"gig": -9., "hack_fail": -11., "hack_ok": 9., "hit": -11., "levelup": -4.,
	"link": -6., "lose": -16., "parry": -8., "riot_down": -14., "riot_sting": -17.,
	"search": -2., "sleep": -6., "surge": -11., "travel": -9., "ui_open": -7., "win": -9.,
	"flyby":-13., "turnstile":-3., "treads":-1., "shutter":-3., "breaker":-3.,
	"sweep":2., "pump":2.5, "bloom":-4., "dispense":0., "trolley":-10.
}
const FOLEY := ["link","parry","surge","collar","carriage","switch","flyby","turnstile",
		"treads","shutter","breaker","sweep","pump","bloom","dispense","trolley"]
var _click_after := 0
# Measured on 24 kHz mono decodes. Bring the quiet recordings close to
# -22 dBFS RMS while preserving headroom on their loudest syllables.
const TRIM_DB := {"mara":-3.5,"jun":6.7,"inez":5.5,"sol":11.5,"ren":.2,"lio":.3,
		"call":-.6,"sister":.7,"doors":-1.6,"waiting":.4,"empty":-.5}
signal radio_changed(clip: String)
signal track_changed(track: String, requested: bool)
var on_air := ""

var _sfx_players: Array[AudioStreamPlayer] = []
var _next := 0
var _closing := false
var _weather: AudioStreamPlayer
var _rain_base := -18.
var _rain_fade: Tween
var _motor: AudioStreamPlayer
var _throttle := 0.
var _sound_rng := RandomNumberGenerator.new()
var _voice: AudioStreamPlayer
var _duck: Tween
var _music: AudioStreamPlayer
var _outgoing: AudioStreamPlayer
var _fade: Tween
var _room: AudioStreamPlayer
var _room_name := ""
var _room_fade: Tween
var _vehicle_after := 0
var _music_track := ""
var _beat_clock := .0
var _cache := {}  # path -> AudioStream (null = known-missing)


func _ready() -> void:
	if OS.has_feature("pc"):
		get_tree().auto_accept_quit = false
	_ensure_buses()
	for i in POOL:
		var p := AudioStreamPlayer.new()
		p.bus = "SFX"
		add_child(p)
		_sfx_players.append(p)
	_sound_rng.randomize()
	_weather = AudioStreamPlayer.new()
	_weather.bus = "SFX"
	_weather.volume_db = -18.0
	_weather.stream = _load(SFX_DIR+"quay.wav")
	if _weather.stream is AudioStreamWAV:
		var drops := _weather.stream as AudioStreamWAV
		drops.loop_mode = AudioStreamWAV.LOOP_FORWARD
		drops.loop_begin = 0
		drops.loop_end = roundi(drops.get_length() * drops.mix_rate)
	add_child(_weather)
	_voice = AudioStreamPlayer.new()
	_voice.bus = "Radio"
	add_child(_voice)
	_voice.finished.connect(stop_radio)
	_music = AudioStreamPlayer.new()
	_music.bus = "Music"
	add_child(_music)
	_outgoing = AudioStreamPlayer.new()
	_outgoing.bus = "Music"
	add_child(_outgoing)
	_room = AudioStreamPlayer.new()
	_room.bus = "SFX"
	add_child(_room)
	apply_volumes()

	# Centralized event SFX, so gameplay code stays clean of audio calls.
	GameState.busted.connect(func() -> void: sfx("bust"))
	GameState.trace_started.connect(func(_r: String, _s: float) -> void: sfx("alarm"))
	GameState.trace_cleared.connect(func(escaped: bool) -> void:
		if escaped:
			sfx("escape"))
	GameState.day_changed.connect(func(_d: int) -> void: sfx("sleep"))
	GameState.jobs_changed.connect(func() -> void: sfx("gig"))
	GameState.leveled_up.connect(func() -> void: sfx("levelup"))


# Give the audio thread time to retire the looping streams on a normal window
# close. GameState receives the same notification and checkpoints immediately.
func _notification(what: int) -> void:
	if what != NOTIFICATION_WM_CLOSE_REQUEST or not OS.has_feature("pc") or _closing:
		return
	_closing = true
	stop_all()
	await get_tree().create_timer(0.15, true, false, true).timeout
	get_tree().quit()


func _exit_tree() -> void:
	# Quitting a desktop SceneTree directly (including a headless packaged
	# launch) bypasses the window event and leaves no more render frames.
	# The mixer still needs its last buffer to release the two loop streams.
	if OS.has_feature("pc") and not _closing and not _music_track.is_empty():
		_closing = true
		stop_all()
		OS.delay_msec(150)


func _ensure_buses() -> void:
	for bus_name in ["Music", "SFX", "Radio"]:
		if AudioServer.get_bus_index(bus_name) == -1:
			AudioServer.add_bus()
			AudioServer.set_bus_name(AudioServer.bus_count - 1, bus_name)


# Play a one-shot sound effect (round-robins the player pool). A little random
# pitch keeps repeated sounds from feeling mechanical.
func sfx(name: String, pitch_var := 0.06) -> void:
	if _closing: return
	var file := name
	if name == "click":
		var now := Time.get_ticks_msec()
		if now < _click_after: return
		_click_after = now + 64
		file = "switch"
	var stream := _load(SFX_DIR + file + (".wav" if file in FOLEY else ".mp3"))
	if stream == null:
		return
	var p := _sfx_players[_next]
	_next = (_next + 1) % POOL
	p.stream = stream
	p.volume_db = EFFECT_DB.get(name,-8.)
	p.pitch_scale = 1.0 + _sound_rng.randf_range(-pitch_var, pitch_var)
	p.play()


# The track currently playing (""/empty = silence). Lets callers stash the
# district track before swapping to event music (e.g. a boss theme) and restore
# it afterward.
func current_track() -> String:
	return _music_track


func record_beat() -> float:
	# Time since the last mix resets on a separate thread. Interpolate
	# the dancers between buffers without reversing a step. Only a record
	# change, seek or wrap to the next loop moves the playhead backwards.
	var seconds := _music.get_playback_position()+minf(.04,AudioServer.get_time_since_last_mix())
	_beat_clock = seconds if seconds<(_beat_clock-.5) else maxf(_beat_clock,seconds)
	return _beat_clock*float(SCORES.get(_music_track,0.))/60.


func cue_break() -> void:
	# Rook's tape is the break in the actual set. Keep the player's music
	# level, ducking and beat clock, even when they play without sound.
	if _music_track!="afterimage": music("afterimage",true)
	_beat_clock = .0
	_music.seek(36.8)


# Switch the looping background track (no-op if it's already playing).
func music(track: String, requested := false) -> void:
	if _closing: return
	if track in ["","title"]: ambience("")
	if track == "": _weather.stop()
	if track == _music_track:
		return
	_music_track = track
	_beat_clock = .0
	if _fade and _fade.is_valid(): _fade.kill()
	if _duck and _duck.is_valid(): _duck.kill()
	_outgoing.stop()
	var vorbis := track in SCORES and track not in CLASSICS
	var stream := _load(MUSIC_DIR + track + (".ogg" if vorbis else ".mp3")) if track != "" else null
	if stream == null:
		_music.stop()
		track_changed.emit("",false)
		return
	var blending := _music.playing
	if blending:
		var previous := _music
		_music = _outgoing
		_outgoing = previous
		_fade = create_tween()
		_fade.tween_property(_outgoing,"volume_db",-58.,.38).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
		_fade.tween_callback(_outgoing.stop)
	var level := -6. if on_air.is_empty() else -18.
	_music.volume_db = -36. if blending else level
	_music.stream = stream
	_music.play()
	track_changed.emit(track,requested)
	if blending: _duck_to(level,.32)


func ambience(sound: String) -> void:
	if _closing or sound == _room_name: return
	_room_name = sound
	if _room_fade and _room_fade.is_valid(): _room_fade.kill()
	_room.stop()
	if sound.is_empty(): return
	_room.stream = _load("res://assets/audio/ambience/"+sound+".ogg")
	_room.volume_db = -60.
	_room.play()
	_room_level(.46)


func _room_level(seconds: float) -> void:
	if _room_name.is_empty(): return
	if _room_fade and _room_fade.is_valid(): _room_fade.kill()
	var db: float = AMBIENCE[_room_name] - (0. if on_air.is_empty() else 9.)
	_room_fade = create_tween()
	_room_fade.tween_property(_room,"volume_db",db,seconds)


func passing_vehicle(on_rails := false) -> void:
	var now := Time.get_ticks_msec()
	if now < _vehicle_after or GameState.is_ui_locked() or not on_air.is_empty(): return
	_vehicle_after = now + 8300
	if on_rails: sfx("trolley",.018)
	else: sfx("flyby",.11)


func rainfall(outside: bool, intensity := .53) -> void:
	if _closing: return
	var level := -18.+(clampf(intensity,0.,1.)-.53)*6.
	if not is_equal_approx(level,_rain_base) or not _weather.playing:
		_rain_base = level
		_rain_level(.14 if _weather.playing else 0.)
	if outside and _weather.stream and not _weather.playing:
		_weather.play()
	elif not outside:
		_weather.stop()


func _rain_level(seconds: float) -> void:
	if _rain_fade and _rain_fade.is_valid(): _rain_fade.kill()
	var level := _rain_base-(7. if on_air!="" else 0.)
	if seconds<=0. or not _weather.playing:
		_weather.volume_db = level
		return
	_rain_fade = create_tween()
	_rain_fade.tween_property(_weather,"volume_db",level,seconds)


# Only the operator drives this channel. Bystanders and allies can ride
# alongside without multiplying the sound. Use actual travel after sliding.
func board_speed(speed: float, delta: float) -> void:
	if _closing or GameState.sfx_vol<=.01:
		if _throttle>0.: park_board()
		return
	var target := clampf(speed/10.25,0.,1.2) if speed>.25 else 0.
	if target==0. and _throttle==0.: return
	_throttle = move_toward(_throttle,target,delta*(3.46 if target>_throttle else 4.12))
	if _throttle==0.:
		park_board()
		return
	if not _motor:
		_motor = AudioStreamPlayer.new()
		_motor.bus = "SFX"
		_motor.stream = _load(SFX_DIR+"induction.wav")
		add_child(_motor)
	_motor.pitch_scale = .79+.51*_throttle
	_motor.volume_db = (-20. if on_air.is_empty() else -32.)+linear_to_db(minf(1.,_throttle))
	if not _motor.playing: _motor.play()


func park_board() -> void:
	_throttle = 0.
	if _motor: _motor.stop()


func stop_all() -> void:
	park_board()
	if _duck and _duck.is_valid(): _duck.kill()
	if _fade and _fade.is_valid(): _fade.kill()
	if _room_fade and _room_fade.is_valid(): _room_fade.kill()
	if _rain_fade and _rain_fade.is_valid(): _rain_fade.kill()
	for p in _sfx_players:
		p.stop()
	_music_track = ""
	track_changed.emit("",false)
	_music.stop()
	_outgoing.stop()
	_room.stop()
	_room_name = ""
	_voice.stop()
	on_air = ""
	radio_changed.emit("")
	_weather.stop()
	_music.volume_db = -6.0


func radio(clip: String) -> void:
	if _closing: return
	var sound := _load("res://assets/audio/voice/" + clip + ".mp3")
	if not sound or GameState.voice_vol <= 0.01:
		stop_radio()
		return
	_voice.stream = sound
	_voice.volume_db = TRIM_DB.get(clip,0.)
	_voice.play()
	on_air = clip
	radio_changed.emit(clip)
	_duck_to(-18.0, 0.1)
	_room_level(.1)
	_rain_level(.1)


## Negative for a silent radio or a different speaker. Use the channel's
## playhead so that replaying a line also restarts the actor's expression.
func radio_time(clip: String) -> float:
	if clip != on_air or not _voice.playing or GameState.voice_vol <= 0.01:
		return -1.0
	return _voice.get_playback_position()


func stop_radio() -> void:
	_voice.stop()
	on_air = ""
	radio_changed.emit("")
	if not _closing:
		_duck_to(-6.0, 0.4)
		_room_level(.4)
		_rain_level(.4)


func _duck_to(db: float, seconds: float) -> void:
	if _duck and _duck.is_valid():
		_duck.kill()
	_duck = create_tween()
	_duck.tween_property(_music, "volume_db", db, seconds)


func apply_volumes() -> void:
	if GameState.sfx_vol<=.01: park_board()
	if not _voice.playing:
		_music.volume_db = -6.0
	AudioServer.set_bus_volume_db(AudioServer.get_bus_index("Radio"), _vol_db(GameState.voice_vol))
	AudioServer.set_bus_volume_db(AudioServer.get_bus_index("Music"), _vol_db(GameState.music_vol))
	AudioServer.set_bus_volume_db(AudioServer.get_bus_index("SFX"), _vol_db(GameState.sfx_vol))


func _vol_db(v: float) -> float:
	return -80.0 if v <= 0.01 else linear_to_db(v)


func _load(path: String) -> AudioStream:
	if _cache.has(path):
		return _cache[path]
	var stream: AudioStream = null
	if ResourceLoader.exists(path):
		stream = load(path)
		# Music loops; one-shot SFX don't.
		if stream is AudioStreamMP3:
			stream.loop = path.begins_with(MUSIC_DIR)
		elif stream is AudioStreamOggVorbis:
			stream.loop = path.begins_with(MUSIC_DIR) or path.begins_with("res://assets/audio/ambience/")
	_cache[path] = stream
	return stream
