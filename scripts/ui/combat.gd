extends Panel
## The portrait, damage previews and commands all read one CombatSession.
## Buttons are valid for one revealed intent only.
signal closed(enemy_id: String, outcome: String)
const CombatSessionScript := preload("res://scripts/combat/combat_session.gd")
const Product := preload("res://scripts/nightline/product.gd")
const Print := preload("res://scripts/nightline/print.gd")
const Art := preload("res://scripts/ui/signal_art.gd")
const C_RED := UITheme.CORAL
const C_CYAN := UITheme.MINT
const C_YEL := UITheme.GOLD
const LINES := {
	"byte_bully":"“You want the train? Come take it.”",
	"packet_jackal":"“One knock for the money. Two for the dead.”",
	"tunnel_warden":"“Put your ear to the concrete. Hear them?”",
	"ice_barron":"“Under the terms of their tickets, we own the passengers.”",
	"ghost_admin":"“They pay me to keep the lights on. What do they pay you?”",
	"deep_marrow":"“You don’t get to touch him.”",
	"riot":"“Stop taking things that aren’t yours.”",
	"r10t":"“You’re a long way from the Plaza.”",
	"r10t_final":"“They’re alive down there. Who are you to pull the plug?”",
	"trunk":"“Please stand clear of the closing doors.”",
	"street_hacker":"“Wrong corner, friend.”",
	"script_kid":"“Watch this.”",
	"tracker_unit":"“Found you.”",
}

var _session: CombatSessionScript
var _prev_player_hp := 0
var _prev_enemy_hp := 0
var _enemy_name: Label
var _enemy_bar: ProgressBar
var _enemy_bar_label: Label
var _player_bar: ProgressBar
var _player_bar_label: Label
var _player_name: Label
var _turn: Label
var _result: Label
const Plate := preload("res://scripts/nightline/fight_plate.gd")
var _art: Plate
var _intent: Label
var _upcoming: Label
var _guide: Label
var _pip_label: Label
var _pips: Array[ColorRect] = []
var _actions: VBoxContainer
var _boss_burst: Control
var _boss_title: Label
var _boss_subtitle: Label
var _boss_flash: ColorRect
var _prev_music := ""
var _combat_audio := false
var _outcome_applied := false
var _transition: Tween
var _burst: Tween
var _reward := ""
var _gear_drop := ""
var _lesson := ""
var _token := 0


func _ready() -> void:
	theme = UITheme.theme()
	z_index = 14
	_build_ui()
	visible = false


func start(enemy_id: String, friend := "") -> void:
	if visible or not GameData.ENEMIES.has(enemy_id):
		return
	visible = true
	GameState.lock_ui()
	_begin(enemy_id,friend)
	_start_combat_audio()
	Navigation.push(self)


# A practice rematch stays in the same modal and music session. Items are
# consumed on use, so a replay cannot duplicate a healing or attack program.
func _begin(enemy_id: String, friend := "") -> void:
	_outcome_applied = false
	_lesson = ""
	_reward = ""
	_gear_drop = ""
	_boss_burst.hide()
	_session = CombatSessionScript.new()
	_session.init(GameState.combat_stats(),enemy_id,-1,friend)
	_prev_player_hp = _session.player_hp
	_prev_enemy_hp = _session.enemy_hp
	if _transition and _transition.is_valid(): _transition.kill()
	_art.clear_impact()
	_play_open_animation()
	_render()
	_render_actions("choose")


func _rematch() -> void:
	if _session.outcome != _session.LOSE or not _session.enemy.get("practice",false): return
	_begin(_session.enemy_id)
	Audio.sfx("parry")


func _play_open_animation() -> void:
	pivot_offset = size*.5
	set_meta("animating_out",false)
	set_meta("animating_in",not GameState.reduced_motion)
	if GameState.reduced_motion: return
	modulate.a = .12
	scale = Vector2(.977,.977)
	_transition = create_tween().set_parallel(true)
	_transition.tween_property(self,"modulate:a",1.0,.16)
	_transition.tween_property(self,"scale",Vector2.ONE,.2).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	_transition.finished.connect(func() -> void: set_meta("animating_in",false))


