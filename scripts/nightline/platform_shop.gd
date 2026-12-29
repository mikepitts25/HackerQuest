extends RefCounted
## Content for the HUD's two existing panels. Only the next construction
## step can spend cash. The optional errands use the usual walk preview.
const Print := preload("res://scripts/nightline/print.gd")
const Salvage := preload("res://scripts/nightline/rail_salvage.gd")
const ART := ["smart_bed","espresso","vpn_rack","server_closet","potted_palm",
		"band_posters","shag_rug","neon_sign","jelly_tank","arcade_cab"]


static func repairs(panel: Dictionary, install: Callable, visit: Callable) -> void:
	var rows: VBoxContainer = panel.rows
	panel.title.text = "PLATFORM 4B    /    $%d" % GameState.cash
	var tier := GameState.platform_stage()
	var next := tier+1
	var finished := next >= GameData.PLATFORM_STAGES.size()
	var dirty := tier == 0 and not GameState.platform_clean
	var headline := "HOME   /   " + GameState.apartment_name().to_upper()
	if not finished and not dirty: headline += "    ·    %d OF 3" % tier
	Print.label(rows,headline,23,UITheme.MINT,UITheme.HEAD,true)
	if dirty:
		Print.image(rows,Print.tile(Print.Platform,0,2),Vector2(0,181))
		Print.label(rows,"Sweep out the old ticket hall and hook up the work lights. The leaks will take more work.",24,UITheme.TEXT,UITheme.BODY,true)
		var tidy := Print.button(rows,"Clear the platform   ·   Free",install.bind("clean"),true,84)
		tidy.name = "Sweep"
	if finished:
		Print.image(rows,Print.tile(Print.Platform,tier,2),Vector2(0,264))
		Print.label(rows,"The platform is back in service. The night cooks collect fresh mint at dawn.",25,UITheme.TEXT,UITheme.BODY,true)
		_totals(rows)
		_navigation(panel.root)
		return
	var id: String = GameData.PLATFORM_STAGES[next]
	var project: Dictionary = GameData.APARTMENTS[id]
	var bill := GameState.platform_quote(id)
	var card := Print.column(Print.box(rows,UITheme.GLASS,14,UITheme.GOLD),9)
	if not dirty: Print.image(card,Print.tile(Print.Platform,next,2),Vector2(0,182))
	Print.label(card,"NEXT   /   "+project.name.to_upper(),29,UITheme.GOLD,UITheme.HEAD,true)
	Print.label(card,project.desc,23,UITheme.TEXT,UITheme.BODY,true)
	var gain := "+%d max energy   ·   Lose %d more Heat overnight" % [bill.energy,bill.cool]
	if bill.income: gain += "\n+$%d per active shift" % bill.income
	Print.label(card,gain,22,UITheme.MINT,UITheme.STRONG,true)
	var label := "%s   ·   $%d" % [project.action,bill.price]
	var buy := Print.button(card,label,install.bind(id),bill.error.is_empty(),82)
	buy.name = "Repair"
	buy.disabled = not bill.error.is_empty()
	if buy.disabled: Print.label(card,bill.error,22,UITheme.GOLD,UITheme.BODY,true)
	var savings: int = project.price - bill.price
	var note := "Optional parts cut the price" if savings==0 else "$%d saved on parts" % savings
	Print.label(rows,note,23,UITheme.TEXT,UITheme.STRONG,true)
	for zone: String in Salvage.NEIGHBORS:
		var resident: Dictionary = Salvage.NEIGHBORS[zone]
		if resident.stage == id: _supply(rows,zone,resident,visit)
	if tier > 0: _totals(rows)
	_navigation(panel.root)


