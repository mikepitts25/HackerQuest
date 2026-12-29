extends Control
## One local draft drives creation and the in-game mirror. Only the bottom
## action can publish it. Editing an existing operator never rerolls a class.
const WORLD_SCENE := "res://scenes/iso/iso_main.tscn"
const Print := preload("res://scripts/nightline/print.gd")
const Art := preload("res://scripts/ui/signal_art.gd")
const Operator := preload("res://scripts/nightline/operator.gd")
const Appearance := preload("res://scripts/nightline/appearance.gd")
const Turntable := preload("res://scripts/nightline/turntable.gd")
const TABS := {"profile":"Profile", "hair":"Hair", "features":"Features", "makeup":"Makeup", "style":"Style"}
const OUTFITS := {"raincoat":"Slicker", "hoodie_gray":"Ash", "hoodie_red":"Ember", "jacket_neon":"Neon"}
const HATS := {"hat_none":"No hat", "hat_beanie":"Beanie", "hat_cap":"Cap"}
const EXTRA := {"hat_crown":"Crown", "hat_conductor":"Conductor", "jacket_arcade":"Star Bomber", "coat_conductor":"Conductor"}
const BACKGROUNDS := {"scrapper":"Scrapper", "coder":"Coder", "face":"Face", "runner":"Runner"}
const PERKS := {
	"scrapper":"Salvage 50% more scrap from the streets.",
	"coder":"Start with 2 extra CPU and 1 skill point.",
	"face":"Earn 1 extra reputation each time you gain rep.",
	"runner":"Start with a hoverboard. Travel 60% faster.",
}

var editing := false
var _handle_edit: LineEdit
var _stand := Turntable.new()
var _zoom: Button
var _undo: Button
var _perk: Label
var _error: Label
var _scroll: ScrollContainer
var _skin := 1
var _tones := Appearance.COLORS.skin.duplicate()
var _choice := Appearance.DEFAULT.duplicate()
var _history: Array[Dictionary] = []
var _tabs := {}
var _pages := {}
var _page := ""
var _buttons := {}
var _swatches: Array[Button] = []
var _values := {}
var _starting := false
var _random := RandomNumberGenerator.new()


func _ready() -> void:
	if editing:
		_choice = GameState.appearance.duplicate()
		_choice.background = GameState.background
		_choice.outfit = GameState.equipped.get("outfit", "")
		_choice.hat = GameState.equipped.get("hat", "")
		if not GameState.skin_tone in _tones.values():
			_tones["original"] = GameState.skin_tone
		_choice.skin = _tones.find_key(GameState.skin_tone)
	else:
		_choice.merge({"outfit":"raincoat", "hat":"hat_none", "background":"coder", "skin":"peach"})
	theme = UITheme.theme()
	Print.background(self)
	var stack := Print.column(Print.frame(self), 10)
	var head := Print.row(stack)
	Art.badge(head, "operator", 43, UITheme.MAGENTA)
	Print.label(head, "EDIT LOOK" if editing else "YOUR OPERATOR", 43, UITheme.PAPER, UITheme.DISPLAY, true)
	var shuffle := Print.button(head, "Shuffle", _shuffle)
	shuffle.accessibility_name = "Shuffle hair, face and accessories"
	_undo = Print.button(head, "Undo", _undo_choice)
	_undo.disabled = true
	Print.button(head, "Cancel" if editing else "Back", _back)
	_stand.open(stack)
	_zoom = Print.button(_stand, "Zoom in", _toggle_zoom)
	_zoom.name = "Zoom"
	_zoom.custom_minimum_size.x = 110
	_zoom.set_anchors_preset(Control.PRESET_BOTTOM_LEFT)
	_zoom.offset_left = 16
	_zoom.offset_right = 126
	_zoom.offset_top = -92
	_zoom.offset_bottom = -14
	var strip := Print.row(stack, 7)
	for key: String in TABS:
		var tab := Print.button(strip, TABS[key], _show_page.bind(key))
		tab.name = "Tab_" + key
		tab.size_flags_horizontal = SIZE_EXPAND_FILL
		_allow_wrap(tab)
		_tabs[key] = tab
	Navigation.horizontal(strip)
	_scroll = ScrollContainer.new()
	_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_scroll.follow_focus = true
	_scroll.scroll_deadzone = 14
	stack.add_child(_scroll)
	var content := Print.column(_scroll, 0)
	for key: String in TABS:
		var page := Print.column(content, 10)
		page.visible = false
		_pages[key] = page
	_profile(_pages.profile)
	_picker(_pages.hair, "hair", "HAIRSTYLE", 4)
	_picker(_pages.hair, "dye", "HAIR COLOR", 6)
	_picker(_pages.features, "eyes", "EYE COLOR")
	_picker(_pages.features, "brows", "BROWS", 0, true)
	_picker(_pages.features, "lashes", "EYELASHES", 0, true)
	_picker(_pages.features, "beard", "FACIAL HAIR", 0, true)
	_picker(_pages.features, "glasses", "GLASSES", 0, true)
	_picker(_pages.makeup, "shadow", "EYE SHADOW")
	_picker(_pages.makeup, "blush", "BLUSH")
	_picker(_pages.makeup, "lips", "LIPSTICK")
	_picker(_pages.makeup, "marks", "FACE DETAILS")
	_picker(_pages.style, "frame", "BUILD")
	_picker(_pages.style, "outfit", "OUTFIT", 4)
	_picker(_pages.style, "hat", "HAT", 5)
	_picker(_pages.style, "headphones", "HEADPHONES")
	_error = Print.label(stack,"",23,UITheme.CORAL,UITheme.STRONG,true)
	_error.hide()
	var finish := Print.button(stack, "Save changes" if editing else "Go home", _on_begin, true, 86)
	finish.add_theme_font_size_override("font_size", 30)
	Art.button(finish, "check" if editing else "train", 34, UITheme.INK)
	_show_page("profile")
	_refresh_preview()
	stack.resized.connect(_fit_choices)
	stack.minimum_size_changed.connect(_fit_choices)
	_fit_choices()
	Navigation.push(self, _swatches[_skin])
	# The booth is a separate 3D viewport. Let it submit its first frame
	# before revealing the form so an empty turntable never flashes up.
	if not GameState.reduced_motion:
		stack.modulate.a = .01
		var reveal := stack.create_tween().set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
		reveal.tween_property(stack,"modulate:a",1.,.15).set_delay(.018)


