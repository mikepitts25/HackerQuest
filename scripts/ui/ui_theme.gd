class_name UITheme
## Night Line. Yellow marks the next action, cyan the live circuit, pink an
## incoming signal. Muted text and inactive controls stay legible on dark glass.
const GOLD := Color("ffdb43")
const MINT := Color("46f6f1")
const CORAL := Color("ff8097")
const PAPER := Color("fffaff")
const MUTED := Color("b0bfdd")
const GLASS := Color("141f3d")
const LINE := Color("374c70")
const GREEN := Color("6cf8bb")
const CYAN := MINT
const MAGENTA := Color("ff68bf")
const VIOLET := Color("ba9cff")
const INK := Color("070b1c")
const WELL := Color("0d142c")
const KEY := Color("1b2b4d")
const LIVE := Color("0b4255")
const CAUTION := Color("483713")
const ALERT := Color("4a1b37")
const TEXT := Color("e9f2ff")
const DISPLAY := preload("res://assets/fonts/BarlowCondensed-BlackItalic.ttf")
const HEAD := preload("res://assets/fonts/BarlowCondensed-Bold.ttf")
const STRONG := preload("res://assets/fonts/BarlowSemiCondensed-Bold.ttf")
const BODY := preload("res://assets/fonts/BarlowSemiCondensed-Medium.ttf")
const Plate := preload("res://scripts/ui/rail_plate.gd")

static var _theme: Theme
static var _mono: SystemFont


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


## Square-edged insets for tables, gauges and other continuous surfaces.
static func surface(radius := 10, color := GLASS) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = color
	style.set_corner_radius_all(mini(radius,4))
	style.set_border_width_all(1)
	style.border_color = LINE
	style.set_content_margin_all(16)
	return style


static func panel(color := GLASS, pad := 14, accent := Color.TRANSPARENT, sheet := false) -> StyleBox:
	var edge := LINE.lerp(accent,.24 if sheet else .10) if accent.a > 0. else LINE
	return Plate.new(Plate.Kind.SHEET if sheet else Plate.Kind.PANEL, color, edge, accent, pad)


static func cap(fill: Color, state: String, kind := Plate.Kind.ACTION, accent := Color.TRANSPARENT, pad := 10) -> StyleBox:
	var down := state == "pressed"
	var hot := state == "hover"
	# Keep dark lettering readable on a held coral or pink action.
	var depth := .07 if kind == Plate.Kind.ACTION else .22
	var base := fill.lightened(.04 if kind == Plate.Kind.SELECTED else .1) if hot else (fill.darkened(depth) if down else fill)
	var edge := accent if accent.a > 0. else fill.lightened(.38)
	if kind == Plate.Kind.BUTTON: edge = LINE.lightened(.12)
	if (hot or down) and kind != Plate.Kind.SELECTED:
		edge = PAPER if kind == Plate.Kind.ACTION else MINT
	return Plate.new(kind, base, edge, accent, pad, down)


static func _build() -> Theme:
	var t := Theme.new()
	t.default_font = ui_font()
	t.default_font_size = 21
	t.set_font("font", "Button", STRONG)
	t.set_stylebox("normal", "Button", cap(KEY,"normal",Plate.Kind.BUTTON,Color.TRANSPARENT,12))
	t.set_stylebox("hover", "Button", cap(Color("1d3a5e"),"hover",Plate.Kind.BUTTON,Color.TRANSPARENT,12))
	t.set_stylebox("pressed", "Button", cap(LIVE,"pressed",Plate.Kind.SELECTED,MINT,12))
	t.set_stylebox("disabled", "Button", panel(Color("10192f"),10))
	var ring := Plate.new(Plate.Kind.FOCUS, Color.TRANSPARENT, PAPER)
	t.set_stylebox("focus", "Button", ring)
	t.set_stylebox("focus", "HSlider", ring)
	for grip: String in ["grabber","grabber_highlight"]:
		t.set_icon(grip,"HSlider",preload("res://assets/ui/icons/fader.svg"))
	for key: String in ["slider","grabber_area","grabber_area_highlight"]:
		var bar := StyleBoxFlat.new()
		bar.bg_color = LINE if key=="slider" else (MINT if key=="grabber_area" else GOLD)
		bar.set_corner_radius_all(2)
		bar.set_content_margin(SIDE_TOP,6)
		bar.set_content_margin(SIDE_BOTTOM,6)
		t.set_stylebox(key,"HSlider",bar)
	for key: String in ["scroll","grabber","grabber_highlight","grabber_pressed"]:
		var track := StyleBoxFlat.new()
		track.bg_color = WELL if key=="scroll" else (LINE.lightened(.27) if key=="grabber" else MINT)
		track.set_content_margin_all(4)
		t.set_stylebox(key,"VScrollBar",track)
	t.set_color("font_color", "Button", TEXT)
	t.set_color("font_hover_color", "Button", Color.WHITE)
	t.set_color("font_pressed_color", "Button", MINT)
	t.set_color("font_focus_color", "Button", PAPER)
	t.set_color("font_disabled_color", "Button", Color("92a2c2"))
	t.set_font_size("font_size", "Button", 22)
	t.set_stylebox("panel", "PanelContainer", panel())
	t.set_color("font_color", "Label", TEXT)
	t.set_stylebox("normal", "LineEdit", panel(WELL,16,MINT))
	t.set_stylebox("focus", "LineEdit", ring)
	t.set_color("font_color", "LineEdit", TEXT)
	t.set_color("caret_color", "LineEdit", MINT)
	t.set_color("font_placeholder_color","LineEdit",MUTED)
	return t
