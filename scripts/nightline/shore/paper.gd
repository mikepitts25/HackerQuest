extends RefCounted
## Paper and ink shared by street conversations and the citywide book.
const Print := preload("res://scripts/nightline/print.gd")
const Book := preload("res://scripts/nightline/shore/addresses.gd")
const Mail := preload("res://scripts/nightline/shore/mail.gd")
const Letters := preload("res://scripts/nightline/shore/letters.gd")
const Line := preload("res://scripts/nightline/line.gd")
const Listen := preload("res://scripts/nightline/listen.gd")


static func button(parent: Control, title: String, id: String, call: Callable, strong := false) -> Button:
	var b := Print.button(parent,title,call,strong,92 if strong else 82)
	b.name = id
	b.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	return b


static func portrait(body: Control, zone: String, who: String) -> void:
	var frame := PanelContainer.new()
	frame.name = "Postcard"
	frame.add_theme_stylebox_override("panel",StyleBoxEmpty.new())
	body.add_child(frame)
	var cover := ColorRect.new()
	cover.mouse_filter = Control.MOUSE_FILTER_IGNORE
	frame.add_child(cover)
	var mat := ShaderMaterial.new()
	mat.shader = preload("res://assets/nightline/shore/postcard.gdshader")
	mat.set_shader_parameter("accent",Book.ink(zone))
	_plate(mat,Print.face(who),"face","crop")
	_plate(mat,Print.district(zone),"place","street")
	cover.material = mat
	var caption := MarginContainer.new()
	frame.add_child(caption)
	caption.add_theme_constant_override("margin_right",16)
	caption.add_theme_constant_override("margin_bottom",24)
	var label := Print.column(caption,3)
	label.alignment = BoxContainer.ALIGNMENT_END
	Print.label(label,who.capitalize(),56,UITheme.PAPER,UITheme.DISPLAY,true)
	var job: String = Mail.Story.CREW[who].title if who in Mail.Story.CREW else Book.JOBS[who]
	Print.label(label,job,26,Book.ink(zone).lightened(.2),UITheme.STRONG,true)
	frame.resized.connect(func() -> void:
		if frame.size.x<1: return
		frame.custom_minimum_size.y = roundf(frame.size.x*.487)
		caption.add_theme_constant_override("margin_left",roundi(frame.size.x*.524))
		mat.set_shader_parameter("ratio",frame.size.aspect()))


static func _plate(mat: ShaderMaterial, art: AtlasTexture, sheet: String, region: String) -> void:
	var size := art.atlas.get_size()
	var start := art.region.position/size
	var span := art.region.size/size
	mat.set_shader_parameter(sheet,art.atlas)
	mat.set_shader_parameter(region,Vector4(start.x,start.y,span.x,span.y))


static func speak(body: Control, words: String, caption := "") -> void:
	if caption!="": Print.label(body,caption,24,UITheme.MINT,UITheme.HEAD,true)
	Print.label(body,"“"+words.replace("“","‘").replace("”","’")+"”",31,UITheme.TEXT,UITheme.BODY,true)


# The keeper is speaking now. This can never play a sold passenger’s voice.
static func finding(body: Control, zone: String, play := false) -> void:
	if Mail.step(GameState.shore,zone)<3: return
	var who := Book.narrator(zone)
	var story: Dictionary = Letters.CASES[zone]
	if story.has("question"): Print.label(body,story.question,25,UITheme.GOLD,UITheme.BODY,true)
	var bar := Print.row(body)
	Print.label(bar,who.to_upper()+"   /   DISCOVERY",23,Book.ink(zone),UITheme.HEAD,true)
	var listen := Listen.new()
	listen.mount(bar,who+"_find")
	listen.accessibility_name = "Recording from "+who.capitalize()
	speak(body,story.find)
	if play and not listen.disabled: Audio.radio(listen.clip)


static func mark(parent: Control, zone: String, length: float, dim := false) -> TextureRect:
	var seal := Print.image(parent,Print.stamp(Book.CASES.find(zone)),Vector2(length,length))
	seal.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	if dim: seal.modulate = Color("777d9c")
	return seal


static func chapter(body: Control, zone: String) -> void:
	var bar := Print.row(body,19)
	mark(bar,zone,136)
	var col := Print.column(bar,2)
	col.alignment = BoxContainer.ALIGNMENT_CENTER
	Print.label(col,Book.name_of(zone).to_upper(),24,Book.ink(zone),UITheme.HEAD,true)
	Print.label(col,Book.title(zone),45,UITheme.PAPER,UITheme.DISPLAY,true)
	Print.label(col,Book.venue(zone)+"  /  "+Book.host(zone).capitalize(),23,UITheme.MUTED,UITheme.STRONG,true)


static func letter(body: Control, zone: String) -> void:
	var ending := Letters.result(GameState.shore,zone)
	var panel := Print.column(Print.box(body,Color("ffeac4"),26),11)
	var head := Print.row(panel,21)
	var to: String = "Pix" if zone=="home" else Line.TAPES[Book.STOPS.find(Book.stop(zone))].capitalize()
	var col := Print.column(head,2)
	col.alignment = BoxContainer.ALIGNMENT_CENTER
	Print.label(col,"To "+to,48,UITheme.INK,UITheme.DISPLAY,true)
	Print.label(col,Book.name_of(zone).to_upper(),23,Color("8b3225"),UITheme.HEAD,true)
	mark(head,zone,138)
	var rule := ColorRect.new()
	rule.color = Color("be7045")
	rule.custom_minimum_size.y = 3
	panel.add_child(rule)
	Print.label(panel,ending[2],31,UITheme.WELL,UITheme.BODY,true)
	Print.label(panel,ending[0].to_upper(),23,Color("953b15"),UITheme.HEAD,true)
	Print.label(body,ending[1],26,UITheme.TEXT,UITheme.BODY,true)


static func tape(body: Control, zone: String) -> void:
	if zone=="home" or not GameState.line_history.has(Book.stop(zone)): return
	var n := Line.ORDER.find(Book.stop(zone))
	var kept := Mail.kept(GameState,zone)
	var panel := Print.column(Print.box(body,UITheme.WELL,16),7)
	var header := Print.row(panel)
	var title := "  /  SAVED" if kept else "  /  SOLD"
	Print.label(header,Line.CHAPTERS[n].who.to_upper()+title,23,UITheme.MINT if kept else UITheme.GOLD,UITheme.HEAD,true)
	if kept: Listen.new().mount(header,Line.TAPES[n])
	Print.label(panel,Line.CHAPTERS[n].tape if kept else Line.CHAPTERS[n].cut,25,UITheme.TEXT,UITheme.BODY,true)
