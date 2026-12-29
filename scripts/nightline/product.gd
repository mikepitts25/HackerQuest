extends RefCounted
## A shared drawing for every appearance of an item. Load a page only
## while one of its pictures is on screen.
const Print := preload("res://scripts/nightline/print.gd")
const Work := preload("res://scripts/work_system.gd")
const KIT := ["rig_script","rig_breaker","rig_zeroday","rig_sidewalk_slicer",
	"rig_kiosk_needle","rig_tunnel_splice","rig_corpbreaker","rig_ghostroot",
	"rig_trunkneedle","fw_foam","fw_ice","fw_black",
	"imp_reflex","imp_neural","imp_ghost","used_laptop"]
const GOODS := ["battery","wifi_adapter","hoverboard","maglev_board",
	"ram_upgrade","vpn","desk_setup","workstation",
	"server_rack","quantum_rig","instant_noodles","energy_drink",
	"focus_pills","logic_bomb","patch_kit","proxy_smoke"]


static func illustration(id: String) -> AtlasTexture:
	var i := KIT.find(id)
	var sheet: Texture2D
	if i>=0:
		sheet = load("res://assets/nightline/gear.png")
	else:
		i = GOODS.find(id)
		if i<0: return null
		sheet = load("res://assets/nightline/stock.png")
	var side := sheet.get_width()/4.
	return Print._region(sheet,Rect2(side*(i%4),side*(i/4),side,side).grow(-3.))


static func tile(parent: Control, id: String, edge := 98) -> TextureRect:
	var rect := Print.image(parent,illustration(id),Vector2(edge,edge),TextureRect.STRETCH_KEEP_ASPECT_CENTERED)
	rect.name = "Art_"+id
	rect.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	return rect


static func on_button(b: Button, id: String, edge := 58) -> void:
	var art := illustration(id)
	if art==null: return
	b.icon=art
	b.expand_icon=true
	b.add_theme_constant_override("icon_max_width",edge)
	b.add_theme_constant_override("h_separation",15)


static func _comparison(label: String, old: int, future: int, unit := "") -> String:
	return "%s    %d%s   →   %d%s" % [label,old,unit,future,unit]


static func _build(preview: Node) -> Dictionary:
	var stats: Dictionary = preview.combat_stats()
	var kit := Work.gear_utility(preview)
	return {"Attack":stats.attack,"Defense":stats.defense,"HP":stats.integrity,
		"Critical chance":roundi(stats.crit*100),"Technical pay":roundi(kit.pay*100),
		"Job Heat blocked":kit.heat,"Job clues":kit.clues}


static func _upgrade(id: String, state: Node, future: Node) -> String:
	if state.owned(id): return "Installed."
	var u: Dictionary = GameData.UPGRADES[id]
	if u.req!="" and not state.owned(u.req): return "Install %s first." % GameData.UPGRADES[u.req].name
	future.cash = maxi(future.cash,u.price)
	if not future.buy_upgrade(id): return ""
	match id:
		"battery": return _comparison("Maximum energy",state.max_energy,future.max_energy)
		"hoverboard","maglev_board":
			return _comparison("Walking speed",roundi(100.*state.street_speed_multiplier()),roundi(100.*future.street_speed_multiplier()),"%")
		"vpn": return _comparison("For a 20 Heat job",state.heat_gain(20),future.heat_gain(20)," Heat")
		"wifi_adapter": return "Use More, then WiFi, to look for signals."
		"desk_setup":
			return _comparison("Reputation",state.reputation,future.reputation) + "\n" + _comparison("Income next morning",state.overnight().income,future.overnight().income)
	return _comparison("Maximum CPU",state.max_cpu,future.max_cpu)


static func _equipment(id: String, state: Node, future: Node) -> String:
	var g: Dictionary = GameData.GEAR[id]
	if state.gear.get(g.slot,"")==id: return "Already equipped.\n"+Work.equipment_text(id,state)
	var base := _build(state)
	if not future.owns_gear(id): future.grant_gear(id)
	future.equip_gear(id)
	var equipped := _build(future)
	var rows: Array[String] = []
	for key in equipped:
		if equipped[key]!=base[key]:
			rows.append(_comparison(key,base[key],equipped[key],"%" if key in ["Critical chance","Technical pay"] else ""))
	for site in GameData.TARGETS.values():
		if site.get("required_gear","")==id:
			rows.append("Up to two extra patch slots on matching files.")
			break
	if not state.owns_gear(id) and not g.get("crew_drop",false):
		rows.append("Buying adds this to your bag. Equip it to change these stats.")
	return "\n".join(rows)


