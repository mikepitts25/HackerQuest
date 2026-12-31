extends Control
## Mobile-first HUD. Top: operator card, resources and current objective.
## Bottom: four primary destinations and contextual controls.

const Art := preload("res://scripts/ui/signal_art.gd")
const DOCK_HEIGHT := 108
const CHANNELS := {
	"map":UITheme.MINT, "quests":UITheme.GOLD, "bag":UITheme.MAGENTA, "more":UITheme.VIOLET,
	"skills":UITheme.GOLD, "operator":UITheme.MAGENTA, "settings":UITheme.VIOLET,
	"phone":UITheme.MAGENTA, "work":UITheme.GOLD, "gear":UITheme.MINT,
}
const PlatformShop := preload("res://scripts/nightline/platform_shop.gd")
const Salvage := preload("res://scripts/nightline/rail_salvage.gd")
const Journey := preload("res://scripts/nightline/journey.gd")
const Product := preload("res://scripts/nightline/product.gd")
const Print := preload("res://scripts/nightline/print.gd")
const Line := preload("res://scripts/nightline/line.gd")
const Appearance := preload("res://scripts/nightline/appearance.gd")
var _guide: Button
var _task := {}
var _subline: Label
var _world: Node
var _following := false
var work_ui: RefCounted

var _reward_panel: PanelContainer
var _reward_title: Label
var _reward_detail: Label
var _reward_tween: Tween
const FEED_FADE := 3.7
const FEED_DURATION := 4.5
var _feed_age := 0.0
var _more_modal := {}
var _operator_summary: Label
var _operator_photo: Control
var _operator_handle: Label
var _edit_look: Button

var _cash_label: Label
var _status_label: Label
var _meta_label: Label   # DAY · LVL · REP · BOT, one quiet line
var _quest_label: Label
var _skills_btn: Button
var _wifi_btn: Button
var _xp_bar: ProgressBar  # thin ambient strip, no text
var _bars := {}  # key -> {"bar": ProgressBar, "label": Label}
var _chat_feed: PanelContainer
var _chat_rows: VBoxContainer

var _interact_btn: Button
var _interact_label: Label

var _dialog_panel: PanelContainer
var _dialog_label: Label
var _speaker: Label
var _speaker_image: TextureRect
var _accept_label := ""
var _decline_label := ""
var _dialog_ok_btn: Button
var _dialog_cancel_btn: Button
var _dialog_queue: Array = []
var _dialog_confirm_action := Callable()
var _type_tween: Tween
var _heat_tween: Tween
var _trace_banner: PanelContainer
var _trace_label: Label

var _jobs_modal := {}
var _skills_modal := {}
var _bag_modal := {}
var _wifi_modal := {}
var _apt_modal := {}
var _furnish_modal := {}
var _settings_modal := {}
var _contracts_modal := {}
var _map_modal := {}
var _phone_modal := {}
var _favors_modal := {}
var _goods_modal := {}
var _quests_modal := {}
var _loadout_modal := {}
var _pets_modal := {}
var _city_map: Control
var _modals: Array = []  # every modal, for one-at-a-time enforcement


func _ready() -> void:
	theme = UITheme.theme()
	_world = get_parent().get_parent()
	_build_stats_bar()
	_build_chat_feed()
	_build_trace_banner()
	_build_controls()
	_build_reward_banner()
	_build_dialog()
	_jobs_modal = _make_modal("JOB BOARD")
	_skills_modal = _make_modal("SKILLS", "skills")
	_bag_modal = _make_modal("BACKPACK", "bag")
	_wifi_modal = _make_modal("WIFI SNIFFER", "wifi")
	_apt_modal = _make_modal("Platform repairs", "train")
	_furnish_modal = _make_modal("Furnish Platform 4B", "train")
	_settings_modal = _make_modal("SETTINGS", "settings")
	_contracts_modal = _make_modal("CONTRACTS")
	_favors_modal = _make_modal("COMMUNITY BOARD")
	_goods_modal = _make_modal("GOODS EXCHANGE")
	_quests_modal = _make_modal("JOURNAL", "quests")
	_loadout_modal = _make_modal("LOADOUT", "gear")
	_pets_modal = _make_modal("PET SHOP", "star")
	_phone_modal = _make_modal("BURNER PHONE", "phone")
	_map_modal = _make_modal("NIGHT LINE", "map")
	_map_modal.root.add_to_group("route_preview")
	_more_modal = _make_modal("Your operator", "operator")
	_build_more_menu()
	_city_map = preload("res://scripts/ui/city_map.gd").new()
	_city_map.size_flags_horizontal = SIZE_EXPAND_FILL
	_city_map.travel_requested.connect(_on_map_travel)
	_city_map.local_requested.connect(_open_neighborhood)
	_map_modal.rows.add_child(_city_map)
	_modals = [_jobs_modal, _skills_modal, _bag_modal, _wifi_modal, _apt_modal, _furnish_modal, _settings_modal, _contracts_modal, _favors_modal, _goods_modal, _quests_modal, _loadout_modal, _pets_modal, _phone_modal, _map_modal, _more_modal]
	work_ui = preload("res://scripts/ui/work_ui.gd").new()
	work_ui.setup(self)
	GameState.stats_changed.connect(_refresh_stats)
	GameState.cosmetics_changed.connect(_refresh_identity)
	GameState.cosmetics_changed.connect(_invalidate_photo)
	GameState.stats_changed.connect(_refresh_quest)  # active gigs surface here too
	GameState.toast.connect(add_feed_message)
	GameState.toast.connect(_on_reward_message)
	Audio.track_changed.connect(_record_change)
	GameState.prompt_changed.connect(_on_prompt_changed)
	GameState.quest_changed.connect(_refresh_quest)
	_refresh_stats()
	_refresh_quest()
	get_node("StatusCard").resized.connect(_layout_safe_hud)
	resized.connect(_layout_safe_hud)
	_layout_safe_hud.call_deferred()
	Navigation.push(self, _guide, true)


func _unhandled_input(event: InputEvent) -> void:
	if not event.is_action_pressed("ui_cancel"): return
	var owner_page := Navigation.page()
	if owner_page == _dialog_panel:
		_on_dialog_cancel()
	elif owner_page == self and not GameState.is_ui_locked():
		_open_modal(_more_modal)
	else:
		for modal in _modals:
			if modal.root == owner_page:
				_close_modal(modal)
				get_viewport().set_input_as_handled()
				return
		return
	get_viewport().set_input_as_handled()


# --- Stats bar ---------------------------------------------------------------

func _build_stats_bar() -> void:
	var panel := PanelContainer.new()
	panel.name = "StatusCard"
	panel.add_theme_stylebox_override("panel",UITheme.panel(Color(UITheme.INK,.95),12,UITheme.MINT,true))
	add_child(panel)
	panel.anchor_right = 1.0
	panel.offset_left = 18
	panel.offset_right = -18
	panel.offset_top = 18
	var vbox := Print.column(panel, 7)
	var header := Print.row(vbox,12)
	Art.badge(header,"pin",34,UITheme.MINT)
	_status_label = Print.label(header, "", 36, UITheme.PAPER, UITheme.DISPLAY)
	_status_label.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	_status_label.size_flags_horizontal = SIZE_EXPAND_FILL
	_meta_label = Print.label(header,"",22,UITheme.MUTED,UITheme.HEAD)
	_cash_label = Print.label(header,"",34,UITheme.MINT,UITheme.HEAD)
	_xp_bar = ProgressBar.new()
	_xp_bar.show_percentage = false
	_xp_bar.custom_minimum_size.y = 3
	_xp_bar.accessibility_name = "Experience"
	var xbg := StyleBoxFlat.new()
	xbg.bg_color = UITheme.LINE
	var xfg := xbg.duplicate()
	xfg.bg_color = UITheme.VIOLET
	_xp_bar.add_theme_stylebox_override("background", xbg)
	_xp_bar.add_theme_stylebox_override("fill", xfg)
	vbox.add_child(_xp_bar)
	var vitals := Print.row(vbox, 16)
	vitals.add_child(_make_bar("energy", UITheme.GOLD))
	vitals.add_child(_make_bar("cpu", UITheme.MINT))
	vitals.add_child(_make_bar("heat", UITheme.MAGENTA))
	var strip := Print.box(vbox,UITheme.GLASS,8,UITheme.GOLD)
	var line := Print.row(strip,12)
	Art.badge(line,"target",40,UITheme.GOLD)
	var objective := Print.column(line,0)
	objective.alignment = BoxContainer.ALIGNMENT_CENTER
	_quest_label = Print.label(objective,"",27,UITheme.PAPER,UITheme.STRONG,true)
	_quest_label.max_lines_visible = 2
	_quest_label.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	_subline = Print.label(objective,"",22,UITheme.MUTED,UITheme.BODY,true)
	_subline.max_lines_visible = 2
	_subline.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	_guide = Print.button(line,"Go",_on_guide,true,78)
	_guide.name = "FollowRoute"
	_guide.custom_minimum_size.x = 128
	_guide.add_theme_font_size_override("font_size",25)
	_build_navigation_dock()


func _build_navigation_dock() -> void:
	var dock := PanelContainer.new()
	dock.name = "NavigationDock"
	dock.add_theme_stylebox_override("panel",UITheme.panel(Color(UITheme.INK,.96),8,UITheme.MAGENTA,true))
	add_child(dock)
	dock.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
	dock.offset_left = 18
	dock.offset_right = -18
	dock.offset_top = -DOCK_HEIGHT - 18
	dock.offset_bottom = -18
	var row := Print.row(dock, 6)
	_nav_button(row, "MapButton", "Map", "map", _open_map, true)
	_nav_button(row, "QuestsButton", "Quests", "quests", show_quests, true)
	_nav_button(row, "BagButton", "Bag", "bag", _open_bag, true)
	_nav_button(row, "MoreButton", "More", "more", func() -> void: _open_modal(_more_modal), true)
	Navigation.horizontal(row)


func _nav_button(parent: Control, node_name: String, label: String, icon: String, action: Callable, dock := false) -> Button:
	var button := Print.button(parent, label, action)
	button.name = node_name
	button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var tint: Color = CHANNELS.get(icon, UITheme.MINT)
	if dock:
		Art.button(button,icon,41,tint,3)
		button.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
		button.vertical_icon_alignment = VERTICAL_ALIGNMENT_TOP
		button.add_theme_font_size_override("font_size",23)
		var rest := StyleBoxEmpty.new()
		rest.set_content_margin_all(3)
		button.add_theme_stylebox_override("normal",rest)
		for state in ["hover","pressed"]:
			button.add_theme_stylebox_override(state, UITheme.cap(UITheme.GLASS,state,UITheme.Plate.Kind.SELECTED,tint,3))
	else:
		Art.button(button,icon,35,tint)
		button.add_theme_font_size_override("font_size",24)
	return button


