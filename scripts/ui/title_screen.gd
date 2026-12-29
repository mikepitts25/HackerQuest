extends Control
## An existing run stays untouched until the new operator is confirmed and saved.
const Print = preload("res://scripts/nightline/print.gd")
const Art := preload("res://scripts/ui/signal_art.gd")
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
var _frame: MarginContainer
var _info: Dictionary
var _busy := false
var _reflection: Tween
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
	_poster = Print.image(self, preload("res://assets/nightline/night_signal.png"), Vector2.ZERO, TextureRect.STRETCH_SCALE)
	_poster.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_poster.material = ShaderMaterial.new()
	_poster.material.shader = preload("res://assets/nightline/poster.gdshader")
	# Keep the tracks on their own canvas item, outside the poster shader.
	var margin := Control.new()
	margin.mouse_filter = MOUSE_FILTER_IGNORE
	_poster.add_child(margin)
	margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	margin.draw.connect(_side_tracks.bind(margin))
	var rain := preload("res://scripts/nightline/weather.gd").new()
	add_child(rain)
	_frame = Print.frame(self, 38, 642)
	var col := Print.column(_frame, 0)
	_logo = Print.image(col, preload("res://assets/nightline/wordmark.svg"), Vector2.ZERO, TextureRect.STRETCH_KEEP_ASPECT_CENTERED)
	_logo.material = ShaderMaterial.new()
	_logo.material.shader = preload("res://assets/nightline/wordmark.gdshader")
	var band := Print.row(col,18)
	Art.rail(band,false,UITheme.MAGENTA)
	var subtitle := Print.label(band,"N  I  G  H  T      L  I  N  E",29,UITheme.PAPER,UITheme.STRONG)
	subtitle.accessibility_name = "Night Line"
	Art.rail(band,true,UITheme.MAGENTA)
	Print.space(col, true)
	_menu = Print.column(col, 12)
	if not _info.is_empty():
		var cont := Print.button(_menu, "Continue    /    Day %d" % _info.day, _on_continue, true, 92)
		cont.name = "Continue"
		cont.add_theme_font_size_override("font_size", 33)
		Art.button(cont,"play",36,UITheme.INK)
		var line := Print.row(_menu,10)
		Art.badge(line,"operator",28,UITheme.MAGENTA)
		var handle := Print.label(line,str(_info.handle).left(16),23,UITheme.PAPER,UITheme.HEAD,true)
		var progress := Print.label(line,"LV %d    /    %d OF 6 STOPS    /    %d %s" % [
			_info.level,_info.stops,_info.voices,"VOICE" if _info.voices==1 else "VOICES"],23,UITheme.TEXT,UITheme.HEAD)
		for caption in [handle,progress]:
			caption.add_theme_constant_override("outline_size",6)
			caption.add_theme_color_override("font_outline_color",UITheme.INK)
	var actions := Print.row(_menu,14)
	_new_btn = Print.button(actions, "New game   /   Switch operator" if _has_files else "New game", _on_new_game, _latest<0, 80 if _has_files else 104)
	_new_btn.name = "NewGame"
	_new_btn.size_flags_horizontal = SIZE_EXPAND_FILL
	_new_btn.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	var controls := Print.button(actions,"Settings",_settings)
	controls.name = "TitleSettings"
	controls.custom_minimum_size.x = 170.
	controls.add_theme_font_size_override("font_size",25)
	Art.button(controls,"settings",32,UITheme.MINT)
	Navigation.horizontal(actions)
	if not _has_files:
		_new_btn.add_theme_font_size_override("font_size", 38)
		Art.button(_new_btn,"play",39,UITheme.INK,16)
	else:
		Art.button(_new_btn,"swap",31,UITheme.MINT if _latest >= 0 else UITheme.INK)
	_error = Print.label(_menu, "", 23, UITheme.CORAL, UITheme.STRONG, true)
	_error.visible = false
	if _has_files and _latest<0:
		_error.text = "Your save could not be read. You can start in a different slot."
		_error.visible = true
	if not _has_files:
		var foot := Print.row(col,12)
		foot.custom_minimum_size.y = 76
		Art.badge(foot,"train",29,UITheme.MINT)
		Print.label(foot, "PLATFORM 4B",23,UITheme.TEXT,UITheme.HEAD)
		Print.space(foot)
		Art.badge(foot,"radio",30,UITheme.MAGENTA)
		Print.label(foot, "02:16",22,UITheme.TEXT,UITheme.mono_font())
	_frame.resized.connect(_layout)
	_frame.theme_changed.connect(_layout)
	_layout()
	if not GameState.reduced_motion:
		_reflection = _logo.create_tween().set_trans(Tween.TRANS_SINE)
		_reflection.tween_method(_shine,-.2,1.4,1.25)


