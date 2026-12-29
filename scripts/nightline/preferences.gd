extends Control
## Let players adjust the very first radio call. Changes are live, but
## the title never writes a slot. Only requested edits follow a Continue.
signal changed(key: String, value: Variant)
const Print := preload("res://scripts/nightline/print.gd")
const Art := preload("res://scripts/ui/signal_art.gd")
const CHANNELS := {"music_vol":"Music","sfx_vol":"Sound FX","voice_vol":"Radio"}
var _sliders := {}
var _backup := {}
var _mute: Button
var _ready_to_close := false


func open() -> void:
	name = "Preferences"
	theme = UITheme.theme()
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	Print.background(self)
	var stack := Print.column(Print.frame(self,35,670),16)
	Print.space(stack,true)
	var bar := Print.row(stack)
	Art.badge(bar,"settings",47,UITheme.VIOLET)
	Print.label(bar,"SETTINGS",53,UITheme.PAPER,UITheme.DISPLAY,true)
	var credits := Print.button(bar,"Credits",_credits)
	credits.name = "Credits"
	var panel := Print.column(Print.box(stack,UITheme.GLASS,18,UITheme.MINT),6)
	var audio_bar := Print.row(panel)
	Art.badge(audio_bar,"radio",30,UITheme.MINT)
	Print.label(audio_bar,"SOUND",30,UITheme.MINT,UITheme.HEAD,true)
	_mute = Print.button(audio_bar,"Mute all",_mute_all)
	_mute.name = "MuteAll"
	_mute.custom_minimum_size.x = 150
	for key: String in CHANNELS:
		_sliders[key] = volume_row(panel,CHANNELS[key],GameState.get(key),_volume.bind(key))
		_sliders[key].name = key
	_update_mute()
	Print.label(panel,"All radio calls have captions.",24,UITheme.MUTED,UITheme.BODY,true)
	_option(stack,"reduced_motion","Reduce motion","Stop rain, camera shake, pulses and idle animation.")
	_option(stack,"relaxed_trace","Longer escapes","Triple the time to escape a new trace.")
	Print.label(stack,"Changes apply to the next operator you play.",24,UITheme.MUTED,UITheme.BODY,true)
	var done := Print.button(stack,"Done",_close,true,90)
	done.name = "SettingsDone"
	Print.space(stack,true)
	Navigation.push(self,_mute)
	_ready_to_close = true


static func volume_row(parent: Control, title: String, value: float, update: Callable) -> HSlider:
	var row := Print.row(parent,14)
	var label := Print.label(row,title,26,UITheme.TEXT,UITheme.STRONG)
	label.custom_minimum_size.x = 110
	var slider := HSlider.new()
	slider.min_value = 0.
	slider.max_value = 1.
	slider.step = 0.01
	slider.value = value
	slider.size_flags_horizontal = SIZE_EXPAND_FILL
	slider.accessibility_name = title
	slider.custom_minimum_size = Vector2(0,82)
	slider.focus_mode = Control.FOCUS_ALL
	row.add_child(slider)
	var pct := Print.label(row,"%d%%" % roundi(slider.value*100.),24,UITheme.PAPER,UITheme.HEAD)
	pct.custom_minimum_size.x = 62
	pct.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	slider.value_changed.connect(func(v: float) -> void:
		pct.text = "%d%%" % roundi(v*100.)
		update.call(v))
	return slider


func _option(list: Control, key: String, heading: String, detail: String) -> void:
	var row := Print.row(Print.box(list,UITheme.GLASS,18),18)
	var info := Print.column(row,3)
	Print.label(info,heading,29,UITheme.PAPER,UITheme.STRONG,true)
	Print.label(info,detail,24,UITheme.MUTED,UITheme.BODY,true)
	var toggle := Print.button(row,"",_toggle.bind(key))
	toggle.name = key
	toggle.accessibility_name = heading
	toggle.toggle_mode = true
	toggle.custom_minimum_size.x = 125
	toggle.size_flags_vertical = SIZE_SHRINK_CENTER
	_show_state(toggle,GameState.get(key))


static func _show_state(toggle: Button, active: bool) -> void:
	toggle.text = "On" if active else "Off"
	toggle.set_pressed_no_signal(active)
	Print.select(toggle,active)


func _toggle(key: String) -> void:
	var enabled: bool = not GameState.get(key)
	GameState.set(key,enabled)
	changed.emit(key,enabled)
	_show_state(find_child(key,true,false),enabled)
	GameState.stats_changed.emit()


func _volume(value: float, key: String) -> void:
	GameState.set(key,value)
	changed.emit(key,value)
	Audio.apply_volumes()
	if key=="sfx_vol": Audio.sfx("click")
	_update_mute()


func _silent() -> bool:
	return GameState.music_vol<=.01 and GameState.sfx_vol<=.01 and GameState.voice_vol<=.01


func _update_mute() -> void:
	_mute.text = "Restore sound" if _silent() else "Mute all"


func _mute_all() -> void:
	if _silent():
		var mix := _backup if not _backup.is_empty() else {"music_vol":.8,"sfx_vol":.9,"voice_vol":1.}
		for key: String in CHANNELS:
			_mix_channel(key,mix[key])
	else:
		_backup.clear()
		for key: String in CHANNELS:
			_backup[key] = GameState.get(key)
			_mix_channel(key,0.)


func _mix_channel(key: String, value: float) -> void:
	# A zeroed slider emits no change. Mute all must also silence a
	# different operator whose saved level for that channel is nonzero.
	if is_equal_approx(_sliders[key].value,value):
		changed.emit(key,value)
	else:
		_sliders[key].value = value


func _credits() -> void:
	if has_node("CreditsPage"):return
	var page := preload("res://scripts/nightline/credits.gd").new()
	add_child(page)
	page.open()


func _input(event: InputEvent) -> void:
	if _ready_to_close and Navigation.page()==self and event.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled()
		_close()


func _close() -> void:
	if not _ready_to_close:return
	_ready_to_close = false
	hide()
	queue_free()
