extends Control
## One page of the Platform 4B opening. Keep the primary action above the
## home indicator. Extra room on taller phones goes to the station view.
signal action
signal room_tapped(point: Vector2)
signal menu
signal edit(bit: int)
const Print := preload("res://scripts/nightline/print.gd")
const Art := preload("res://scripts/ui/signal_art.gd")
const Line := preload("res://scripts/nightline/line.gd")
const Listen := preload("res://scripts/nightline/listen.gd")
const Console := preload("res://scripts/nightline/power_console.gd")
const Power := preload("res://scripts/nightline/power_signal.gd")
const Stage := Power.Stage
const ACTIONS := ["Read the power log", "Write signal", "Listen to Train 09", "Send blink", "Let Pix hear the reply", "Take the stairs to the Plaza"]
var frame: MarginContainer
var scroll: ScrollContainer
var window: Control
var room: Control
var console: Console
var submit: Button
var hint: Button
var pause: Button
var instruction: Label
var heading: Label
var feedback: Label
var _power: Power
var _screen := ShaderMaterial.new()
var _indicator: Label
var _word: Label
var _wave: Control
var _signal := 0
var _clock: Label
var _error: Label
var _hint := 0
var _tap_start := Vector2.INF


func build(power: Power) -> void:
	_power = power
	name = "PowerPage"
	set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	var street := power.stage in [Stage.ARRIVAL, Stage.PIX]
	var editing := power.stage in [Stage.LOG_OPEN, Stage.BLINK]
	_screen.shader = preload("res://assets/nightline/standby.gdshader")
	_screen.set_shader_parameter("sheet", Print.Platform)
	_screen.set_shader_parameter("street", street)
	if street:
		Print.background(self, Color.TRANSPARENT).material = _screen
	else:
		Print.background(self)
	frame = Print.frame(self, 24)
	var column := Print.column(frame, 13)
	var top := Print.row(column)
	Art.badge(top,"train",44,UITheme.MINT)
	Print.label(top,"NIGHT LINE",31,UITheme.MINT,UITheme.HEAD)
	Print.label(top," /  PLATFORM 4B",31,UITheme.PAPER,UITheme.HEAD)
	Art.rail(top,false,UITheme.MAGENTA)
	pause = Print.button(top, "Menu", menu.emit)
	pause.name = "PowerMenu"
	pause.custom_minimum_size.x = 130
	scroll = ScrollContainer.new()
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll.size_flags_vertical = SIZE_EXPAND_FILL
	scroll.follow_focus = true
	column.add_child(scroll)
	var content := Print.column(scroll, 12 if editing else 16)
	content.size_flags_vertical = SIZE_EXPAND_FILL
	_view(content, street)
	var story: Control = Print.box(content, Color(UITheme.INK,.97), 18, UITheme.MINT) if street else content
	var body := Print.column(story, 10 if editing or power.stage == Stage.PIX else 14)
	match power.stage:
		Stage.ARRIVAL:
			_label(body, "02:16    /    ABANDONED SUBWAY STATION")
			_title(body, "LEAVE A LIGHT ON")
			_copy(body, "The radio gets as far as “more rain” before your last battery dies. The lamp goes out. You shift your bedroll one tile to the left.")
			_label(body, "02:17    /    A PULSE ON THE LINE", UITheme.MAGENTA)
			_copy(body, "Right on time, the empty drinks machine lights up. Eight seconds of pink across the wet tiles.")
			_copy(body, "The repairs bench caught the signal. If that machine can get power, so can you.", UITheme.MUTED)
		Stage.LOG_OPEN, Stage.BLINK:
			_build_console(body, power.stage == Stage.BLINK)
		Stage.ONLINE:
			_title(body, "THE LIGHTS HOLD")
			_copy(body, "Warm light reaches your bed. The radio crackles. Eight seconds pass. Then nine.")
			var log := Print.column(Print.box(body, UITheme.GLASS, 18, UITheme.MINT), 8)
			Print.label(log, "02:17   TRAIN 09 / REQUEST STOP", 24, UITheme.MINT, UITheme.mono_font())
			Print.label(log, "4B      OPERATOR ON DUTY", 24, UITheme.PAPER, UITheme.mono_font())
			_copy(body, "Each stop request gives 4B eight seconds of power. A steady lamp means someone’s on duty. All these years, only the drinks machine answered.")
			_radio(body, "call", Line.CALL)
		Stage.REPLY:
			_label(body, "TRAIN 09    /    UNKNOWN PASSENGER")
			_title(body, "SOMEONE SAW IT")
			_copy(body, "The octopus disappears for one beat. The radio stays on.")
			var reply := Print.column(Print.box(body, UITheme.GLASS, 24, UITheme.MINT))
			Print.label(reply, "“I saw it. Leave it on, will you? My sister’s meeting me under that octopus.”", 36, UITheme.PAPER, UITheme.STRONG, true)
			_copy(body, "Pix goes quiet. You’ve got the whole reply on tape.", UITheme.MUTED)
		Stage.PIX:
			_radio(body, "sister", Line.SISTER)
			var identity := Print.row(body, 19)
			Art.brackets(Print.image(identity, Print.face("lio"), Vector2(106, 106)), UITheme.GOLD,4.)
			var card := Print.column(identity, 2)
			Print.label(card, "LIO    /    TRAIN 09", 37, UITheme.PAPER, UITheme.DISPLAY, true)
			_label(card, "PLAZA    /    TICKET WAITING", UITheme.GOLD)
			_copy(body, "A printer rattles over Pix’s open mic. You leave the lamp on for Lio.")
			_copy(body, "At each relay, save a voice or sell it for cash.", UITheme.MUTED)
			preload("res://scripts/nightline/stubs.gd").new().mount(body, true)
	_error = Print.label(column, "", 25, UITheme.CORAL, UITheme.STRONG, true)
	_error.hide()
	var bar := Print.row(column, 14)
	if editing:
		hint = Print.button(bar, "Hint", _show_hint)
		hint.custom_minimum_size.x = 161
		hint.name = "PowerHint"
	submit = Print.button(bar, ACTIONS[power.stage], action.emit, true, 92)
	submit.name = "PowerAction"
	submit.size_flags_horizontal = SIZE_EXPAND_FILL
	submit.add_theme_font_size_override("font_size", 30)
	submit.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	refresh()
	if power.stage == Stage.ARRIVAL and not GameState.reduced_motion:
		# The captured test stays in the log after the reflection fades.
		var pulse := create_tween().set_trans(Tween.TRANS_SINE)
		pulse.tween_interval(7.5)
		pulse.tween_property(_screen, "shader_parameter/vending", 0., .5)
	var entry := submit
	if editing and not power.tripped:
		entry = console.keys[2 if power.selected == Power.RADIO else 0]
	Navigation.push(self, entry)


