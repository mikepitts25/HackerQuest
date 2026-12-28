extends Control
## Free play at Extra Life. A record is a replayable tape kept on this
## operator's save slot. Leaving the cabinet banks the current hand.
const Run := preload("res://scripts/nightline/one_credit.gd")
const Print := preload("res://scripts/nightline/print.gd")
const Product := preload("res://scripts/nightline/product.gd")
const Forecast := preload("res://scripts/nightline/forecast.gd")
const Plate := preload("res://scripts/nightline/fight_plate.gd")
const PINK := Color("ff90b3")
const POSTER := preload("res://assets/nightline/arcade.png")

var _active := false
var _root: VBoxContainer
var _run: Run
var _best: Run
var _mode := ""
var _high := false
var _won_jacket := false
var _portrait: Plate
var _prompt: Label
var _next: Label
var _hint: Label
var _reply: Label
var _meters := {}
var _charge: Label
var _strike: Button
var _catch: Button
var _surge: Button


func open() -> void:
	name = "OneCredit"
	_active = true
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	GameState.lock_ui()
	Print.background(self,Color("14142c"))
	_root = Print.column(Print.frame(self,28,686),13)
	Audio.sfx("ui_open")
	var record := Run.new()
	if record.restore(GameState.arcade_record) and record.finished() and record.score() == GameState.arcade_best:
		_best = record
	var saved := Run.new()
	if saved.restore(GameState.arcade_draft):
		_run = saved
		_show_hand()
	else:
		_attract()


func _page(mode: String, heading: String, close := "Leave") -> void:
	_mode = mode
	Print.clear(_root)
	var row := Print.row(_root)
	Print.label(row,heading,26,PINK,UITheme.HEAD,true)
	var back := Print.button(row,close,_leave)
	back.name = "LeaveArcade"
	back.custom_minimum_size.x = 135


func _poster() -> void:
	var art := Print.image(_root,POSTER,Vector2(0,164))
	art.size_flags_vertical = SIZE_EXPAND_FILL


func _attract() -> void:
	_page("lobby","EXTRA LIFE     /     FREE PLAY")
	_poster()
	Print.label(_root,"ONE CREDIT",82,UITheme.PAPER,UITheme.DISPLAY)
	var signboard := Print.column(Print.box(_root,UITheme.GLASS,18,PINK),9)
	Print.label(signboard,"SIX RIVALS    /    ONE HEALTH BAR",29,PINK,UITheme.HEAD,true)
	Print.label(signboard,"Pick an upgrade after each win. Beat all six to take home the Star Bomber.",27,UITheme.PAPER,UITheme.STRONG,true)
	Print.label(signboard,"Your gear, cash and energy stay safe. Clear the last round for bonus points based on health and speed.",23,UITheme.TEXT,UITheme.BODY,true)
	Print.label(_root,"BEST    %06d" % GameState.arcade_best,32,UITheme.MINT,UITheme.HEAD)
	if _best:
		Print.button(_root,"Chase your best   /   Same deck",_start.bind(_best.deck)).name = "RaceBest"
	var go := Print.button(_root,"Start a run",_start,true,95)
	go.name = "StartRun"
	Navigation.push(self,go)


func _start(deck := -1) -> void:
	if not _active or _mode not in ["lobby","finish"]: return
	if deck < 0:
		var random := RandomNumberGenerator.new()
		random.randomize()
		deck = random.randi_range(0,2147483647)
	_run = Run.new()
	_run.start(deck)
	_high = false
	_won_jacket = false
	GameState.arcade_draft = _run.snapshot()
	Audio.sfx("crew_sting")
	_show_hand()


func _show_hand() -> void:
	if _run.finished():
		_finish()
	elif _run.choosing():
		_upgrade()
	else:
		_duel()


func _meter(color: Color, who: String) -> void:
	var column := Print.column(_root,4)
	var row := Print.row(column)
	var caption := Print.label(row,who,28,color,UITheme.HEAD,true)
	var amount := Print.label(row,"",24,UITheme.PAPER,UITheme.STRONG)
	var bar := ProgressBar.new()
	bar.show_percentage = false
	bar.custom_minimum_size.y = 18
	for key in ["background","fill"]:
		var ink := StyleBoxFlat.new()
		ink.bg_color = color if key == "fill" else Color("443e5e")
		bar.add_theme_stylebox_override(key,ink)
	column.add_child(bar)
	_meters[who] = {"amount":amount,"bar":bar,"caption":caption}


func _fill(who: String, amount: int, maximum: int) -> void:
	var line: Dictionary = _meters[who]
	line.amount.text = "%d / %d HP" % [amount,maximum]
	line.bar.max_value = maximum
	line.bar.value = amount


