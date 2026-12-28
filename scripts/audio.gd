extends Node
## Central mixer. Music and street effects keep separate levels. Radio
## narration dips the music channel temporarily. None of the sound variation
## consumes the gameplay RNG used for loot or encounters.

const SFX_DIR := "res://assets/audio/sfx/"
const MUSIC_DIR := "res://assets/audio/music/"
const POOL := 8
# Source levels differ by over 50 dB. Give alarms and rival entrances room
# to overlap rewards, radio or dialogue without drowning the rest of the mix.
const EFFECT_DB := {
	"alarm": -12., "bust": -7., "carriage": -7., "cash": -4., "click": -8.,
	"collar": -5., "crew_down": -11., "crew_sting": -14., "escape": -7.,
	"gig": -9., "hack_fail": -11., "hack_ok": 9., "hit": -11., "levelup": -4.,
	"link": -6., "lose": -16., "parry": -8., "riot_down": -14., "riot_sting": -17.,
	"search": -2., "sleep": -6., "surge": -11., "travel": -9., "ui_open": -7., "win": -9.
}
const FOLEY := ["link","parry","surge","collar","carriage","switch"]
var _click_after := 0
# Measured on 24 kHz mono decodes. Bring the quiet recordings close to
# -22 dBFS RMS while preserving headroom on their loudest syllables.
const TRIM_DB := {"mara":-3.5,"jun":6.7,"inez":5.5,"sol":11.5,"ren":.2,"lio":.3,
		"call":-.6,"sister":.7,"doors":-1.6,"waiting":.4,"empty":-.5}
signal radio_changed(clip: String)
var on_air := ""

var _sfx_players: Array[AudioStreamPlayer] = []
var _next := 0
var _closing := false
var _weather: AudioStreamPlayer
var _sound_rng := RandomNumberGenerator.new()
var _voice: AudioStreamPlayer
var _duck: Tween
var _music: AudioStreamPlayer
var _music_track := ""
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


# Switch the looping background track (no-op if it's already playing).
func music(track: String) -> void:
	if _closing: return
	if track == "":
		_weather.stop()
	if track == _music_track:
		return
	_music_track = track
	var stream := _load(MUSIC_DIR + track + ".mp3")
	if stream == null:
		_music.stop()
		return
	_music.stream = stream
	_music.play()


func rainfall(outside: bool) -> void:
	if _closing: return
	if outside and _weather.stream and not _weather.playing:
		_weather.play()
	elif not outside:
		_weather.stop()


func stop_all() -> void:
	if _duck and _duck.is_valid(): _duck.kill()
	for p in _sfx_players:
		p.stop()
	_music_track = ""
	_music.stop()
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


func _duck_to(db: float, seconds: float) -> void:
	if _duck and _duck.is_valid():
		_duck.kill()
	_duck = create_tween()
	_duck.tween_property(_music, "volume_db", db, seconds)


func apply_volumes() -> void:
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
	_cache[path] = stream
	return stream