func _label(parent: Control, words: String, ink := UITheme.MINT) -> Label:
	return Print.label(parent, words, 26, ink, UITheme.HEAD, true)


func _title(parent: Control, words: String) -> void:
	Print.label(parent, words, 56, UITheme.PAPER, UITheme.DISPLAY, true)


func _copy(parent: Control, words: String, ink := UITheme.TEXT) -> void:
	Print.label(parent, words, 30, ink, UITheme.BODY, true)


func _radio(parent: Control, clip: String, words: String) -> void:
	var box := Print.column(Print.box(parent, UITheme.GLASS, 17, UITheme.GOLD), 8)
	var row := Print.row(box, 17)
	Art.brackets(Print.image(row, Print.face("pix"), Vector2(85, 85)), UITheme.GOLD,3.)
	_label(row, "PIX    /    RADIO", UITheme.GOLD)
	Listen.new().mount(row, clip)
	_copy(box, words)
	Audio.radio(clip)


func _view(content: Control, street: bool) -> void:
	window = Control.new() if street else ColorRect.new()
	window.name = "StationView"
	window.custom_minimum_size.y = 204 if street else 126
	window.size_flags_vertical = SIZE_EXPAND_FILL
	content.add_child(window)
	if not street:
		window.material = _screen
		window.resized.connect(_fit_picture)
	else:
		_screen.set_shader_parameter("blackout", _power.stage == Stage.ARRIVAL)
		# Tablets can see the room on both sides of the centered text column.
		room = Control.new()
		room.name = "WalkableFloor"
		add_child(room)
		room.gui_input.connect(_approach)
		window.item_rect_changed.connect(_fit_room)
		resized.connect(_fit_room)
		scroll.get_v_scroll_bar().value_changed.connect(func(_value: float) -> void: _fit_room())
	if not street: Art.brackets(window,UITheme.MINT,7.)
	var band := Print.box(window, Color(UITheme.INK,.93), 11)
	band.set_anchors_and_offsets_preset(PRESET_BOTTOM_WIDE)
	band.visible = _power.stage != Stage.PIX
	band.grow_vertical = GROW_DIRECTION_BEGIN
	var row := Print.row(band)
	_indicator = Print.label(row, "", 24, UITheme.MINT, UITheme.HEAD)
	_wave = Print.space(row)
	_wave.draw.connect(_trace)
	_word = Print.label(row, "", 23, UITheme.TEXT, UITheme.mono_font())
	if not street:
		_clock = Print.label(window, "02:17", 27, UITheme.GOLD, UITheme.mono_font())
		_clock.set_anchors_and_offsets_preset(PRESET_TOP_RIGHT)
		_clock.grow_horizontal = GROW_DIRECTION_BEGIN
		_clock.offset_right = -21
		_clock.offset_top = 18
		_clock.add_theme_constant_override("outline_size", 9)
		_clock.add_theme_color_override("font_outline_color", UITheme.INK)


