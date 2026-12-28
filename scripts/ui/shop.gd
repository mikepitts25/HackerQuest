extends Panel
## One shelf at a time. Browsing and setting a savings goal never spend cash.
## The Market preserves the equipped build when buying a new piece of gear.
const Work := preload("res://scripts/work_system.gd")
const Product := preload("res://scripts/nightline/product.gd")
const Inspection := preload("res://scripts/nightline/inspection.gd")
const Print := preload("res://scripts/nightline/print.gd")
const DEPTS := ["UPGRADES","RIGS","FIREWALLS","IMPLANTS","SUPPLIES","STYLE","TROPHIES","SELL"]
const SLOTS := {"rig":"RIGS","implant":"IMPLANTS","firewall":"FIREWALLS"}

var _shelf := "UPGRADES"
var _rows: VBoxContainer
var _cash: Label
var _summary: Label
var _scroll: ScrollContainer
var _buttons := {}
var _prioritize := ""
var _version := 0
var _inspection: Panel
var _alert: Label


func _ready() -> void:
	theme = UITheme.theme()
	add_theme_stylebox_override("panel",UITheme.surface(0,UITheme.INK))
	var col := Print.column(Print.frame(self,23,750),12)
	var top := Print.row(col,18)
	Print.label(top,"PAWN SHOP",46,UITheme.PAPER,UITheme.DISPLAY)
	Print.space(top)
	_cash = Print.label(top,"",36,UITheme.MINT,UITheme.STRONG)
	var picture := Print.image(col,Print.scene(1),Vector2(0,116))
	picture.name = "Market"
	var categories := GridContainer.new()
	categories.columns = 4
	categories.add_theme_constant_override("h_separation",8)
	categories.add_theme_constant_override("v_separation",8)
	col.add_child(categories)
	for key: String in DEPTS:
		var b := Print.button(categories,key,_browse.bind(key),false,70)
		b.size_flags_horizontal = SIZE_EXPAND_FILL
		b.add_theme_font_override("font",UITheme.HEAD)
		b.add_theme_font_size_override("font_size",22)
		_buttons[key] = b
	_summary = Print.label(col,"",22,UITheme.MUTED,UITheme.STRONG,true)
	_alert = Print.label(col,"",23,UITheme.GOLD,UITheme.STRONG,true)
	_alert.visible=false
	_scroll = ScrollContainer.new()
	_scroll.follow_focus = true
	_scroll.size_flags_vertical = SIZE_EXPAND_FILL
	_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_scroll.scroll_deadzone = 13
	col.add_child(_scroll)
	_rows = Print.column(_scroll,10)
	Print.button(col,"Back to city",close_shop,false,78)
	GameState.stats_changed.connect(_refresh)


func open() -> void:
	if visible: return
	GameState.lock_ui()
	show()
	Navigation.push(self)
	_prioritize = Work.goal_info(GameState).get("id","")
	# Show the next prerequisite at the top even if the player targeted a more
	# expensive machine. The goal itself remains visible and unchanged.
	if _prioritize == "" and GameState.active_contract != "":
		var target: String = GameData.CONTRACTS[GameState.active_contract].target
		if GameState.max_cpu < GameData.TARGETS[target].cpu_cost:
			for id in ["used_laptop","ram_upgrade","workstation","server_rack","quantum_rig"]:
				if not GameState.owned(id):
					_prioritize = id
					break
	while _prioritize in GameData.UPGRADES:
		var req: String = GameData.UPGRADES[_prioritize].req
		if req == "" or GameState.owned(req): break
		_prioritize = req
	_browse(SLOTS[GameData.GEAR[_prioritize].slot] if GameData.GEAR.has(_prioritize) else "UPGRADES")


func close_shop() -> void:
	if not visible: return
	_version += 1
	_close_case()
	hide()
	GameState.unlock_ui()


func _input(event: InputEvent) -> void:
	if visible and Navigation.page()==self and event.is_action_pressed("ui_cancel"):
		close_shop()
		get_viewport().set_input_as_handled()


func _browse(category: String) -> void:
	_shelf = category
	_scroll.scroll_vertical = 0
	_refresh()