func _build_more_menu() -> void:
	var card := Print.row(Print.box(_more_modal.rows, UITheme.GLASS, 13, UITheme.MAGENTA), 18)
	_operator_photo = CenterContainer.new()
	card.add_child(_operator_photo)
	var id := Print.column(card, 3)
	id.alignment = BoxContainer.ALIGNMENT_CENTER
	_operator_handle = Print.label(id, "", 31, UITheme.PAPER, UITheme.STRONG, true)
	_operator_summary = Print.label(id, "", 23, UITheme.MUTED, UITheme.BODY, true)
	_more_modal.rows.minimum_size_changed.connect(_refit_visible_modal.bind(_more_modal))
	var equipment := Print.row(_more_modal.rows,12)
	_skills_btn = _nav_button(equipment, "SkillsButton", "Skills", "skills", _open_skills)
	_nav_button(equipment, "GearButton", "Loadout", "gear", show_loadout)
	var personal := Print.row(_more_modal.rows,12)
	_nav_button(personal, "PhoneButton", "Messages", "phone", _open_phone)
	_edit_look = _nav_button(personal, "EditLook", "Edit look", "operator", _edit_appearance)
	var system := Print.row(_more_modal.rows,12)
	_wifi_btn = _nav_button(system, "WifiButton", "Wi-Fi", "wifi", _open_wifi)
	_nav_button(system, "SettingsButton", "Settings", "settings", show_settings)


func _edit_appearance() -> void:
	if GameState.trace_active or Navigation.page() != _more_modal.root or has_node("EditOperator"):
		return
	# More owns the street input lock. Closing it must also dismiss the
	# mirror, for example when a trace interrupts a menu.
	var editor := preload("res://scenes/ui/char_creation.tscn").instantiate()
	editor.name = "EditOperator"
	editor.editing = true
	add_child(editor)
	editor.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_more_modal.root.visibility_changed.connect(editor._back, CONNECT_ONE_SHOT)


func _build_chat_feed() -> void:
	_chat_feed = PanelContainer.new()
	_chat_feed.name = "ChatFeed"
	_chat_feed.modulate.a = 0.0
	_chat_feed.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_chat_feed.add_theme_stylebox_override("panel", UITheme.panel(Color(UITheme.INK,.91), 11, UITheme.MINT))
	add_child(_chat_feed)
	_chat_feed.anchor_left = 0.0
	_chat_feed.anchor_right = 1.0
	_chat_feed.anchor_top = 0.0
	_chat_feed.anchor_bottom = 0.0
	_chat_feed.offset_left = 18.0
	_chat_feed.offset_right = -18.0
	_chat_feed.offset_top = 252.0
	_chat_feed.offset_bottom = 253.0

	_chat_rows = VBoxContainer.new()
	_chat_rows.add_theme_constant_override("separation", 3)
	_chat_rows.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_chat_feed.add_child(_chat_rows)


func _record_change(track: String, requested: bool) -> void:
	for row: Label in _chat_rows.get_children():
		if row.has_meta("record"):
			_chat_rows.remove_child(row)
			row.queue_free()
	if requested:
		add_feed_message("Now playing  ·  "+track.capitalize(),GameState.COL_GOOD,true)


func add_feed_message(text: String, color: Color = GameState.COL_INFO, record := false) -> void:
	if _chat_rows == null:
		return
	# Don't revive a previous failure with a successful repair, or show
	# the same record twice when requesting another performance.
	for row: Label in _chat_rows.get_children():
		if _feed_age >= FEED_FADE or row.text == text:
			_chat_rows.remove_child(row)
			row.queue_free()
	_feed_age = 0.0
	_chat_feed.modulate.a = 1.0
	var label := Label.new()
	if record: label.set_meta("record",true)
	label.text = text
	label.custom_minimum_size.y = 36
	label.max_lines_visible = 2
	label.clip_text = true
	label.add_theme_font_override("font", UITheme.ui_font())
	label.add_theme_font_size_override("font_size", 20)
	label.add_theme_color_override("font_color", color)
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_chat_rows.add_child(label)
	while _chat_rows.get_child_count() > 2:
		var oldest := _chat_rows.get_child(0)
		_chat_rows.remove_child(oldest)
		oldest.queue_free()
	_chat_feed.offset_bottom = _chat_feed.offset_top + 42


func _build_trace_banner() -> void:
	_trace_banner = PanelContainer.new()
	_trace_banner.visible = false
	_trace_banner.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_trace_banner.add_theme_stylebox_override("panel", UITheme.panel(UITheme.ALERT, 10, UITheme.CORAL))
	add_child(_trace_banner)
	_trace_banner.set_anchors_preset(Control.PRESET_TOP_WIDE)
	_trace_banner.offset_left = 18
	_trace_banner.offset_right = -18
	_trace_banner.offset_top = 250
	_trace_banner.offset_bottom = 306

	var line := Print.row(_trace_banner,14)
	_trace_label = Print.label(line,"",25,Color("ffccd2"),UITheme.HEAD,true)
	_trace_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	var challenge := Print.button(line,"Review fight",_trace_options,false,78)
	challenge.name = "ReviewTrace"
	challenge.custom_minimum_size.x = 202
	challenge.visible = _world.has_method("review_trace")
	Print.paint(challenge,UITheme.CORAL)


func _trace_options() -> void:
	if GameState.trace_active and _world.has_method("review_trace"): _world.review_trace()


func _refresh_identity() -> void:
	var gs := GameState
	var nxt := gs.next_status()
	var rep_text := ("REP %d max" % gs.reputation) if nxt.is_empty() \
			else ("REP %d→%d %s" % [gs.reputation, nxt.need, nxt.title])
	_operator_handle.text = gs.handle
	_operator_summary.text = "%s\n%s   /   Botnet %d" % [Appearance.identity(gs.status_title(), gs.appearance), rep_text, gs.botnet_size]


func _invalidate_photo() -> void:
	Print.clear(_operator_photo)
	if _more_modal.root.visible: _refresh_photo()


func _refresh_photo() -> void:
	if _operator_photo.get_child_count(): return
	var look := {"skin":GameState.skin_tone, "appearance":GameState.appearance,
		"outfit":GameState.equipped.get("outfit",""), "hat":GameState.equipped.get("hat","")}
	var photo := preload("res://scripts/nightline/operators.gd").portrait(_operator_photo, look)
	Art.brackets(photo, UITheme.MAGENTA, 2.)


func _refresh_stats() -> void:
	var gs := GameState
	var here := _here()
	_status_label.text = GameData.district_name(here).to_upper()
	_cash_label.text = "$%d" % gs.cash
	_meta_label.text = "DAY %d   /   LV %d   /   REP %d  " % [gs.day, gs.level, gs.reputation]
	_refresh_identity()
	_skills_btn.text = "Skills +%d" % gs.skill_points if gs.skill_points > 0 else "Skills"
	_wifi_btn.visible = gs.has_wifi_adapter()

	_xp_bar.max_value = gs.xp_needed()
	_xp_bar.value = gs.xp
	var energy_text := "Energy %d/%d" % [gs.energy, gs.max_energy]
	if gs.is_fatigued():
		energy_text += "  TIRED"
	_set_bar("energy", gs.energy, gs.max_energy, energy_text)
	_bars["energy"].label.add_theme_color_override("font_color",
		UITheme.CORAL if gs.is_fatigued() else UITheme.TEXT)
	if gs.has_computer:
		var cpu_text := "CPU %d/%d" % [gs.cpu, gs.max_cpu]
		if gs.wired_cpu > 0:
			cpu_text += " ⚡"
		_set_bar("cpu", gs.cpu, gs.max_cpu, cpu_text)
	else:
		_set_bar("cpu", 0, 1, "CPU —")
	_set_bar("heat", gs.heat, 100, "Heat %d · %s" % [gs.heat, gs.heat_tier_name()])
	_bars["heat"].label.add_theme_color_override("font_color",
		Color(gs.heat_tier_color()) if gs.heat_penalty() > 0.0 else UITheme.TEXT)
	_set_heat_pulse(gs.heat_penalty() > 0.0 and not gs.reduced_motion)


# Above Clean, the heat bar breathes — you should feel hunted at a glance.
func _set_heat_pulse(on: bool) -> void:
	var bar: ProgressBar = _bars["heat"].bar
	if on and (_heat_tween == null or not _heat_tween.is_valid()):
		_heat_tween = bar.create_tween().set_loops()
		_heat_tween.tween_property(bar, "modulate", Color(1, 0.5, 0.5), 0.45)
		_heat_tween.tween_property(bar, "modulate", Color.WHITE, 0.45)
	elif not on and _heat_tween and _heat_tween.is_valid():
		_heat_tween.kill()
		_heat_tween = null
		bar.modulate = Color.WHITE


func _here() -> String:
	if is_instance_valid(_world) and _world.has_method("go_to"):
		return str(_world.get("current_district_id"))
	return "home"


func _side_quest() -> bool:
	return _task.key.begins_with("tide_") or _task.key.begins_with("post_") or _task.key=="passage_corp_datacenter"


func _refresh_quest() -> void:
	var here := _here()
	_status_label.text = GameData.district_name(here).to_upper()
	_task = Journey.plan(GameState,here)
	if not GameState.line_started and GameState.active_jobs.is_empty() and GameState.purchase_goal.is_empty() and not GameState.trace_active and not _side_quest():
		if not GameState.has_computer:
			if GameState.cash >= 100:
				_task = Journey.point("plaza","plaza_repair","READY TO UPGRADE","Patch kiosk  /  Used Laptop $100")
			else:
				_task = Journey.point("plaza","plaza_board","First rig   $%d / $100" % GameState.cash,"Plaza jobs  /  Laptop at Patch kiosk")
		else:
			_task = Journey.point("plaza","relay","Train Nine is calling","Start the Night Line in the Plaza")
	if not GameState.trace_active and _world.get("trail") and _world.trail.tracking():
		_task = Journey.point(here,"bell","Null’s trail   /   %d of 6" % GameState.night_bells.size(),_world.trail.clue())
	_quest_label.text = _task.title
	_subline.text = _task.detail
	if _side_quest():
		var guard := GameData.transit_guard(here,_task.zone)
		if guard!="" and not GameState.crew_boss_defeated(guard):
			var needed: int = GameData.STATUS_RANKS[GameData.RIOT_CREW_CHALLENGE_REQ[guard]].rep
			_subline.text = "%s   /   Win to travel" % GameData.ENEMIES[guard].name if GameState.crew_boss_ready(guard) else "%s   /   %d of %d REP" % [GameData.ENEMIES[guard].name,GameState.reputation,needed]
	_route_button()