func _shine(at: float) -> void:
	_logo.material.set_shader_parameter("glint",at)


func _layout() -> void:
	var area := _frame.size
	if area.y <= 0.: return
	var top := _frame.get_theme_constant("margin_top")
	_logo.custom_minimum_size.y = clampf(minf(area.y * .205, area.y * .284 - top - 48.), 0., 306.)
	_poster.material.set_shader_parameter("width_ratio",area.aspect()/_poster.texture.get_size().aspect())


# A pair of transit lines sits in the spare ink on wider tablets. Use
# the last played operator's stop count, without loading or editing a save.
func _side_tracks(margin: Control) -> void:
	var area := margin.size
	var gutter := (area.x - area.y * _poster.texture.get_size().aspect()) * .5
	if gutter < 48.: return
	var stops: int = _info.get("stops",0)
	for side in 2:
		var ink := UITheme.CYAN if side == 0 else UITheme.MAGENTA
		var dx := 1. if side == 0 else -1.
		var x := roundf((0. if side == 0 else area.x) + dx * gutter * .48)
		var a := Vector2(x, area.y * .27)
		var b := Vector2(x, area.y * .73)
		var corner := Vector2(dx*16.,-16.)
		var turn := b + Vector2(dx*16.,16.)
		var route := PackedVector2Array([a+corner+Vector2.UP*96.,a+corner,a,b,turn,turn+Vector2.DOWN*96.])
		margin.draw_polyline(route,Color(ink,.3),2.,true)
		for i in 6:
			var point := a.lerp(b, i / 5.)
			margin.draw_circle(point,7.,UITheme.INK,true,-1,true)
			margin.draw_circle(point,6.,Color(ink,.82 if i<stops else .42),i<stops,-1. if i<stops else 2.,true)
		for i in 3:
			var pos := a + corner + Vector2.UP * (103.+11.*i)
			margin.draw_line(pos,pos+Vector2(dx*9.,-9.),Color(ink,.76-i*.2),4.,true)


func _change(key: String, value: Variant) -> void:
	_edits[key] = value
	if key == "reduced_motion" and value and _reflection and _reflection.is_valid():
		_reflection.kill()
		_shine(-1.)


func _settings() -> void:
	if _busy or Navigation.page()!=_menu or has_node("Preferences"):return
	var panel := preload("res://scripts/nightline/preferences.gd").new()
	add_child(panel)
	panel.changed.connect(_change)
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
		_create_operator(0,false)
		return
	var selection := preload("res://scripts/nightline/operators.gd").new()
	add_child(selection)
	selection.continuing.connect(_on_continue)
	selection.starting.connect(_create_operator)
	selection.open(_roster,_latest)


func _create_operator(slot: int, replacing: bool) -> void:
	if _busy: return
	if not GameState.reserve_operator(slot,replacing):
		_error.text = "That slot changed. Return to the title and check your operators."
		_error.visible = true
		return
	_busy = true
	get_tree().change_scene_to_file(CREATION_SCENE)