# Every fight swaps the district ambience for combat music, restored when the
# fight ends. R10T and his crew get the rival boss theme plus a signature
# arrival sting; ordinary ambushes and trace units get the general battle theme.
func _start_combat_audio() -> void:
	_combat_audio = false
	var track := "battle"
	if _session.enemy_id in ["riot", "r10t", "r10t_final", "trunk"]:
		track = "riot_boss"
		Audio.sfx("riot_sting")
	elif _session.enemy.get("crew", "") == "r10t":
		track = "riot_boss"
		Audio.sfx("crew_sting")
	_prev_music = Audio.current_track()
	_combat_audio = true
	Audio.music(track)


func _input(event: InputEvent) -> void:
	# No escape hatch mid-fight — only the buttons (or a resolved CONTINUE) exit.
	if visible and event.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled()
		if _session and _session.outcome != _session.ONGOING: _on_continue()


# --- UI construction ----------------------------------------------------------

func _build_ui() -> void:
	Print.background(self)
	var stack := Print.column(Print.frame(self,23),12)
	var info := Print.row(stack)
	Art.badge(info,"target",32,UITheme.CORAL)
	_turn = Print.label(info,"",24,UITheme.CORAL,UITheme.HEAD)
	Art.rail(info,false,UITheme.CORAL)
	Print.label(info,"NIGHT LINE    /    DUEL",22,UITheme.MUTED,UITheme.HEAD)
	var rival := Print.row(stack)
	_enemy_name = Print.label(rival,"",48,UITheme.PAPER,UITheme.DISPLAY,true)
	_enemy_bar_label = Print.label(rival,"",28,UITheme.CORAL,UITheme.HEAD)
	_enemy_bar = Art.gauge(stack,UITheme.CORAL,19)
	_art = Plate.new()
	_art.custom_minimum_size.y = 213
	stack.add_child(_art)
	_art.size_flags_vertical = SIZE_EXPAND_FILL
	_art.clip_contents = true
	_result = Print.label(stack,"",25,UITheme.PAPER,UITheme.STRONG,true)
	_result.custom_minimum_size.y = 63
	_result.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	var panel := Print.column(Print.box(stack, UITheme.GLASS,14,UITheme.GOLD),3)
	var tell := Print.row(panel,8)
	_intent = Print.label(tell,"",31,UITheme.GOLD,UITheme.HEAD,true)
	_upcoming = Print.label(tell,"",22,UITheme.MUTED,UITheme.HEAD)
	_guide = Print.label(panel,"",23,UITheme.TEXT,UITheme.BODY,true)
	_guide.custom_minimum_size.y = 60
	var player := Print.row(stack)
	Art.badge(player,"operator",32,UITheme.MINT)
	_player_name = Print.label(player,"",29,UITheme.MINT,UITheme.HEAD,true)
	_player_bar_label = Print.label(player,"",28,UITheme.MINT,UITheme.HEAD)
	_player_bar = Art.gauge(stack,UITheme.MINT,19)
	var power := Print.row(stack)
	_pip_label = Print.label(power,"",22,UITheme.MUTED,UITheme.HEAD)
	for k in 3:
		var pip := ColorRect.new()
		pip.custom_minimum_size = Vector2(0,15)
		pip.size_flags_horizontal = SIZE_EXPAND_FILL
		pip.size_flags_vertical = SIZE_SHRINK_CENTER
		power.add_child(pip)
		_pips.append(pip)
	_actions = Print.column(stack,10)
	_build_boss_burst()


func _label(words: String, pt: int, color: Color) -> Label:
	var tag := Label.new()
	tag.text = words
	tag.add_theme_font_override("font",UITheme.DISPLAY if pt > 30 else UITheme.STRONG)
	tag.add_theme_font_size_override("font_size",pt)
	tag.add_theme_color_override("font_color",color)
	tag.mouse_filter = MOUSE_FILTER_IGNORE
	return tag


func _build_boss_burst() -> void:
	_boss_burst = Control.new()
	_boss_burst.name = "BossBurstOverlay"
	_boss_burst.visible = false
	_boss_burst.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_boss_burst)
	_boss_burst.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

	_boss_flash = ColorRect.new()
	_boss_flash.color = Color(1, 0.12, 0.18, 0.0)
	_boss_flash.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_boss_burst.add_child(_boss_flash)
	_boss_flash.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

	var center := CenterContainer.new()
	center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_boss_burst.add_child(center)
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

	var stack := VBoxContainer.new()
	stack.mouse_filter = Control.MOUSE_FILTER_IGNORE
	stack.alignment = BoxContainer.ALIGNMENT_CENTER
	stack.add_theme_constant_override("separation", 6)
	center.add_child(stack)

	_boss_title = _label("", 50, C_RED)
	_boss_title.name = "BossBurstTitle"
	_boss_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_boss_title.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.95))
	_boss_title.add_theme_constant_override("outline_size", 10)
	stack.add_child(_boss_title)

	_boss_subtitle = _label("", 25, C_YEL)
	_boss_subtitle.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_boss_subtitle.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.95))
	_boss_subtitle.add_theme_constant_override("outline_size", 6)
	stack.add_child(_boss_subtitle)