func _route_button() -> void:
	_guide.visible = is_instance_valid(_world) and _world.has_method("follow")
	if not _guide.visible or _task.is_empty():
		return
	if GameState.trace_active:
		_guide.text = "Travel"
	elif _following:
		_guide.text = "Stop"
	elif _task.key == "bell":
		_guide.text = "Pick up" if _world.trail.reached() else "Listen"
	elif _task.key in ["loadout","ending","bells","projects"]:
		_guide.text = "Open"
	elif _task.zone != _here():
		var guard := GameData.transit_guard(_here(),_task.zone)
		_guide.text = "Rival" if _side_quest() and guard!="" and not GameState.crew_boss_defeated(guard) else "Travel"
	elif _world.player and is_instance_valid(_world.player._current) and _world.world_container.get_child_count() > 0 and Journey.find(_world.world_container.get_child(0),_task.key) == _world.player._current:
		_guide.text = "Open" if Journey.opens_menu(_task.key,_world.player._current) else "Details"
	else:
		_guide.text = "Walk"


func _on_guide() -> void:
	if GameState.is_ui_locked() or not _world.has_method("follow"):
		return
	if GameState.trace_active:
		_world.follow(Journey.point("plaza" if _here()=="home" else "home","escape","",""))
		return
	if _world.player.route.walking:
		_world.player.route.stop()
		_following = false
		_route_button()
		return
	_refresh_quest()
	if _guide.text == "Details":
		show_quests()
	else:
		_world.follow(_task)


func _make_bar(key: String, color: Color) -> VBoxContainer:
	var group := VBoxContainer.new()
	group.size_flags_horizontal = SIZE_EXPAND_FILL
	group.add_theme_constant_override("separation",4)
	var line := Print.row(group,6)
	Art.badge(line,key,27,color)
	var label := Print.label(line,"",22,UITheme.TEXT,UITheme.HEAD)
	label.size_flags_horizontal = SIZE_EXPAND_FILL
	var bar := Art.gauge(group,color,7)
	_bars[key] = {"bar": bar, "label": label}
	return group


func _set_bar(key: String, value: float, max_value: float, text: String) -> void:
	var b: Dictionary = _bars[key]
	b.bar.max_value = max_value
	b.bar.value = value
	b.label.text = text
	b.bar.accessibility_name = text


func _text_label(parent: Control, size: int, color: Color) -> Label:
	var label := Label.new()
	label.add_theme_font_size_override("font_size", size)
	label.add_theme_color_override("font_color", color)
	parent.add_child(label)
	return label


# --- Touch controls ----------------------------------------------------------

func _build_controls() -> void:
	var joystick := preload("res://scripts/ui/virtual_joystick.gd").new()
	joystick.name = "MovementStick"
	add_child(joystick)
	joystick.anchor_top = 1.0
	joystick.anchor_bottom = 1.0
	joystick.offset_left = 30
	joystick.offset_top = -340
	joystick.offset_right = 230
	joystick.offset_bottom = -140

	_interact_btn = Button.new()
	_interact_btn.name = "ActionButton"
	_interact_btn.text = ""
	_interact_btn.disabled = true
	_interact_btn.clip_text = false
	_interact_btn.focus_mode = Control.FOCUS_ALL
	_interact_btn.add_theme_font_size_override("font_size", 23)
	Print.paint(_interact_btn, UITheme.MINT)
	add_child(_interact_btn)
	_interact_btn.anchor_left = 1.0
	_interact_btn.anchor_right = 1.0
	_interact_btn.anchor_top = 1.0
	_interact_btn.anchor_bottom = 1.0
	_interact_btn.offset_left = -292
	_interact_btn.offset_top = -254
	_interact_btn.offset_right = -24
	_interact_btn.offset_bottom = -144
	_interact_btn.pressed.connect(func() -> void: GameState.interact_requested.emit())

	_interact_label = Label.new()
	_interact_label.name = "ActionPromptLabel"
	_interact_label.text = "Tap a street to walk"
	_interact_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_interact_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_interact_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_interact_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_interact_label.clip_text = true
	_interact_label.add_theme_font_override("font",UITheme.STRONG)
	_interact_label.add_theme_font_size_override("font_size", 26)
	_interact_label.add_theme_color_override("font_color", UITheme.MUTED)
	_interact_btn.add_child(_interact_label)
	_interact_label.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_interact_label.offset_left = 18
	_interact_label.offset_top = 12
	_interact_label.offset_right = -18
	_interact_label.offset_bottom = -12

	# TEMP DEBUG: remove before production. Fast-forwards economy/status for endgame testing.
	var god_btn := Button.new()
	god_btn.name = "GodTestButton"
	god_btn.text = "GOD TEST"
	god_btn.focus_mode = Control.FOCUS_ALL
	god_btn.custom_minimum_size = Vector2(170, 44)
	god_btn.add_theme_font_size_override("font_size", 14)
	var god_style := StyleBoxFlat.new()
	god_style.bg_color = Color("3a1f10", 0.9)
	god_style.set_corner_radius_all(20)
	god_style.set_border_width_all(1)
	god_style.border_color = Color(GameState.COL_WARN, 0.85)
	god_style.set_content_margin_all(8)
	god_btn.add_theme_stylebox_override("normal", god_style)
	god_btn.add_theme_stylebox_override("hover", god_style)
	god_btn.add_theme_color_override("font_color", GameState.COL_WARN)
	add_child(god_btn)
	god_btn.hide()
	god_btn.anchor_left = 1.0
	god_btn.anchor_right = 1.0
	god_btn.anchor_top = 1.0
	god_btn.anchor_bottom = 1.0
	god_btn.offset_left = -210
	god_btn.offset_top = -286
	god_btn.offset_right = -40
	god_btn.offset_bottom = -242
	god_btn.pressed.connect(func() -> void:
		Audio.sfx("click")
		GameState.grant_debug_god_mode())


func _on_prompt_changed(text: String) -> void:
	_route_button()
	var hint := "Tap to walk" if _here()=="home" else "Tap a street to walk"
	if _here()=="home" and not GameState.platform_clean: hint = "Tap the repair bench"
	_interact_label.text = "Stop walking" if _following else (text if text != "" else hint)
	_interact_btn.disabled = text == "" and not _following
	_interact_btn.accessibility_name = _interact_label.text
	_interact_label.add_theme_color_override("font_color",
			UITheme.MUTED if _interact_btn.disabled else UITheme.INK)


func _process(_delta: float) -> void:
	if _world.has_method("follow") and _world.player and _world.player.route.walking != _following:
		_following = _world.player.route.walking
		_world.player.refresh_prompt()
	_refresh_trace_banner()
	_feed_age += _delta
	if _chat_feed:
		_chat_feed.visible = _chat_rows.get_child_count() > 0 and not GameState.trace_active and not _reward_panel.visible and _feed_age < FEED_DURATION
		_chat_feed.modulate.a = move_toward(_chat_feed.modulate.a, 0.0 if _feed_age > FEED_FADE else 1.0, _delta * 1.5)


func _refresh_trace_banner() -> void:
	if _trace_banner == null:
		return
	_trace_banner.visible = GameState.trace_active and not GameState.is_ui_locked()
	if _trace_banner.visible: _reward_panel.hide()
	if not _trace_banner.visible: return
	_trace_label.text = "TRACE    /    %02d s left\nAt zero, lose half your cash and bots" % ceili(GameState.trace_seconds_left)


# --- Dialog box ----------------------------------------------------------------

func _build_dialog() -> void:
	_dialog_panel = PanelContainer.new()
	_dialog_panel.visible = false
	_dialog_panel.add_theme_stylebox_override("panel", UITheme.panel(UITheme.INK, 19, UITheme.MAGENTA, true))
	add_child(_dialog_panel)
	_dialog_panel.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
	_dialog_panel.offset_left = 20
	_dialog_panel.offset_right = -20
	_dialog_panel.offset_top = -460
	_dialog_panel.offset_bottom = -130
	_dialog_panel.grow_vertical = Control.GROW_DIRECTION_BEGIN
	_dialog_panel.name = "Conversation"
	var body := Print.column(_dialog_panel,17)
	var band := Print.row(body,17)
	band.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_speaker_image = Print.image(band,Print.face("pix"),Vector2(176,176))
	_speaker_image.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	Art.brackets(_speaker_image,UITheme.MAGENTA)
	var words := Print.column(band,6)
	_speaker = Print.label(words,"",30,UITheme.MAGENTA,UITheme.HEAD,true)
	_dialog_label = Print.label(words,"",26,UITheme.PAPER,UITheme.BODY,true)
	_dialog_label.size_flags_vertical = Control.SIZE_EXPAND_FILL
	var buttons := Print.row(body,13)
	_dialog_cancel_btn = Print.button(buttons,"Cancel",_on_dialog_cancel,false,86)
	_dialog_cancel_btn.name = "Decline"
	_dialog_cancel_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_dialog_ok_btn = Print.button(buttons,"Continue",_on_dialog_ok,true,86)
	_dialog_ok_btn.name = "Advance"
	_dialog_ok_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL


func show_dialog(lines: Array) -> void:
	if lines.is_empty(): return
	_dialog_confirm_action = Callable()
	_set_dialog_buttons(false)
	for line in lines: _dialog_queue.append(line)
	if not _dialog_panel.visible:
		_dialog_panel.visible = true
		GameState.lock_ui()
		_show_dialog_line(_dialog_queue.pop_front())


func show_confirm_dialog(lines: Array, confirm_text: String, cancel_text: String, on_confirm: Callable) -> void:
	if lines.is_empty(): return
	_dialog_queue = lines.duplicate()
	_dialog_confirm_action = on_confirm
	_accept_label = confirm_text
	_decline_label = cancel_text
	if not _dialog_panel.visible:
		_dialog_panel.visible = true
		GameState.lock_ui()
	_show_dialog_line(_dialog_queue.pop_front())


func _show_dialog_line(line: String) -> void:
	# A choice belongs to the final, complete quote. Advance and confirmation
	# never share the same label while prices are still hidden.
	var final_offer := _dialog_confirm_action.is_valid() and _dialog_queue.is_empty()
	_set_dialog_buttons(final_offer,_accept_label,_decline_label)
	Navigation.push(_dialog_panel, _dialog_cancel_btn if final_offer else _dialog_ok_btn)
	if final_offer and _dialog_ok_btn.has_focus():
		_dialog_cancel_btn.grab_focus(not _dialog_ok_btn.has_focus(true))
	var prefix := line.get_slice(": ",0) if line.contains(": ") else ""
	var id := prefix.to_lower().replace(" ","_")
	if id == "r10t": id = "riot"
	var named := id in GameData.NPCS
	for person: Dictionary in Salvage.NEIGHBORS.values():
		if person.id == id: named = true
	_speaker.visible = named
	_speaker_image.visible = named
	if named:
		_speaker.text = prefix.to_upper()
		_speaker_image.texture = Print.face(id)
		line = line.trim_prefix(prefix+": ").trim_prefix("\"").trim_suffix("\"")
	_dialog_label.text = line
	if _type_tween and _type_tween.is_valid(): _type_tween.kill()
	_dialog_label.visible_ratio = 1.0
	if GameState.reduced_motion or final_offer: return
	_dialog_label.visible_ratio = 0.0
	_type_tween = _dialog_label.create_tween()
	_type_tween.tween_property(_dialog_label,"visible_ratio",1.0,clampf(line.length()*.011,.2,1.42))


