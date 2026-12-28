extends Control
## Used on the title (free call), at physical relays, and on the laptop.
## A single overlay owns a single input lock even over a terminal.
signal closed(delivered: bool)
const Circuit = preload("res://scripts/nightline/circuit.gd")
const Line = preload("res://scripts/nightline/line.gd")
const Listen = preload("res://scripts/nightline/listen.gd")
const RailView = preload("res://scripts/nightline/rail_view.gd")
const Print = preload("res://scripts/nightline/print.gd")

var circuit: Circuit
var rail: RailView
var info := {}
var intro := false
var story := false
var _owns_lock := false
var _sent := false
var _closing := false
var _col: VBoxContainer
var _art: TextureRect
var _guide: Label
var _budget: Label
var _count: Label
var _price: Label
var _send: Button
var _undo: Button
var _hint: Button
var _fare_hint: Button
var _skip: Button


func open(ticket: Dictionary = {}) -> void:
	info = ticket
	intro = ticket.is_empty()
	story = not intro and info.key in Line.ORDER
	theme = UITheme.theme()
	name = "Transmission"
	z_index = 24
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	Print.background(self)
	if intro:
		circuit = Circuit.new()
		circuit.setup(Circuit.INTRO)
	else:
		GameState.lock_ui()
		_owns_lock = true
		GameState.trace_started.connect(_on_trace)
		circuit = Line.board(info)
		circuit.restore(GameState.line_drafts.get(info.key, []))
	var index: int = 0 if intro else info.index
	var frame := Print.frame(self, 24)
	_col = Print.column(frame, 12)
	var nav := Print.row(_col)
	var district := str(GameData.DISTRICTS[Line.ORDER[index]].name).to_upper()
	var label := "FIRST CALL    /    FREE RETRIES" if intro else ("NIGHT LINE    /    %02d   %s" % [index + 1, district] if story else "DESK    /    %s" % district)
	Print.label(nav, label, 23, UITheme.MINT, UITheme.HEAD)
	Print.space(nav)
	_skip = Print.button(nav, "Back" if intro else "Leave", _close, false, 64)
	_skip.custom_minimum_size.x = 106
	_skip.name = "Leave"
	_art = Print.image(_col, Print.scene(index))
	_art.name = "Platform"
	_art.clip_contents = true
	var title: String = "Connect Pix to Train Nine" if intro else (Line.CHAPTERS[index].name if story else str(info.key).replace("_", " "))
	var band := Print.box(_art, Color(UITheme.INK, 0.9), 8, UITheme.GOLD)
	band.set_anchors_preset(Control.PRESET_BOTTOM_LEFT)
	band.grow_vertical = Control.GROW_DIRECTION_BEGIN
	band.offset_left = 12
	band.offset_bottom = -12
	band.offset_top = -12
	Print.label(band, "  " + title.to_upper() + "  ", 38, UITheme.PAPER, UITheme.DISPLAY)
	if intro or story:
		_radio(_col, Line.CALL if intro else Line.CHAPTERS[index].call)
	var metrics := Print.row(_col)
	_count = Print.label(metrics, "", 25, UITheme.PAPER, UITheme.HEAD)
	Print.space(metrics)
	_budget = Print.label(metrics, "", 24, UITheme.MINT, UITheme.STRONG)
	rail = RailView.new()
	rail.name = "Rails"
	rail.circuit = circuit
	rail.first_call = intro
	rail.size_flags_vertical = Control.SIZE_EXPAND_FILL
	rail.changed.connect(_edit)
	_col.add_child(rail)
	if not intro:
		var legend := Print.row(_col, 16)
		legend.alignment = BoxContainer.ALIGNMENT_CENTER
		var wave := Control.new()
		wave.custom_minimum_size = Vector2(30, 26)
		wave.draw.connect(_waveform.bind(wave))
		legend.add_child(wave)
		Print.label(legend, "Voice  +2 HP" if story else "Low heat", 21, RailView.PINK, UITheme.STRONG)
		Print.label(legend, "or", 20, UITheme.MUTED)
		Print.label(legend, "+$%d  extra" % Line.quote(GameState, info, circuit).bonus, 21, UITheme.GOLD, UITheme.STRONG)
		if "!" in circuit.cells:
			Print.label(legend, " !  Adds Heat", 21, UITheme.CORAL, UITheme.STRONG)
	_guide = Print.label(_col, "", 23, UITheme.TEXT, UITheme.BODY, true)
	_guide.custom_minimum_size.y = 62
	_guide.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_price = Print.label(_col, "", 21, UITheme.MUTED, UITheme.STRONG, true)
	_price.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_price.visible = not intro
	var row := Print.row(_col)
	_undo = Print.button(row, "Undo", _undo_step, false, 70)
	_undo.name = "Undo"
	var next_label := "Hint" if intro else ("Voice hint" if story else "Quiet hint")
	_hint = Print.button(row, next_label, _suggest.bind("" if intro else "V"))
	_hint.name = "Hint"
	if not intro:
		_fare_hint = Print.button(row, "Fare hint" if story else "Cash hint", _suggest.bind("$"))
		_fare_hint.name = "FareHint"
	var reset := Print.button(row, "Reset", _reset, false, 70)
	reset.name = "Reset"
	for btn in row.get_children():
		btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_send = Print.button(_col, "", _submit, true, 86)
	_send.name = "Send"
	_layout()
	resized.connect(_layout)
	Navigation.push(self, rail)
	_update()
	if intro:
		Audio.radio("call")
	else:
		Audio.sfx("ui_open")


