extends Control
## Train Nine's relay and desk editor. Compile locally, review the real bill,
## then explicitly send. Only a successful send ever spends or awards anything.
signal closed(delivered: bool)
signal visit(task: Dictionary)
const Patch := preload("res://scripts/nightline/patch_program.gd")
const Console := preload("res://scripts/nightline/patch_console.gd")
const Command := preload("res://scripts/nightline/patch_key.gd")
const Art := preload("res://scripts/ui/signal_art.gd")
const Line := preload("res://scripts/nightline/line.gd")
const Listen := preload("res://scripts/nightline/listen.gd")
const Print := preload("res://scripts/nightline/print.gd")

var patch: Patch
var info := {}
var story := false
var _owns_lock := false
var _sent := false
var _closing := false
var _failed := false
var _col: VBoxContainer
var _scroll: ScrollContainer
var _body: VBoxContainer
var _art: TextureRect
var _band: PanelContainer
var _guide: Label
var _price: Label
var _console: Console
var _modes: Array[Button] = []
var _keys: Array[Command] = []
var _commands: VBoxContainer
var _review: VBoxContainer
var _details: Label
var _outcome: Label
var _tools: HBoxContainer
var _confirm: HBoxContainer
var _send: Button
var _edit: Button
var _run: Button
var _undo: Button
var _hint: Button
var _reset: Button
var _skip: Button
var _person := ""
var _mark := -1
var _hold := Timer.new()
var _held := -1
var _previewing := false
var _note := ""


func open(ticket: Dictionary) -> void:
	info = ticket
	story = info.key in Line.ORDER
	theme = UITheme.theme()
	name = "Transmission"
	z_index = 24
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	Print.background(self)
	GameState.lock_ui()
	_owns_lock = true
	GameState.trace_started.connect(_on_trace)
	var draft: Array = GameState.line_drafts.get(info.key, [])
	patch = Line.resume(info,draft)
	var frame := Print.frame(self,24)
	_col = Print.column(frame,10)
	_scroll = ScrollContainer.new()
	_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_scroll.follow_focus = true
	_scroll.size_flags_vertical = SIZE_EXPAND_FILL
	_col.add_child(_scroll)
	_body = Print.column(_scroll,10)
	_body.size_flags_vertical = SIZE_EXPAND_FILL
	_header()
	var pick := Print.row(_body,10)
	var bonus: int = Line.quote(GameState,info,patch).bonus
	var keep := "Save %s   +2 HP" % _person if story else "Low Heat"
	var sell := ("Sell voice" if story else "Full pay") + "   +$%d" % bonus
	for title: String in [keep,sell]:
		var quiet := _modes.is_empty()
		var b := Print.button(pick,title,_choose.bind("V" if quiet else "$"),false,80)
		b.name = "Keep" if quiet else "Sell"
		b.size_flags_horizontal = SIZE_EXPAND_FILL
		b.add_theme_font_size_override("font_size",24)
		_modes.append(b)
	Navigation.horizontal(pick)
	_console = Console.new()
	_body.add_child(_console)
	_console.build(patch)
	_commands = Print.column(_body,8)
	var rule := Print.label(_commands,patch.instruction(),24,UITheme.TEXT,UITheme.BODY,true)
	rule.name = "Rule"
	_hold.one_shot = true
	_hold.wait_time = .24
	_hold.timeout.connect(_peek)
	add_child(_hold)
	var row: HBoxContainer
	for i in patch.commands.size():
		if i % 2 == 0: row = Print.row(_commands,10)
		var key := Command.new()
		key.build(patch,i,_stage)
		key.button_down.connect(_begin_hold.bind(i))
		key.button_up.connect(_end_hold.bind(i))
		key.mouse_exited.connect(_end_hold.bind(i))
		row.add_child(key)
		_keys.append(key)
		if i%2==1: Navigation.horizontal(row)
	_review = Print.column(_body,10)
	_review.size_flags_vertical = SIZE_EXPAND_FILL
	_review.alignment = BoxContainer.ALIGNMENT_CENTER
	var card := Print.column(Print.box(_review,UITheme.GLASS,18,UITheme.MINT),6)
	Print.label(card,"PATCH VERIFIED",24,UITheme.MINT,UITheme.mono_font())
	_outcome = Print.label(card,"",40,UITheme.PAPER,UITheme.DISPLAY,true)
	_details = Print.label(card,"",26,UITheme.TEXT,UITheme.BODY,true)
	_footer()
	_layout()
	_col.resized.connect(_layout)
	var initial := ""
	if not draft.is_empty() and not patch.steps.is_empty() and not draft[0] is String:
		initial = "Earlier progress recovered. Check the stack before sending."
	_update(initial)
	Navigation.push(self,_edit if patch.passed else _keys[0])
	Audio.sfx("ui_open")