func _on_dialog_ok() -> void:
	if not _dialog_panel.visible: return
	if _dialog_label.visible_ratio < 1.0:
		if _type_tween and _type_tween.is_valid():
			_type_tween.kill()
		_dialog_label.visible_ratio = 1.0
		return
	if _dialog_queue.is_empty():
		var action := _dialog_confirm_action
		_dialog_confirm_action = Callable()
		_set_dialog_buttons(false)
		_dialog_panel.visible = false
		if Audio.on_air in Line.TAPES:
			Audio.stop_radio()
		GameState.unlock_ui()
		if action.is_valid():
			action.call()
	else:
		_show_dialog_line(_dialog_queue.pop_front())


func _on_dialog_cancel() -> void:
	if not _dialog_panel.visible: return
	if _type_tween and _type_tween.is_valid():
		_type_tween.kill()
	_dialog_confirm_action = Callable()
	_dialog_queue.clear()
	_set_dialog_buttons(false)
	_dialog_panel.visible = false
	if Audio.on_air in Line.TAPES:
		Audio.stop_radio()
	GameState.unlock_ui()


func _set_dialog_buttons(confirming: bool, confirm_text := "YES", cancel_text := "NO") -> void:
	if _dialog_ok_btn == null or _dialog_cancel_btn == null:
		return
	_dialog_ok_btn.text = confirm_text if confirming else "Continue"
	_dialog_cancel_btn.text = cancel_text
	_dialog_cancel_btn.visible = confirming


# --- Shared modal helper -------------------------------------------------------

func _make_modal(title: String, icon := "work") -> Dictionary:
	var channel: Color = CHANNELS.get(icon, UITheme.MINT)
	var root := Panel.new()
	root.visible = false
	var dim := StyleBoxFlat.new()
	dim.bg_color = Color("030617",.73)
	root.add_theme_stylebox_override("panel", dim)
	add_child(root)
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

	# CenterContainer (with side margins) reliably centers the panel even though
	# its size is only known after rows are added.
	var center := MarginContainer.new()
	center.add_theme_constant_override("margin_left", 24)
	center.add_theme_constant_override("margin_right", 24)
	center.mouse_filter = Control.MOUSE_FILTER_IGNORE  # taps fall through to the dim
	root.add_child(center)
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

	var holder := CenterContainer.new()
	holder.mouse_filter = Control.MOUSE_FILTER_IGNORE
	holder.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	holder.size_flags_vertical = Control.SIZE_EXPAND_FILL
	center.add_child(holder)

	var inner := PanelContainer.new()
	inner.name = "ModalPanel"
	inner.add_theme_stylebox_override("panel", UITheme.panel(UITheme.INK, 18, channel, true))
	holder.add_child(inner)
	inner.custom_minimum_size = Vector2(620, 0)

	var vbox := VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 12)
	inner.add_child(vbox)

	var title_label := Label.new()
	title_label.text = title
	title_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	title_label.add_theme_font_override("font", UITheme.DISPLAY)
	title_label.add_theme_font_size_override("font_size", 40)
	title_label.uppercase = true
	title_label.add_theme_color_override("font_color", UITheme.PAPER)
	title_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	title_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	var modal_header := HBoxContainer.new()
	modal_header.add_theme_constant_override("separation", 12)
	Art.badge(modal_header,icon,44,channel)
	modal_header.add_child(title_label)
	vbox.add_child(modal_header)

	var rule := ColorRect.new()
	rule.color = Color(channel, .35)
	rule.custom_minimum_size = Vector2(0, 2)
	rule.mouse_filter = Control.MOUSE_FILTER_IGNORE
	vbox.add_child(rule)
	var sweep := ColorRect.new()
	sweep.mouse_filter = Control.MOUSE_FILTER_IGNORE
	sweep.color = channel
	rule.add_child(sweep)
	sweep.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

	var scroll := ScrollContainer.new()
	scroll.follow_focus = true
	scroll.name = "ModalScroll"
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll.scroll_deadzone = 12
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	vbox.add_child(scroll)

	var rows := VBoxContainer.new()
	rows.add_theme_constant_override("separation", 10)
	rows.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.add_child(rows)

	var modal := {"root": root, "inner": inner, "scroll": scroll, "title": title_label, "rows": rows, "fade": null, "sweep": sweep}

	var dismiss := Button.new()
	dismiss.text = "×"
	dismiss.tooltip_text = "Close"
	dismiss.accessibility_name = "Close "+title
	dismiss.custom_minimum_size = Vector2(78, 78)
	dismiss.focus_mode = Control.FOCUS_ALL
	dismiss.add_theme_font_size_override("font_size", 38)
	dismiss.pressed.connect(func() -> void: _close_modal(modal))
	modal_header.add_child(dismiss)

	# Tapping the dimmed area outside the panel closes the modal — a reliable
	# escape on touch so a modal can never strand the player.
	root.gui_input.connect(func(ev: InputEvent) -> void:
		if ev is InputEventMouseButton and ev.pressed:
			_close_modal(modal))

	var close := Button.new()
	close.text = "Back to city"
	Art.button(close,"back",32,channel)
	close.add_theme_font_size_override("font_size",25)
	close.focus_mode = Control.FOCUS_ALL
	close.custom_minimum_size = Vector2(0, 78)
	close.pressed.connect(func() -> void: _close_modal(modal))
	vbox.add_child(close)

	return modal


func _on_map_travel(district_id: String) -> void:
	_close_modal(_map_modal)
	var scene := get_tree().current_scene
	if scene.has_method("go_to"):
		scene.go_to(district_id, "fast_travel")  # no such mark -> a safe entrance (see spawn_point)


func _open_phone() -> void:
	_clear_rows(_phone_modal)
	for msg: Dictionary in Inbox.messages():
		var bulletin: bool = msg.id == "wire"
		var tint := UITheme.CORAL if msg.id=="riot" else (UITheme.GOLD if bulletin or msg.visit else UITheme.MINT)
		var panel := Print.box(_phone_modal.rows,UITheme.GLASS,14,tint)
		panel.size_flags_horizontal = SIZE_EXPAND_FILL
		var line := Print.row(panel,14)
		if not bulletin:
			var face := Print.image(line,Print.face(msg.id),Vector2(91,91))
			face.size_flags_vertical = SIZE_SHRINK_BEGIN
			Art.brackets(face,tint,3.)
		var note := Print.column(line,6)
		var title: String = msg.from
		if msg.visit: title += "    /    "+GameData.DISTRICTS[msg.zone].name
		Print.label(note,title,25,tint,UITheme.HEAD,true)
		Print.label(note,msg.text,24,UITheme.TEXT,UITheme.BODY,true)
		if msg.visit and _world.has_method("follow") and not GameState.trace_active:
			var local: bool = _world.current_district_id==msg.zone
			var action := "Walk to %s" if local else "Travel to %s"
			var check := Print.button(note,action % msg.from,_contact.bind(msg.zone,msg.id))
			check.name = "Visit_"+msg.id
			check.disabled = not GameState.district_unlocked(msg.zone)
	# The first interactive offer may be far below Pix's opening message.
	_open_modal(_phone_modal,true)


func _contact(zone: String, id: String) -> void:
	if GameState.trace_active: return
	_close_modal(_phone_modal)
	_world.follow(Journey.point(zone,"contact_"+id,"",""))


func _open_map() -> void:
	# Both shells (main.gd / main_3d.gd) expose current_district_id; anything
	# else (title screen) just shows the map without a YOU ARE HERE marker.
	var cur: Variant = get_tree().current_scene.get("current_district_id")
	var local: bool = _world.has_method("follow") and not GameState.trace_active and (cur=="home" or cur in Line.ORDER or cur in GameData.SIDE_STOPS)
	_city_map.rebuild(cur if cur is String else "",local,_world.has_method("open_tide"))
	work_ui.map_sources(_map_modal)
	_open_modal(_map_modal)


func _open_neighborhood() -> void:
	if not _map_modal.root.visible or GameState.trace_active or has_node("WalkingMap"): return
	var district: Node3D = _world.world_container.get_child(0)
	var book := preload("res://scripts/nightline/street_directory.gd").gather(district,_world.current_district_id)
	if book.is_empty(): return
	var page := preload("res://scripts/nightline/neighborhood.gd").new()
	add_child(page)
	page.walk_requested.connect(_walk_nearby)
	page.open(_world,book,_task,_map_modal.root)


func _walk_nearby(place: Area3D, key: String) -> void:
	if not _map_modal.root.visible or GameState.trace_active: return
	# Don't change tracking on preview. The explicit walk to a job pin
	# decides which conversation opens at a shared customer or laptop.
	if key in place.job_ids and key!=GameState.tracked_job:
		if not work_ui.select_job(key): return
	_close_modal(_map_modal)
	if not _world.player.walk_to(place):
		GameState.notify("Path blocked. Move a step and try again.",GameState.COL_WARN)


func _any_modal_open() -> bool:
	for m in _modals:
		if not m.is_empty() and m.root.visible:
			return true
	return false


func _open_modal(modal: Dictionary, read_from_top := false) -> void:
	if modal.root == _more_modal.root:
		_edit_look.disabled = GameState.trace_active
	if modal.root.visible:
		_fit_modal_to_viewport(modal)
		get_tree().process_frame.connect(_refit_visible_modal.bind(modal), CONNECT_ONE_SHOT)
		return
	# Don't stack a modal on a dialog (that double-locked the UI) — let the
	# player finish reading it first.
	if _dialog_panel.visible:
		return
	# If something non-HUD owns the screen (combat / terminal / shop), don't
	# open over it either — that's how the player got soft-locked.
	if GameState.is_ui_locked() and not _any_modal_open():
		return
	var was_open := _any_modal_open()
	# Only ever one modal at a time.
	for m in _modals:
		if m != modal and not m.is_empty():
			m.root.visible = false
	_fit_modal_to_viewport(modal)
	# Don't let focus drag us past the heading while the rows are still
	# wrapping at their provisional widths. Navigation reveals the chosen
	# control after the layout settles.
	modal.scroll.follow_focus = false
	modal.scroll.scroll_vertical = 0
	modal.root.visible = true
	if modal.root == _more_modal.root: _refresh_photo()
	Navigation.push(modal.root, null if read_from_top else modal.rows)
	get_tree().process_frame.connect(_refit_visible_modal.bind(modal), CONNECT_ONE_SHOT)
	Audio.sfx("ui_open")
	if modal.fade is Tween and modal.fade.is_valid():
		modal.fade.kill()
	modal.root.modulate.a = 1.0 if GameState.reduced_motion else 0.
	modal.sweep.visible = not GameState.reduced_motion
	if not GameState.reduced_motion:
		# A single pass along the header identifies the selected channel.
		# Controls are live from the first frame and never move under a tap.
		var fl: Tween = modal.root.create_tween().set_parallel().set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
		modal.fade = fl
		fl.tween_property(modal.root,"modulate:a",1.,.14).set_delay(.018)
		fl.tween_property(modal.sweep,"scale:x",1.,.24).from(0.)
		fl.tween_property(modal.sweep,"modulate:a",0.,.20).from(1.).set_delay(.12)
	if not was_open:
		GameState.lock_ui()


