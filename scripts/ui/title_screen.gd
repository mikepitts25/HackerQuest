extends Control
## The first call is playable before character creation. An existing run is
## untouched until the new identity is explicitly confirmed and saved.
const Print = preload("res://scripts/nightline/print.gd")
const Transmission = preload("res://scripts/nightline/transmission.gd")
const WORLD_SCENE := "res://scenes/iso/iso_main.tscn"
const CREATION_SCENE := "res://scenes/ui/char_creation.tscn"
var _new_btn: Button
var _menu: VBoxContainer
var _roster: Array
var _latest := -1
var _has_files := false
var _error: Label
var _logo: TextureRect
var _poster: TextureRect
var _info: Dictionary
var _busy := false
var _edits := {}


func _ready() -> void:
	GameState.autosave_enabled = false
	theme = UITheme.theme()
	GameState.cancel_operator()
	_roster = GameState.operator_roster()
	for record: Dictionary in _roster:
		_has_files = _has_files or not record.empty
		if record.valid and (_latest < 0 or record.revision > _info.revision):
			_info = record
			_latest = record.slot
	for id: String in _info.get("prefs", {}):
		GameState.set(id, _info.prefs[id])
	Audio.apply_volumes()
	Audio.music("title")
	Audio.rainfall(true)
	_build()
	Navigation.push(_menu)


func _build() -> void:
	Print.background(self)
	_poster = Print.image(self, preload("res://assets/nightline/harbor.png"))
	_poster.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var rain := preload("res://scripts/nightline/weather.gd").new()
	add_child(rain)
	var layout := Print.frame(self, 44, 628)
	var col := Print.column(layout, 0)
	_logo = Print.image(col, preload("res://assets/nightline/wordmark.svg"), Vector2.ZERO, TextureRect.STRETCH_KEEP_ASPECT_CENTERED)
	var subtitle := Print.label(col, "N  I  G  H  T       L  I  N  E", 24, UITheme.GOLD, UITheme.STRONG)
	subtitle.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	Print.space(col, true)
	_menu = Print.column(col, 10)
	if not _info.is_empty():
		var cont := Print.button(_menu, "Continue    /    Day %d" % _info.day, _on_continue, true, 86)
		cont.name = "Continue"
		cont.add_theme_font_size_override("font_size", 32)
		var caption := Print.label(_menu, "%s     /     LEVEL %d     /     %d OF 6 STOPS     /     %d %s" % [
			str(_info.handle).left(16),_info.level,_info.stops,_info.voices,"VOICE" if _info.voices==1 else "VOICES"], 21, UITheme.TEXT, UITheme.HEAD,true)
		caption.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	var actions := Print.row(_menu,12)
	_new_btn = Print.button(actions, "New game   /   Switch operator" if _has_files else "Answer the call", _on_new_game, _latest<0, 78 if _has_files else 92)
	_new_btn.name = "NewGame"
	_new_btn.size_flags_horizontal = SIZE_EXPAND_FILL
	var controls := Print.button(actions,"Settings",_settings)
	controls.name = "TitleSettings"
	controls.custom_minimum_size.x = 143.
	controls.icon = preload("res://assets/ui/icons/settings.svg")
	controls.add_theme_constant_override("h_separation",8)
	Navigation.horizontal(actions)
	if not _has_files:
		_new_btn.add_theme_font_size_override("font_size", 33)
	_error = Print.label(_menu, "", 23, UITheme.CORAL, UITheme.STRONG, true)
	_error.visible = false
	if _has_files and _latest<0:
		_error.text = "Your save could not be read. You can start in a different slot."
		_error.visible = true
	var foot := Print.row(col)
	foot.custom_minimum_size.y = 62 if not _has_files else 16
	if not _has_files:
		Print.space(foot)
		Print.label(foot, "TRAIN 09     /     DISTRESS FREQUENCY", 19, UITheme.MUTED, UITheme.HEAD)
		Print.space(foot)
	resized.connect(_layout)
	_layout()


func _layout() -> void:
	# Leave the bell in full view even on a wide tablet.
	var wide := size.aspect() > 0.62
	_logo.custom_minimum_size.y = minf(300.0, size.y * (0.18 if wide else 0.203))
	_poster.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED if wide else TextureRect.STRETCH_KEEP_ASPECT_COVERED


func _settings() -> void:
	if _busy or Navigation.page()!=_menu or has_node("Preferences"):return
	var panel := preload("res://scripts/nightline/preferences.gd").new()
	add_child(panel)
	panel.changed.connect(func(key: String, value: Variant) -> void: _edits[key]=value)
	panel.open()


func _on_continue(slot := -1) -> void:
	if _busy:
		return
	if slot<0: slot = _latest
	if slot<0 or not GameState.load_game(slot):
		_error.text = "Unable to load your save. The file hasn’t been changed."
		_error.visible = true
		return
	# Loading applies that operator's own mix. Carry only the individual
	# choices made explicitly on this visit to the title.
	for key: String in _edits:
		GameState.set(key,_edits[key])
	Audio.apply_volumes()
	_busy = true
	get_tree().change_scene_to_file(WORLD_SCENE)


func _on_new_game() -> void:
	if _busy or has_node("Operators"): return
	if not _has_files:
		_answer(0,false)
		return
	var selection := preload("res://scripts/nightline/operators.gd").new()
	add_child(selection)
	selection.continuing.connect(_on_continue)
	selection.starting.connect(_answer)
	selection.open(_roster,_latest)


func _answer(slot: int, replacing: bool) -> void:
	if _busy: return
	if not GameState.reserve_operator(slot,replacing):
		_error.text = "That slot changed. Return to the title and check your operators."
		_error.visible = true
		return
	_busy = true
	var call := Transmission.new()
	add_child(call)
	call.closed.connect(_on_call_closed)
	call.open()


func _on_call_closed(delivered: bool) -> void:
	if delivered:
		get_tree().change_scene_to_file(CREATION_SCENE)
	else:
		_busy = false
		GameState.cancel_operator()