func _header() -> void:
	var index: int = info.index
	var nav := Print.row(_body)
	var district := str(GameData.DISTRICTS[Line.ORDER[index]].name).to_upper()
	var label := "NIGHT LINE    /    %02d   %s" % [index + 1,district] if story else "SIGNAL DESK    /    %s" % district
	Art.badge(nav,"train" if story else "terminal",40,UITheme.MINT)
	Print.label(nav,label,27,UITheme.MINT,UITheme.HEAD,true)
	_skip = Print.button(nav,"Leave",_close)
	_skip.custom_minimum_size.x = 112
	_skip.name = "Leave"
	_art = Print.image(_body,Print.scene(index))
	_art.size_flags_vertical = SIZE_EXPAND_FILL
	_art.name = "Platform"
	_art.clip_contents = true
	Art.brackets(_art, UITheme.GOLD, 7.)
	var title: String = Line.CHAPTERS[index].name if story else str(info.key).replace("_", " ")
	_band = Print.box(_art, Color(UITheme.INK,.9),8,UITheme.GOLD)
	_band.set_anchors_preset(Control.PRESET_BOTTOM_LEFT)
	_band.grow_vertical = Control.GROW_DIRECTION_BEGIN
	_band.offset_left = 12
	_band.offset_bottom = -12
	_band.offset_top = -12
	Print.label(_band,"  "+title.to_upper()+"  ",38,UITheme.PAPER,UITheme.DISPLAY)
	if story:
		_person = str(Line.CHAPTERS[index].who).get_slice(" ",0)
		var radio := Print.row(_body,15)
		var face := Print.image(radio,Print.face("pix"),Vector2(86,86))
		face.size_flags_vertical = SIZE_SHRINK_CENTER
		Art.brackets(face,UITheme.MAGENTA,3.)
		var copy := Print.column(radio,0)
		Print.label(copy,"PIX    /    RADIO",20,UITheme.MAGENTA,UITheme.HEAD)
		Print.label(copy,Line.CHAPTERS[index].call,24,UITheme.TEXT,UITheme.BODY,true)
	else:
		Print.label(_body,patch.file.job,24,UITheme.TEXT,UITheme.BODY,true)


func _footer() -> void:
	_guide = Print.label(_col,"",23,UITheme.TEXT,UITheme.BODY,true)
	_guide.custom_minimum_size.y = 62
	_guide.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_price = Print.label(_col,"",23,UITheme.MUTED,UITheme.STRONG,true)
	_price.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_tools = Print.row(_col)
	_undo = Print.button(_tools,"Undo",_undo_step)
	_undo.name = "Undo"
	_reset = Print.button(_tools,"Reset",_start_over)
	_reset.name = "Reset"
	_hint = Print.button(_tools,"Hint",_suggest)
	_hint.name = "Hint"
	for b in [_undo,_reset,_hint]: b.size_flags_horizontal = SIZE_EXPAND_FILL
	_run = Print.button(_tools,"Run patch",_test,true,86)
	_run.name = "RunPatch"
	_run.size_flags_horizontal = SIZE_EXPAND_FILL
	_run.size_flags_stretch_ratio = 1.8
	_confirm = Print.row(_col)
	# Keep the harmless Edit button where Run was, even during a double tap.
	_send = Print.button(_confirm,"",_submit,true,86)
	_send.name = "Send"
	_send.size_flags_horizontal = SIZE_EXPAND_FILL
	_edit = Print.button(_confirm,"Edit",_revise,false,86)
	_edit.name = "Edit"
	_edit.custom_minimum_size.x = 255
	_edit.size_flags_horizontal = SIZE_EXPAND_FILL
	_edit.size_flags_stretch_ratio = .74
	Navigation.horizontal(_confirm)