func _refit_visible_modal(modal: Dictionary) -> void:
	if is_instance_valid(modal.root) and modal.root.visible:
		_fit_modal_to_viewport(modal)
		modal.scroll.follow_focus = true


func _close_modal(modal: Dictionary) -> void:
	if not modal.root.visible:
		return
	if modal.fade is Tween and modal.fade.is_valid():
		modal.fade.kill()
	modal.root.modulate.a = 1.0
	modal.root.visible = false
	GameState.unlock_ui()


func _fit_modal_to_viewport(modal: Dictionary) -> void:
	var viewport := get_viewport_rect().size
	_size_modal(modal,viewport,Print.safe_margins(viewport))


func _size_modal(modal: Dictionary, viewport: Vector2, cut: Vector2) -> void:
	var side_margin := 48.0
	var vertical_margin := 2.0 * maxf(cut.x,cut.y)
	# Subtract the actual header, footer, theme padding and separators.
	# Their height grows when a long title wraps or the font is enlarged.
	var chrome_height := maxf(230.,modal.inner.get_combined_minimum_size().y-modal.scroll.get_combined_minimum_size().y)
	var width := minf(768.0, maxf(280.0, viewport.x - side_margin))
	var rows_height: float = modal.rows.get_combined_minimum_size().y
	var max_rows_height := maxf(180.0, viewport.y - vertical_margin - chrome_height)
	modal.inner.custom_minimum_size = Vector2(width, 0)
	modal.scroll.custom_minimum_size = Vector2(0, minf(rows_height, max_rows_height))


func close_blocking_ui() -> void:
	_dismiss_dialog()
	for m in _modals:
		if not m.is_empty() and m.root.visible:
			_close_modal(m)


# Dismiss the dialog box and release its UI lock, if one is showing.
func _dismiss_dialog() -> void:
	if not _dialog_panel.visible:
		return
	if _type_tween and _type_tween.is_valid():
		_type_tween.kill()
	_dialog_panel.visible = false
	_dialog_queue.clear()
	_dialog_confirm_action = Callable()
	_set_dialog_buttons(false)
	GameState.unlock_ui()


func _clear_rows(modal: Dictionary) -> void:
	for child in modal.rows.get_children():
		modal.rows.remove_child(child)
		child.queue_free()


# Standard modal row: name + dim description on the left, action button right.
func _add_row(modal: Dictionary, name_text: String, desc_text: String, btn_text: String, btn_disabled: bool, on_press: Callable, artwork := "") -> void:
	var row_panel := Print.box(modal.rows,UITheme.WELL,12)

	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 12)
	row_panel.add_child(row)
	if artwork!="": Product.tile(row,artwork)

	var info := VBoxContainer.new()
	info.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(info)
	var name_label := Label.new()
	name_label.text = name_text
	name_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	name_label.add_theme_font_override("font",UITheme.STRONG)
	name_label.add_theme_font_size_override("font_size", 24)
	info.add_child(name_label)
	if desc_text != "":
		var desc := Label.new()
		desc.text = desc_text
		desc.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		desc.add_theme_font_size_override("font_size", 21)
		desc.add_theme_color_override("font_color", UITheme.MUTED)
		info.add_child(desc)

	if btn_text != "":
		var btn := Button.new()
		btn.text = btn_text
		if artwork!="": btn.name="ItemAction_"+artwork
		btn.focus_mode = Control.FOCUS_ALL
		btn.custom_minimum_size = Vector2(145, 78)
		btn.accessibility_name = btn_text+" "+name_text
		btn.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		btn.add_theme_font_size_override("font_size",22)
		btn.disabled = btn_disabled
		if modal == _settings_modal and btn_text in ["On","Off"]:
			Print.select(btn,btn_text == "On")
		if not btn_disabled and on_press.is_valid():
			btn.pressed.connect(func() -> void:
				Audio.sfx("click")
				on_press.call())
		row.add_child(btn)
	if modal.root.visible:
		_fit_modal_to_viewport(modal)


# --- Job board ------------------------------------------------------------------

var _jobs_board := "plaza"


func show_jobs(board: String = "plaza") -> void:
	work_ui.show_source("corp_board" if board == "corp" else "plaza_board")


# Loadout — derived combat/hacking stats + equipped gear. Buy/equip at shop.
func show_loadout() -> void:
	_clear_rows(_loadout_modal)
	var work = preload("res://scripts/work_system.gd")
	var utility: Dictionary = work.gear_utility(GameState)
	var info := Print.column(Print.box(_loadout_modal.rows,UITheme.GLASS,14,UITheme.MINT),6)
	Print.label(info,"%d HP    %d ATTACK    %d DEFENSE    %d%% CRIT" % [GameState.total_integrity(),GameState.total_cyber_attack(),GameState.total_defense(),int(GameState.total_crit()*100)],25,UITheme.MINT,UITheme.HEAD,true)
	Print.label(info,"Technical pay +%d%%    Heat −%d    Clues %d" % [roundi(utility.pay*100),utility.heat,utility.clues],23,UITheme.PAPER,UITheme.STRONG,true)
	Print.label(info,"Equipping changes future offers. Accepted pay stays fixed.",21,UITheme.MUTED,UITheme.BODY,true)
	for slot in GameData.GEAR_SLOTS:
		_quest_section(_loadout_modal.rows,slot.to_upper())
		var any := false
		for id in GameState.owned_gear:
			if not GameData.GEAR.has(id) or GameData.GEAR[id].slot != slot: continue
			any = true
			var item: Dictionary = GameData.GEAR[id]
			var selected: bool = GameState.gear.get(slot, "") == id
			_add_row(_loadout_modal,item.name,work.equipment_text(id,GameState),"EQUIPPED" if selected else "EQUIP",selected,_equip_owned.bind(id),id)
		if not any: Print.label(_loadout_modal.rows,"Empty   /   Find gear at Patch or the Market.",22,UITheme.MUTED,UITheme.BODY,true)
	_open_modal(_loadout_modal)

func _equip_owned(id: String) -> void:
	if not GameState.commit_reward(func(next: Node) -> void: next.equip_gear(id)):
		_loadout_modal.title.text="Couldn’t save. Equip again."
		return
	_loadout_modal.title.text = "LOADOUT"
	Audio.sfx("link")
	show_loadout()


func show_pet_shop() -> void:
	_refresh_pet_shop()
	_open_modal(_pets_modal)


func _refresh_pet_shop() -> void:
	_pets_modal.title.text = "PET SHOP   ($%d)" % GameState.cash
	_clear_rows(_pets_modal)
	var active_name := "none"
	if GameState.has_pet():
		active_name = GameData.PETS[GameState.active_pet].name
	_modal_label(_pets_modal, "Traveling companion   /   %s" % active_name, UITheme.MINT, 22)
	for id in GameData.PETS:
		var p: Dictionary = GameData.PETS[id]
		var owned: bool = GameState.owns_pet(id)
		var active: bool = owned and GameState.active_pet == id
		var btn_text: String = "ACTIVE" if active else ("TRAVEL WITH" if owned else "$%d" % int(p.price))
		var disabled: bool = active or (not owned and GameState.cash < int(p.price))
		var desc: String = "%s  (%s)" % [p.desc, p.ability]
		var pet_id := str(id)
		_add_row(_pets_modal, p.name, desc, btn_text, disabled,
				func() -> void:
					if GameState.owns_pet(pet_id):
						GameState.equip_pet(pet_id)
					else:
						GameState.buy_pet(pet_id)
					_refresh_pet_shop())


# Quest log — the main story chain + repeatable district bounties.
func show_quests() -> void:
	_refresh_quests()
	_open_modal(_quests_modal)


