extends RefCounted
## Reusable typesetting and bounded regions of the Night Line art sheets.
const Art := preload("res://assets/nightline/cast.png")
const Crew := preload("res://assets/nightline/tide/crew.png")
const Venues := preload("res://assets/nightline/tide/venues.png")
const Kitchen := preload("res://assets/nightline/tide/kitchen.png")
const Addresses := preload("res://scripts/nightline/shore/addresses.gd")
# A street, HUD or home with no mail needs none of these. AtlasTexture
# keeps the relevant sheet alive only while a card is actually visible.
const Riders := preload("res://scripts/nightline/bus/roster.gd")
const KEEPERS := "res://assets/nightline/shore/keepers.png"
const GUESTS := "res://assets/nightline/shore/witnesses.png"
const STAMPS := "res://assets/nightline/shore/stamps.png"
const COOKS := ["teo","aya","kettle"]
const PORTRAITS := ["rook","sena","paz","otis","dove","jin","orla","buoy","mako"]
const Street := preload("res://assets/nightline/street.png")
const Locals := preload("res://assets/nightline/locals.png")
const LOCAL := {"glitch":0,"marlowe":1,"vex":2,"cipher":3,"sparks":4,"tess":5,"mara":6,"lio":7,"cat":8}
const SIDE := {"script_kid":0,"street_hacker":1,"tracker_unit":2,"contract_sentry":3,"contract_ice":4,"contract_guardian":5,"oracle":6,"ozark":7,"fathom":8}
const Keepsakes := preload("res://assets/nightline/keepsakes.png")
const Trades := preload("res://assets/nightline/trades.png")
const Places := preload("res://assets/nightline/stations.png")
const Platform := preload("res://assets/nightline/undercity/platform.png")
const Neighbors := preload("res://assets/nightline/undercity/neighbors.png")
const Fittings := preload("res://assets/nightline/undercity/fittings.png")
const Lanes := preload("res://assets/nightline/undercity/lanes.png")
const AfterHours := preload("res://assets/nightline/undercity/afterhours.png")
const Tiles := preload("res://assets/nightline/undercity/tiles.png")
const Walls := preload("res://assets/nightline/undercity/walls.png")
const FACES := {"pix": 0, "riot": 1, "r10t": 1, "r10t_final": 1, "trunk": 2,
	"byte_bully": 3, "packet_jackal": 4, "tunnel_warden": 5, "ice_barron": 6,
	"ghost_admin": 7, "deep_marrow": 8}

static func face(id: String) -> AtlasTexture:
	if id in Riders.RIDERS: return tile(load(Riders.SHEET),Riders.RIDERS.find(id),4)
	if id in Addresses.KEEPERS: return tile(load(KEEPERS),Addresses.KEEPERS.find(id),3)
	if id in Addresses.GUESTS: return tile(load(GUESTS),Addresses.GUESTS.find(id),3)
	if id in PORTRAITS: return tile(Crew,PORTRAITS.find(id),3)
	if id in COOKS: return tile(Kitchen,COOKS.find(id),2)
	for person: Dictionary in preload("res://scripts/nightline/rail_salvage.gd").NEIGHBORS.values():
		if person.id == id: return tile(Neighbors,person.portrait,3)
	var who := Locals if LOCAL.has(id) else (Street if SIDE.has(id) else Art)
	var i: int = LOCAL.get(id,SIDE.get(id, FACES.get(id,2)))
	var w := who.get_width() / 3.0
	return _region(who, Rect2(w * (i % 3), w * (i / 3), w, w).grow(-3))


static func stamp(i: int) -> AtlasTexture:
	return tile(load(STAMPS),i,3)


static func tile(sheet: Texture2D, id: int, columns: int) -> AtlasTexture:
	var size := sheet.get_size() / columns
	return _region(sheet, Rect2(Vector2(id%columns,id/columns)*size,size).grow(-5))


static func district(zone: String) -> AtlasTexture:
	if zone in GameData.SIDE_STOPS: return tile(Venues,0 if zone=="low_tide" else 1,2)
	if zone=="corp_datacenter": zone = "corp_row"
	var i := preload("res://scripts/nightline/line.gd").ORDER.find(zone)
	return scene(i) if i>=0 else tile(Platform,0,2)


