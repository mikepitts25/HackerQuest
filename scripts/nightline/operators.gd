extends Control
## Every save has its own operator, city, passenger list and preferences.
## A reservation doesn't write. Starting the prologue still leaves a way back.
signal continuing(slot: int)
signal starting(slot: int, replace_existing: bool)
const Print := preload("res://scripts/nightline/print.gd")
const Art := preload("res://scripts/ui/signal_art.gd")
const Operator := preload("res://scripts/nightline/operator.gd")
const Appearance := preload("res://scripts/nightline/appearance.gd")
const Model := preload("res://assets/iso/characters/char_player.tscn")
var _confirm: Control
var _entries: Array
var _active := true


func open(roster: Array, latest: int) -> void:
	name = "Operators"
	_entries = roster
	theme = UITheme.theme()
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	Print.background(self)
	var stack := Print.column(Print.frame(self,26,720),18)
	var head := Print.row(stack)
	Art.badge(head,"operator",48,UITheme.MAGENTA)
	Print.label(head, "OPERATORS", 55, UITheme.PAPER, UITheme.DISPLAY)
	Print.space(head)
	var back := Print.button(head,"Back",_close)
	back.name = "BackToTitle"
	Print.label(stack,"Each operator has a separate story on this device.",26,UITheme.MUTED,UITheme.BODY,true)
	var scroll := ScrollContainer.new()
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll.scroll_deadzone = 14
	scroll.follow_focus = true
	scroll.size_flags_vertical = SIZE_EXPAND_FILL
	stack.add_child(scroll)
	var list := Print.column(scroll,17)
	var first: Button
	for entry: Dictionary in roster:
		var action := _card(list,entry,entry.slot==latest)
		if action and (not first or entry.slot==latest): first=action
	Navigation.push(self,first if first else back)


func _card(parent: Control, entry: Dictionary, recent: bool) -> Button:
	var n: int = entry.slot + 1
	var accent := UITheme.CORAL if not entry.valid else (UITheme.GOLD if recent else UITheme.MINT)
	var paper := Print.box(parent,UITheme.GLASS,18,UITheme.LINE if entry.empty else accent)
	var card := Print.column(paper,13)
	if entry.empty:
		var strip := Print.row(card)
		Print.label(strip,"0%d    /    OPEN SLOT" % n,25,UITheme.MUTED,UITheme.HEAD)
		Print.space(strip)
		var fresh := Print.button(strip,"New operator",_start.bind(entry.slot,false))
		fresh.name = "NewSlot%d" % n
		fresh.accessibility_name = "New operator in slot %d" % n
		fresh.custom_minimum_size.x = 218
		return fresh
	var caption := Print.row(card)
	Print.label(caption,"0%d   /   %s" % [n,"LAST PLAYED" if recent else ("OPERATOR" if entry.valid else "UNREADABLE")],23,accent,UITheme.HEAD)
	if entry.valid:
		Print.space(caption)
		Print.label(caption,"DAY %d     /     LEVEL %d" % [entry.day,entry.level],22,UITheme.MUTED,UITheme.HEAD)
		var identity := Print.row(card,18)
		Art.brackets(portrait(identity,entry),accent,2.)
		var text := Print.column(identity,3)
		Print.label(text,Appearance.identity(entry.handle.left(16),entry.appearance),34,UITheme.PAPER,UITheme.STRONG,true)
		var role := str(entry.background).capitalize() if entry.background!="none" else "Operator"
		var area: String = GameData.DISTRICTS.get(entry.last_district,{}).get("name","Home")
		Print.label(text,"%s    /    %s    /    $%d" % [role,area,entry.cash],23,UITheme.TEXT,UITheme.BODY,true)
		var progress := "Line complete" if entry.ending else "%d / 6 stops" % entry.stops
		Print.label(text,"%s    /    %d %s" % [progress,entry.voices,"voice" if entry.voices==1 else "voices"],24,UITheme.MINT,UITheme.STRONG,true)
	else:
		Print.label(card,"This save couldn’t be read. Use another slot to keep this file intact.",25,UITheme.PAPER,UITheme.BODY,true)
	var actions := Print.row(card)
	var resume: Button
	if entry.valid:
		resume = Print.button(actions,"Continue",_continue_slot.bind(entry.slot),true)
		if not recent: Print.paint(resume,UITheme.MINT)
		resume.name = "ResumeSlot%d" % n
		resume.accessibility_name = "Continue as %s in slot %d" % [entry.handle,n]
		resume.size_flags_horizontal = SIZE_EXPAND_FILL
	var replace := Print.button(actions,"Replace…",_ask.bind(entry.slot))
	replace.name = "ReplaceSlot%d" % n
	replace.accessibility_name = "Replace operator in slot %d" % n
	replace.custom_minimum_size.x = 172
	Navigation.horizontal(actions)
	return resume


static func portrait(parent: Control, entry: Dictionary) -> TextureRect:
	var photo := TextureRect.new()
	photo.custom_minimum_size = Vector2(114,120)
	photo.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	photo.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	photo.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(photo)
	var view := SubViewport.new()
	view.size = Vector2i(228,240)
	view.gui_disable_input = true
	view.transparent_bg = true
	view.own_world_3d = true
	photo.add_child(view)
	var camera := Operator.light_booth(view,true)
	if entry.appearance.hair == "buns": camera.size = 1.36
	var avatar: Node3D = Model.instantiate()
	avatar.get_node("AnimationPlayer").autoplay = ""
	view.add_child(avatar)
	avatar.rotation.y = .34
	Operator.dress(avatar,entry.skin,entry.outfit,entry.hat,entry.appearance)
	photo.texture = view.get_texture()
	view.render_target_update_mode = SubViewport.UPDATE_ONCE
	return photo


func _ask(slot: int) -> void:
	if not _active or _confirm: return
	var entry: Dictionary = _entries[slot]
	_confirm = Control.new()
	_confirm.name = "Replacement"
	add_child(_confirm)
	_confirm.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	Print.background(_confirm,Color(UITheme.INK,.93))
	var body := Print.column(Print.frame(_confirm,34,648))
	Print.space(body,true)
	var paper := Print.column(Print.box(body,UITheme.GLASS,24,UITheme.CORAL),17)
	Print.label(paper,"REPLACE SLOT %d?" % (slot+1),47,UITheme.PAPER,UITheme.DISPLAY)
	var name_text: String = "the unreadable save"
	if entry.valid: name_text = "the story of %s (day %d)" % [str(entry.handle).left(16),entry.day]
	Print.label(paper,"Choosing “Go home” with a new operator will permanently replace %s." % name_text,28,UITheme.TEXT,UITheme.BODY,true)
	var safe := Print.button(paper,"Keep save",_cancel,true)
	Print.button(paper,"Start over",_start.bind(slot,true))
	Print.space(body,true)
	Navigation.push(_confirm,safe)


func _cancel() -> void:
	if not _confirm: return
	_confirm.hide()
	_confirm.queue_free()
	_confirm = null


func _continue_slot(slot: int) -> void:
	if not _active or _confirm: return
	_close()
	continuing.emit(slot)


func _start(slot: int, replacing: bool) -> void:
	if not _active or replacing!=is_instance_valid(_confirm): return
	_close()
	starting.emit(slot,replacing)


func _input(event: InputEvent) -> void:
	if not _active or not event.is_action_pressed("ui_cancel"): return
	get_viewport().set_input_as_handled()
	if _confirm: _cancel()
	else: _close()


func _close() -> void:
	if not _active: return
	_active = false
	hide()
	queue_free()