func _refresh_quests() -> void:
	_clear_rows(_quests_modal)
	_refresh_quest()
	var rows: VBoxContainer = _quests_modal.rows
	_quest_section(rows,"CURRENT OBJECTIVE")
	var card := Print.box(rows, UITheme.GLASS,14,UITheme.GOLD)
	var body := Print.column(card, 12)
	var mission := Print.row(body,16)
	var artwork := Print.tile(Print.Platform,GameState.platform_stage(),2) if _task.zone=="home" else Print.district(_task.zone)
	var destination := Print.image(mission, artwork, Vector2(158,106))
	Art.brackets(destination, UITheme.GOLD)
	var copy := Print.column(mission,4)
	copy.alignment = BoxContainer.ALIGNMENT_CENTER
	Print.label(copy,_task.title,30,UITheme.PAPER,UITheme.STRONG,true)
	Print.label(copy,_task.detail,23,UITheme.TEXT,UITheme.BODY,true)
	if _world.has_method("follow"):
		if _guide.text == "Details":
			Print.label(body,"Use the action at the lower right when you’re ready.",21,UITheme.MINT,UITheme.STRONG,true)
		else:
			var action := _guide.text if _task.key in ["bell","bells"] else "Follow objective"
			Print.button(body,action,_follow_from_journal,true,70)
	if _world.has_method("open_tide") and not GameState.trace_active:
		var ally: String = GameState.tide.get("partner","")
		var tag := "Low Tide club" if GameState.tide.is_empty() else "Radio crew"
		if ally!="": tag = ally.capitalize()+" on air"
		var kitchen := preload("res://scripts/nightline/tide/kitchen.gd")
		if kitchen.ready(GameState.tide) and GameState.district_unlocked("drowned_quarter") and kitchen.progress(GameState.tide)<3:
			tag = "Second Helpings"
		var club := Print.button(rows,"The B-side    /    "+tag,_open_tide)
		club.name = "TideJournal"
		Print.ink(club,UITheme.MINT)
	if _world.has_method("open_mail") and not GameState.trace_active:
		var mail := preload("res://scripts/nightline/shore/mail.gd")
		var note := "%d of 6 replies"%mail.posted(GameState.shore)
		if GameState.shore.has("track"): note = mail.Book.title(GameState.shore.track)
		elif GameState.line_history.is_empty(): note = "Around town"
		var letters := Print.button(rows,"Return Mail    /    "+note,_open_mail)
		letters.name = "MailJournal"
		Print.ink(letters,UITheme.GOLD)
	if _world.has_method("open_bus") and not GameState.trace_active:
		var bus := preload("res://scripts/nightline/bus/service.gd")
		var rides := Print.button(rows,"Night bus    /    "+bus.NAMES[bus.run(GameState)],_open_bus)
		rides.name = "BusJournal"
		Print.ink(rides,UITheme.MINT)
	if _world.get("trail") and GameState.line_history.size()>0 and not GameState.trace_active and _task.key!="bells":
		var title := "Null’s trail    /    %d of 6 bells" % GameState.night_bells.size()
		Print.button(rows,title,_open_bells,false,76).name = "BellSearch"
	if _task.key == "bell":
		Print.label(rows,"Listen for a direction and distance. Tap the street to move, or use the stick.",22,UITheme.TEXT,UITheme.BODY,true)
		Print.button(rows,"Pause search",_pause_bells,false,76)
	if _world.has_method("open_projects") and GameState.line_history.size()>0 and not GameState.trace_active and _task.key!="projects":
		var caption := "Reopen the line    /    %d of 6 stations" % GameState.line_projects.size()
		Print.button(rows,caption,_open_projects).name = "RebuildLine"
	if _world.has_method("open_arcade") and GameState.line_projects.has("darknet") and not GameState.trace_active:
		var play := "Play One Credit" if GameState.arcade_draft.is_empty() else "Resume One Credit"
		if GameState.arcade_best: play += "    /    Best %d" % GameState.arcade_best
		Print.button(rows,play,_open_arcade).name = "PlayArcade"
	if GameState.game_beaten and Line.next_stop(GameState)==6 and not GameState.trace_active:
		Print.button(rows,"Replay the last train",_replay)
	work_ui.journal(_quests_modal)
	_quest_section(rows,"NIGHT LINE    /    %d OF 6 VOICES SAVED" % Line.count_voices(GameState))
	preload("res://scripts/nightline/stubs.gd").new().mount(rows,false,false,true)
	if not GameState.line_started and _world.has_method("follow"):
		Print.button(rows,"Answer the Plaza relay",_start_line,true,76)
	for i in 6:
		var record: String = GameState.line_history.get(Line.ORDER[i],"")
		if record.is_empty():
			if i == Line.next_stop(GameState):
				var reason := Line.block(GameState,i)
				Print.label(rows,"%02d   %s   /   %s" % [i+1,GameData.DISTRICTS[Line.ORDER[i]].name,reason if reason != "" else "Waiting for your call"],22,UITheme.MUTED,UITheme.BODY,true)
			break
		var chapter: Dictionary = Line.CHAPTERS[i]
		var entry := Print.row(Print.box(rows,UITheme.WELL,10),12)
		var art := Print.image(entry,Print.keepsake(i) if record == "V" else Print.scene(i),Vector2(105,105))
		art.size_flags_vertical = SIZE_SHRINK_CENTER
		var text := Print.column(entry,4)
		var kept := record == "V"
		Print.label(text,"%02d   %s   /   %s" % [i+1,chapter.who,"+2 HP" if kept else "Sold"],21,UITheme.MINT if kept else UITheme.GOLD,UITheme.STRONG,true)
		Print.label(text,chapter.tape if kept else chapter.cut,21,UITheme.TEXT,UITheme.BODY,true)
		if kept:
			preload("res://scripts/nightline/listen.gd").new().mount(entry,Line.TAPES[i])
	_quest_section(rows, "CAREER")
	var career := Print.column(Print.box(rows,UITheme.WELL,13),5)
	Print.label(career, GameState.current_quest_text(),24,UITheme.TEXT,UITheme.STRONG,true)
	var b := "Ozark’s quota filled for today." if GameState.scrap_bounty_done else "Bring Ozark %d scrap in the Underpass for $120 and 2 REP." % GameState.SCRAP_BOUNTY_NEED
	Print.label(career,b,22,UITheme.MUTED,UITheme.BODY,true)


func _open_bus() -> void:
	_close_modal(_quests_modal)
	_world.open_bus()


func _open_mail() -> void:
	_close_modal(_quests_modal)
	_world.open_mail()


func _open_tide() -> void:
	_close_modal(_quests_modal)
	_world.open_tide()


func _open_arcade() -> void:
	_close_modal(_quests_modal)
	_world.open_arcade()


func _open_projects() -> void:
	_close_modal(_quests_modal)
	_world.open_projects()


func _open_bells() -> void:
	_close_modal(_quests_modal)
	_world.trail.book()


func _pause_bells() -> void:
	_world.trail.cancel()
	_refresh_quests()


func _follow_from_journal() -> void:
	_close_modal(_quests_modal)
	_world.follow(_task)


func _start_line() -> void:
	_close_modal(_quests_modal)
	_world.follow(Journey.point("plaza","relay","",""))


func _replay() -> void:
	_close_modal(_quests_modal)
	_world._check_ending(true)


func _quest_section(parent: Control, text: String) -> void:
	var row := Print.row(parent,14)
	var heading := Print.label(row,text,24,UITheme.MINT,UITheme.HEAD,true)
	heading.size_flags_stretch_ratio = 3.
	Art.rail(row,true,UITheme.MINT)


# Plaza favors — REP, not cash. One of each per day.
func show_favors() -> void:
	_refresh_favors()
	_open_modal(_favors_modal)


func _refresh_favors() -> void:
	_favors_modal.title.text = "COMMUNITY BOARD   (REP %d · E %d/%d)" % [
			GameState.reputation, GameState.energy, GameState.max_energy]
	_clear_rows(_favors_modal)
	for fav in GameData.FAVORS:
		var done: bool = fav.id in GameState.favors_done
		var btn := "DONE ✓" if done else "-%dE → +%d REP" % [fav.energy, fav.rep]
		var disabled: bool = done or GameState.energy < fav.energy
		_add_row(_favors_modal, fav.name, fav.desc, btn, disabled,
				func() -> void:
					if GameState.do_favor(fav.id):
						_refresh_favors())


# Market goods exchange — buy low, sell high. Prices reset each day.
func show_goods() -> void:
	_refresh_goods()
	_open_modal(_goods_modal)


func _refresh_goods() -> void:
	_goods_modal.title.text = "GOODS EXCHANGE   ($%d)" % GameState.cash
	_clear_rows(_goods_modal)
	for id in GameData.GOODS:
		var g: Dictionary = GameData.GOODS[id]
		var price: int = GameState.goods_price(id)
		var held: int = GameState.goods.get(id, 0)
		var base: int = g.base
		var arrow := "▲" if price > base else ("▼" if price < base else "•")
		var desc := "today $%d %s   (you hold %d)" % [price, arrow, held]
		var row := _favor_row_buysell(g.name, desc, id, held, price)
		_goods_modal.rows.add_child(row)


# A goods row with paired BUY / SELL buttons (the standard _add_row has one).
func _favor_row_buysell(name_text: String, desc_text: String, id: String, held: int, price: int) -> Control:
	var panel := PanelContainer.new()
	panel.add_theme_stylebox_override("panel",UITheme.panel(UITheme.WELL,10))
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 10)
	panel.add_child(row)
	var col := VBoxContainer.new()
	col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(col)
	var nm := Label.new()
	nm.text = name_text
	nm.add_theme_font_override("font",UITheme.STRONG)
	nm.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	nm.add_theme_font_size_override("font_size", 24)
	col.add_child(nm)
	var ds := Label.new()
	ds.text = desc_text
	ds.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	ds.add_theme_font_size_override("font_size", 22)
	ds.add_theme_color_override("font_color",UITheme.MUTED)
	col.add_child(ds)
	var buy := Button.new()
	buy.text = "Buy"
	buy.custom_minimum_size = Vector2(95,78)
	buy.accessibility_name = "Buy "+name_text
	buy.focus_mode = Control.FOCUS_ALL
	buy.disabled = GameState.cash < price
	buy.pressed.connect(func() -> void:
		if GameState.buy_good(id):
			_refresh_goods())
	row.add_child(buy)
	var sell := Button.new()
	sell.text = "Sell"
	sell.custom_minimum_size = Vector2(95,78)
	sell.accessibility_name = "Sell "+name_text
	sell.focus_mode = Control.FOCUS_ALL
	sell.disabled = held <= 0
	sell.pressed.connect(func() -> void:
		if GameState.sell_good(id):
			_refresh_goods())
	row.add_child(sell)
	return panel


func _close_jobs() -> void:
	_close_modal(_jobs_modal)


func _refresh_jobs() -> void:
	var title := "GIG BOARD" if _jobs_board == "corp" else "JOB BOARD"
	_jobs_modal.title.text = "%s   ($%d · active %d)" % [
		title, GameState.cash, GameState.active_jobs.size()]
	_clear_rows(_jobs_modal)
	# Active gigs up top with their destination, so you know where to go.
	for active in GameState.active_jobs:
		var aj: Dictionary = active
		var cpu_text := "" if int(aj.get("cpu", 0)) <= 0 else " · -%d CPU/stop" % int(aj.cpu)
		_add_row(_jobs_modal, "● " + aj.name,
				"ACTIVE %d/%d — %s in %s. -%dE/stop%s. Final payout about $%d." % [
					aj.step, aj.steps_total, aj.objective, GameData.DISTRICTS[aj.district]["name"],
					aj.energy, cpu_text, aj.cash],
				"", true, Callable())
	# Today's board. R10T may have beaten you to one of them.
	var gigs: Array = GameState.daily_gigs(_jobs_board)
	var claimed := -1
	if hash("r10t_%s_%d" % [_jobs_board, GameState.day]) % 4 == 0 and gigs.size() > 0:
		claimed = hash("r10ti_%s_%d" % [_jobs_board, GameState.day]) % gigs.size()
	for i in gigs.size():
		var id: String = gigs[i]
		if GameState.has_active_job(id):
			continue  # already shown in the active list above
		var job: Dictionary = GameData.JOBS[id]
		if i == claimed:
			_add_row(_jobs_modal, job.name,
					"CLAIMED — R10T got here first. Check back tomorrow.", "TAKEN", true, Callable())
			continue
		var bkind := "jobs_corp" if _jobs_board == "corp" else "jobs_plaza"
		var pay := int(round(job.cash * GameState.hustle_mult()
				* GameState.daily_mult(bkind) * GameState.mastery_mult(bkind)))
		var heat: int = job.get("heat", 0)
		var success := int(round((1.0 - GameState.gig_risk(id)) * 100.0))
		var status_req: int = job.get("status_req", 0)
		var cpu_hint := " + CPU" if job.get("archetype", "") in ["wifi", "heist", "recon"] and job.get("req_computer", false) else ""
		var desc: String = "%s   → random city route · 2-3 stops · about -%dE%s/stop · ~$%d" % [
			job.desc, job.energy, cpu_hint, pay]
		if heat > 0:
			desc += "   [risk: +%d heat · %d%% clean]" % [heat, success]
		var btn_text := "ACCEPT"
		var disabled := false
		var on_press := _accept_job.bind(id)
		if GameState.status_index() < status_req:
			btn_text = "LOCKED"
			disabled = true
			on_press = Callable()
			desc += "  (requires %s status)" % GameData.STATUS_RANKS[status_req]["title"]
		elif job.req_computer and not GameState.has_computer:
			btn_text = "NEED PC"
			disabled = true
			on_press = Callable()
		_add_row(_jobs_modal, job.name, desc, btn_text, disabled, on_press)


