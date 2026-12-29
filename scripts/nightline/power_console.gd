extends PanelContainer
## Technician's tests, editable four-bit word and the resulting waveform.
## The same column geometry is used for evidence, buttons and trace.
signal bit_pressed(bit: int)
const Print := preload("res://scripts/nightline/print.gd")
const Power := preload("res://scripts/nightline/power_signal.gd")
const CELL := 90
const GAP := 7
const INSET := 14
var _tests: Array[HBoxContainer] = []
var keys: Array[Button] = []
var _load: Label
var _wave: Control
var _pattern := 0
var _ink := UITheme.MINT


func mount(parent: Control, blinking: bool) -> void:
	name = "PowerConsole"
	parent.add_child(self)
	var skin := UITheme.surface(11, UITheme.LINE)
	skin.shadow_size = 0
	skin.set_content_margin_all(2)
	add_theme_stylebox_override("panel", skin)
	var list := Print.column(self, 1)
	var head := _row(list, UITheme.GLASS, 60)
	Print.label(head, ">_", 27, UITheme.MINT, UITheme.mono_font())
	Print.label(head, " service.log", 26, UITheme.TEXT, UITheme.mono_font())
	Print.space(head)
	Print.label(head, "LAST TESTS", 23, UITheme.MUTED, UITheme.HEAD)
	for id: String in Power.LOG:
		var row := _row(list, Color("091e28") if _tests.size() % 2 == 0 else Color("0d2530"), 53)
		_tests.append(row)
		Print.label(row, id, 25, UITheme.TEXT, UITheme.HEAD).size_flags_horizontal = SIZE_EXPAND_FILL
		var digits := Power.digits(Power.LOG[id])
		for digit in digits:
			var cell := Print.label(row, digit, 30, UITheme.MINT if digit == "1" else UITheme.MUTED, UITheme.mono_font())
			cell.custom_minimum_size.x = CELL
			cell.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	var edit := _row(list, UITheme.GLASS, 148, 14)
	var caption := Print.column(edit, 5)
	caption.alignment = BoxContainer.ALIGNMENT_CENTER
	Print.label(caption, "blink.pwr" if blinking else "night.pwr", 25, UITheme.PAPER, UITheme.mono_font())
	_load = Print.label(caption, "", 25, UITheme.TEXT, UITheme.HEAD)
	var inputs := Print.column(edit, 7)
	inputs.size_flags_horizontal = SIZE_SHRINK_END
	var row := Print.row(inputs, GAP)
	for i in 4:
		var key := Print.button(row, "", bit_pressed.emit.bind(8 >> i), false, 89)
		key.name = "Bit%d" % (i + 1)
		key.custom_minimum_size.x = CELL
		key.add_theme_font_override("font", UITheme.mono_font())
		key.add_theme_font_size_override("font_size", 46)
		keys.append(key)
	_wave = Control.new()
	_wave.custom_minimum_size.y = 22
	_wave.mouse_filter = MOUSE_FILTER_IGNORE
	inputs.add_child(_wave)
	_wave.draw.connect(_trace)


func _row(parent: Control, fill: Color, h: int, pad := 0) -> HBoxContainer:
	var bar := Print.box(parent, fill, 0)
	bar.custom_minimum_size.y = h
	var skin := bar.get_theme_stylebox("panel") as StyleBoxFlat
	skin.set_corner_radius_all(0)
	skin.set_border_width_all(0)
	skin.content_margin_left = INSET
	skin.content_margin_right = INSET
	skin.content_margin_top = pad
	skin.content_margin_bottom = pad
	return Print.row(bar, GAP)


func update_panel(panel: Power, hint: int) -> void:
	var blink := panel.stage == Power.Stage.BLINK
	var load_count := Power.load_of(panel.draft)
	_pattern = panel.draft ^ panel.selected
	_ink = UITheme.CORAL if load_count > 2 else (UITheme.GOLD if panel.selected else UITheme.MINT)
	_load.text = "One beat" if blink else "Load  %d / 2" % load_count
	_load.add_theme_color_override("font_color", _ink)
	for i in 4:
		var bit := 8 >> i
		var active := bool(panel.draft & bit)
		var selected := bit == panel.selected
		var key := keys[i]
		key.text = "1" if active else "0"
		key.disabled = not panel.editable(bit)
		key.focus_mode = FOCUS_NONE if key.disabled else FOCUS_ALL
		key.accessibility_name = "Bit %d, %s" % [i + 1, "on" if active else "off"]
		key.accessibility_description = ("Selected to blink" if selected else "Select to blink") if blink else "Tap to switch"
		var ink := UITheme.GOLD if selected else (UITheme.MINT if active else UITheme.MUTED)
		var fill := Color("534228") if selected else (Color("114a4c") if active else Color("0c222c"))
		for state: String in ["normal", "hover", "pressed"]:
			var skin := UITheme.surface(10, fill.lightened(.09) if state == "hover" else (fill.darkened(.32) if state == "pressed" else fill))
			skin.shadow_size = 0
			skin.set_content_margin_all(5)
			skin.border_color = ink if active else Color("38606b")
			skin.set_border_width_all(2)
			skin.border_width_bottom = 9 if selected else (5 if active else 2)
			key.add_theme_stylebox_override(state, skin)
		for state: String in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color"]:
			key.add_theme_color_override(state, ink)
		for j in _tests.size():
			var cell := _tests[j].get_child(i + 1) as Label
			var compare := i == (2 if j < 2 else 0)
			var mark := hint >= 2 and compare and (j >= 2 or not blink)
			cell.add_theme_color_override("font_color", UITheme.GOLD if mark else (UITheme.MINT if cell.text == "1" else UITheme.MUTED))
			cell.add_theme_color_override("font_outline_color", Color("82522a"))
			cell.add_theme_constant_override("outline_size", 6 if mark else 0)
	Navigation.horizontal(keys[0].get_parent())
	_wave.queue_redraw()


func _trace() -> void:
	var pitch := CELL + GAP
	for y: float in [2., _wave.size.y - 2.]:
		_wave.draw_dashed_line(Vector2(0, y), Vector2(_wave.size.x, y), Color("46727a"), 1.5, 6.)
	var last := Vector2(0, _wave.size.y - 2.)
	for i in 4:
		var y := 2. if _pattern & (8 >> i) else _wave.size.y - 2.
		var end := Vector2(minf(_wave.size.x, (i + 1) * pitch - GAP * .5), y)
		_wave.draw_line(last, Vector2(last.x, y), _ink, 3.)
		_wave.draw_line(Vector2(last.x, y), end, _ink, 3.)
		last = end