func _show_boss_burst(title: String, subtitle: String) -> void:
	if _burst and _burst.is_valid():
		_burst.kill()
	_clear_boss_effect_nodes()
	_boss_burst.show()
	_boss_burst.modulate = Color.WHITE
	_boss_title.text = title
	_boss_subtitle.text = subtitle
	_boss_title.scale = Vector2.ONE
	_boss_subtitle.modulate.a = 1.0
	_boss_flash.color = Color(UITheme.INK,.78)
	_burst = create_tween()
	if not GameState.reduced_motion:
		_spawn_boss_rings()
		_spawn_boss_sparks()
		_boss_title.pivot_offset = _boss_title.size*.5
		_boss_title.scale = Vector2(.75,.75)
		_burst.tween_property(_boss_title,"scale",Vector2.ONE,.23).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	_burst.tween_interval(.69)
	_burst.tween_property(_boss_burst,"modulate:a",0.0,.17 if not GameState.reduced_motion else 0.0)
	_burst.tween_callback(_boss_burst.hide)


func _clear_boss_effect_nodes() -> void:
	for child in _boss_burst.get_children():
		if child.get_meta("boss_fx", false):
			child.queue_free()


func _spawn_boss_rings() -> void:
	var colors := [UITheme.CORAL, UITheme.GOLD, UITheme.MINT]
	for i in colors.size():
		var ring := Panel.new()
		ring.set_meta("boss_fx", true)
		ring.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var style := StyleBoxFlat.new()
		style.bg_color = Color(0, 0, 0, 0)
		style.set_border_width_all(4)
		style.border_color = Color(colors[i], 0.9)
		style.set_corner_radius_all(220)
		ring.add_theme_stylebox_override("panel", style)
		ring.custom_minimum_size = Vector2(120, 120)
		_boss_burst.add_child(ring)
		ring.anchor_left = 0.5
		ring.anchor_right = 0.5
		ring.anchor_top = 0.5
		ring.anchor_bottom = 0.5
		ring.offset_left = -60
		ring.offset_right = 60
		ring.offset_top = -60
		ring.offset_bottom = 60
		ring.scale = Vector2(0.15, 0.15)
		ring.pivot_offset = Vector2(60, 60)
		var tw := create_tween().set_parallel(true)
		tw.tween_property(ring, "scale", Vector2(6.0 + i * 1.35, 6.0 + i * 1.35), 0.85 + i * 0.12).set_delay(i * 0.08)
		tw.tween_property(ring, "modulate:a", 0.0, 0.75 + i * 0.12).set_delay(0.12 + i * 0.08)
		tw.chain().tween_callback(ring.queue_free)


func _spawn_boss_sparks() -> void:
	var center := get_viewport_rect().size * 0.5
	for i in 28:
		var spark := ColorRect.new()
		spark.set_meta("boss_fx", true)
		spark.mouse_filter = Control.MOUSE_FILTER_IGNORE
		spark.color = [C_RED, C_YEL, C_CYAN][i % 3]
		spark.size = Vector2(10 + (i % 4) * 4, 3)
		_boss_burst.add_child(spark)
		spark.position = center
		spark.rotation = TAU * float(i) / 28.0
		var dir := Vector2.RIGHT.rotated(spark.rotation)
		var dist := 180.0 + float((i * 37) % 220)
		var tw := create_tween().set_parallel(true)
		tw.tween_property(spark, "position", center + dir * dist, 0.65).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
		tw.tween_property(spark, "modulate:a", 0.0, 0.55).set_delay(0.12)
		tw.chain().tween_callback(spark.queue_free)


# --- rendering ----------------------------------------------------------------