func _accept_job(id: String) -> void:
	GameState.accept_job(id)
	_refresh_jobs()


# --- Skills ------------------------------------------------------------------------

func _open_skills() -> void:
	_refresh_skills()
	_open_modal(_skills_modal)


func _refresh_skills() -> void:
	var pts := GameState.skill_points
	_skills_modal.title.text = "SKILLS — %d point%s" % [pts, "" if pts == 1 else "s"]
	_clear_rows(_skills_modal)
	for id in GameData.SKILLS:
		var s: Dictionary = GameData.SKILLS[id]
		var rank := GameState.skill(id)
		var pips := "● ".repeat(rank) + "○ ".repeat(s.max - rank)
		var maxed: bool = rank >= s.max
		var btn_text := "MAXED" if maxed else "+1 RANK"
		_add_row(_skills_modal, "%s   %s" % [s.name, pips], s.desc, btn_text,
				maxed or pts < 1, _buy_skill.bind(id))
	if pts < 1:
		var hint := Label.new()
		hint.text = "Level up to earn skill points."
		hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		hint.add_theme_font_size_override("font_size", 22)
		hint.add_theme_color_override("font_color", UITheme.MUTED)
		_skills_modal.rows.add_child(hint)


func _buy_skill(id: String) -> void:
	GameState.buy_skill(id)
	_refresh_skills()


# --- Backpack -----------------------------------------------------------------------

func _open_bag() -> void:
	_refresh_bag()
	_open_modal(_bag_modal)


func _refresh_bag() -> void:
	_bag_modal.title.text = "BACKPACK"
	_clear_rows(_bag_modal)
	# Deliveries have their own owner and lifetime. Keep them out of the
	# inventory that shops, combat and crafting are allowed to consume.
	var carrying: bool = work_ui.cargo_list(_bag_modal)
	if GameState.inventory.is_empty():
		if carrying: return
		var empty := Label.new()
		empty.text = "Your bag is empty. Find scrap in the Market or pick up supplies at the pawn shop."
		empty.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		empty.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		empty.add_theme_font_size_override("font_size", 24)
		empty.add_theme_color_override("font_color", UITheme.MUTED)
		_bag_modal.rows.add_child(empty)
		return

	if carrying: _quest_section(_bag_modal.rows,"SUPPLIES")
	var totals := "ENERGY    %d/%d      CPU    %d/%d" % [GameState.energy,GameState.max_energy,GameState.cpu,GameState.max_cpu]
	Print.label(_bag_modal.rows,totals,25,UITheme.MINT,UITheme.HEAD,true)
	# Keep supplies in the same order after a JSON save and reload.
	for id in GameData.CONSUMABLES:
		if int(GameState.inventory.get(id,0))<=0: continue
		var c: Dictionary = GameData.CONSUMABLES[id]
		var action := "USE"
		var detail: String = c.desc
		if c.has("combat"): action = "IN FIGHT"
		elif c.cpu>0 and not GameState.has_computer: action = "NO LAPTOP"
		elif c.cpu>0 and GameState.cpu>=GameState.max_cpu: action = "CPU FULL"
		elif c.wired==0 and c.energy>0 and GameState.energy>=GameState.max_energy: action = "FULL"
		if action=="USE":
			var effect: Array[String] = []
			if c.energy: effect.append("%d → %d energy" % [GameState.energy,mini(GameState.max_energy,GameState.energy+int(c.energy))])
			if c.cpu or c.wired: effect.append("%d → %d CPU" % [GameState.cpu,mini(GameState.max_cpu,GameState.cpu+int(c.cpu))+int(c.wired)])
			if c.wired: effect.append("+%d max CPU until sleep" % c.wired)
			detail="    /    ".join(effect)
		_add_row(_bag_modal, "%s  ×%d" % [c.name,GameState.inventory[id]],detail,
				action,action!="USE",_use_consumable.bind(id),id)
	for id in GameState.inventory:
		if GameState.is_consumable(id):
			continue
		var item: Dictionary = GameData.ITEMS[id]
		var desc: String = str(item.get("desc", "Junk — sell for ~$%d each at the pawn shop." % int(round(item.price * GameState.hustle_mult()))))
		if item.get("key_item", false):
			desc = str(item.get("desc", "Key item."))
		_add_row(_bag_modal, "%s  ×%d" % [item.name, GameState.inventory[id]],
				desc,
				"", true, Callable())


func _use_consumable(id: String) -> void:
	if not GameState.commit_reward(func(next: Node) -> void: next.use_consumable(id)):
		_bag_modal.title.text="Couldn’t save. Item kept."
		return
	_refresh_bag()


# --- WiFi sniffer (wild encounters) ------------------------------------------

func _open_wifi() -> void:
	GameState.sniff_wifi(_current_district_id())
	_refresh_wifi()
	_open_modal(_wifi_modal)


func _current_district_id() -> String:
	var cur: Variant = get_tree().current_scene.get("current_district_id")
	return cur if cur is String else ""


func _refresh_wifi() -> void:
	_clear_rows(_wifi_modal)
	var net: Dictionary = GameState.wifi_current
	if net.is_empty():
		_modal_label(_wifi_modal, "No signal. Sniff again.", UITheme.MUTED)
	else:
		var enc: Dictionary = GameData.WIFI_ENCRYPTION[net.enc]
		var pct := int(GameState.wifi_chance(net) * 100)
		var card := Print.column(Print.box(_wifi_modal.rows,UITheme.GLASS,16,UITheme.MINT),6)
		var title := Print.row(card,12)
		Print.label(title,net.ssid,29,UITheme.PAPER,UITheme.STRONG,true)
		Art.badge(title,"wifi",32,UITheme.MINT)
		var strength := Print.label(title,"%d / 4" % net.bars,24,UITheme.MINT,UITheme.HEAD)
		strength.accessibility_name = "Signal strength %d of 4" % net.bars
		Print.label(card,"%s   /   ~%d%% crack chance   /   $%d–$%d" % [enc.name,pct,enc.min,enc.max],24,UITheme.GOLD,UITheme.HEAD,true)
		Print.label(card,"%d CPU    ·    1 Energy    ·    +%d Heat" % [enc.diff, enc.heat],23,UITheme.TEXT,UITheme.BODY,true)
		if str(net.get("district", "")) != "":
			var dname := GameData.district_name(net.district)
			Print.label(card,"%s backdoor + bot seed" % dname,22,UITheme.MINT,UITheme.BODY,true)
		var no_cpu: bool = GameState.cpu < enc.diff
		_add_row(_wifi_modal, "Crack it", "", "NEED CPU" if no_cpu else "CRACK", no_cpu, _do_crack)
	_add_row(_wifi_modal, "Keep driving", "", "SNIFF AGAIN", false, func() -> void:
		GameState.sniff_wifi(_current_district_id())
		_refresh_wifi())

	# Saved networks you've found — revisit any to re-target it.
	if not GameState.known_networks.is_empty():
		_quest_section(_wifi_modal.rows,"SAVED NETWORKS")
		for i in GameState.known_networks.size():
			var k: Dictionary = GameState.known_networks[i]
			var kenc: Dictionary = GameData.WIFI_ENCRYPTION[k.enc]
			var idx := i  # capture
			_add_row(_wifi_modal, "%s" % k.ssid, kenc.name, "LOAD", false, func() -> void:
				GameState.load_known(idx)
				_refresh_wifi())


func _do_crack() -> void:
	var r := GameState.crack_wifi()
	if r.has("blocked"):
		GameState.notify("Can't crack that right now.", GameState.COL_WARN)
	elif r.ok:
		var msg := "Cracked %s! +$%d, +%d Heat" % [r.ssid, r.payout, r.heat]
		if int(r.get("bots", 0)) > 0:
			msg += ", +%d BOT" % int(r.bots)
		if int(r.get("backdoor", 0)) > 0:
			msg += " (%s backdoor)" % GameData.district_name(str(r.district))
		if r.data:
			msg += " (+Stolen Data)"
		GameState.notify(msg, GameState.COL_GOOD)
	else:
		GameState.notify("%s shrugged you off. +%d Heat." % [r.ssid, r.heat], GameState.COL_BAD)
	GameState.sniff_wifi(_current_district_id())  # next network rolls in
	_refresh_wifi()


# --- Platform 4B --------------------------------------------------------------

func show_apartments() -> void:
	_clear_rows(_apt_modal)
	PlatformShop.repairs(_apt_modal,_install_repair,_visit_supplier)
	_open_modal(_apt_modal)


func meet_supplier(zone: String) -> void:
	if GameState.is_ui_locked() or GameState.trace_active: return
	var contact: Dictionary = Salvage.NEIGHBORS[zone]
	var greeting: String = contact.name + ": "
	if Salvage.installed(GameState,zone):
		show_dialog([greeting + contact.done])
	elif GameState.rail_parts.has(zone):
		show_dialog([greeting + contact.later])
	else:
		var words := "%s%s\n\n%s  ·  Save $%d on %s at home." % [greeting, contact.offer, contact.part,
				contact.saving, GameData.APARTMENTS[contact.stage].name]
		show_confirm_dialog([words],"Send home","Later",_claim_supply.bind(zone))


func _claim_supply(zone: String) -> void:
	if GameState.collect_rail_part(zone):
		Audio.sfx("turnstile",0.)
	else:
		GameState.notify("Delivery failed. Ask again when you’re ready.",GameState.COL_WARN)


func _visit_supplier(zone: String) -> void:
	if not _apt_modal.root.visible or not GameState.district_unlocked(zone) or GameState.trace_active: return
	_close_modal(_apt_modal)
	if _world.has_method("follow"):
		_world.follow(Journey.point(zone,"salvage_"+zone,"",""))
	elif _world.has_method("go_to"):
		# The original 2D maps have no walking guide.
		_world.go_to(zone,"fast_travel")
		if _here()==zone: meet_supplier(zone)


