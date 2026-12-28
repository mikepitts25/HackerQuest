class_name UITheme
## Harbor transit palette. Shared geometry and bundled fonts keep mobile,
## desktop and headless layout measurements consistent.
const GOLD := Color("ffbe43")
const MINT := Color("57f1d7")
const CORAL := Color("ff8069")
const PAPER := Color("fff3d4")
const MUTED := Color("a6c4ca")
const GLASS := Color("0d2833")
const LINE := Color("2a4d56")
const GREEN := MINT
const CYAN := MINT
const MAGENTA := Color("eb9bec")
const INK := Color("06141e")
const TEXT := Color("e6f4f2")
const DISPLAY := preload("res://assets/fonts/BarlowCondensed-BlackItalic.ttf")
const HEAD := preload("res://assets/fonts/BarlowCondensed-Bold.ttf")
const STRONG := preload("res://assets/fonts/BarlowSemiCondensed-Bold.ttf")
const BODY := preload("res://assets/fonts/BarlowSemiCondensed-Medium.ttf")

static var _theme: Theme
static var _mono: SystemFont



# Monospace stack — resolves to whatever the OS has (Menlo on macOS/iOS,
# Consolas on Windows, a droid mono on Android). The terminal look for free.
static func mono_font() -> SystemFont:
	if _mono == null:
		_mono = SystemFont.new()
		_mono.font_names = PackedStringArray(
			["Menlo", "Consolas", "JetBrains Mono", "Courier New", "monospace"])
	return _mono


static func theme() -> Theme:
	if _theme == null:
		_theme = _build()
	return _theme


static func ui_font() -> Font:
	return BODY


static func surface(radius := 10, color := GLASS) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = color
	style.set_corner_radius_all(radius)
	style.set_border_width_all(1)
	style.border_color = Color(1, 1, 1, 0.07)
	style.set_content_margin_all(16)
	style.shadow_color = Color(0, 0, 0, 0.22)
	style.shadow_size = 8
	style.shadow_offset = Vector2(0, 4)
	return style


static func _build() -> Theme:
	var t := Theme.new()
	t.default_font = ui_font()
	t.default_font_size = 21
	t.set_font("font", "Button", STRONG)
	t.set_stylebox("normal", "Button", _btn(Color("193946"), Color(1, 1, 1, 0.06)))
	t.set_stylebox("hover", "Button", _btn(Color("215363"), Color(CYAN, 0.35)))
	t.set_stylebox("pressed", "Button", _btn(Color("13636a"), Color("82efd3")))
	t.set_stylebox("disabled", "Button", _btn(Color("112935"), Color(1, 1, 1, 0.03)))
	var ring := _btn(Color.TRANSPARENT, Color("fff7ca"))
	ring.draw_center = false
	ring.set_border_width_all(4)
	ring.set_expand_margin_all(3)
	ring.shadow_color = Color("020e16")
	ring.shadow_size = 3
	t.set_stylebox("focus", "Button", ring)
	t.set_stylebox("focus", "HSlider", ring)
	for grip: String in ["grabber","grabber_highlight"]:
		t.set_icon(grip,"HSlider",preload("res://assets/ui/icons/fader.svg"))
	for key: String in ["slider","grabber_area","grabber_area_highlight"]:
		var bar := StyleBoxFlat.new()
		bar.bg_color = Color("3d606f") if key=="slider" else (MINT if key=="grabber_area" else GOLD)
		bar.set_corner_radius_all(7)
		bar.set_content_margin(SIDE_TOP,6)
		bar.set_content_margin(SIDE_BOTTOM,6)
		t.set_stylebox(key,"HSlider",bar)
	t.set_color("font_color", "Button", TEXT)
	t.set_color("font_hover_color", "Button", Color.WHITE)
	t.set_color("font_pressed_color", "Button", Color.WHITE)
	t.set_color("font_disabled_color", "Button", Color("839ea7"))
	t.set_font_size("font_size", "Button", 21)
	t.set_stylebox("panel", "PanelContainer", surface())
	t.set_color("font_color", "Label", TEXT)
	var edit := surface(12, Color("0d1728"))
	edit.shadow_size = 0
	t.set_stylebox("normal", "LineEdit", edit)
	var focused := edit.duplicate()
	focused.border_color = Color("82efd3")
	t.set_stylebox("focus", "LineEdit", focused)
	t.set_color("font_color", "LineEdit", TEXT)
	t.set_color("caret_color", "LineEdit", Color("82efd3"))
	return t


static func _btn(bg: Color, border: Color) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = bg
	sb.set_corner_radius_all(8)
	sb.set_border_width_all(1)
	sb.border_color = border
	sb.content_margin_left = 12
	sb.content_margin_right = 12
	sb.content_margin_top = 12
	sb.content_margin_bottom = 12
	return sb