func _render() -> void:
	var s := _session
	_enemy_name.text = str(s.enemy.name).to_upper()
	_turn.text = ("TURN  %02d" % (s.turn+1)) if s.outcome == s.ONGOING else "%d MOVES" % s.turn
	_enemy_bar_label.text = "%d / %d HP" % [s.enemy_hp,s.enemy_max]
	_player_name.text = GameState.handle.to_upper()
	_player_bar_label.text = "%d / %d HP" % [s.player_hp,s.player_max]
	_enemy_bar.accessibility_name = _enemy_name.text + " " + _enemy_bar_label.text
	_player_bar.accessibility_name = _player_name.text + " " + _player_bar_label.text
	_bar_to(_enemy_bar,s.enemy_max,s.enemy_hp,_prev_enemy_hp)
	_bar_to(_player_bar,s.player_max,s.player_hp,_prev_player_hp)
	_prev_enemy_hp = s.enemy_hp
	_prev_player_hp = s.player_hp
	_art.pose(s.form(),s._enemy_guard)
	_pip_label.text = "CHARGE    %d / 3    " % s.charge
	for i in 3:
		_pips[i].color = UITheme.MAGENTA if i < s.charge else UITheme.LINE
	if s.turn == 0:
		_result.text = s.Team.introduction(s.helper,s.form()) if s.helper!="" else LINES.get(s.form(),"Defeat the guard to recover the case.")
	else:
		_result.text = s.action_text + ("      /      " + s.reply_text if s.reply_text != "" else "")
	_upcoming.visible = s.outcome == s.ONGOING
	if s.outcome == s.ONGOING:
		_telegraph()
	else:
		match s.outcome:
			s.WIN:
				_intent.text = "SIGNAL CLEAR"
				_guide.text = _reward if not _reward.is_empty() else "The channel is yours."
			s.LOSE:
				_intent.text = "CONNECTION LOST"
				if s.enemy_id == "tracker_unit":
					_guide.text = _reward + " Travel to avoid a fight next time."
				else:
					_guide.text = _reward + " " + (_lesson if _lesson != "" else "Save Catch for a heavy hit and use Surge to cancel the next one.")
			s.FLED:
				_intent.text = "SLIPPED AWAY"
				_guide.text = "You got away with all your credits."


func _telegraph() -> void:
	var forecast := preload("res://scripts/nightline/forecast.gd").read(_session)
	_upcoming.text = forecast.upcoming
	_intent.text = forecast.intent
	_guide.text = forecast.guide


func _bar_to(bar: ProgressBar, capacity: int, hp: int, prev: int) -> void:
	bar.max_value = capacity
	var old: Tween = bar.get_meta("movement") if bar.has_meta("movement") else null
	if old and old.is_valid(): old.kill()
	if GameState.reduced_motion or hp == prev or _session.turn == 0:
		bar.value = hp
	else:
		bar.value = prev
		var animation := bar.create_tween()
		bar.set_meta("movement",animation)
		animation.tween_property(bar,"value",hp,.19).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)


func _command(host: Node, title: String, key: String, callback: Callable, strong := false, height := 81) -> Button:
	var btn := Print.button(host,title,_once.bind(_token,callback),strong,height)
	btn.name = key
	btn.size_flags_horizontal = SIZE_EXPAND_FILL
	btn.add_theme_font_size_override("font_size",24 if strong else 23)
	return btn


func _once(version: int, action: Callable) -> void:
	if visible and _session and version == _token and not get_meta("animating_out",false):
		_token += 1
		action.call()