# The top instrument shows what the station actually received. The
# editable waveform below the keys is the operator's unsent version.
func _trace() -> void:
	var w := _wave.size.x - 24.
	if w < 32.: return
	var y := floorf(_wave.size.y*.5)
	var tint := _indicator.get_theme_color("font_color")
	var trace := PackedVector2Array([Vector2(12.,y+8)])
	for i in 4:
		var level := y-8 if _signal & (8 >> i) else y+8
		if trace[-1].y != level: trace.append(Vector2(12. + i*w*.25,level))
		trace.append(Vector2(12. + (i+1)*w*.25,level))
	_wave.draw_dashed_line(Vector2(12.,y-8),Vector2(w+12.,y-8),UITheme.LINE,1.5,6.)
	_wave.draw_polyline(trace, Color(tint,.17), 9., true)
	_wave.draw_polyline(trace, tint, 2.5, true)
	_wave.draw_circle(trace[-1], 4., tint, true, -1, true)


func _fit_picture() -> void:
	_screen.set_shader_parameter("height_ratio", window.size.y * 1.5 / maxf(window.size.x, 1.))


func _fit_room() -> void:
	var visible_room := window.get_global_rect().intersection(scroll.get_global_rect())
	room.position = Vector2(0., visible_room.position.y - global_position.y)
	room.size = Vector2(size.x, visible_room.size.y)
	_screen.set_shader_parameter("room_top", room.position.y / maxf(size.y, 1.))