func _layout() -> void:
	if _sent or not is_instance_valid(_art): return
	# A compact screen with both a sensor and home bar can lose nearly
	# 200 logical pixels. Take that from the panorama before reducing keys.
	var tight := _col.size.y < 1160
	var tall := _col.size.y >= 1350
	_col.add_theme_constant_override("separation",6 if tight else 10)
	_body.add_theme_constant_override("separation",5 if tight else (14 if tall else 8))
	_commands.add_theme_constant_override("separation",5 if tight else 8)
	_art.custom_minimum_size.y = 73 if tight else (145 if tall else 100)
	_band.offset_bottom = -4 if tight else -12
	_band.offset_top = _band.offset_bottom - _band.get_combined_minimum_size().y
	for key in _keys: key.custom_minimum_size.y = 78 if tight else 86


func _store() -> void:
	if _sent or _closing: return
	if patch.steps.is_empty() and patch.cargo == "V":
		GameState.line_drafts.erase(info.key)
		GameState.legacy_desk_drafts.erase(info.key)
	else:
		GameState.line_drafts[info.key] = patch.record()


func _choose(mode: String) -> void:
	if _sent or _closing or patch.cargo == mode: return
	patch.choose(mode)
	_changed()


func _begin_hold(i: int) -> void:
	if _closing or _sent or patch.passed: return
	_held = i
	_hold.start()


func _peek() -> void:
	if _held<0 or _closing or _sent or patch.passed or not _keys[_held].is_pressed(): return
	# Simulate either an append or a rewind on a private copy. No save,
	# charge, sound or mutation while inspecting a command.
	var projected := Line.program(info)
	if not projected.restore(patch.record()) or not projected.stage(_held): return
	_previewing = true
	_readout(projected,true)
	var verb := "rewind" if _held in patch.steps else "queue"
	_guide.text = "Release to %s %s. Slide off to cancel." % [verb,Patch.KEYS[_held]]
	_guide.add_theme_color_override("font_color",UITheme.GOLD)


func _end_hold(i: int) -> void:
	if i!=_held or _closing or _sent: return
	_hold.stop()
	_held = -1
	if _previewing: _update(_note)


func _stage(i: int) -> void:
	if _sent or _closing or patch.passed: return
	if not patch.stage(i):
		if patch.matches(): _update("All slots match. Run the patch to verify it.")
		else: _reject("Stack full. Run the patch or undo a command.")
		return
	_changed()
	Audio.sfx("link")


func _changed() -> void:
	_mark = -1
	_failed = false
	_store()
	_update()


func _diagnosis() -> String:
	if not story and patch.steps.size()==patch.limit+1 and GameState.tide.get("partner","")!="rook":
		if preload("res://scripts/nightline/tide/story.gd").recruited(GameState.tide,"rook"):
			return "One slot short. Undo a command or call Rook in Quests → The B-side → Crew."
	return patch.diagnosis()


func _instruction(q: Dictionary) -> String:
	if patch.passed:
		if patch.alarms:
			return "%s adds %d Heat to the total below. You can still edit the patch." % [Patch.KEYS[patch.hot],q.penalty]
		return "Check the payout. Sending is permanent." if story else "Send to collect. Editing and testing are free."
	if patch.steps.size() > patch.limit: return _diagnosis()
	if patch.matches(): return "All slots match. Run the patch to verify it for free."
	if patch.steps.size() == patch.limit:
		return "Stack full. Run to check the file, or tap a used command to rewind."
	if story and patch.cargo == "$":
		var alert := "  ! adds %d Heat." % q.penalty if patch.hot>=0 else ""
		return "Selling erases %s’s voice forever. Nothing changes until you send." % _person + alert
	if patch.hot >= 0:
		return "Command %s adds %d Heat if sent. Hold a command to preview it." % [Patch.KEYS[patch.hot],q.penalty]
	if story and info.index == 0:
		return "Build MARA or pick Sell voice. Hold a key to preview it. Only confirmation is final."
	return "Use each command once. Hold a key to preview it. Testing is free."


func _readout(shown: Patch, preview: bool) -> Dictionary:
	var q := Line.quote(GameState,info,shown)
	var danger: bool = GameState.heat + q.heat >= 100
	var cost := "" if story else "−1 energy   ·   −%d CPU   ·   " % q.cpu
	var fee := "Heat %d → %d" % [GameState.heat, mini(100, GameState.heat + q.heat)]
	_price.text = cost + "+$%d   ·   +%d REP   ·   %s" % [q.funds,q.rep,fee]
	_price.add_theme_color_override("font_color",UITheme.CORAL if danger else UITheme.MUTED)
	_console.refresh(shown,_failed and not preview,GameState.reduced_motion or preview or _previewing,preview)
	return q