func _fit_choices() -> void:
	# Keep the preview, tabs and final action in place. Allow for a second
	# row of earned outfits, insets and the inline save error before scrolling.
	var stack := _scroll.get_parent() as VBoxContainer
	var frame := stack.get_parent() as MarginContainer
	var room := size.y - frame.get_theme_constant("margin_top") - frame.get_theme_constant("margin_bottom")
	for row: Control in stack.get_children():
		if row != _scroll and row.visible:
			room -= row.get_combined_minimum_size().y + stack.get_theme_constant("separation")
	var wanted := maxf(518., _pages.style.get_combined_minimum_size().y)
	_scroll.custom_minimum_size.y = clampf(room, 120., wanted)


func _profile(page: VBoxContainer) -> void:
	var line := Print.row(page, 18)
	if editing:
		Print.label(line, GameState.handle, 31, UITheme.PAPER, UITheme.STRONG, true)
		Print.label(line, BACKGROUNDS.get(_choice.background,"Operator"), 25, UITheme.MUTED, UITheme.HEAD)
	else:
		Print.label(line, "HANDLE", 24, UITheme.MUTED, UITheme.HEAD)
		_handle_edit = LineEdit.new()
		_handle_edit.max_length = 16
		_handle_edit.accessibility_name = "Operator handle"
		_handle_edit.placeholder_text = "Echo"
		_handle_edit.custom_minimum_size.y = 78
		_handle_edit.size_flags_horizontal = SIZE_EXPAND_FILL
		_handle_edit.add_theme_font_override("font", UITheme.STRONG)
		_handle_edit.add_theme_font_size_override("font_size", 29)
		line.add_child(_handle_edit)
		_handle_edit.text_submitted.connect(func(_value: String) -> void: _buttons.gender[_choice.gender].grab_focus())
	_picker(page, "gender", "GENDER")
	_picker(page, "skin", "SKIN TONE", 7)
	if editing:
		Print.label(page, "You can change your look for free. Your background and perks stay the same.", 24, UITheme.MUTED, UITheme.BODY, true)
	else:
		_picker(page, "background", "BACKGROUND")
		_perk = Print.label(page, "", 24, UITheme.MINT, UITheme.BODY, true)
		_perk.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER


func _options(slot: String) -> Dictionary:
	if slot == "skin": return _tones
	if slot == "background": return BACKGROUNDS
	if slot in Appearance.CHOICES: return Appearance.CHOICES[slot]
	if slot in Appearance.COLORS: return Appearance.COLORS[slot]
	var starter := OUTFITS if slot == "outfit" else HATS
	if not editing: return starter
	var owned := {}
	for id: String in GameData.COSMETICS:
		if GameData.COSMETICS[id].slot == slot and (GameState.owns_cosmetic(id) or _choice[slot] == id):
			owned[id] = starter.get(id, EXTRA.get(id, GameData.COSMETICS[id].name))
	return owned


func _picker(parent: Control, slot: String, heading: String, columns := 0, inline := false) -> void:
	var options := _options(slot)
	var palette := slot in Appearance.COLORS
	var group: BoxContainer
	if inline:
		group = Print.row(parent, 8)
		var caption := Print.label(group, heading, 23, UITheme.MUTED, UITheme.HEAD, true)
		caption.custom_minimum_size.x = 116
		caption.size_flags_horizontal = SIZE_FILL
	else:
		group = Print.column(parent, 5)
		var title := Print.row(group)
		Print.label(title, heading, 23, UITheme.MUTED, UITheme.HEAD)
		Print.space(title)
		if palette or slot == "hair":
			_values[slot] = Print.label(title, "", 22, UITheme.MINT, UITheme.STRONG)
		elif slot == "gender":
			Print.label(title, "All styles available", 21, UITheme.MUTED, UITheme.BODY)
	var row: HBoxContainer
	_buttons[slot] = {}
	if columns == 0: columns = options.size()
	var index := 0
	for id: String in options:
		if index % columns == 0:
			row = Print.row(group, 7)
			row.size_flags_horizontal = SIZE_EXPAND_FILL
		var text: String = id.capitalize() if palette else options[id]
		var action := _select_skin.bind(index) if slot == "skin" else _select.bind(slot, id)
		var b := Print.button(row, "" if palette and id != "none" else text, action)
		b.name = slot + "_" + id
		b.size_flags_horizontal = SIZE_EXPAND_FILL
		b.set_meta("description", heading.capitalize() + ", " + text)
		if not b.text.is_empty(): _allow_wrap(b)
		if palette and id != "none":
			var shade := Color(options[id])
			for state: String in ["normal", "hover", "pressed"]:
				var sample := UITheme.surface(3, shade.lightened(.10) if state=="hover" else shade.darkened(.22) if state=="pressed" else shade)
				sample.set_content_margin_all(6)
				b.add_theme_stylebox_override(state, sample)
			b.add_theme_font_size_override("font_size", 33)
			Print.ink(b, UITheme.PAPER if shade.srgb_to_linear().get_luminance() < .18 else UITheme.INK)
		if slot == "skin": _swatches.append(b)
		_buttons[slot][id] = b
		index += 1
		if index % columns == 0 or index == options.size():
			Navigation.horizontal(row)


func _allow_wrap(button: Button) -> void:
	# Keep room for each source label, then let longer translations use
	# a second line without widening a row beyond a phone's safe area.
	var width := UITheme.STRONG.get_string_size(button.text, HORIZONTAL_ALIGNMENT_LEFT, -1, 22).x
	button.custom_minimum_size.x = maxf(button.custom_minimum_size.x, ceilf(width) + 20.)
	button.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART


func _mark(button: Button, selected: bool, swatch := false, accent := UITheme.MINT) -> void:
	var description: String = button.get_meta("description",button.text)
	button.accessibility_name = description + (", selected" if selected else "")
	if swatch:
		var ink := button.get_theme_color("font_color")
		if selected:
			Art.button(button, "check", 36, ink)
			button.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
		else:
			button.icon = null
		for state in ["normal", "hover", "pressed"]:
			var ring := button.get_theme_stylebox(state) as StyleBoxFlat
			ring.set_border_width_all(3 if selected else 0)
			ring.border_color = ink
		return
	Print.select(button, selected, accent)


