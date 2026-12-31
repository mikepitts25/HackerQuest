extends Control
## A visual front end for the existing simulated laptop. The optional roll and
## the classic shell share one resolution path. Verified patches use Line.send.
const Line := preload("res://scripts/nightline/line.gd")
const Print := preload("res://scripts/nightline/print.gd")
const Art := preload("res://scripts/ui/signal_art.gd")
const Journey := preload("res://scripts/nightline/journey.gd")
const Ticket := preload("res://scripts/nightline/transmission.gd")

var console: Panel
var selected := ""
var _detail: VBoxContainer
var _entries: VBoxContainer
var _scroll: ScrollContainer
var _stats: Label
var _notice: Label
var _taking := false
var _story: Control
var _banner: TextureRect
var _post := ""
var _outcome := UITheme.MINT
var _menu: Button


func setup(shell: Panel) -> void:
	console = shell
	name = "SignalDesk"
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	Print.background(self)
	var stack := Print.column(Print.frame(self,22),10)
	var nav := Print.row(stack)
	Art.badge(nav,"terminal",40,UITheme.MINT)
	Print.label(nav,"SIGNAL DESK",40,UITheme.PAPER,UITheme.DISPLAY)
	Art.rail(nav,false,UITheme.MINT)
	_menu = Print.button(nav,"Commands",console.show_commands,false,66)
	Print.button(nav,"Exit",console.close_terminal,false,66).custom_minimum_size.x = 95
	_stats = Print.label(stack,"",23,UITheme.MINT,UITheme.HEAD,true)
	_stats.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_banner = Print.image(stack, Print.scene(0), Vector2(0,161))
	Art.brackets(_banner)
	_notice = Print.label(stack,"",23,UITheme.MINT,UITheme.STRONG,true)
	_detail = Print.column(Print.box(stack, UITheme.GLASS,14,UITheme.MINT),7)
	var section := Print.row(stack)
	Print.label(section,"SITES",24,UITheme.PAPER,UITheme.HEAD)
	Art.rail(section,false,UITheme.MINT)
	Print.label(section,"One connection per site each day",20,UITheme.MUTED)
	_scroll = ScrollContainer.new()
	_scroll.follow_focus = true
	_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_scroll.scroll_deadzone = 12
	stack.add_child(_scroll)
	_entries = Print.column(_scroll,9)


func recommended() -> String:
	var next := Journey.recommended_site(GameState)
	return next if next != "" else str(GameData.TARGETS.keys()[0])


func open(first := true) -> void:
	if first or selected == "":
		selected = recommended()
		_scroll.scroll_vertical = 0
		_post = ""
	show()
	refresh()


func refresh() -> void:
	if not is_visible_in_tree() or selected == "" or not is_instance_valid(_entries):
		return
	Print.clear(_detail)
	Print.clear(_entries)
	_stats.text = "CPU  %d/%d      ENERGY  %d/%d      HEAT  %d      REP  %d      $%d" % [GameState.cpu,GameState.max_cpu,GameState.energy,GameState.max_energy,GameState.heat,GameState.reputation,GameState.cash]
	var target: Dictionary = GameData.TARGETS[selected]
	var site := Line.site(GameState,selected)
	_banner.texture = Print.scene(site.index)
	_banner.custom_minimum_size.y = minf(270,161+maxf(0,(size.y-1280)*.24))
	_notice.visible = _post != ""
	_notice.text = _post
	_notice.add_theme_color_override("font_color",_outcome)
	var done := GameState.exploited.has(selected)
	var area: String = GameData.DISTRICTS[target.district].name
	var header := Print.row(_detail)
	Print.label(header,Journey.display(selected),30,UITheme.PAPER,UITheme.STRONG,true)
	Print.label(header,area.to_upper(),21,UITheme.MINT,UITheme.HEAD)
	if done:
		_linked(target)
	else:
		_preview(target,site)
	# Connected entries stay accessible for the collection action. Very late
	# sites can be inspected even before reaching their rank.
	var active: String = GameData.CONTRACTS.get(GameState.active_contract,{}).get("target","")
	var order := GameData.TARGETS.keys()
	if active in order:
		order.erase(active)
		order.push_front(active)
	for id: String in order:
		var t: Dictionary = GameData.TARGETS[id]
		var linked := GameState.exploited.has(id)
		var ready := Line.site_block(GameState,id).is_empty()
		var tint := UITheme.GOLD if id == selected else Color.TRANSPARENT
		var row := Print.row(Print.box(_entries,UITheme.KEY if id == selected else UITheme.WELL,9,tint),10)
		var copy := Print.column(row,2)
		var flag := "Contract  /  " if active == id else ""
		Print.label(copy,flag+Journey.display(id),23,UITheme.TEXT if ready or linked else UITheme.MUTED,UITheme.STRONG,true)
		var note := "%d CPU   /   $%d – %d" % [t.cpu_cost,t.payout_min,t.payout_max]
		if linked: note = "Connected  /  Income linked" if GameState.botted.has(id) else "Connected  /  Income available"
		elif not ready: note = Line.site_block(GameState,id)
		elif GameState.line_drafts.has(id) and not GameState.line_drafts[id].is_empty(): note = "Patch in progress  /  " + note
		Print.label(copy,note,20,UITheme.MINT if linked else UITheme.MUTED,UITheme.BODY,true)
		var choose := Print.button(row,"Selected" if id == selected else "Inspect",_select.bind(id),false,68)
		choose.name = "Select_" + id
		choose.custom_minimum_size.x = 129
		choose.disabled = id == selected