func _update(note := "") -> void:
	_hold.stop()
	_held = -1
	_note = note
	var q := _readout(patch,false)
	_previewing = false
	var keep := patch.cargo == "V"
	var danger: bool = GameState.heat + q.heat >= 100
	_guide.text = note if note != "" else _instruction(q)
	_guide.add_theme_color_override("font_color",UITheme.CORAL if _failed else (UITheme.GOLD if note != "" else UITheme.TEXT))
	for i in 2:
		var selected := (i==0)==keep
		var b := _modes[i]
		var accent := UITheme.MINT if i==0 else UITheme.GOLD
		Print.select(b, selected, accent)
		b.text = ("•  " if selected else "") + b.text.trim_prefix("•  ")
		b.accessibility_name = b.text + (". Selected target" if selected else ". Change target")
	_commands.visible = not patch.passed
	_review.visible = patch.passed
	_tools.visible = not patch.passed
	_confirm.visible = patch.passed
	if patch.passed:
		if story:
			_outcome.text = ("KEEP %s’S VOICE" if keep else "SELL %s’S VOICE") % _person.to_upper()
			_details.text = "Save the recording and gain 2 permanent HP." if keep else "You get the fare. This recording will be lost forever."
		else:
			_outcome.text = "LOW HEAT" if keep else "FULL PAY"
			_details.text = "This patch connects the site for today. It costs %d CPU and 1 energy." % q.cpu
		if danger: _details.text += " Sending starts a trace."
		_send.text = ("Save voice" if story and keep else ("Sell voice" if story else "Collect")) + "   /   +$%d" % q.funds
		Print.paint(_send,UITheme.CORAL if danger else UITheme.GOLD)
		return
	for k in _keys: k.refresh(patch,_mark)
	_undo.disabled = patch.steps.is_empty()
	_reset.disabled = _undo.disabled
	_run.disabled = _undo.disabled
	Navigation.horizontal(_tools)
	var under := _undo if not _undo.disabled else _hint
	for i in _keys.size():
		var key := _keys[i]
		key.focus_neighbor_top = key.get_path_to(_modes[i] if i<2 else _keys[i-2])
		var bottom := under if i%2==0 else (_hint if _run.disabled else _run)
		key.focus_neighbor_bottom = key.get_path_to(bottom if i>=_keys.size()-2 else _keys[i+2])


func _undo_step() -> void:
	if _sent or _closing or patch.passed: return
	var focus := _undo.has_focus()
	patch.undo()
	_changed()
	if focus and _undo.disabled: _keys[0].grab_focus()


func _start_over() -> void:
	if _sent or _closing or patch.passed: return
	patch.reset()
	_changed()
	_keys[0].grab_focus()


func _suggest() -> void:
	if _sent or _closing or patch.passed: return
	var option := patch.hint()
	_failed = false
	_mark = -1
	if option.undo > 0:
		_update("Undo %d command%s to get back on track." % [option.undo,"" if option.undo==1 else "s"])
		_undo.grab_focus()
	elif option.key >= 0:
		_mark = option.key
		_update("Try %s next. %s" % [Patch.KEYS[_mark],patch.command(_mark)])
		_keys[_mark].grab_focus()
	else:
		_update("All slots match. Run the patch.")
		_run.grab_focus()


func _reject(reason: String) -> void:
	_mark = -1
	_failed = true
	_update(reason)
	Audio.sfx("hack_fail")


func _test() -> void:
	if _sent or _closing or patch.passed or patch.steps.is_empty(): return
	if not patch.run():
		_reject(_diagnosis())
		return
	_changed()
	_edit.grab_focus()
	Audio.sfx("collar")


func _revise() -> void:
	if _sent or _closing or not patch.passed: return
	patch.passed = false
	_changed()
	_keys[patch.steps.back()].grab_focus()


func _input(event: InputEvent) -> void:
	if _closing or Navigation.page() != self or not event.is_pressed() or event.is_echo(): return
	if event.is_action_pressed("ui_cancel"):
		if not _sent and patch.passed: _revise()
		else: _close()
	elif not _sent and event is InputEventKey and event.keycode == KEY_BACKSPACE:
		if patch.passed: _revise()
		else: _undo_step()
	else:
		return
	get_viewport().set_input_as_handled()


