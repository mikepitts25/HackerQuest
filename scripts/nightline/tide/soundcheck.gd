extends AudioStreamPlayer
## Rook's four dry channels. Schedule the samples on the audio thread so
## a slow frame can't drop a knock or drift away from the lamps.
const Dial := preload("res://scripts/nightline/tide/instrument.gd")
const HITS := [
	preload("res://assets/audio/tide/floor.wav"), preload("res://assets/audio/tide/tunnel.wav"),
	preload("res://assets/audio/tide/door.wav"), preload("res://assets/audio/tide/rain.wav")
]
const ROUNDS := 3
const LEAD := .70
var _channels: AudioStreamSynchronized
var _latency := 0.
var _last_column := -1


func start(data: Array) -> void:
	if not _channels:
		bus = "Music"
		_channels = AudioStreamSynchronized.new()
		_channels.stream_count = HITS.size()
		for i in HITS.size():
			_channels.set_sync_stream(i,_pattern(HITS[i],Dial.STRIPS[i]))
		stream = _channels
	mix_channels(data)
	_latency = AudioServer.get_output_latency()
	_last_column = -1
	Audio.cue_break()
	play()


func mix_channels(data: Array) -> void:
	if not _channels: return
	for i in HITS.size():
		_channels.set_sync_stream_volume(i,0. if data[i] else -80.)


func column() -> int:
	if not playing: return -1
	# The mixer and render clocks update on separate threads. At a block
	# boundary a fresh time estimate can go back a few ms. Use the actual
	# sample cursor for the discrete lamps and never wrap into a fourth pass.
	var elapsed := get_playback_position()-_latency-LEAD
	_last_column = maxi(_last_column,floori(elapsed*Audio.SCORES.afterimage/60.))
	if _last_column<0 or _last_column>=ROUNDS*Dial.TARGET.length(): return -1
	return _last_column % Dial.TARGET.length()


func _pattern(hit: AudioStreamWAV, strip: String) -> AudioStreamWAV:
	# Imports are mono, uncompressed 16-bit. Padding, not pitch, sets the tempo.
	var beat_bytes := 2*roundi(hit.mix_rate*60./Audio.SCORES.afterimage)
	var pcm := PackedByteArray()
	pcm.resize(2*roundi(hit.mix_rate*LEAD))
	pcm.fill(0)
	var attack := hit.data
	var silence := PackedByteArray()
	silence.resize(beat_bytes)
	silence.fill(0)
	attack.append_array(silence)
	attack.resize(beat_bytes)
	for j in strip.length()*ROUNDS:
		pcm.append_array(attack if strip[j%strip.length()]=="1" else silence)
	var layer := AudioStreamWAV.new()
	layer.format = AudioStreamWAV.FORMAT_16_BITS
	layer.mix_rate = hit.mix_rate
	layer.data = pcm
	return layer