func _render_actions(state: String) -> void:
	_token += 1
	Print.clear(_actions)
	var s := _session
	if state == "done":
		if _gear_drop != "" and GameState.gear.get("rig","") != _gear_drop and int(GameData.GEAR[_gear_drop].cyber) > int(GameState.gear_stat("rig","cyber")):
			var diff := int(GameData.GEAR[_gear_drop].cyber)-int(GameState.gear_stat("rig","cyber"))
			var prefix := "+" if diff > 0 else ""
			var offer := "Equip %s   /   %s%d attack" % [GameData.GEAR[_gear_drop].name,prefix,diff]
			var slot := _command(_actions,offer,"EquipDrop",_equip_drop,false,86)
			Product.on_button(slot,_gear_drop,62)
		if s.outcome == s.LOSE and s.enemy.get("practice",false):
			_command(_actions,"Rematch","Rematch",_rematch,true,89)
			_command(_actions,"Back to the street","Continue",_on_continue,false,80)
			return
		_command(_actions,"Continue","Continue",_on_continue,true,89)
		return
	var programs := CombatSessionScript.available_programs(GameState.inventory,GameState.botnet_size)
	if state == "program":
		for entry: Dictionary in programs:
			var effect: Dictionary = entry.combat
			var detail := "%d damage" % effect.get("damage",0)
			if effect.has("heal"): detail = "Restore %d HP" % effect.heal
			if effect.has("flee_bonus"): detail = "Boost escape"
			if entry.id == "botnet_flood": detail += "   /   Burn %d bots" % ceili(GameState.botnet_size*.5)
			var use := _command(_actions,"%s   /   %s" % [entry.name,detail],"Use_"+entry.id,_on_run_program.bind(entry),false,67)
			Product.on_button(use,entry.id,49)
			use.disabled = (effect.has("flee_bonus") and not s.enemy.get("flee",true)) or (effect.has("heal") and s.player_hp == s.player_max)
		_command(_actions,"Back","Back",_render_actions.bind("choose"),false,66)
		return
	var row := Print.row(_actions,10)
	var strike := _command(row,"Strike   /   %d damage%s" % [s.strike," !" if s.spike else ""],"Strike",_on_exploit,true,95)
	Art.button(strike,"energy",32,UITheme.INK)
	var guard := "Catch   /   Take %d" % s.catch_damage() if s.can_catch() else ("Catch   /   Resting" if s.guarded else "Can’t catch this")
	if s.can_catch() and s.siphon():
		guard = "Siphon   /   +%d HP" % s.catch_heal() if s.catch_heal() > 0 else "Siphon   /   Stop shield"
	elif s.can_catch() and s.hijack():
		guard = "Hijack   /   +%d charge" % mini(s.FULL-s.charge,2)
	var parry := _command(row,guard,"Catch",_on_firewall,false,95)
	parry.disabled = not s.can_catch()
	Art.button(parry,"gear",32,UITheme.INK)
	if not parry.disabled: Print.paint(parry,UITheme.MINT)
	var ready := s.charge == s.FULL
	var words := "Surge   /   %d damage + interrupt" % s.surge_damage() if ready else "Surge   /   Needs 3 charge"
	if ready and s.surge_heal() > 0:
		words = "Surge   /   %d damage   +%d HP   + interrupt" % [s.surge_damage(),s.surge_heal()]
	var special := _command(_actions,words,"Surge",_on_surge,ready,81)
	special.disabled = not ready
	Art.button(special,"radio",34,UITheme.INK)
	if ready: Print.paint(special,UITheme.MAGENTA)
	_support()
	var menu := Print.row(_actions)
	var inventory := _command(menu,"Programs   /   %d" % programs.size(),"Programs",_on_program,false,72)
	inventory.disabled = programs.is_empty()
	var chance := s.escape_chance()
	var leave := _command(menu,"Exit locked" if chance == 0 else "Escape   /   %d%%" % roundi(chance*100),"Exit",_on_jack_out,false,72)
	leave.disabled = chance == 0
	Navigation.horizontal(row)
	Navigation.horizontal(menu)


func _support() -> void:
	var s := _session
	var offer := CombatSessionScript.Team.offer(s)
	if offer.is_empty(): return
	var role := Print.row(_actions)
	var face := Print.image(role,Print.face(s.helper),Vector2(76,76))
	face.size_flags_vertical = SIZE_SHRINK_CENTER
	var title: String = s.helper.capitalize()+"  ×1   /   "+offer.title
	if offer.ready and not offer.get("flee",false): title += " + interrupt"
	var call := _command(role,title,"TeamUp",_on_cover.bind(s.helper,s.turn),false,81)
	call.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	call.accessibility_name = title+". Once this fight."
	call.disabled = not offer.ready
	if offer.ready: Print.select(call,true)


func _on_cover(who: String, turn: int) -> void:
	var hp := _session.enemy_hp
	if not _session.cover(who,turn):
		_render_actions("choose")
		return
	var damage := hp-_session.enemy_hp
	_art.impact("surge" if damage>0 else "catch",damage)
	Audio.sfx("link")
	_post_move()


func _equip_drop() -> void:
	GameState.equip_gear(_gear_drop)
	_guide.text = "%s equipped. Your attack is now %d." % [GameData.GEAR[_gear_drop].name,GameState.total_cyber_attack()]
	_render_actions("done")


func _on_surge() -> void:
	if _session.charge < 3: return
	_art.impact("surge",_session.surge_damage())
	Audio.sfx("surge")
	_session.player_surge()
	_post_move()