func _submit() -> void:
	if not patch.passed or _sent or _closing:
		return
	_sent = true
	# A hot send owns its receipt until the player has read the consequence.
	# Ordinary traces still close an unfinished program immediately.
	add_to_group("line_receipt")
	var result := Line.send(GameState,info,patch.record())
	if result.has("error"):
		remove_from_group("line_receipt")
		_sent = false
		_reject(result.error)
		return
	if _closing:
		return
	Audio.stop_radio()
	Audio.sfx("hack_ok")
	_receipt(result)


const Witness := preload("res://scripts/nightline/bus/witnesses.gd")


func _receipt(result: Dictionary) -> void:
	Print.clear(_col)
	var friend := Witness.present(GameState) if story else ""
	_col.add_theme_constant_override("separation", 11 if friend!="" else 20)
	var i: int = info.index
	var c: Dictionary = Line.CHAPTERS[i]
	var head := Print.row(_col)
	Art.badge(head, "radio" if story else "terminal",39,UITheme.MINT)
	Print.label(head, "NIGHT LINE    /    %02d OF 06" % (i + 1) if story else "DESK    /    SITE CONNECTED", 23, UITheme.MINT, UITheme.HEAD)
	Art.rail(head, false, UITheme.MAGENTA)
	if story and result.cargo == "V":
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
		Print.picture(_col,Print.scene(i),min_height)
	var kept: bool = result.cargo == "V"
	var title := "VOICE SAVED" if kept else "FARE TAKEN"
	Print.label(_col, title if story else "CONNECTED", 56, UITheme.PAPER, UITheme.DISPLAY)
	var content := Print.row(Print.box(_col,UITheme.GLASS,18,UITheme.MINT if kept else UITheme.GOLD),14)
	if story and kept:
		var token := Print.face("mara" if i == 0 else "lio") if i in [0,5] else Print.keepsake(i)
		var art := Print.image(content,token,Vector2(144,144))
		Art.brackets(art)
		art.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	var card := Print.column(content,8)
	if story:
		Print.label(card, str(c.who).to_upper() if kept else "RECORDING LOST", 23, UITheme.GOLD, UITheme.HEAD)
		Print.label(card, c.tape if kept else c.cut, 29, UITheme.TEXT, UITheme.BODY, true)
		if friend!="":
			var reply := Print.row(_col,13)
			reply.name = "CrewReaction"
			Print.image(reply,Print.face(friend),Vector2(74,74)).size_flags_vertical = Control.SIZE_SHRINK_CENTER
			var quote := friend.capitalize()+"   “"+Witness.words(friend,i,kept)+"”"
			Print.label(reply,quote,24,UITheme.GOLD,UITheme.STRONG,true)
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
	if story and not GameState.trace_active:
		preload("res://scripts/nightline/stubs.gd").new().mount(_col)
		var book := preload("res://scripts/nightline/shore/addresses.gd")
		var district: String = Line.ORDER[i]
		var place := book.venue(district)
		Print.label(_col,"Quests   /   Return Mail     ·     "+book.host(district).capitalize()+" at the "+place.to_lower(),23,UITheme.GOLD,UITheme.STRONG,true)
	var action := "Back to the street" if story else "Back to desk"
	if GameState.trace_active:
		Print.label(_col,"TRACE PAUSED    /    Leave the district when you resume.",24,UITheme.CORAL,UITheme.HEAD,true)
		action = "Start escape    /    %d sec" % ceili(GameState.trace_seconds_left)
	var row := Print.row(_col)
	var next := Print.button(row, action, _close, true, 88)
	next.size_flags_horizontal = SIZE_EXPAND_FILL
	next.name = "Continue"
	if story and not GameState.trace_active and not (GameState.game_beaten and i==5 and not GameState.line_ending_seen):
		var letter := preload("res://scripts/nightline/shore/mail.gd")
		var zone: String = Line.ORDER[i]
		var task := letter.objective(GameState,zone,zone)
		if not task.is_empty():
			var meet := Print.button(row,task.title,_meet.bind(task),false,88)
			meet.name = "MeetKeeper"
			meet.custom_minimum_size.x = 197
			Navigation.horizontal(row)
	Navigation.push(self,next)
	if not GameState.reduced_motion:
		_col.modulate.a = 0.2
		create_tween().tween_property(_col, "modulate:a", 1.0, 0.22)


func _meet(task: Dictionary) -> void:
	if _closing or not _sent or GameState.trace_active: return
	_close()
	visit.emit(task)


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