func _waveform(wave: Control) -> void:
	for i in 5:
		var p := Vector2(3.0 + i * 6.0, wave.size.y * 0.5)
		var dy := Vector2.DOWN * float([4, 10, 6, 11, 4][i])
		wave.draw_line(p - dy, p + dy, RailView.PINK, 3.0, true)


func _layout() -> void:
	if _sent or not is_instance_valid(_art):
		return
	var short := size.y <= 1350
	_col.add_theme_constant_override("separation", 9 if short else 14)
	var base := 228.0 if intro or not story else 166.0
	_art.custom_minimum_size.y = minf(335, base + maxf(0, size.y - 1280) * 0.27)


func _radio(parent: Node, words: String) -> void:
	var radio := Print.row(parent, 15)
	Print.image(radio, Print.face("pix"), Vector2(86, 86))
	var copy := Print.column(radio, 0)
	Print.label(copy, "PIX    /    RADIO", 19, UITheme.GOLD, UITheme.HEAD)
	Print.label(copy, words, 23, UITheme.TEXT, UITheme.BODY, true)


func _edit() -> void:
	if not intro and not _sent:
		GameState.line_drafts[info.key] = circuit.taps.duplicate()
	_update()


func _instruction() -> String:
	if circuit.tip != "":
		return circuit.tip
	if circuit.done():
		if intro:
			return "Pix’s radio is connected. Open the line to hear who’s calling."
		if story:
			return "Send once. Keep the voice forever." if circuit.cargo == "V" else "Send once. Take the fare and lose this voice forever."
		return "Send to collect. A completed route always connects."
	if circuit.best_route().is_empty():
		if intro:
			return _first_call_rewind()
		return "Dead end. Undo a link or tap an earlier point."
	if intro:
		if circuit.taps.is_empty():
			return "Help Pix hear who’s calling. From the triangle, tap or drag along the wires to the diamond."
		if not circuit.collected:
			return "Now light the diamond. It powers the relay to the train."
		if circuit.can_enter(circuit.cells.find("E")):
			return "Tap the train to finish the connection."
		return "Relay on. Follow the top wire to the train, one dot at a time."
	if story and info.index == 0 and circuit.cargo == "":
		if circuit.taps.is_empty():
			return "Go up to save the voice or down to sell it. Pass through the diamond and reach the train."
		if circuit.can_enter(circuit.cells.find("V")):
			return "Tap the pink wave to save the voice. You can switch routes until you send."
		if circuit.can_enter(circuit.cells.find("$")):
			return "Tap the gold $ for cash. Sending this route will cost you the voice."
	if circuit.cells[circuit.path[-1]] == "P":
		return "Tunnel crossed. Keep going from the other ring."
	if circuit.cells[circuit.path[-1]] in Circuit.ARROWS:
		return "The arrow sets your next direction."
	if circuit.ready_for_exit():
		return "The train is live. Connect it to finish."
	var extras := ""
	if "P" in circuit.cells:
		extras += " Rings jump in pairs."
	for arrow in Circuit.ARROWS:
		if arrow in circuit.cells:
			extras += " Follow arrows out."
			break
	if circuit.cargo == "":
		return "Pick one cargo. Light every diamond, then reach the train." + extras
	return "Light the remaining diamonds." + extras