static func _supply(rows: Control, zone: String, person: Dictionary, visit: Callable) -> void:
	var found := GameState.rail_parts.has(zone)
	var row := Print.row(Print.box(rows,UITheme.GLASS,10),12)
	var image := Print.image(row,Print.tile(Print.Fittings,10+person.portrait,4),Vector2(78,78))
	image.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	var info := Print.column(row,3)
	Print.label(info,"%s   ·   −$%d" % [person.part,person.saving],23,UITheme.PAPER,UITheme.STRONG,true)
	Print.label(info,"%s in %s" % [person.name,GameData.DISTRICTS[zone].name],21,UITheme.MUTED,UITheme.BODY,true)
	if found:
		Print.label(row,"READY",23,UITheme.MINT,UITheme.HEAD)
	else:
		var open := GameState.district_unlocked(zone)
		var rank: int = GameData.DISTRICTS[zone].status_req
		var gate := "%d REP" % GameData.STATUS_RANKS[rank].rep
		var button := Print.button(row,"Visit" if open else gate,visit.bind(zone))
		button.custom_minimum_size.x = 107
		button.name = "Visit_"+zone
		button.accessibility_name = "Visit %s in %s" % [person.name,GameData.DISTRICTS[zone].name]
		if not open: button.accessibility_name += " at "+gate
		button.disabled = not open or GameState.trace_active


static func _totals(rows: Control) -> void:
	var words := "Station total   ·   +%d energy cap   ·   −%d Heat per night   ·   $%d per active shift" % [
		GameState.apartment_perk("max_energy"),GameState.apartment_perk("cool"),GameState.apartment_perk("income")]
	Print.label(rows,words,21,UITheme.MUTED,UITheme.BODY,true)


static func fittings(panel: Dictionary, install: Callable) -> void:
	var rows: VBoxContainer = panel.rows
	panel.title.text = "FURNISH 4B    /    $%d" % GameState.cash
	Print.label(rows,"%d Style   ·   +%d REP per active shift" % [GameState.style_score(),GameState.style_rep_per_day()],25,UITheme.MINT,UITheme.STRONG,true)
	Print.label(rows,"Every 30 Style earns 1 REP. Fittings stay through every repair.",21,UITheme.MUTED,UITheme.BODY,true)
	for id: String in ART:
		var item: Dictionary = GameData.FURNITURE[id]
		var owned := GameState.owns_furniture(id)
		var locked: bool = GameState.status_index() < item.status_req
		var row := Print.row(Print.box(rows,UITheme.GLASS,12),11)
		var picture := Print.image(row,Print.tile(Print.Fittings,ART.find(id),4),Vector2(86,86))
		picture.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		var info := Print.column(row,4)
		Print.label(info,item.name,24,UITheme.PAPER,UITheme.STRONG,true)
		Print.label(info,item.desc,21,UITheme.TEXT,UITheme.BODY,true)
		var detail := "+%d Style" % item.style
		if not owned and locked: detail += "   ·   Needs %d REP" % GameData.STATUS_RANKS[item.status_req].rep
		Print.label(info,detail,21,UITheme.MINT if owned else UITheme.GOLD,UITheme.BODY,true)
		var caption := "Owned" if owned else "$%d" % item.price
		var buy := Print.button(row,caption,install.bind(id))
		buy.name = "Install_"+id
		buy.accessibility_name = "%s   %s" % [item.name,caption]
		buy.custom_minimum_size.x = 116
		buy.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		buy.disabled = owned or locked or GameState.cash<item.price or GameState.trace_active
	_navigation(panel.root)


static func _navigation(page: Control) -> void:
	# A disabled repair and a scrolled-off Visit button can sit between
	# two enabled actions. Give the D-pad the same order as keyboard Tab.
	var enabled: Array[Button] = []
	for control: Button in page.find_children("*","Button",true,false):
		if control.visible and not control.disabled: enabled.append(control)
	for i in enabled.size():
		var current := enabled[i]
		current.focus_neighbor_top = current.get_path_to(enabled[maxi(i-1,0)])
		current.focus_neighbor_bottom = current.get_path_to(enabled[mini(i+1,enabled.size()-1)])