static func surface(index: int) -> AtlasTexture:
	# Train doors, murals and floor tiles have slightly different heights.
	var edges := [0,342,661,1024]
	var row := index / 2
	return _region(Tiles,Rect2((index%2)*768,edges[row],768,edges[row+1]-edges[row]).grow(-5))


static func keepsake(i: int) -> AtlasTexture:
	var w := Keepsakes.get_width()/3.0
	return _region(Keepsakes,Rect2(w*(i%3),w*(i/3),w,w).grow(-3))


static func scene(i: int, atlas: Texture2D = Places) -> AtlasTexture:
	var w := atlas.get_width() / 2.0
	var h := atlas.get_height() / 3.0
	return _region(atlas, Rect2(w * (i % 2), h * (i / 2), w, h).grow(-3))


static func _region(source: Texture2D, region: Rect2) -> AtlasTexture:
	var piece := AtlasTexture.new()
	piece.atlas = source
	piece.region = region
	piece.filter_clip = true
	return piece


static func image(parent: Node, tex: Texture2D, dim := Vector2.ZERO, mode := TextureRect.STRETCH_KEEP_ASPECT_COVERED) -> TextureRect:
	var rect := TextureRect.new()
	rect.texture = tex
	# The new print sheets include mipmaps for small cards on phone screens.
	if tex is AtlasTexture and (tex.atlas in [Crew,Kitchen,Venues] \
			or tex.atlas.resource_path in [KEEPERS,GUESTS,STAMPS,Riders.SHEET]):
		rect.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	rect.custom_minimum_size = dim
	rect.stretch_mode = mode
	rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(rect)
	return rect


static func picture(parent: Node, part: AtlasTexture, min_height: float) -> ColorRect:
	var rect := ColorRect.new()
	rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	rect.custom_minimum_size.y = min_height
	rect.size_flags_vertical = Control.SIZE_EXPAND_FILL
	var mat := ShaderMaterial.new()
	mat.shader = preload("res://assets/nightline/picture.gdshader")
	mat.set_shader_parameter("sheet",part.atlas)
	mat.set_shader_parameter("edge",UITheme.INK)
	var position := part.region.position/part.atlas.get_size()
	var span := part.region.size/part.atlas.get_size()
	mat.set_shader_parameter("tile",Vector4(position.x,position.y,span.x,span.y))
	rect.material = mat
	var ratio := part.region.size.aspect()
	rect.resized.connect(func() -> void:
		if rect.size.x>0.: mat.set_shader_parameter("height_ratio",rect.size.y*ratio/rect.size.x))
	parent.add_child(rect)
	return rect


static func label(parent: Node, text: String, size: int, color := UITheme.TEXT, font: Font = UITheme.BODY, wrap := false) -> Label:
	var l := Label.new()
	l.text = text
	l.add_theme_font_override("font", font)
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", color)
	if wrap:
		l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(l)
	return l


static func row(parent: Node, gap := 10) -> HBoxContainer:
	var bar := HBoxContainer.new()
	bar.add_theme_constant_override("separation", gap)
	parent.add_child(bar)
	return bar


static func column(parent: Node, gap := 10) -> VBoxContainer:
	var col := VBoxContainer.new()
	col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	col.add_theme_constant_override("separation", gap)
	parent.add_child(col)
	return col


static func space(parent: Node, vertical := false) -> Control:
	var s := Control.new()
	s.mouse_filter = Control.MOUSE_FILTER_IGNORE
	if vertical:
		s.size_flags_vertical = Control.SIZE_EXPAND_FILL
	else:
		s.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	parent.add_child(s)
	return s


static func box(parent: Node, color := UITheme.GLASS, pad := 14, accent := Color.TRANSPARENT) -> PanelContainer:
	var p := PanelContainer.new()
	# Zero-padding rows form continuous console tables. Keep their edges flush.
	if pad == 0:
		var table := UITheme.surface(0, color)
		table.set_content_margin_all(0)
		p.add_theme_stylebox_override("panel", table)
	else:
		p.add_theme_stylebox_override("panel", UITheme.panel(color, pad, accent))
	parent.add_child(p)
	return p