func _preview(t: Dictionary, site: Dictionary) -> void:
	var reason := Line.site_block(GameState,selected)
	var patch := Line.program(site)
	var q := Line.quote(GameState,site,patch)
	var extra := patch.limit - int(patch.file.limit)
	var boost := "   /   +%d patch slot%s" % [extra,"" if extra==1 else "s"] if extra>0 else ""
	if extra>0 and extra==site.spare and GameState.tide.get("partner","")=="rook":
		boost = "   /   +1 slot from Rook" if extra==1 else "   /   +%d slots with Rook" % extra
	Print.label(_detail,t.desc,21,UITheme.TEXT,UITheme.BODY,true)
	if reason != "":
		Print.label(_detail,reason,24,UITheme.CORAL,UITheme.STRONG,true)
		Print.label(_detail,"1 energy  /  %d CPU  /  $%d – %d" % [t.cpu_cost,t.payout_min,t.payout_max],21,UITheme.MUTED,UITheme.BODY,true)
		return
	Print.label(_detail,"1 energy   /   %d CPU   /   $%d – %d%s" % [t.cpu_cost,t.payout_min,t.payout_max,boost],23,UITheme.GOLD,UITheme.STRONG,true)
	Print.label(_detail,"Choose low Heat or full pay. Run free tests before sending for +%d REP." % q.rep,22,UITheme.TEXT,UITheme.BODY,true)
	var success := GameState.heat_gain(t.heat)
	var failure := GameState.heat_gain(ceili(float(t.heat)*.5))
	var risk := "a trace" if int(t.heat) >= GameState.high_risk_hack_heat_threshold() or failure+GameState.heat>=100 else "+%d heat" % failure
	var chance := int(round(console._chance(t)*100))
	var text := "Roll for +%d REP and +%d heat. A miss costs the same resources and triggers %s." % [1+int(GameState.background=="face"),success,risk]
	Print.label(_detail,text,20,UITheme.CORAL if risk=="a trace" or success+GameState.heat>=100 else UITheme.MUTED,UITheme.BODY,true)
	var bar := Print.row(_detail)
	var resume: bool = not GameState.line_drafts.get(selected,[]).is_empty()
	var draw := Print.button(bar,"Resume patch" if resume else "Hack file",_patch_file.bind(selected),true,79)
	draw.name = "HackFile"
	draw.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var roll := Print.button(bar,"Roll    %d%%" % chance,_roll.bind(selected),false,79)
	roll.name = "Roll"
	roll.custom_minimum_size.x = 189


func _linked(t: Dictionary) -> void:
	var caption := "Linked to your botnet" if GameState.botted.has(selected) else "Add %d to your botnet" % t.botnet_value
	Print.label(_detail,caption,22,UITheme.MINT,UITheme.STRONG,true)
	if not GameState.botted.has(selected):
		var heat := GameState.heat_gain(2)
		var btn := Print.button(_detail,"Link income   /   1 CPU   /   +%d heat" % heat,_bot.bind(selected),false,69)
		btn.disabled = GameState.cpu < 1
		btn.name = "Link"
	if GameState.botnet_size > 0:
		var amount := GameState.botnet_size * 2
		if GameState.owned("desk_setup"):
			amount = roundi(amount*1.5)
		var gain := GameState.heat_gain(maxi(1,GameState.botnet_size/3))
		var collect := Print.button(_detail,"Collect $%d   /   1 CPU   /   +%d heat" % [amount,gain],_collect,false,67)
		collect.disabled = GameState.cpu < 1
	var next := recommended()
	if next != selected and Line.site_block(GameState,next).is_empty():
		Print.button(_detail,"Next   /   "+Journey.display(next),_select.bind(next),true,73)


func _select(id: String) -> void:
	selected = id
	_post = ""
	Audio.sfx("click")
	refresh()
	_focus_patch()


func _focus_patch() -> void:
	# The detail row was rebuilt. Returning to the selected file must not
	# put a resource-spending roll or income link under a second press.
	if Navigation.page()!=console or not is_visible_in_tree() or GameState.trace_active: return
	var entry := _detail.find_child("HackFile",true,false) as Button
	if entry: entry.grab_focus()


func _patch_file(id: String) -> void:
	if id != selected or _taking or GameState.trace_active or Line.site_block(GameState,id) != "":
		return
	_taking = true
	_story = Ticket.new()
	console.add_child(_story)
	_story.closed.connect(_returned)
	_story.open(Line.site(GameState,id))


func _returned(complete: bool) -> void:
	_story = null
	_taking = false
	refresh()
	if not complete: _focus_patch()


func _roll(id: String) -> void:
	if id != selected or _taking or GameState.trace_active or Line.site_block(GameState,id) != "":
		return
	_taking = true
	var balance := GameState.cash
	var heat := GameState.heat
	console._cmd_exploit(id)
	var won := GameState.exploited.has(id)
	_post = ("Connected   /   +$%d" % [GameState.cash-balance] if won else "Missed   /   No payout") + "   /   +%d heat" % (GameState.heat-heat)
	_outcome = UITheme.MINT if won else UITheme.CORAL
	_taking = false
	GameState.save_game()
	refresh()


func _bot(id: String) -> void:
	if id == selected and not GameState.trace_active:
		console._cmd_install_bot(id)
		GameState.save_game()
		refresh()


func _collect() -> void:
	if GameState.trace_active: return
	var balance := GameState.cash
	console._cmd_collect()
	_post = "Collected $%d" % (GameState.cash - balance)
	_outcome = UITheme.MINT
	GameState.save_game()
	refresh()