func _first_call_rewind() -> String:
	var steps := circuit.rewind_count("")
	return "Dead end. Undo %d link%s to get back on track. Retries are free." % [steps, "" if steps == 1 else "s"]


func _update() -> void:
	var left := circuit.budget - circuit.taps.size()
	_count.text = "DIAMONDS    %d / %d" % [circuit.collected, circuit.switches]
	_budget.text = "%d link%s left" % [left, "" if left == 1 else "s"]
	_guide.text = _instruction()
	_guide.add_theme_color_override("font_color", UITheme.PAPER if circuit.done() else UITheme.TEXT)
	_undo.disabled = circuit.taps.is_empty()
	_hint.disabled = circuit.done() and (intro or circuit.cargo == "V")
	if _fare_hint: _fare_hint.disabled = circuit.done() and circuit.cargo == "$"
	Navigation.horizontal(_undo.get_parent())
	_send.disabled = not circuit.done()
	_send.text = "Send signal" if circuit.done() else "Connect the train"
	if intro:
		_count.text = "RELAY ON" if circuit.collected else "RELAY OFF"
		if circuit.done():
			_count.text = "SIGNAL READY"
		_send.text = "Open the line" if circuit.done() else "Connect to Train Nine"
		rail.accessibility_description = _guide.text
		return
	var q := Line.quote(GameState, info, circuit)
	var cost := "" if story else "1 energy   ·   %d CPU   ·   " % q.cpu
	var danger: bool = GameState.heat + q.heat >= 100
	var fee := "Heat %d → %d" % [GameState.heat, mini(100, GameState.heat + q.heat)]
	_price.text = cost + "$%d   ·   +%d REP   ·   %s" % [q.funds, q.rep, fee]
	_price.add_theme_color_override("font_color", UITheme.CORAL if danger else UITheme.MUTED)
	if circuit.done():
		_send.text = "Send   /   " + ("Save voice" if story and circuit.cargo == "V" else "Collect $%d" % q.funds)
		if danger:
			_send.text += "   /   Start trace!"
			Print.paint(_send, UITheme.CORAL)
		else:
			Print.paint(_send)


func _undo_step() -> void:
	circuit.undo()
	rail.hint = -1
	rail.queue_redraw()
	_edit()


func _reset() -> void:
	circuit.reset()
	rail.hint = -1
	rail.queue_redraw()
	_edit()


func _suggest(want := "") -> void:
	rail.hint = circuit.suggest(want)
	if intro:
		circuit.tip = "Follow the gold ring for the next link." if rail.hint >= 0 else _first_call_rewind()
	else:
		var action := "save the voice" if story else "keep Heat low"
		if want == "$": action = "take the fare" if story else "get full pay"
		if rail.hint >= 0:
			circuit.tip = "Follow the gold ring to %s." % action
		else:
			var steps := circuit.rewind_count(want)
			if steps > 0:
				circuit.tip = "Undo %d link%s to %s." % [steps,"s" if steps != 1 else "",action]
	var source := _fare_hint if want == "$" else _hint
	if source and source.has_focus(true): rail.grab_focus()
	rail.queue_redraw()
	_update()