static func forecast(id: String, state: Node) -> String:
	if id in GameData.COSMETICS:
		return "You’re wearing this." if state.is_wearing(id) else "Preview only. Clothing changes how you look."
	if id in GameData.CONSUMABLES:
		var count: int = state.inventory.get(id,0)
		return _comparison("In your bag",count,count+1)+"\n"+("Use Programs in a duel." if GameData.CONSUMABLES[id].has("combat") else "Use it from your bag.")
	if id not in GameData.GEAR and id not in GameData.UPGRADES: return ""
	var future: Node = state.preview_profile()
	var result := _equipment(id,state,future) if id in GameData.GEAR else _upgrade(id,state,future)
	future.free()
	return result


static func inspect_button(parent: Node, id: String, title: String, open: Callable) -> Button:
	var clothes := id in GameData.COSMETICS
	var btn := Print.button(parent,"",open,false,134)
	btn.name="Inspect_"+id
	btn.custom_minimum_size.x=110.
	btn.size_flags_vertical=Control.SIZE_SHRINK_CENTER
	btn.accessibility_name=("Try on " if clothes else "Inspect ")+title
	var face := Control.new()
	face.mouse_filter=Control.MOUSE_FILTER_IGNORE
	btn.add_child(face)
	face.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT,Control.PRESET_MODE_MINSIZE,6)
	if clothes:
		var swatch := Control.new()
		swatch.mouse_filter=Control.MOUSE_FILTER_IGNORE
		face.add_child(swatch)
		swatch.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		swatch.offset_bottom=-28.
		swatch.draw.connect(_swatch.bind(swatch,id))
	else:
		var photo := Print.image(face,illustration(id),Vector2.ZERO,TextureRect.STRETCH_KEEP_ASPECT_CENTERED)
		photo.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		photo.offset_bottom=-29.
	var caption := Print.label(face,"Try on" if clothes else "Inspect",21,UITheme.TEXT,UITheme.HEAD)
	caption.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	caption.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
	caption.offset_top=-29.
	return btn


static func _swatch(view: Control, id: String) -> void:
	var record: Dictionary = GameData.COSMETICS[id]
	var shade := Color(record.color)
	var outline := UITheme.GOLD if record.get("earned",false) else UITheme.MUTED
	var points: PackedVector2Array
	if id=="hat_none":
		view.draw_arc(Vector2(49,45),27,0.,TAU,32,outline,3,true)
		view.draw_line(Vector2(26,68),Vector2(72,22),outline,3,true)
		return
	if record.slot=="outfit":
		points=PackedVector2Array([Vector2(33,14),Vector2(16,21),Vector2(8,55),Vector2(22,61),
			Vector2(27,48),Vector2(26,78),Vector2(72,78),Vector2(71,48),Vector2(76,61),Vector2(90,55),
			Vector2(82,21),Vector2(65,14),Vector2(49,24)])
	elif record.style=="crown":
		points=PackedVector2Array([Vector2(10,27),Vector2(31,43),Vector2(49,14),Vector2(67,43),
			Vector2(88,27),Vector2(80,69),Vector2(18,69)])
	else:
		points=PackedVector2Array([Vector2(14,60),Vector2(18,33),Vector2(30,21),Vector2(55,18),
			Vector2(73,32),Vector2(78,56),Vector2(90,62),Vector2(79,70),Vector2(15,70)])
	view.draw_colored_polygon(points,shade)
	points.append(points[0])
	view.draw_polyline(points,outline,2.,true)
	if record.slot=="outfit":
		view.draw_line(Vector2(49,24),Vector2(49,78),shade.lightened(.42),3.,true)
	else:
		view.draw_line(Vector2(17,58),Vector2(78,58),shade.lightened(.47),4.,true)