func _on_exploit() -> void:
	# Record only alternatives the player could actually have selected at
	# that instant. After the move the forecast belongs to a different turn.
	var s := _session
	var n := s.turn + 1
	if s.charge == s.FULL and s.incoming > 0:
		_lesson = "Turn %d. Surge was ready. It would have stopped %d damage." % [n,s.incoming]
	elif s.can_catch() and (s.intent == "ddos" or s.critical or s.incoming >= s.player_hp):
		_lesson = "Turn %d. Catch would have cut that hit from %d damage to %d." % [n,s.incoming,s.catch_damage()]
	elif s.guarded and s.intent == "ddos":
		_lesson = "Turn %d. Catch was recovering. Save it for the Flood." % n
	_art.impact("strike",_session.strike)
	Audio.sfx("hit")
	_session.player_exploit()
	_post_move()


func _on_firewall() -> void:
	_art.impact("catch",0)
	Audio.sfx("parry")
	_session.player_firewall()
	_post_move()


func _on_program() -> void:
	if CombatSessionScript.available_programs(GameState.inventory, GameState.botnet_size).is_empty():
		_session._log("> no combat programs loaded.")
		_render()
		return
	_render_actions("program")


func _on_run_program(entry: Dictionary) -> void:
	if entry.id == "botnet_flood":
		var payload := GameState.consume_botnet_flood()
		if not payload.get("ok", false):
			_session._log("> botnet flood unavailable.")
			_render()
			_render_actions("choose")
			return
		_session._log("> you burn %d bots into a synchronized flood." % int(payload.burn))
		_session.player_program(payload.combat, payload.name)
	else:
		if not GameState.consume_item(entry.id):
			_render_actions("choose")
			return
		_session.player_program(entry.combat, entry.name)
	_post_move()


func _on_jack_out() -> void:
	_session.player_jack_out()
	_post_move()


# After any resolved move, refresh the view and branch on the outcome.
func _post_move() -> void:
	_render()
	# A gauntlet phase may have swapped the enemy mid-fight: refresh the name and
	# punch in a boss-burst + sting for the new arrival.
	if not _session.phase_banner.is_empty():
		var pb: Dictionary = _session.phase_banner
		_session.phase_banner = {}
		if pb.has("sting"):
			Audio.sfx(pb.sting)
		_show_boss_burst(pb.get("title", ""), pb.get("subtitle", ""))
	if _session.outcome == _session.ONGOING:
		_render_actions("choose")
	else:
		Audio.sfx("escape" if _session.outcome==_session.FLED else ("win" if _session.outcome==_session.WIN else "lose"))
		_apply_outcome()
		_render()  # loot/penalty lines were appended to the log
		_render_actions("done")


func _on_continue() -> void:
	if _session == null or _session.outcome == _session.ONGOING or get_meta("animating_out",false): return
	if _transition and _transition.is_valid(): _transition.kill()
	if _burst and _burst.is_valid(): _burst.kill()
	_boss_burst.hide()
	set_meta("animating_in",false)
	var closed_enemy_id: String = _session.enemy_id
	var closed_outcome: String = _session.outcome
	# Drop the combat track and bring the district ambience back.
	if _combat_audio:
		Audio.music(_prev_music)
		_combat_audio = false
		_prev_music = ""
	set_meta("animating_out", true)
	if not GameState.reduced_motion:
		var tw := create_tween().set_parallel(true)
		tw.tween_property(self, "modulate:a", 0.0, 0.16)
		tw.tween_property(self, "scale", Vector2(1.018, 1.018), 0.16).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN)
		await tw.finished
	else:
		await get_tree().process_frame
	visible = false
	scale = Vector2.ONE
	modulate.a = 1.0
	set_meta("animating_out", false)
	GameState.unlock_ui()
	_session = null
	closed.emit(closed_enemy_id, closed_outcome)


# --- outcome / rewards --------------------------------------------------------