func _input(event: InputEvent) -> void:
	if _closing or Navigation.page() != self or not event.is_pressed() or event.is_echo():
		return
	if event.is_action_pressed("ui_cancel"):
		_close()
	elif not _sent and (event is InputEventKey or event is InputEventJoypadButton):
		if event is InputEventKey and event.keycode == KEY_BACKSPACE:
			_undo_step()
		elif rail.has_focus() or get_viewport().gui_get_focus_owner() == null:
			var movement := {"ui_up": Vector2i.UP, "ui_down": Vector2i.DOWN, "ui_left": Vector2i.LEFT, "ui_right": Vector2i.RIGHT}
			if event.is_action_pressed("ui_accept"):
				if circuit.done(): _submit()
				elif intro or not circuit.cargo.is_empty(): _suggest(circuit.cargo)
				else:
					_hint.grab_focus()
					circuit.tip = "Choose which route you’d like a hint for."
					_update()
			else:
				for key in movement:
					if not event.is_action_pressed(key): continue
					rail.grab_focus()
					var p := circuit.point(circuit.path[-1]) + Vector2i(movement[key])
					if Rect2i(0, 0, circuit.width, circuit.height).has_point(p):
						rail.visit(p.x + p.y * circuit.width)
					get_viewport().set_input_as_handled()
					return
				return
		else:
			return
	else:
		return
	get_viewport().set_input_as_handled()


func _submit() -> void:
	if not circuit.done() or _sent or _closing:
		return
	_sent = true
	var result := {}
	if not intro:
		# A hot send owns its receipt until the player has read the consequence.
		# Ordinary traces still close an unfinished route immediately.
		add_to_group("line_receipt")
		result = Line.send(GameState, info, circuit.taps)
		if result.has("error"):
			remove_from_group("line_receipt")
			_sent = false
			_guide.text = result.error
			return
	if _closing:
		return
	Audio.stop_radio()
	if not intro:
		Audio.sfx("hack_ok")
	_receipt(result)