func _duel() -> void:
	_page("fight","ONE CREDIT     /     %d OF 6" % (_run.wins+1),"Save & exit")
	_meters.clear()
	_meter(PINK,"rival")
	_portrait = Plate.new()
	_portrait.size_flags_vertical = SIZE_EXPAND_FILL
	_portrait.custom_minimum_size.y = 142.
	_portrait.clip_contents = true
	_root.add_child(_portrait)
	_reply = Print.label(_root,"",22,UITheme.TEXT,UITheme.STRONG,true)
	_reply.custom_minimum_size.y = 54.
	var info := Print.column(Print.box(_root,Color("282343"),15,PINK),6)
	var row := Print.row(info,7)
	_prompt = Print.label(row,"",27,UITheme.PAPER,UITheme.HEAD,true)
	_next = Print.label(row,"",22,PINK,UITheme.HEAD)
	_hint = Print.label(info,"",24,UITheme.TEXT,UITheme.BODY,true)
	_hint.custom_minimum_size.y = 98
	_meter(UITheme.MINT,"YOU")
	_charge = Print.label(_root,"",23,UITheme.MINT,UITheme.HEAD,true)
	var controls := Print.row(_root)
	_strike = _move(controls,"Strike","s",UITheme.GOLD)
	_catch = _move(controls,"Catch","c",UITheme.MINT)
	_surge = _move(_root,"Surge","x",PINK)
	_render()
	Navigation.horizontal(controls)
	Navigation.push(self,_strike)


func _move(where: Control, tag: String, key: String, color: Color) -> Button:
	var btn := Print.button(where,"",_act.bind(key),false,94)
	btn.name = tag
	btn.size_flags_horizontal = SIZE_EXPAND_FILL
	Print.paint(btn,color)
	return btn


func _render() -> void:
	var s := _run.duel
	_meters.rival.caption.text = s.enemy.name.to_upper()
	_fill("rival",s.enemy_hp,s.enemy_max)
	_fill("YOU",s.player_hp,s.player_max)
	_portrait.pose(s.enemy_id,s._enemy_guard)
	var guide := Forecast.read(s,true)
	_prompt.text = guide.intent
	_next.text = guide.upcoming
	_hint.text = guide.guide
	_reply.text = "Score %d     /     %d moves" % [_run.score(),_run.moves] if not s.turn else s.action_text+"    ·    "+s.reply_text
	_charge.text = "CHARGE    %d / 3       •       ATK   %d       •       DEF   %d" % [s.charge,s.atk,s.def]
	_strike.text = "Strike   /   %d damage%s" % [s.strike," !" if s.spike else ""]
	_catch.disabled = not s.can_catch()
	if _catch.disabled:
		_catch.text = "Catch   /   Resting" if s.guarded else "Can’t catch this"
	elif s.hijack():
		_catch.text = "Hijack   /   Block Lock"
	elif s.siphon():
		_catch.text = "Siphon   /   +%d HP" % s.catch_heal() if s.catch_heal() else "Siphon   /   Block heal"
	else:
		_catch.text = "Catch   /   Take %d" % s.catch_damage()
	_surge.disabled = s.charge < s.FULL
	_surge.text = "Surge   /   Needs 3 charge" if _surge.disabled else "Surge   /   %d damage + interrupt" % s.surge_damage()
	var focus := get_viewport().gui_get_focus_owner()
	if focus in [_catch,_surge] and focus.disabled: _strike.grab_focus()


func _act(key: String) -> void:
	if not _active or _mode not in ["fight","upgrade"]: return
	var old_hp := _run.duel.enemy_hp
	if not _run.act(key): return
	GameState.arcade_draft = _run.snapshot()
	if _run.finished():
		_finish()
	elif _run.choosing():
		Audio.sfx("link")
		_upgrade()
	elif _mode == "upgrade":
		Audio.sfx("collar")
		_duel()
	else:
		Audio.sfx({"s":"hit","x":"surge","c":"parry"}[key])
		_render()
		_portrait.impact({"s":"strike","x":"surge","c":"catch"}[key],old_hp-_run.duel.enemy_hp)


func _upgrade() -> void:
	_page("upgrade","ROUND %d CLEAR     /     %d PTS" % [_run.wins,_run.score()],"Save & exit")
	var next: String = Run.RIVALS[_run.wins]
	var plate := Plate.new()
	plate.clip_contents = true
	plate.custom_minimum_size.y = 126.
	plate.size_flags_vertical = SIZE_EXPAND_FILL
	_root.add_child(plate)
	plate.pose(next,false)
	Print.label(_root,"UP NEXT    /    "+GameData.ENEMIES[next].name.to_upper(),29,PINK,UITheme.HEAD,true)
	Print.label(_root,"%d HP LEFT    /    %d MOVES" % [_run.hp,_run.moves],35,UITheme.PAPER,UITheme.HEAD,true)
	if _best and _best.deck == _run.deck and _best.splits.size() >= _run.wins:
		var split: Dictionary = _best.splits[_run.wins-1]
		Print.label(_root,"Your record here     %d HP    /    %d moves" % [split.hp,split.moves],23,UITheme.MINT,UITheme.STRONG,true)
	Print.label(_root,"PICK ONE",52,UITheme.GOLD,UITheme.DISPLAY)
	Print.label(_root,"You gain 2 attack and 2 defense each round. Choose a bonus before the next fight.",24,UITheme.TEXT,UITheme.BODY,true)
	var power := _option("rig_ghostroot","a","Overdrive","+%d attack for this run" % Run.POWER,UITheme.GOLD)
	_option("fw_ice","d","Plating","+%d defense for this run" % Run.ARMOR,UITheme.MINT)
	_option("patch_kit","h","Spare cell","Heal %d HP and start with 2 charge next round" % mini(Run.PATCH,Run.MAX_HP-_run.hp),PINK)
	Navigation.push(self,power)