func _approach(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		if event.pressed:
			_tap_start = event.position
		else:
			if _tap_start.distance_to(event.position) < 20.:
				room_tapped.emit(room.global_position + event.position)
			_tap_start = Vector2.INF


func _build_console(body: Control, blink: bool) -> void:
	var task := Print.column(body, 2)
	if blink: _label(task, "TRAIN 09    /    UNKNOWN PASSENGER")
	_title(task, "BLINK THE LIGHT" if blink else "POWER YOUR HOME")
	var words := "Turn on the platform lamp and radio. Each 1 runs one device. The night supply can run two."
	if blink:
		words = "“I can see the orange octopus. Blink the platform light once so I know somebody’s there.”"
	instruction = Print.label(task, words, 28, UITheme.TEXT, UITheme.BODY, true)
	console = Console.new()
	console.mount(body, blink)
	console.bit_pressed.connect(edit.emit)
	var output := Print.column(body, 4)
	heading = Print.label(output, "", 23, UITheme.MINT, UITheme.mono_font(), true)
	feedback = Print.label(output, "", 26, UITheme.TEXT, UITheme.BODY, true)
	feedback.custom_minimum_size.y = 66


func _lights() -> void:
	var live := _power.live
	_screen.set_shader_parameter("tripped", _power.tripped)
	var captured := _power.stage == Stage.ARRIVAL
	_screen.set_shader_parameter("lamp", float(bool(live & Power.LAMP)))
	_screen.set_shader_parameter("radio", float(bool(live & Power.RADIO)))
	_screen.set_shader_parameter("vending", float(captured or bool(live & Power.VENDING)))
	if _clock: _clock.visible = bool(live & Power.CLOCK)
	_word.text = "02:17 / 08s" if captured else "LIVE " + Power.digits(live)
	_indicator.text = "CAPTURED PULSE" if captured else ("POWER ON" if live == Power.HOME else ("STANDBY" if not live else "PARTIAL POWER"))
	if _power.tripped: _indicator.text = "BREAKER TRIPPED"
	_indicator.add_theme_color_override("font_color", UITheme.CORAL if _power.tripped else (UITheme.MAGENTA if captured else UITheme.MINT))
	_signal = Power.VENDING if captured else live
	_wave.queue_redraw()


func dip(bit: int) -> void:
	_signal = _power.live ^ bit
	_wave.queue_redraw()
	_word.text = "LIVE " + Power.digits(_signal)
	_indicator.text = "RADIO CUT" if bit == Power.RADIO else "LAMP OFF"
	var prop := "shader_parameter/radio" if bit == Power.RADIO else "shader_parameter/lamp"
	var tween := create_tween().set_trans(Tween.TRANS_SINE)
	tween.tween_property(_screen, prop, 0., .14)
	tween.tween_interval(.19)
	tween.tween_property(_screen, prop, 1., .16)
	await tween.finished


func failed_save() -> void:
	_error.text = "Couldn’t save the signal. Check free space and try again."
	_error.show()


func _log(message: String, detail: String, ink := UITheme.MINT) -> void:
	heading.text = "> " + message
	heading.add_theme_color_override("font_color", ink)
	feedback.text = detail


func refresh() -> void:
	_error.hide()
	_lights()
	if not console: return
	var blink := _power.stage == Stage.BLINK
	var count := Power.load_of(_power.draft)
	var overload := count > 2
	submit.text = "Reset breaker" if _power.tripped else ACTIONS[_power.stage]
	submit.disabled = blink and _power.selected == 0
	submit.focus_mode = FOCUS_NONE if submit.disabled else FOCUS_ALL
	hint.disabled = _power.tripped
	hint.focus_mode = FOCUS_NONE if hint.disabled else FOCUS_ALL
	Print.paint(submit, UITheme.CORAL if overload and not _power.tripped else UITheme.GOLD)
	console.update_panel(_power, 0)
	Navigation.horizontal(hint.get_parent())
	for key: Button in console.keys:
		if not key.disabled:
			key.focus_neighbor_bottom = key.get_path_to(hint if submit.disabled else submit)
	if blink:
		if _power.missed:
			_log("BLINK FAILED / RADIO CUT", "“Hello? I’m still here.” Both are back on. Try the other 1.", UITheme.CORAL)
		elif _power.selected:
			_log("ONE BEAT / " + Power.digits(Power.HOME ^ _power.selected), "This switch will drop to 0 and come back on.", UITheme.GOLD)
		else:
			_log("KEEP THE RADIO ON", "Tap a 1 to switch it off for one beat.")
	elif _power.tripped:
		_log("WRITE FAILED / OVERLOAD", "%d devices on a two-device supply. Everything went dark. Reset to edit again." % count, UITheme.CORAL)
	elif overload:
		_log("OVERLOAD / %d DEVICES" % count, "Writing this will trip the breaker. Turn off a 1 to reduce the load.", UITheme.CORAL)
	elif _power.written and _power.draft == _power.live:
		if not _power.live:
			_log("NO POWER / 0000", "Only the standby screen is still on. Turn on two switches.", UITheme.CORAL)
		else:
			var missing := "You need the lamp and radio."
			if _power.live & Power.RADIO: missing = "The lamp is still dark."
			if _power.live & Power.LAMP: missing = "The radio is silent."
			_log("WRONG CIRCUIT / " + Power.digits(_power.live), _power.devices() + " on. " + missing, UITheme.CORAL)
	elif _power.written and _power.live:
		_log("EDITING / " + Power.digits(_power.draft), "Still on until you write\n" + _power.devices())
	else:
		var status := "CAPTURED / 0100" if _power.draft == Power.VENDING else "EDITING / " + Power.digits(_power.draft)
		_log(status, "Compare the tests. Tap the digits to edit, then write the signal.")


func _show_hint() -> void:
	_hint = mini(_hint + 1, 3)
	var tips := [
		"Compare the two vending tests. Which digit changes when the radio comes on?",
		"Gold shows what changed. Compare the clock tests to find the platform lamp.",
		"Bit 1 is the lamp. Bit 3 is the radio. Set 1010 and write the signal.",
	]
	if _power.stage == Stage.BLINK:
		tips = [
			"Only two switches are live. Which one powered the lamp in the clock tests?",
			"Look at the gold digits. The first switch lit the platform.",
			"Select the first 1 and send the blink. Switch 3 keeps the radio on.",
		]
	console.update_panel(_power, _hint)
	_log("HINT %d / 3" % _hint, tips[_hint - 1], UITheme.GOLD)
	hint.text = "Next hint" if _hint < 3 else "Hint"