func _install_repair(id: String) -> void:
	if not _apt_modal.root.visible: return
	var saved := GameState.clean_platform() if id == "clean" else GameState.buy_apartment(id)
	var cue: String = {"clean":"sweep","studio_loft":"pump","safehouse":"breaker","penthouse":"bloom"}.get(id,"breaker")
	_finish_install(_apt_modal,saved,cue)


func show_furnish() -> void:
	_clear_rows(_furnish_modal)
	PlatformShop.fittings(_furnish_modal,_buy_furniture)
	_open_modal(_furnish_modal)


func _buy_furniture(id: String) -> void:
	if not _furnish_modal.root.visible: return
	_finish_install(_furnish_modal,GameState.buy_furniture(id),"shutter")


func _finish_install(sheet: Dictionary, saved: bool, cue: String) -> void:
	if saved:
		_close_modal(sheet)
		Audio.sfx(cue,0.)
		return
	sheet.title.text = "Couldn’t install. Nothing spent."
	Audio.sfx("hack_fail")


# --- Settings (audio volume) -------------------------------------------------

func show_settings() -> void:
	_clear_rows(_settings_modal)
	_settings_modal.title.text = "SETTINGS"
	_add_volume_slider("Music", GameState.music_vol, func(v: float) -> void:
		GameState.music_vol = v
		Audio.apply_volumes()
		GameState.save_game())
	_add_volume_slider("Sound FX", GameState.sfx_vol, func(v: float) -> void:
		GameState.sfx_vol = v
		Audio.apply_volumes()
		Audio.sfx("click")  # audible feedback while dragging
		GameState.save_game())
	_add_volume_slider("Radio", GameState.voice_vol, func(v: float) -> void:
		GameState.voice_vol = v
		Audio.apply_volumes()
		GameState.save_game())
	_add_row(_settings_modal,"Reduce motion","Stop rain, camera shake, relay pulses and idle motion.","On" if GameState.reduced_motion else "Off",false,_toggle_motion)
	_add_row(_settings_modal,"Longer escapes","Triple the time to escape a new trace.","On" if GameState.relaxed_trace else "Off",false,_toggle_trace)
	if GameState.line_projects.has("drowned_quarter"):
		_add_row(_settings_modal,"Daybreak","Switch between sunrise and the rainy night.","On" if GameState.daybreak else "Off",false,_toggle_daybreak)
	_add_row(_settings_modal,"Save and return","Return to the title. Your progress stays on this device.","Title",false,_return_title)
	if OS.is_debug_build() and OS.get_cmdline_user_args().has("--developer-tools"):
		_add_row(_settings_modal, "Developer tools", "Fast-forward progress for testing.", "Boost", false,
				func() -> void: get_node("GodTestButton").pressed.emit())
	_open_modal(_settings_modal)


func _toggle_motion() -> void:
	GameState.reduced_motion = not GameState.reduced_motion
	GameState.stats_changed.emit()
	GameState.save_game()
	show_settings()


func _toggle_daybreak() -> void:
	if not GameState.line_projects.has("drowned_quarter"): return
	GameState.daybreak = not GameState.daybreak
	GameState.stats_changed.emit()
	GameState.save_game()
	show_settings()


func _toggle_trace() -> void:
	GameState.relaxed_trace = not GameState.relaxed_trace
	GameState.save_game()
	show_settings()


func _return_title() -> void:
	if GameState.trace_active:
		return
	_close_modal(_settings_modal)
	if GameState.save_game():
		get_tree().change_scene_to_file("res://scenes/ui/title_screen.tscn")


func _add_volume_slider(label_text: String, value: float, on_change: Callable) -> void:
	var panel := Print.box(_settings_modal.rows,UITheme.GLASS,12)
	preload("res://scripts/nightline/preferences.gd").volume_row(panel,label_text,value,on_change)


# --- Darknet contracts -------------------------------------------------------

func show_contracts() -> void:
	_refresh_contracts()
	_open_modal(_contracts_modal)


func _refresh_contracts() -> void:
	_clear_rows(_contracts_modal)
	var rows: VBoxContainer = _contracts_modal.rows
	var hero := Print.row(Print.box(rows,UITheme.GLASS,14,UITheme.MINT),16)
	Print.image(hero,Print.face("oracle"),Vector2(128,128))
	var intro := Print.column(hero,5)
	Print.label(intro,"ORACLE   /   BOUNTIES",26,UITheme.MINT,UITheme.HEAD)
	var busy := GameState.active_contract != ""
	Print.label(intro,"You can hold one contract. Taking another replaces the active one." if busy else "Accept one bounty. Connect its site at your desk to collect the bonus.",22,UITheme.TEXT,UITheme.BODY,true)
	var ids := GameData.CONTRACTS.keys()
	var last := GameState.final_contract_id()
	if GameState.line_history.has("darknet"):
		ids.erase(last)
		ids.push_front(last)
	for id: String in ids:
		var c: Dictionary = GameData.CONTRACTS[id]
		var t: Dictionary = GameData.TARGETS[c.target]
		var pay := int(round(c.cash*GameState.mastery_mult("contracts")))
		var line := "%s   /   %d CPU   /   %d REP" % [Journey.display(c.target),t.cpu_cost,t.rep_req]
		var desc := "%s\n%s\nBonus   $%d   +%d REP   +%d XP" % [c.desc,line,pay,c.rep,c.xp]
		var label := "REPLACE" if busy else "ACCEPT"
		var disabled := false
		if id in GameState.completed_contracts:
			label = "DONE"
			disabled = true
		elif GameState.active_contract == id:
			label = "ACTIVE"
			disabled = true
		elif GameState.status_index() < c.get("status_req",0):
			label = "LOCKED"
			disabled = true
			desc += "\nReach %d REP to accept." % GameData.STATUS_RANKS[c.status_req].rep
		var title: String = ("Last contract   /   " if id == last else "") + c.name
		_add_row(_contracts_modal,title,desc,label,disabled,_accept_contract.bind(id))
		var action := rows.get_child(-1).find_children("*","Button",true,false)[0] as Button
		action.name = "Take_" + id
		if id == last and not disabled:
			Print.paint(action)


func _accept_contract(id: String) -> void:
	GameState.accept_contract(id)
	_refresh_contracts()


# A centered, optionally-large label inside a modal's row area.
func _modal_label(modal: Dictionary, text: String, color: Color, size: int = 16) -> void:
	var label := Label.new()
	label.text = text
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.add_theme_font_size_override("font_size", maxi(22,size))
	label.add_theme_color_override("font_color", color)
	modal.rows.add_child(label)
	if modal.root.visible:
		_fit_modal_to_viewport(modal)


# Reward feedback is non-blocking and has one slot, so bursts never stack over
# controls or delay play. The persistent feed still keeps the detailed result.
func _build_reward_banner() -> void:
	_reward_panel = PanelContainer.new()
	_reward_panel.name = "RewardBanner"
	_reward_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_reward_panel.z_index = 0
	_reward_panel.add_theme_stylebox_override("panel", UITheme.panel(UITheme.INK,17,UITheme.MINT,true))
	add_child(_reward_panel)
	_reward_panel.anchor_left = 0.5
	_reward_panel.anchor_right = 0.5
	_reward_panel.anchor_top = 0
	_reward_panel.anchor_bottom = 0
	_reward_panel.offset_left = -296
	_reward_panel.offset_right = 296
	var row := Print.row(_reward_panel,16)
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	Art.badge(row,"star",47,UITheme.GOLD)
	var column := Print.column(row,3)
	column.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_reward_title = _text_label(column, 28, UITheme.MINT)
	_reward_title.add_theme_font_override("font", UITheme.DISPLAY)
	_reward_detail = _text_label(column, 22, UITheme.TEXT)
	_reward_title.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_reward_detail.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_reward_title.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_reward_detail.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_reward_panel.hide()


func _on_reward_message(text: String, _color: Color) -> void:
	var title := ""
	if text.begins_with("LEVEL UP!"):
		title = "LEVEL %d · SYSTEM UPGRADED" % GameState.level
	elif text.begins_with("OBJECTIVE COMPLETE!"):
		title = "OBJECTIVE COMPLETE"
	elif text.begins_with("JOB COMPLETE"):
		title = "WORK PAID"
	elif text.begins_with("GOAL READY"):
		title = "PURCHASE WITHIN REACH"
	elif text.begins_with("SIGNAL FOUND"):
		title = "SIGNAL DISCOVERED"
	else:
		return
	if _reward_tween and _reward_tween.is_valid():
		_reward_tween.kill()
	_feed_age = 10.0
	_reward_title.text = title
	_reward_detail.text = text if not text.begins_with("OBJECTIVE COMPLETE!") else text.replace("OBJECTIVE COMPLETE!", "Rewards secured:")
	_reward_panel.show()
	_reward_panel.modulate.a = 1.0 if GameState.reduced_motion else .44
	_reward_tween = create_tween()
	if not GameState.reduced_motion:
		_reward_tween.tween_property(_reward_panel,"modulate:a",1.,.15).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	_reward_tween.tween_interval(4.2 if text.contains("\n“") else 2.3)
	_reward_tween.tween_property(_reward_panel, "modulate:a", 0.0, 0. if GameState.reduced_motion else 0.45)
	_reward_tween.tween_callback(_reward_panel.hide)


func _layout_safe_hud() -> void:
	var top := 18.0
	var bottom := 18.0
	if OS.has_feature("ios") or OS.has_feature("android"):
		var safe := DisplayServer.get_display_safe_area()
		var screen := DisplayServer.screen_get_size()
		if screen.y > 0 and safe.size.y > 0:
			var ratio := get_viewport_rect().size.y / float(screen.y)
			top = maxf(top, safe.position.y * ratio + 8.0)
			bottom = maxf(bottom, (screen.y - safe.end.y) * ratio + 8.0)
	_apply_hud_insets(top, bottom)


func _apply_hud_insets(top: float, bottom: float) -> void:
	var status := get_node("StatusCard") as Control
	status.offset_top = top
	status.offset_bottom = top + status.get_combined_minimum_size().y
	var dock := get_node("NavigationDock") as Control
	dock.offset_top = -bottom - DOCK_HEIGHT
	dock.offset_bottom = -bottom
	var stick := get_node("MovementStick") as Control
	stick.offset_top = -bottom - 322
	stick.offset_bottom = -bottom - 122
	_interact_btn.offset_top = -bottom - 236
	_interact_btn.offset_bottom = -bottom - 126
	var feed_top := top + status.size.y + 12
	_reward_panel.offset_top = feed_top
	_reward_panel.offset_bottom = feed_top + 24
	_chat_feed.offset_top = feed_top
	_chat_feed.offset_bottom = feed_top + 42
	_trace_banner.offset_top = feed_top
	_trace_banner.offset_bottom = feed_top + 99
	_dialog_panel.offset_top = -bottom - 556
	_dialog_panel.offset_bottom = -bottom - 248
