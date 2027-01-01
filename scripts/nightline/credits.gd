extends Control
## Ship attribution with the offline game. The engine supplies the notice
## for the running build, including the version in the exported template.
const Print := preload("res://scripts/nightline/print.gd")
const Art := preload("res://scripts/ui/signal_art.gd")
var _scroll: ScrollContainer
var _about: Control
var _notice: Label
var _tabs: Array[Button] = []
var _foot: HBoxContainer
var _active := true


func open() -> void:
	name = "CreditsPage"
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	Print.background(self)
	var stack := Print.column(Print.frame(self,28,680),16)
	var head := Print.row(stack)
	Art.badge(head,"star",44,UITheme.GOLD)
	Print.label(head,"CREDITS",53,UITheme.PAPER,UITheme.DISPLAY,true)
	var back := Print.button(head,"Back",_close)
	back.name = "CloseCredits"
	var tabs := Print.row(stack)
	for title in ["Game","Godot","Fonts"]:
		var button := Print.button(tabs,title,_select.bind(_tabs.size()))
		button.size_flags_horizontal = SIZE_EXPAND_FILL
		_tabs.append(button)
	Navigation.horizontal(tabs)
	_scroll = ScrollContainer.new()
	_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_scroll.scroll_deadzone = 14
	_scroll.size_flags_vertical = SIZE_EXPAND_FILL
	stack.add_child(_scroll)
	_about = Print.column(_scroll,22)
	Print.picture(_about,Print.scene(0),172.)
	_credit("HACKERQUEST   /   NIGHT LINE","A game by Colibri Code")
	_credit("CITY & CHARACTERS","Built in Godot with the original HackerQuest city kit, new models and light effects.")
	_credit("ILLUSTRATIONS","Night Line artwork created with OpenAI image generation.")
	_credit("RADIO & SOUND","Original HackerQuest score and effects. Train Nine voices by ElevenLabs. Sound created Afterimage and Skywire, voiced Rook, Paz and Sena, and supplied eight tracks and eight voices for Return Mail. The Night Bus theme and 14 witness recordings also use Sound.")
	_credit("TYPE","Barlow Condensed and Barlow Semi Condensed by The Barlow Project Authors.")
	_notice = Print.label(_scroll,"",25,UITheme.TEXT,UITheme.BODY,true)
	_notice.name = "Notice"
	_foot = Print.row(stack)
	for offset in [-1,1]:
		var move := Print.button(_foot,"Page up" if offset < 0 else "Page down",_move.bind(offset))
		move.size_flags_horizontal = SIZE_EXPAND_FILL
	Navigation.horizontal(_foot)
	_select(0)
	Navigation.push(self,back)


func _credit(title: String, detail: String) -> void:
	var pair := Print.column(_about,2)
	Print.label(pair,title,26,UITheme.MINT,UITheme.HEAD,true)
	Print.label(pair,detail,27,UITheme.PAPER,UITheme.BODY,true)


func _select(index: int) -> void:
	for i in _tabs.size():
		Print.select(_tabs[i],i == index)
	_about.visible = index==0
	_notice.visible = index>0
	_foot.visible = index>0
	if index==1:
		_notice.text = Engine.get_license_text()
	elif index==2:
		_notice.text = FileAccess.get_file_as_string("res://assets/fonts/OFL.txt")
	_scroll.scroll_vertical = 0


func _move(direction: int) -> void:
	_scroll.scroll_vertical += roundi(direction*_scroll.size.y*.87)


func _input(event: InputEvent) -> void:
	if not _active or Navigation.page()!=self:return
	if event.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled()
		_close()
	elif event.is_action_pressed("ui_page_up") or event.is_action_pressed("ui_page_down"):
		get_viewport().set_input_as_handled()
		_move(-1 if event.is_action_pressed("ui_page_up") else 1)


func _close() -> void:
	if not _active:return
	_active = false
	hide()
	queue_free()
