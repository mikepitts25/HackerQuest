extends Button
## One radio channel. A saved message can be replayed, stopped by leaving the
## page, or heard again from its entry. Never infer ownership from a caption.
const Print := preload("res://scripts/nightline/print.gd")

var clip := ""


func mount(parent: Control, voice: String) -> void:
	name = "Radio_"+voice
	clip = voice
	focus_mode = Control.FOCUS_ALL
	custom_minimum_size = Vector2(130,78)
	size_flags_vertical = Control.SIZE_SHRINK_CENTER
	size_flags_horizontal = Control.SIZE_SHRINK_END
	add_theme_font_override("font",UITheme.STRONG)
	add_theme_font_size_override("font_size",22)
	parent.add_child(self)
	Audio.radio_changed.connect(_refresh)
	visibility_changed.connect(_visibility)
	_refresh(Audio.on_air)


func _refresh(current: String) -> void:
	var active := clip==current
	disabled = GameState.voice_vol <= .01
	text = "Muted" if disabled else ("Stop audio" if active else "Listen")
	Print.paint(self,UITheme.GOLD if active else UITheme.MINT)


func _pressed() -> void:
	if Audio.on_air==clip:
		Audio.stop_radio()
	else:
		Audio.radio(clip)


func _visibility() -> void:
	if not is_visible_in_tree() and is_instance_valid(Audio) and Audio.on_air == clip:
		Audio.stop_radio()