func _refresh() -> void:
	if not visible: return
	_version += 1
	_close_case()
	_alert.visible=false
	_cash.text = "$%d" % GameState.cash
	for key in _buttons:
		Print.paint(_buttons[key],UITheme.MINT if key == _shelf else Color("15303e"))
		if key != _shelf:
			for prop in ["font_color","font_hover_color","font_pressed_color","font_focus_color"]:
				_buttons[key].add_theme_color_override(prop,UITheme.TEXT)
	Print.clear(_rows)
	var goal := Work.goal_info(GameState)
	var stats := GameState.combat_stats()
	_summary.text = "%d HP     %d ATK     %d DEF     %d MAX CPU     %d REP" % [stats.integrity,stats.attack,stats.defense,GameState.max_cpu,GameState.reputation]
	if not goal.is_empty():
		_summary.text += "\nSaving for %s   /   %s" % [goal.name,"Ready to buy" if goal.shortfall==0 else "$%d to go" % goal.shortfall]
	match _shelf:
		"UPGRADES":
			for id in _sorted(GameData.UPGRADES): _upgrade(id)
		"SUPPLIES":
			for id in GameData.CONSUMABLES:
				var entry: Dictionary = GameData.CONSUMABLES[id]
				_row(id,entry.name,"%s\nOwned   %d" % [entry.desc,GameState.inventory.get(id,0)],"$%d" % entry.price,GameState.cash < entry.price,"buy_consumable")
		"STYLE":
			for id in GameData.COSMETICS: _style(id)
		"SELL":
			for id in GameState.inventory:
				if not GameState.is_junk_item(id): continue
				var item: Dictionary = GameData.ITEMS[id]
				var price := int(round(item.price*GameState.hustle_mult()))
				_row(id,item.name,"%d in bag" % GameState.inventory[id],"SELL   $%d" % price,false,"sell_item")
			if _rows.get_child_count() == 0:
				Print.label(Print.box(_rows),"Your bag has no scrap to sell. Check the salvage piles in the Market.",25,UITheme.TEXT,UITheme.BODY,true)
		_:
			for id in _sorted(GameData.GEAR):
				var gear: Dictionary = GameData.GEAR[id]
				var store: String = "TROPHIES" if gear.get("crew_drop",false) else SLOTS[gear.slot]
				if _shelf == store: _gear(id)


func _sorted(catalog: Dictionary) -> Array:
	var ids := catalog.keys()
	if ids.has(_prioritize):
		ids.erase(_prioritize)
		ids.push_front(_prioritize)
	return ids


func _upgrade(id: String) -> void:
	var u: Dictionary = GameData.UPGRADES[id]
	var owned := GameState.owned(id)
	var locked: bool = u.req != "" and not GameState.owned(u.req)
	var desc: String = u.desc
	if locked: desc += "\nBuy %s first." % GameData.UPGRADES[u.req].name
	var text := _cost(owned,locked,u.price)
	_row(id,u.name,desc,text,owned or locked or GameState.cash<u.price,"buy_upgrade",not owned)


func _gear(id: String) -> void:
	var g: Dictionary = GameData.GEAR[id]
	var desc := Work.equipment_text(id,GameState)
	var owned := GameState.owns_gear(id)
	var equipped: bool = GameState.gear.get(g.slot,"")==id
	var tier := int(g.get("status_req",0))
	var trophy: bool = g.get("crew_drop",false)
	var locked := GameState.status_index()<tier or trophy
	if trophy:
		for enemy in GameData.ENEMIES.values():
			if enemy.get("loot",{}).get("gear","") == id:
				desc = ("Earned from %s" if owned else "Defeat %s") % enemy.name + "\n" + desc
				break
	elif locked and not owned:
		desc += "\nRequires %d REP." % GameData.STATUS_RANKS[tier].rep
	var text := ("EQUIPPED" if equipped else "EQUIP") if owned else ("TROPHY" if trophy else _cost(false,locked,g.price))
	var action := "equip_gear" if owned else "buy_gear"
	_row(id,g.name,desc,text,equipped or (not owned and (locked or GameState.cash < g.price)),action,not owned and not trophy)


func _style(id: String) -> void:
	var item: Dictionary = GameData.COSMETICS[id]
	var tier := int(item.get("status_req",0))
	var desc: String = item.desc
	var owned := GameState.owns_cosmetic(id)
	if item.get("earned",false) and not owned:
		var source := {"jacket_arcade":"ARCADE","coat_conductor":"STATIONS","hat_conductor":"BELLS"}
		_row(id,item.name,item.desc,source.get(id,"PRIZE"),true,"")
		return
	var worn := GameState.is_wearing(id)
	var locked := GameState.status_index() < tier
	if locked and not owned: desc += "\nRequires %d REP." % GameData.STATUS_RANKS[tier].rep
	var text := ("WEARING" if worn else "WEAR") if owned else ("FREE" if item.price==0 else _cost(false,locked,item.price))
	var action := "equip_cosmetic" if owned else "buy_cosmetic"
	_row(id,item.name,desc,text,worn or (not owned and (locked or GameState.cash<item.price)),action)


func _cost(owned: bool, locked: bool, price: int) -> String:
	return "OWNED" if owned else ("LOCKED   $%d" % price if locked else "$%d" % price)


func _entry(id: String) -> Dictionary:
	for shelf: Dictionary in [GameData.GEAR,GameData.UPGRADES,GameData.CONSUMABLES,GameData.COSMETICS,GameData.ITEMS]:
		if shelf.has(id):return shelf[id]
	return {}


