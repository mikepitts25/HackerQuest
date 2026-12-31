extends Control
## Resolves the people on the train after the Trunk goes dark. Free roam
## remains available and the page can be heard again from the journal.
const Print := preload("res://scripts/nightline/print.gd")
const Line := preload("res://scripts/nightline/line.gd")
const Endings := preload("res://assets/nightline/endings.png")
const Carriage := preload("res://scripts/nightline/carriage.gd")
const Passenger := preload("res://scripts/nightline/passenger.gd")
const Witness := preload("res://scripts/nightline/bus/witnesses.gd")
const Letters := preload("res://scripts/nightline/shore/letters.gd")

var _up := false
var _turning := false
var _seats: Array[Button] = []
var _cabin: Carriage
var _col: VBoxContainer
var _selection := -1
var _ask: Button
var _friend := ""
var _listening := false
var _title: Label
var _line: Label
var _release: Button


func open() -> void:
	name = "LastTrain"
	z_index = 24
	theme = UITheme.theme()
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	Print.background(self)
	GameState.lock_ui()
	_up = true
	_col = Print.column(Print.frame(self,26,763),14)
	var heading := Print.row(_col)
	Print.label(heading, "TRAIN  09     /     LAST CAR", 27, UITheme.MINT, UITheme.HEAD)
	Print.space(heading)
	Print.label(heading, "%d / 6    ON BOARD" % Line.count_voices(GameState), 24, UITheme.GOLD, UITheme.HEAD)
	_cabin = Carriage.new()
	_cabin.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_cabin.custom_minimum_size = Vector2(0,380)
	_col.add_child(_cabin)
	_cabin.build()
	_cabin.seat_selected.connect(_pick)
	_cabin.arrived.connect(_signoff)
	var names := Print.row(_col,7)
	for index in 6:
		var b := Print.button(names,"",_pick.bind(index),false,84)
		b.size_flags_horizontal = SIZE_EXPAND_FILL
		b.name = "Seat%d" % (index+1)
		b.add_theme_font_override("font",UITheme.HEAD)
		b.add_theme_font_size_override("font_size",22)
		_seats.append(b)
	Navigation.horizontal(names)
	var ticket := Print.column(Print.box(_col,UITheme.GLASS,17,UITheme.MINT),6)
	_friend = Witness.present(GameState)
	var row := Print.row(ticket)
	_title = Print.label(row,"",24,UITheme.GOLD,UITheme.HEAD,true)
	_ask = Print.button(row,"",_ask_friend,false,78)
	_ask.name = "AskFriend"
	_ask.custom_minimum_size.x = 179
	_ask.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_ask.add_theme_font_size_override("font_size",24)
	_line = Print.label(ticket,"",27,UITheme.PAPER,UITheme.BODY,true)
	_line.custom_minimum_size.y = 102
	_release = Print.button(_col,"Open the doors",_depart,true,88)
	_release.name = "Doors"
	_pick(-1)
	Navigation.push(self,_seats[0])


func _pick(index: int) -> void:
	if _turning or not is_instance_valid(_cabin): return
	_selection = -1 if index==_selection else index
	_cabin.focus_seat(_selection)
	_listening = false
	_ask.visible = _friend!="" and _selection>=0
	_ask.text = "Ask "+_friend.capitalize()
	Audio.stop_radio()
	for i in 6:
		var on_board: bool = GameState.line_history[Line.ORDER[i]]=="V"
		var button := _seats[i]
		var person: String = Passenger.ROLES[i]
		button.text = "%02d\n%s" % [i+1,person.to_upper() if on_board else "FARE"]
		button.accessibility_name = person+", "+("listen" if on_board else "empty seat")
		var tint := UITheme.MINT if on_board else UITheme.GOLD
		if _selection==i:
			Print.paint(button,tint)
		else:
			Print.paint(button,UITheme.LIVE if on_board else UITheme.CAUTION)
			Print.ink(button,tint)
	if _selection<0:
		_title.text = "THE LAST STOP"
		_line.text = "The train has stopped. Choose a passenger to listen one last time, or open the doors."
		if _cabin.actors.is_empty():
			_line.text = "Six paper tickets. Nobody left to use them. Check the seats, or open the doors."
		return
	_passenger()


