extends RefCounted
## The six-column sheet contains only white ink. Reuse each region at any
## density, tint on the control, and leave the button's label accessible.
const Sheet := preload("res://assets/ui/line_icons.svg")
const NAMES := [
	"map", "quests", "bag", "more", "settings", "operator",
	"skills", "gear", "phone", "wifi", "radio", "pin",
	"energy", "cpu", "heat", "train", "target", "play",
	"swap", "back", "check", "terminal", "work", "star"
]
static var _icons := {}


static func glyph(id: String) -> AtlasTexture:
	if not _icons.has(id):
		var i := NAMES.find(id)
		assert(i >= 0, "Unknown Night Line glyph " + id)
		var unit := Sheet.get_width() / 6.
		var icon := AtlasTexture.new()
		icon.atlas = Sheet
		icon.region = Rect2(unit * (i % 6), unit * (i / 6), unit, unit)
		icon.filter_clip = true
		_icons[id] = icon
	return _icons[id]


static func badge(parent: Control, id: String, edge: int, color: Color) -> TextureRect:
	var rect := TextureRect.new()
	rect.texture = glyph(id)
	rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	rect.custom_minimum_size = Vector2.ONE * edge
	rect.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	rect.modulate = color
	parent.add_child(rect)
	return rect


static func button(btn: Button, id: String, edge: int, color: Color, gap := 10) -> void:
	btn.icon = glyph(id)
	btn.expand_icon = true
	btn.icon_alignment = HORIZONTAL_ALIGNMENT_LEFT
	btn.add_theme_constant_override("icon_max_width",edge)
	btn.add_theme_constant_override("h_separation",gap)
	for state in ["normal","hover","pressed","hover_pressed","focus"]:
		btn.add_theme_color_override("icon_"+state+"_color",color)
	btn.add_theme_color_override("icon_disabled_color",UITheme.MUTED)


## Edge marks are children of the image, never siblings in a layout row.
static func brackets(host: Control, tint := UITheme.CYAN, inset := 6.) -> void:
	var frame := Control.new()
	frame.mouse_filter = Control.MOUSE_FILTER_IGNORE
	host.add_child(frame)
	frame.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	frame.draw.connect(_frame.bind(frame, tint, inset))


static func _frame(view: Control, tint: Color, pad: float) -> void:
	var box := Rect2(Vector2.ZERO,view.size).grow(-pad)
	var arm := minf(26., minf(box.size.x,box.size.y) * .22)
	if arm < 3.: return
	for corner: Vector2 in [box.position, box.end, Vector2(box.position.x,box.end.y), Vector2(box.end.x,box.position.y)]:
		var dir := (box.get_center() - corner).sign()
		var points := PackedVector2Array([corner + Vector2(arm*dir.x,0), corner, corner + Vector2(0,arm*dir.y)])
		view.draw_polyline(points, Color(UITheme.INK,.78),6.)
		view.draw_polyline(points, tint,3.)


## Opposing tracks share the six stations of Train Nine.
static func rail(parent: Control, flip: bool, tint: Color) -> Control:
	var track := Control.new()
	track.mouse_filter = Control.MOUSE_FILTER_IGNORE
	track.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	parent.add_child(track)
	track.draw.connect(_rail.bind(track,flip,tint))
	return track


static func _rail(track: Control, flip: bool, tint: Color) -> void:
	var w := track.size.x
	if w < 40.: return
	var y := floorf(track.size.y*.5)
	var origin := Vector2(w if flip else 0., y)
	var step := Vector2.LEFT if flip else Vector2.RIGHT
	track.draw_line(origin,origin+step*(w-4), Color(tint,.6),2.)
	for i in 3:
		var point := origin + step * (w-6-i*13)
		track.draw_circle(point,5., UITheme.INK)
		track.draw_circle(point,3.5,tint,true,-1,true)


## The divisions stay fixed as the value changes. The adjacent number
## remains the source of truth for partial segments.
static func gauge(parent: Control, color: Color, height: int) -> ProgressBar:
	var bar := ProgressBar.new()
	bar.show_percentage = false
	bar.custom_minimum_size.y = height
	bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var bg := StyleBoxFlat.new()
	bg.bg_color = UITheme.LINE
	var fg := StyleBoxFlat.new()
	fg.bg_color = color
	bar.add_theme_stylebox_override("background", bg)
	bar.add_theme_stylebox_override("fill", fg)
	parent.add_child(bar)
	var ticks := Control.new()
	ticks.mouse_filter = Control.MOUSE_FILTER_IGNORE
	bar.add_child(ticks)
	ticks.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	ticks.draw.connect(_ticks.bind(ticks))
	return bar


static func _ticks(view: Control) -> void:
	var slope := Vector2(6,0) if view.size.y > 12 else Vector2.ZERO
	for i in range(1,10):
		var x := roundf(view.size.x*i/10.)
		view.draw_line(Vector2(x,0)+slope,Vector2(x,view.size.y)-slope,UITheme.INK,3.,slope.x > 0)