func _row(id: String, title: String, detail: String, label: String, locked: bool, action: String, can_target := false) -> void:
	var active := GameState.purchase_goal == id and can_target
	var featured := active or _prioritize == id
	var bar := Print.row(Print.box(_rows,UITheme.GLASS,14,UITheme.GOLD if featured else Color.TRANSPARENT),14)
	if action!="sell_item":
		Product.inspect_button(bar,id,title,_inspect.bind(_version,id,detail,label,locked,action))
	var info := Print.column(bar,4)
	Print.label(info,title,26,UITheme.PAPER,UITheme.STRONG,true)
	Print.label(info,detail,23,UITheme.TEXT,UITheme.BODY,true)
	var options := Print.column(bar,8)
	options.size_flags_horizontal = SIZE_SHRINK_END
	options.size_flags_vertical = SIZE_SHRINK_CENTER
	options.custom_minimum_size.x = 168
	var button := Print.button(options,label,_purchase.bind(_version,id,action))
	button.name = "Buy_"+id
	button.accessibility_name = label+" "+title
	button.disabled = locked
	if not locked: Print.paint(button,UITheme.GOLD if featured else UITheme.MINT)
	if can_target:
		var target := Print.button(options,"CLEAR GOAL" if active else "SAVE FOR THIS",_save_for.bind(_version,"" if active else id))
		target.accessibility_name=("Clear goal for " if active else "Save for ")+title
		target.add_theme_font_size_override("font_size",20)


func _close_case() -> void:
	if is_instance_valid(_inspection) and _inspection.visible: _inspection.close()
	_inspection=null


func _inspect(version: int, id: String, detail: String, label: String, locked: bool, action: String) -> void:
	if not visible or _version!=version or (is_instance_valid(_inspection) and _inspection.visible): return
	var entry := _entry(id)
	var cost := -1
	if action.begins_with("buy") and not entry.get("crew_drop",false) and not entry.get("earned",false):
		cost=int(entry.price)
		var verb := "Buy and wear" if id in GameData.COSMETICS else "Buy"
		label=("%s    /    $%d" % [verb,cost]) if not locked else "Locked    /    $%d" % cost
		if not locked and cost==0: label="Wear for free"
		elif locked and GameState.cash<cost: label="Need    /    $%d" % cost
	var commit := _purchase.bind(version,id,action) if not locked else Callable()
	_inspection=Inspection.new()
	add_child(_inspection)
	_inspection.open(id,entry,detail,label,cost,commit)


func _warning(text: String) -> void:
	if is_instance_valid(_inspection) and _inspection.visible:
		_inspection.warning(text)
	else:
		_alert.visible=true
		_alert.add_theme_color_override("font_color",UITheme.CORAL)
		_alert.text=text


func _purchase(version: int, id: String, action: String) -> void:
	if not visible or _version!=version or action=="": return
	var next_look := action in ["buy_cosmetic","equip_cosmetic"]
	var before := GameState.cash
	var change := func(next: Node) -> void:
		match action:
			"buy_gear": next.buy_gear(id)
			"equip_gear": next.equip_gear(id)
			"buy_upgrade": next.buy_upgrade(id)
			"buy_cosmetic": next.buy_cosmetic(id)
			"equip_cosmetic": next.equip_cosmetic(id)
			"sell_item": next.sell_item(id)
			"buy_consumable": next.buy_consumable(id)
	if not GameState.commit_reward(change):
		_warning("Escape the trace first." if GameState.trace_active else "Couldn’t save. Check free space and retry. Nothing spent.")
		return
	if next_look: GameState.cosmetics_changed.emit()
	var changed := before!=GameState.cash
	Audio.sfx("cash" if changed else "link")
	var entry := _entry(id)
	var amount := absi(before-GameState.cash)
	var note: String
	if action=="buy_gear":
		note="%s bought. Choose Equip to use it." % entry.name
	elif action=="sell_item":
		note="%s sold.    +$%d" % [entry.name,amount]
	elif action=="buy_consumable":
		note="%s    /    %d in bag" % [entry.name,GameState.inventory.get(id,0)]
	elif action=="buy_upgrade":
		note="%s installed." % entry.name
	else:
		note="%s equipped." % entry.name
	_alert.visible=true
	_alert.add_theme_color_override("font_color",UITheme.MINT)
	_alert.text=note
	# A sale or purchase rebuilds the shelf. Return focus to the same
	# object instead of whichever department came first.
	var same := _rows.find_child("Inspect_"+id,true,false)
	if same: Navigation.push(self,same)


func _save_for(version: int, id: String) -> void:
	if not visible or _version!=version:return
	if not GameState.commit_reward(func(next: Node) -> void: Work.set_goal(next,id)):
		_warning("Couldn’t save this goal. Try again.")
		return
	GameState.jobs_changed.emit()