func _apply_outcome() -> void:
	if _outcome_applied: return
	_outcome_applied = true
	var work = preload("res://scripts/work_system.gd")
	var job: Dictionary = work.find(GameState,GameState.work_battle)
	work.finish_combat(GameState,_session.enemy_id,_session.outcome)
	if not job.is_empty() and _session.outcome == _session.WIN and job.enemy==_session.enemy_id:
		var pending: Dictionary = work.find(GameState,job.uid)
		if pending.is_empty():
			_reward = "Contract paid   +$%d" % int(job.cash)
		elif pending.step != job.step:
			_reward = "%s secured  /  %s" % [pending.get("cargo","Case"),pending.objective]
	match _session.outcome:
		_session.WIN:
			_award_loot()
			if _session.enemy_id == "tracker_unit" and GameState.trace_active:
				GameState.defeat_trace()
		_session.LOSE:
			if _session.enemy_id == "tracker_unit" and GameState.trace_active:
				# Settle at the last move. Closing the game before Continue
				# must never change a win or allow a loss to be dodged.
				var risk := GameState.bust_cost()
				GameState.lose_trace_fight()
				_reward = "Lost %s. Heat is now 50." % risk.stake
			else:
				_apply_loss()
		_session.FLED:
			_session._log("> you slipped the net. no reward, no scars.")

	GameState.save_game()


func _award_loot() -> void:
	var loot: Dictionary = _session.enemy.get("loot", {})
	var parts: Array[String] = []
	var cash_range: Array = loot.get("cash", [0, 0])
	var cash := randi_range(int(cash_range[0]), int(cash_range[1]))
	if cash > 0:
		GameState.add_cash(cash)
		parts.append("+$%d" % cash)
	var xp := int(loot.get("xp", 0))
	if xp > 0:
		GameState.add_xp(xp)
		parts.append("+%d XP" % xp)
	var rep := int(loot.get("rep", 0))
	if rep > 0:
		GameState.add_rep(rep)
		parts.append("+%d REP" % (rep + int(GameState.background == "face")))
	if loot.has("gear"):
		var gear_id: String = loot.gear
		var fresh := GameState.grant_gear(gear_id)
		_gear_drop = gear_id
		parts.append("%s%s" % [GameData.GEAR[gear_id].name,"" if fresh else " owned"])
	if loot.has("item"):
		var item_id: String = loot.item
		if GameState.inventory.get(item_id, 0) <= 0:
			GameState.add_item(item_id)
			parts.append(GameData.ITEMS[item_id].name)
	if loot.get("heat_clear", false):
		GameState.heat = 0
		GameState.stats_changed.emit()
		parts.append("heat cleared")
	if _session.enemy_id == "riot":
		GameState.cafe_riot_beaten = true
		parts.append("R10T fled to the bay")
	elif _session.enemy_id == "r10t":
		GameState.r10t_beaten = true
		Audio.sfx("riot_down")
		_session._log("> R10T's avatar detonates into corrupted light.")
		_show_boss_burst("R10T DOWN", "rival process terminated")
	elif _session.enemy_id == "r10t_final":
		GameState.r10t_finale_won = true
		if _session._gauntlet and not GameState.crew_boss_defeated("deep_marrow"):
			GameState.mark_crew_boss_defeated("deep_marrow")
			_gear_drop = GameData.ENEMIES.deep_marrow.loot.gear
			GameState.grant_gear(_gear_drop)
			parts.append(GameData.GEAR[_gear_drop].name)
		Audio.sfx("riot_down")
		_session._log("> R10T comes apart on the deck. The R10T Root Key clatters loose.")
		_show_boss_burst("R10T DOWN", "his root key is yours")
	elif _session.enemy_id == "trunk":
		GameState.mark_game_beaten()
		Audio.sfx("riot_down")
		_session._log("> THE TRUNK's core cracks — but it won't die until you wipe it.")
		_show_boss_burst("TRUNK BREACHED", "drive the key home")
	elif _session.enemy.get("crew", "") == "r10t":
		Audio.sfx("crew_down")
		GameState.mark_crew_boss_defeated(_session.enemy_id)
		_session._log("> %s drops out of R10T's channel. The crew just got quieter." % _session.enemy.name)
	if not parts.is_empty():
		_reward = "   /   ".join(parts)
	GameState.quest_changed.emit()
	GameState.save_game()
	_session._log(_reward)


func _apply_loss() -> void:
	if _session.enemy.get("practice",false):
		_reward = "Cash and data safe."
		return
	# Lose one stolen_data if you have it, else ~25% cash.
	if GameState.inventory.get("stolen_data", 0) > 0:
		GameState.consume_item("stolen_data")
		_reward = "Lost one stolen data packet."
	else:
		var lost := int(GameState.cash * 0.25)
		if lost > 0:
			GameState.add_cash(-lost)
			_reward = "Lost $%d during the escape." % lost
		else:
			_reward = "You got away empty-handed."
	GameState.save_game()