func _receipt(result: Dictionary) -> void:
	Print.clear(_col)
	_col.add_theme_constant_override("separation", 20)
	var i: int = 0 if intro else info.index
	var c: Dictionary = Line.CHAPTERS[i]
	var head := Print.row(_col)
	Print.label(head, "TRAIN 09    /    RETURN SIGNAL" if intro else ("NIGHT LINE    /    %02d OF 06" % (i + 1) if story else "DESK    /    SITE CONNECTED"), 23, UITheme.MINT, UITheme.HEAD)
	Print.space(head)
	if intro:
		Listen.new().mount(head,"sister")
	elif story and result.cargo == "V":
		Listen.new().mount(head,Line.TAPES[i])
		Audio.radio(Line.TAPES[i])
	var min_height := 155 if GameState.trace_active else 211
	if story:
		var window := preload("res://scripts/nightline/carriage.gd").new()
		window.custom_minimum_size.y = min_height
		window.size_flags_vertical = Control.SIZE_EXPAND_FILL
		_col.add_child(window)
		window.build(i)
	else:
		Print.picture(_col,Print.scene(5 if intro else i),min_height)
	if intro:
		var source := Print.row(Print.box(_col,UITheme.GLASS,14,UITheme.MINT),16)
		Print.image(source,Print.face("lio"),Vector2(102,102))
		var identity := Print.column(source,0)
		Print.label(identity, "VOICE FOUND    /    TRAIN 09", 22, UITheme.MINT, UITheme.HEAD)
		Print.label(identity, "LIO", 54, UITheme.PAPER, UITheme.DISPLAY)
		_radio(_col, Line.SISTER)
		Audio.radio("sister")
		Print.label(_col, "You got through to Lio. At each of six stops, you can save a passenger’s voice or sell it for cash.", 26, UITheme.TEXT, UITheme.BODY, true)
		Print.label(_col, "Next, answer the relay in the Plaza.", 26, UITheme.GOLD, UITheme.STRONG, true)
	else:
		var kept: bool = result.cargo == "V"
		var title := "VOICE SAVED" if kept else "FARE TAKEN"
		Print.label(_col, title if story else "CONNECTED", 56, UITheme.PAPER, UITheme.DISPLAY)
		var content := Print.row(Print.box(_col,UITheme.GLASS,18,UITheme.MINT if kept else UITheme.GOLD),14)
		if story and kept:
			var token := Print.face("mara" if i == 0 else "lio") if i in [0,5] else Print.keepsake(i)
			var art := Print.image(content,token,Vector2(144,144))
			art.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		var card := Print.column(content,8)
		if story:
			Print.label(card, str(c.who).to_upper() if kept else "RECORDING LOST", 23, UITheme.GOLD, UITheme.HEAD)
			Print.label(card, c.tape if kept else c.cut, 29, UITheme.TEXT, UITheme.BODY, true)
			Print.label(_col, c.lead, 24, UITheme.MUTED, UITheme.BODY, true)
		else:
			Print.label(card, str(info.key).replace("_", " ").capitalize(), 30, UITheme.GOLD, UITheme.STRONG)
			Print.label(card, "You kept a low profile." if kept else "You collected the full payout.", 24)
			if not GameState.botted.has(info.key):
				Print.label(card, "Link this site to your botnet at the desk for 1 CPU.", 23, UITheme.MUTED, UITheme.BODY, true)
		var gain := "+$%d    +%d REP    +%d XP    +%d Heat" % [result.funds, result.rep, result.xp, result.heat_added]
		var extra: Array[String] = []
		if result.bonus_cash > 0: extra.append("+$%d" % result.bonus_cash)
		if result.bonus_xp > 0: extra.append("+%d XP" % result.bonus_xp)
		if not extra.is_empty(): gain += "\nBonus   " + "    ".join(extra)
		if result.refill:
			gain += "\nLevel %d    /    Energy%s refilled" % [GameState.level, " and CPU" if GameState.has_computer else ""]
		if story and kept:
			gain += "\nYou gain 2 permanent HP."
		if result.get("deck", false):
			gain += "\nScript Deck earned. Equip it in Loadout."
		if result.get("drop", false):
			gain += "\nRecovered Stolen Data."
		if result.has("loot"):
			gain += "\nRecovered " + str(result.loot) + "."
		Print.label(_col, gain, 24, UITheme.MINT, UITheme.STRONG, true)
	if (story or intro) and not GameState.trace_active:
		preload("res://scripts/nightline/stubs.gd").new().mount(_col,intro)
	var action := "Choose your operator" if intro else ("Back to the street" if story else "Back to desk")
	if not intro and GameState.trace_active:
		Print.label(_col,"TRACE PAUSED    /    Leave the district when you resume.",24,UITheme.CORAL,UITheme.HEAD,true)
		action = "Start escape    /    %d sec" % ceili(GameState.trace_seconds_left)
	var next := Print.button(_col, action, _close, true, 88)
	next.name = "Continue"
	Navigation.push(self,next)
	if not GameState.reduced_motion:
		_col.modulate.a = 0.2
		create_tween().tween_property(_col, "modulate:a", 1.0, 0.22)


func _on_trace(_reason: String, _seconds: float) -> void:
	if not _sent:
		_close()


func _close() -> void:
	if _closing:
		return
	_closing = true
	if is_in_group("line_receipt"):
		remove_from_group("line_receipt")
	hide()
	Audio.stop_radio()
	if _owns_lock:
		_owns_lock = false
		GameState.unlock_ui()
		if not _sent:
			GameState.save_game()
	closed.emit(_sent)
	queue_free()


func _exit_tree() -> void:
	if not _closing and is_instance_valid(Audio):
		Audio.stop_radio()
	if _owns_lock and is_instance_valid(GameState):
		GameState.unlock_ui()