func _ask_friend() -> void:
	if not _up or _turning or _friend=="" or _selection<0 or not is_instance_valid(_cabin): return
	_listening = not _listening
	if _listening:
		_ask.text = "Ticket"
		_title.text = _friend.to_upper()+"    /    SEAT %02d"%(_selection+1)
		_line.text = "“"+Witness.words(_friend,_selection,_cabin.actors.has(_selection))+"”"
		Audio.stop_radio()
		Audio.sfx("link")
	else:
		_ask.text = "Ask "+_friend.capitalize()
		_passenger()


func _passenger() -> void:
	var chapter: Dictionary = Line.CHAPTERS[_selection]
	var kept := _cabin.actors.has(_selection)
	_title.text = chapter.who.to_upper() if kept else "EMPTY SEAT    /    "+Passenger.ROLES[_selection].to_upper()
	_line.text = chapter.tape if kept else chapter.cut
	var reply := Letters.result(GameState.shore,Line.ORDER[_selection])
	if not reply.is_empty(): _line.text += "\n"+reply[4]
	if kept: Audio.radio(Line.TAPES[_selection])
	else: Audio.sfx("link")


func _depart() -> void:
	if _turning:
		_signoff()
		return
	_turning = true
	_ask.hide()
	Audio.stop_radio()
	_title.text = "DOORS OPENING"
	_line.text = "Beyond the glass, the first light in twelve years."
	_release.text = "Skip"
	for b in _seats: b.disabled = true
	_cabin.depart()


func _signoff() -> void:
	if not _up or _cabin==null: return
	_cabin.set_process(false)
	_cabin = null
	_seats.clear()
	Print.clear(_col)
	var ending := Line.ending(GameState)
	var col := _col
	col.add_theme_constant_override("separation",19)
	var signoff := Line.last_call(GameState)
	var header := Print.row(col)
	Print.label(header, "TRAIN  09     /     TERMINUS", 27, UITheme.MINT, UITheme.HEAD)
	Print.space(header)
	preload("res://scripts/nightline/listen.gd").new().mount(header,signoff.clip)
	var art := AtlasTexture.new()
	art.atlas = Endings
	var panel := Endings.get_height() / 3.0
	art.region = Rect2(0, panel * ending.art, Endings.get_width(), panel).grow(-3)
	art.filter_clip = true
	Print.picture(col,art,237)
	Print.label(col, ending.title.to_upper(), 51, UITheme.PAPER, UITheme.DISPLAY, true)
	var call := Print.row(col, 15)
	Print.image(call, Print.face("pix"), Vector2(111,111))
	var reply := Print.column(call, 5)
	Print.label(reply, "PIX    /    RADIO", 21, UITheme.GOLD, UITheme.HEAD)
	Print.label(reply, signoff.caption, 26, UITheme.TEXT, UITheme.BODY, true)
	var home := Letters.result(GameState.shore,"home")
	var words: String = ending.text if home.is_empty() else ending.text+" "+home[4]
	Print.label(col, words, 28, UITheme.PAPER, UITheme.BODY, true)
	preload("res://scripts/nightline/stubs.gd").new().mount(col,false,true)
	Print.label(col, "THE TRUNK IS QUIET    /    END OF THE NIGHT LINE", 21, UITheme.MUTED, UITheme.HEAD)
	var finish := Print.button(col, "Keep exploring", _close, true, 86)
	Navigation.push(self,finish)
	Audio.radio(signoff.clip)
	if not GameState.reduced_motion:
		col.modulate.a = .15
		create_tween().tween_property(col, "modulate:a", 1.0, .7)


func _input(event: InputEvent) -> void:
	if _up and event.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled()
		if _cabin != null:
			if _selection >= 0 and not _turning: _pick(-1)
			else: _signoff()
		else: _close()


func _close() -> void:
	if not _up:
		return
	_up = false
	GameState.line_ending_seen = true
	GameState.save_game()
	GameState.quest_changed.emit()
	GameState.unlock_ui()
	Audio.stop_radio()
	queue_free()


func _exit_tree() -> void:
	if _up and is_instance_valid(GameState):
		if is_instance_valid(Audio): Audio.stop_radio()
		GameState.unlock_ui()
