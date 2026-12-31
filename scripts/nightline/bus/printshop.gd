extends RefCounted
## Reuse the street's trim and letterforms. Crop the pair inside one
## split panel and keep names, choices and subtitles live at any scale.
const Print := preload("res://scripts/nightline/print.gd")
const Paper := preload("res://scripts/nightline/shore/paper.gd")
const Split := preload("res://assets/nightline/bus/couplet.gdshader")


static func duo(parent: Control, a: String, b: String, accent: Color, keepsake := "") -> void:
	var panel := PanelContainer.new()
	panel.name = "Spread"
	panel.add_theme_stylebox_override("panel",StyleBoxEmpty.new())
	parent.add_child(panel)
	var paint := ColorRect.new()
	paint.mouse_filter = Control.MOUSE_FILTER_IGNORE
	panel.add_child(paint)
	var mat := ShaderMaterial.new()
	mat.shader = Split
	Paper._plate(mat,Print.face(a),"face_a","crop_a")
	Paper._plate(mat,Print.face(b),"face_b","crop_b")
	mat.set_shader_parameter("accent",accent)
	paint.material = mat
	if keepsake!="": preload("res://scripts/nightline/bus/pin.gd").new().mount(paint,keepsake,accent)
	var margin := MarginContainer.new()
	margin.add_theme_constant_override("margin_bottom",15)
	margin.add_theme_constant_override("margin_left",24)
	margin.add_theme_constant_override("margin_right",24)
	panel.add_child(margin)
	var names := Print.row(margin)
	names.size_flags_vertical = Control.SIZE_SHRINK_END
	for who in [a,b]:
		if who==b: Print.space(names)
		var heading := Print.label(names,who.capitalize(),43,UITheme.PAPER,UITheme.DISPLAY)
		heading.add_theme_constant_override("outline_size",6)
		heading.add_theme_color_override("font_outline_color",UITheme.INK)
	panel.resized.connect(func() -> void:
		if panel.size.x<1.: return
		panel.custom_minimum_size.y = roundf(panel.size.x*.421)
		mat.set_shader_parameter("ratio",panel.size.aspect()))


static func title(parent: Control, words: String, size := 43) -> Label:
	return Print.label(parent,words,size,UITheme.PAPER,UITheme.DISPLAY,true)


static func story(parent: Control, words: String, color := UITheme.TEXT, size := 27) -> Label:
	return Print.label(parent,words,size,color,UITheme.BODY,true)


static func tag(parent: Control, words: String, color := UITheme.GOLD) -> Label:
	return Print.label(parent,words.to_upper(),23,color,UITheme.HEAD,true)


static func voice(parent: Control, who: String, line: String, ink := UITheme.MINT, size := 27) -> void:
	var row := Print.row(parent,14)
	Print.image(row,Print.face(who),Vector2(84,84)).size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	var text := Print.column(row,1)
	tag(text,who,ink)
	story(text,line,UITheme.TEXT,size)


static func key(host: Control, label: String, id: String, call: Callable, strong := false) -> Button:
	var btn := Paper.button(host,label,id,call,strong)
	btn.add_theme_font_size_override("font_size",27 if strong else 25)
	return btn


static func end_key(host: Control, label: String, id: String, call: Callable, full_name: String, width := 126.) -> Button:
	var btn := key(host,label,id,call)
	btn.custom_minimum_size.x = width
	btn.size_flags_horizontal = Control.SIZE_SHRINK_END
	btn.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	btn.accessibility_name = full_name
	return btn


static func panel(parent: Control, i: int) -> void:
	var atlas: Texture2D = load("res://assets/nightline/bus/runs.png")
	var size := atlas.get_size()
	var rect := Rect2(0,size.y*i/3.,size.x,size.y/3.).grow(-6)
	var art := Print.picture(parent,Print._region(atlas,rect),188.)
	art.resized.connect(func() -> void:
		if art.size.x>0.: art.custom_minimum_size.y = roundf(art.size.x*.326))