func _option(icon: String, key: String, title: String, effect: String, color: Color) -> Button:
	var btn := Print.button(_root,title+"\n"+effect,_act.bind(key),false,126)
	btn.name = "Upgrade_"+key
	btn.alignment = HORIZONTAL_ALIGNMENT_LEFT
	btn.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	btn.accessibility_name = title+". "+effect
	Product.on_button(btn,icon,82)
	Print.paint(btn,color)
	return btn


func _finish() -> void:
	_high = _run.score() > GameState.arcade_best
	_won_jacket = _run.won() and not GameState.owns_cosmetic(Run.JACKET)
	if not GameState.commit_reward(func(next: Node) -> void:
		if _high:
			next.arcade_best = _run.score()
			next.arcade_record = _run.snapshot()
		if _won_jacket: next.owned_cosmetics.append(Run.JACKET)
		next.arcade_draft = {}
	):
		_save_error()
		return
	if _high: _best = _run
	Audio.sfx("win" if _run.won() else "lose")
	_results()


func _results() -> void:
	_page("finish","EXTRA LIFE     /     %d OF 6 CLEAR" % _run.wins)
	var victory := _run.won()
	if victory:
		var stand := preload("res://scripts/nightline/turntable.gd").new()
		stand.open(_root,4)
		preload("res://scripts/nightline/operator.gd").dress(stand._model,GameState.skin_tone,Run.JACKET,GameState.equipped.hat,GameState.appearance)
	else:
		_poster()
	Print.label(_root,"PERFECT RUN" if victory and _run.hp == Run.MAX_HP else ("ALL CLEAR" if victory else "GAME OVER"),61,UITheme.PAPER,UITheme.DISPLAY,true)
	var score := Print.row(_root)
	Print.label(score,"%06d" % _run.score(),48,UITheme.GOLD,UITheme.HEAD,true)
	Print.label(score,"NEW BEST" if _high else "BEST  %06d" % GameState.arcade_best,27,UITheme.MINT,UITheme.HEAD)
	if victory:
		Print.label(_root,"6,000 clear  +  %d HP bonus  +  %d speed bonus" % [_run.hp*5,maxi(0,60-_run.moves)*10],23,UITheme.TEXT,UITheme.BODY,true)
		var worn := GameState.is_wearing(Run.JACKET)
		var wear := Print.button(_root,"Wearing Star Bomber" if worn else ("Prize   /   Wear Star Bomber" if _won_jacket else "Wear Star Bomber"),_wear)
		wear.name = "WearPrize"
		wear.disabled = worn
		if not worn: Print.paint(wear,PINK)
	else:
		Print.label(_root,"%s stopped you after %d moves. Catch heavy hits. A Surge cancels their move." % [_run.duel.enemy.name,_run.moves],25,UITheme.TEXT,UITheme.BODY,true)
	var retry := Print.button(_root,"Retry the same deck",_start.bind(_run.deck),true,86)
	retry.name = "RetryDeck"
	Print.button(_root,"Shuffle and play",_start).name = "Shuffle"
	Navigation.push(self,retry)


func _wear() -> void:
	if _mode != "finish" or not GameState.owns_cosmetic(Run.JACKET): return
	if GameState.commit_reward(func(next: Node) -> void: next.equipped.outfit = Run.JACKET):
		GameState.cosmetics_changed.emit()
		Audio.sfx("collar")
		_results()
	else:
		find_child("WearPrize",true,false).text = "Couldn’t save    /    Try again"


func _save_error() -> void:
	_page("error","SAVE UNAVAILABLE")
	_poster()
	Print.label(_root,"RUN ON HOLD",53,UITheme.PAPER,UITheme.DISPLAY,true)
	Print.label(_root,"Your run is still in memory. Retry to save it to this operator before closing the game.",26,UITheme.TEXT,UITheme.BODY,true)
	var retry := Print.button(_root,"Retry save",_retry_save,true)
	retry.name = "RetrySave"
	Navigation.push(self,retry)


func _retry_save() -> void:
	if _mode != "error": return
	if _run.finished(): _finish()
	elif GameState.save_game(): _leave()


func _input(event: InputEvent) -> void:
	if _active and event.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled()
		_leave()


func _leave() -> void:
	if not _active: return
	if _mode in ["fight","upgrade"] and not GameState.save_game():
		_save_error()
		return
	_active = false
	hide()
	GameState.unlock_ui()
	queue_free()


func _exit_tree() -> void:
	if _active and is_instance_valid(GameState): GameState.unlock_ui()