static func button(parent: Node, title: String, handler: Callable, strong := false, height := 76) -> Button:
	var btn := Button.new()
	btn.text = title
	btn.custom_minimum_size = Vector2(78,maxf(78.,height))
	btn.focus_mode = Control.FOCUS_ALL
	btn.add_theme_font_override("font", UITheme.STRONG)
	btn.add_theme_font_size_override("font_size", 25 if strong else 22)
	# Fire on activation, so dragging the list across a button stays silent.
	btn.pressed.connect(_click)
	btn.pressed.connect(handler)
	if strong:
		paint(btn, UITheme.GOLD)
	parent.add_child(btn)
	return btn


static func _click() -> void:
	# The print helpers also run in offline art and layout tools, where
	# project autoloads may not exist when the script is compiled.
	var tree := Engine.get_main_loop() as SceneTree
	var mixer := tree.root.get_node_or_null("Audio") if tree else null
	if mixer: mixer.sfx("click")


static func paint(btn: Button, fill := UITheme.GOLD) -> void:
	var bright := fill.srgb_to_linear().get_luminance() > .2
	for key: String in ["normal", "hover", "pressed"]:
		var type := UITheme.Plate.Kind.ACTION if bright else UITheme.Plate.Kind.BUTTON
		btn.add_theme_stylebox_override(key, UITheme.cap(fill, key, type))
	ink(btn, UITheme.INK if bright else UITheme.TEXT)


static func ink(btn: Button, color: Color) -> void:
	for key: String in ["font_color", "font_hover_color", "font_focus_color", "font_pressed_color", "font_hover_pressed_color"]:
		btn.add_theme_color_override(key, color)


static func select(btn: Button, active: bool, accent := UITheme.MINT) -> void:
	var type := UITheme.Plate.Kind.SELECTED if active else UITheme.Plate.Kind.BUTTON
	var fill := UITheme.WELL.lerp(accent,.13) if active else UITheme.KEY
	for state: String in ["normal","hover","pressed"]:
		btn.add_theme_stylebox_override(state, UITheme.cap(fill, state, type, accent))
	ink(btn, accent.lightened(.13) if active else UITheme.TEXT)


static var _paper: ShaderMaterial


static func background(parent: Control, color := UITheme.INK) -> ColorRect:
	var plane := ColorRect.new()
	plane.color = color
	if color == UITheme.INK:
		if not _paper:
			_paper = ShaderMaterial.new()
			_paper.shader = preload("res://assets/nightline/backplane.gdshader")
		plane.material = _paper
	plane.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(plane)
	if color.a >= .95:
		plane.add_to_group("full_page_background")
	plane.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	return plane


static func safe_margins(view: Vector2) -> Vector2:
	var m := Vector2(26, 26)
	if OS.has_feature("ios") or OS.has_feature("android"):
		var safe := DisplayServer.get_display_safe_area()
		var screen := DisplayServer.screen_get_size()
		if screen.y > 0 and safe.size.y > 0:
			var ratio := view.y / screen.y
			m.x = maxf(m.x, safe.position.y * ratio + 8.0)
			m.y = maxf(m.y, (screen.y - safe.end.y) * ratio + 8.0)
	return m


static func frame(parent: Control, pad := 28, max_width := 768) -> MarginContainer:
	var holder := MarginContainer.new()
	parent.add_child(holder)
	holder.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	# Insets are a property of the page, independent of the height of
	# wrapping children. Measuring the margin container while it grows
	# can feed its own insets back into the safe-area calculation.
	var layout := func() -> void:
		if not is_instance_valid(holder): return
		var cut := safe_margins(parent.size)
		var inset := maxi(pad, int((parent.size.x - max_width) * 0.5))
		holder.add_theme_constant_override("margin_left", inset)
		holder.add_theme_constant_override("margin_right", inset)
		holder.add_theme_constant_override("margin_top", ceili(cut.x))
		holder.add_theme_constant_override("margin_bottom", ceili(cut.y))
	parent.resized.connect(layout)
	layout.call()
	return holder


static func clear(parent: Node) -> void:
	for c: Node in parent.get_children():
		parent.remove_child(c)
		c.queue_free()