func _show_page(key: String) -> void:
	if key == _page: return
	var change_hat: bool = _choice.hat != "hat_none" and (key == "hair" or _page == "hair")
	_page = key
	for id: String in TABS:
		_pages[id].visible = id == key
		_mark(_tabs[id], id == key, false, UITheme.MAGENTA)
	_scroll.scroll_vertical = 0
	_set_zoom(key in ["hair", "features", "makeup"])
	_stand._model.rotation.y = 0. if key in ["features","makeup"] else -.37
	if change_hat: _dress()


func _toggle_zoom() -> void:
	_set_zoom(not _stand._close_up)


func _set_zoom(value: bool) -> void:
	_stand.close_up(value)
	_zoom.text = "Full body" if value else "Zoom in"


func _remember() -> void:
	if _history.size() >= 32: _history.pop_front()
	_history.append(_choice.duplicate())
	_undo.disabled = false


func _select(slot: String, id: String) -> void:
	if _choice[slot] == id: return
	_remember()
	_choice[slot] = id
	_refresh_preview(slot)


func _select_skin(i: int) -> void:
	_select("skin", _tones.keys()[i])


func _undo_choice() -> void:
	if _history.is_empty(): return
	_choice = _history.pop_back()
	_undo.disabled = _history.is_empty()
	if _undo.disabled and _undo.has_focus(): _tabs[_page].grab_focus()
	_refresh_preview()


func _shuffle() -> void:
	# Leave identity, complexion, build, clothing and perks alone. This
	# generator never advances the game's loot or encounter random stream.
	_remember()
	for slot: String in ["hair","dye","eyes","brows","lashes","beard","glasses","shadow","blush","lips","marks","headphones"]:
		var ids := _options(slot).keys()
		if slot == "hair": ids.erase(_choice.hair)
		if "none" in ids and _random.randf() < (.75 if slot in ["beard","glasses"] else .42):
			_choice[slot] = "none"
		else:
			_choice[slot] = ids[_random.randi_range(0,ids.size()-1)]
	_refresh_preview()


func _dress() -> void:
	# Show the actual cut without unequipping the player's hat.
	var preview_hat: String = "hat_none" if _page == "hair" else _choice.hat
	Operator.dress(_stand._model, _tones[_choice.skin], _choice.outfit, preview_hat, _choice)


func _refresh_preview(changed := "") -> void:
	_skin = _tones.keys().find(_choice.skin)
	if changed not in ["gender", "background"]:
		_dress()
	for slot: String in _buttons:
		if changed != "" and slot != changed: continue
		for id: String in _buttons[slot]:
			_mark(_buttons[slot][id], _choice[slot] == id, slot in Appearance.COLORS and id != "none")
		if _values.has(slot):
			_values[slot].text = str(_choice[slot]).capitalize()
	_values.hair.text = Appearance.CHOICES.hair[_choice.hair]
	if _choice.hat != "hat_none": _values.hair.text += "   ·   Hat hidden here"
	if _perk: _perk.text = PERKS[_choice.background]


func _unhandled_input(event: InputEvent) -> void:
	if not _starting and Navigation.page() == self and event.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled()
		_back()


func _back() -> void:
	if _starting: return
	if editing:
		hide()
		queue_free()
	else:
		get_tree().change_scene_to_file("res://scenes/ui/title_screen.tscn")


func _failed(message: String) -> void:
	_starting = false
	_error.text = message
	_error.show()
	_fit_choices()


func _on_begin() -> void:
	if _starting: return
	_starting = true
	if editing:
		if not GameState.save_appearance(_tones[_choice.skin], _choice, _choice.outfit, _choice.hat):
			_failed("Couldn’t save. Your old look is safe. Check free space and retry.")
			return
		hide()
		queue_free()
		return
	GameState.new_game(false)
	var alias := _handle_edit.text.strip_edges()
	GameState.handle = alias if not alias.is_empty() else "Echo"
	GameState.skin_tone = _tones[_choice.skin]
	GameState.appearance = Appearance.normalize(_choice)
	for slot in ["outfit","hat"]:
		var id: String = _choice[slot]
		if not GameState.owns_cosmetic(id):
			GameState.owned_cosmetics.append(id)
		GameState.equipped[slot] = id
	GameState.apply_background(_choice.background)
	preload("res://scripts/nightline/power_signal.gd").begin(GameState)
	if not GameState.commit_operator():
		_failed("Couldn’t save this operator. Check free space or go back to select a slot again.")
		return
	GameState.autosave_enabled = true
	get_tree().change_scene_to_file(WORLD_SCENE)
