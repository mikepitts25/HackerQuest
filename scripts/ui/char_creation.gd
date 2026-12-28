extends Control
## A live turntable uses the in-world rig. Browsing options never changes a save.
const WORLD_SCENE := "res://scenes/iso/iso_main.tscn"
const Print := preload("res://scripts/nightline/print.gd")
const Operator := preload("res://scripts/nightline/operator.gd")
const SKINS := ["f8d7b8", "e8b890", "c88e62", "955939", "603626"]
const OUTFITS := [
	["raincoat","Slicker"], ["hoodie_gray","Ash"], ["hoodie_red","Ember"], ["jacket_neon","Neon"]
]
const HATS := [["hat_none","No hat"], ["hat_beanie","Beanie"], ["hat_cap","Cap"]]
const BACKGROUNDS := [
	["scrapper","Scrapper","Salvage 50% more scrap from the streets."],
	["coder","Coder","Start with 2 extra CPU and 1 skill point."],
	["face","Face","Earn 1 extra reputation each time you gain rep."],
	["runner","Runner","Start with a hoverboard. Travel 60% faster."],
]

var _handle_edit: LineEdit
var _model: Node3D
var _perk: Label
var _skin := 1
var _choice := {"outfit": "raincoat", "hat": "hat_none", "background": "coder"}
var _buttons := {}
var _swatches: Array[Button] = []
var _starting := false


func _ready() -> void:
	theme = UITheme.theme()
	Print.background(self)
	var stack := Print.column(Print.frame(self), 11)
	var head := Print.row(stack)
	Print.label(head, "YOUR OPERATOR", 45, UITheme.PAPER, UITheme.DISPLAY)
	Print.space(head)
	Print.button(head, "Back", _back, false, 62)
	_turntable(stack)
	var name_row := Print.row(stack, 22)
	Print.label(name_row, "HANDLE", 24, UITheme.MUTED, UITheme.HEAD)
	_handle_edit = LineEdit.new()
	_handle_edit.max_length = 16
	_handle_edit.placeholder_text = "Echo"
	_handle_edit.custom_minimum_size.y = 78
	_handle_edit.size_flags_horizontal = SIZE_EXPAND_FILL
	_handle_edit.add_theme_font_override("font", UITheme.STRONG)
	_handle_edit.add_theme_font_size_override("font_size", 29)
	name_row.add_child(_handle_edit)
	_handle_edit.text_submitted.connect(func(_value: String) -> void: _swatches[_skin].grab_focus())

	var swatches := Print.row(stack, 12)
	for i in SKINS.size():
		var b := Print.button(swatches, "", _select_skin.bind(i), false, 66)
		b.size_flags_horizontal = SIZE_EXPAND_FILL
		b.accessibility_name = "Skin tone %d" % (i + 1)
		_swatches.append(b)
	Navigation.horizontal(swatches)
	_picker(stack, "outfit", OUTFITS)
	_picker(stack, "hat", HATS)
	Print.label(stack, "BACKGROUND", 24, UITheme.MUTED, UITheme.HEAD)
	_picker(stack, "background", BACKGROUNDS)
	_perk = Print.label(stack, "", 24, UITheme.MINT, UITheme.BODY, true)
	_perk.custom_minimum_size.y = 60
	_perk.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	Print.button(stack, "Enter the Plaza", _on_begin, true, 86)
	_refresh_preview()
	Navigation.push(self, _swatches[_skin])


func _turntable(stack: VBoxContainer) -> void:
	var stand := preload("res://scripts/nightline/turntable.gd").new()
	stand.open(stack)
	_model = stand._model


func _picker(parent: Node, slot: String, choices: Array) -> void:
	var strip := Print.row(parent)
	_buttons[slot] = {}
	for info: Array in choices:
		var b := Print.button(strip, info[1], _select.bind(slot,info[0]), false, 74)
		b.size_flags_horizontal = SIZE_EXPAND_FILL
		_buttons[slot][info[0]] = b
	Navigation.horizontal(strip)


func _select(slot: String, id: String) -> void:
	_choice[slot] = id
	_refresh_preview()
	Audio.sfx("click")


func _select_skin(i: int) -> void:
	_skin = i
	_refresh_preview()
	Audio.sfx("click")


func _refresh_preview() -> void:
	Operator.dress(_model, SKINS[_skin], _choice.outfit, _choice.hat)
	for i in _swatches.size():
		var b := _swatches[i]
		var shade := Color(SKINS[i])
		Print.paint(b, shade)
		b.text = "•" if i == _skin else ""
		b.add_theme_font_size_override("font_size", 33)
		if i >= 3:
			for state in ["font_color","font_pressed_color","font_hover_color","font_focus_color"]:
				b.add_theme_color_override(state, UITheme.PAPER)
	for slot: String in _buttons:
		for id: String in _buttons[slot]:
			var button: Button = _buttons[slot][id]
			Print.paint(button, UITheme.MINT if _choice[slot] == id else Color("183444"))
			if _choice[slot] != id:
				for state in ["font_color","font_pressed_color","font_hover_color","font_focus_color"]:
					button.add_theme_color_override(state, UITheme.PAPER)
	for entry: Array in BACKGROUNDS:
		if entry[0] == _choice.background:
			_perk.text = entry[2]


func _unhandled_input(event: InputEvent) -> void:
	if not _starting and event.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled()
		_back()


func _back() -> void:
	get_tree().change_scene_to_file("res://scenes/ui/title_screen.tscn")


func _on_begin() -> void:
	if _starting:
		return
	_starting = true
	GameState.new_game(false)
	var alias := _handle_edit.text.strip_edges()
	GameState.handle = alias if not alias.is_empty() else "Echo"
	GameState.skin_tone = SKINS[_skin]
	for slot in ["outfit","hat"]:
		var id: String = _choice[slot]
		if not GameState.owns_cosmetic(id):
			GameState.owned_cosmetics.append(id)
		GameState.equipped[slot] = id
	GameState.apply_background(_choice.background)
	GameState.line_started = true
	GameState.last_district = "plaza"
	if not GameState.commit_operator():
		_starting = false
		_perk.text = "Couldn’t save this operator. Check free space or go back to select a slot again."
		return
	GameState.autosave_enabled = true
	get_tree().change_scene_to_file(WORLD_SCENE)
