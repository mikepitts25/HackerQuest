extends "res://tests/portrait_test.gd"
## Give every product a counter visit. A preview must be observational,
## including when the item is locked or the display already owns it.
const Product := preload("res://scripts/nightline/product.gd")
const Data := preload("res://scripts/game_data.gd")
var shop: Node
var appearance := 0


func _snapshot() -> Dictionary:
	var record := {}
	for key: String in gs.PERSISTED: record[key]=gs.get(key)
	return record.duplicate(true)


func _escape() -> void:
	for down in [true,false]:
		var event := InputEventKey.new()
		event.keycode=KEY_ESCAPE
		event.pressed=down
		root.push_input(event,true)
		await process_frame
	await wait_n()


func _inspect(id: String) -> bool:
	var original := _snapshot()
	var save := FileAccess.get_file_as_bytes(gs.SAVE_PATH)
	var origin := button(shop,"Inspect_"+id)
	if not await press("Inspect_"+id,shop):return false
	await wait_n()
	var detail: Node = shop._inspection
	if not ok(is_instance_valid(detail) and detail.visible,"Inspect "+id):return false
	ok(root.gui_get_focus_owner()==detail._back and root.get_node("Navigation").page()==detail,id+" defaults to Back")
	ok(detail._comparison.text.length()>0,"Useful forecast for "+id)
	var scroll: ScrollContainer = detail.find_child("DetailScroll",true,false)
	ok(scroll.get_v_scroll_bar().max_value<=scroll.size.y+2,"Fits "+id+" detail")
	audit(detail,id)
	if id in ["hat_conductor","coat_conductor","track_gold","hoodie_red"]:
		var look: Node3D = detail._stand._model
		ok(look.get_node("Body").scale.x>1. and look.get_node("Body/Head").material_override is ShaderMaterial,"Fitting room preserves build and makeup for "+id)
		ok(not look.get_node("AnimationPlayer").is_playing(),"Quiet fitting room with reduced motion")
		var prev := look.rotation.y
		await press("TurnRight",detail)
		ok(not is_equal_approx(look.rotation.y,prev),"Preview rotates "+id)
		await press("TurnLeft",detail)
		ok(is_equal_approx(look.rotation.y,prev),"Rotation returns "+id)
	if id=="coat_conductor":
		ok(detail._action.disabled and detail._action.text=="STATIONS","Coat is a station reward")
	if id=="hat_conductor":ok(detail._action.disabled and detail._action.text=="BELLS","Hat earned through bells")
	if id in ["used_laptop","rig_breaker","fw_black","imp_ghost","patch_kit","rig_trunkneedle","coat_conductor","hoodie_red"]:
		await snap("market_"+id)
	ok(original==_snapshot() and save==FileAccess.get_file_as_bytes(gs.SAVE_PATH),"Viewing and rotating cannot change "+id)
	await _escape()
	ok(shop.visible and gs.is_ui_locked() and not is_instance_valid(shop._inspection),"Single back closes just the product")
	ok(root.gui_get_focus_owner()==origin,"Returns to the same shelf position "+id)
	return true


func _collection() -> void:
	var total := 0
	var used := {}
	for key: String in shop.DEPTS:
		if key=="SELL":continue
		if not await press(key,shop):return
		var ids := []
		for part in shop._rows.find_children("Inspect_*","Button",true,false):
			ids.append(part.name.trim_prefix("Inspect_"))
		ok(ids.size()>0,"Shelf is populated "+key)
		audit(shop,key)
		if key in ["STYLE","IMPLANTS","TROPHIES"]:await snap("shelf_"+key)
		for id in ids:
			total+=1
			if id not in Data.COSMETICS:
				var art := Product.illustration(id)
				if not ok(art!=null,"Tile for "+id):return
				var stamp := art.atlas.resource_path+"/"+str(art.region)
				ok(not used.has(stamp),id+" has its own illustration")
				used[stamp]=true
			if not await _inspect(id): return
	ok(total==Data.UPGRADES.size()+Data.GEAR.size()+Data.COSMETICS.size()+Data.CONSUMABLES.size(),"Inspected entire catalog")
	ok(used.size()==32,"All 32 illustrations reached")
	print("INSPECTED ",total," PRODUCTS WITH ",used.size()," THUMBNAILS")


func _purchase() -> void:
	root.size=Vector2i(392,852)
	await wait_n()
	if not await press("UPGRADES",shop):return
	var before := _snapshot()
	if not await press("Inspect_used_laptop",shop):return
	var detail: Panel=shop._inspection
	ok(detail._comparison.text.contains("0   →   6"),"Laptop previews the real capacity")
	var save := FileAccess.get_file_as_bytes(gs.SAVE_PATH)
	if not ok(DirAccess.make_dir_absolute(gs.SAVE_PATH+".new")==OK,"Block staged purchase"):return
	await press("UseOffer",detail)
	ok(DirAccess.remove_absolute(gs.SAVE_PATH+".new")==OK,"Allow writes")
	ok(_snapshot()==before and save==FileAccess.get_file_as_bytes(gs.SAVE_PATH),"Failed sale is invisible to economy and disk")
	if not ok(detail.visible and detail._alert.text.contains("save"),"Keep a failed purchase open"):return
	await snap("market_retry")
	var token: int=shop._version
	if not await press("UseOffer",detail):return
	ok(gs.cash==before.cash-100 and gs.has_computer and gs.max_cpu==6,"Laptop benefit delivered")
	shop._purchase(token,"used_laptop","buy_upgrade")
	ok(gs.cash==before.cash-100,"Cannot replay old button")
	await wait_n()
	ok(shop.visible and not is_instance_valid(shop._inspection),"Purchase returns to catalog")
	if not await press("Inspect_ram_upgrade",shop):return
	ok(shop._inspection._comparison.text.contains("6   →   10"),"CPU exactly matches prior one")
	await snap("market_ram")
	if not await press("UseOffer",shop._inspection):return
	ok(gs.max_cpu==10,"Delivered new CPU cap")
	for id in ["workstation","server_rack","quantum_rig","desk_setup","vpn","battery","hoverboard","maglev_board"]:
		if not await press("Inspect_"+id,shop):return
		if id=="desk_setup": ok(shop._inspection._comparison.text.contains("Income"),"Preview sleep income on an active shift")
		if id=="maglev_board": ok(shop._inspection._comparison.text.contains("160%   →   220%"),"Motor speeds")
		if not await press("UseOffer",shop._inspection):return
		ok(gs.owned(id),"Installed "+id)
	ok(gs.max_cpu==48 and gs.max_energy==14 and is_equal_approx(gs.street_speed_multiplier(),2.2),"Machine, battery and vehicle capacities")
	if not await press("RIGS",shop):return
	var original: Dictionary=gs.gear.duplicate()
	if not await press("Inspect_rig_breaker",shop):return
	var text: String=shop._inspection._comparison.text
	ok(text.contains("0   →   7") and text.contains("0%   →   15%"),"Equipment preview includes work income")
	if not await press("UseOffer",shop._inspection):return
	ok(gs.owns_gear("rig_breaker") and gs.gear==original,"A purchase respects your loadout")
	if not await press("Inspect_rig_breaker",shop):return
	if not await press("UseOffer",shop._inspection):return
	ok(gs.gear.get("rig")=="rig_breaker" and gs.total_cyber_attack()==7,"Equip explicitly for the advertised attack")
	if not await press("STYLE",shop):return
	if not await press("Inspect_hoodie_red",shop):return
	var bought: int=appearance
	if not await press("UseOffer",shop._inspection):return
	ok(appearance==bought+1 and gs.is_wearing("hoodie_red"),"Real outfit refreshes on purchase once")
	if not await press("SUPPLIES",shop):return
	for id in Data.CONSUMABLES:
		if not await press("Buy_"+id,shop):return
		ok(gs.inventory.get(id,0)==1,"Single supply purchase "+id)
	if not await press("Back to city",shop):return
	ok(gs.load_game() and gs.gear.get("rig")=="rig_breaker" and gs.is_wearing("hoodie_red") and gs.owned("quantum_rig"),"Loadout, clothes and upgrades persist")
	hud._open_bag()
	await wait_n(10)
	var bag: Control = hud._bag_modal.root
	ok(bag.visible and not shop.visible,"Opened backpack")
	var fight:=0
	for b in bag.find_children("*","Button",true,false):
		if b.text=="IN FIGHT" and b.disabled:fight+=1
	ok(fight==3,"Combat tools explain where they can be used")
	audit(bag,"backpack")
	await snap("market_bag")
	var energy: int=gs.energy
	if not await press("ItemAction_instant_noodles",bag):return
	ok(gs.inventory.get("instant_noodles",0)==0 and gs.load_game() and gs.inventory.get("instant_noodles",0)==0 and gs.energy==energy+3,"Consuming food survives reload")
	await press("Back to city",bag)
	hud.show_loadout()
	await wait_n(7)
	await snap("market_loadout")
	await press("Back to city",hud)


func scenario() -> void:
	_device="compact"
	root.size=Vector2i(360,640)
	gs.reputation=124
	gs.status_seen=gs.status_index()
	gs.energy=4
	gs.cash=75000
	gs.botnet_size=6
	gs.line_started=true
	gs.last_district="market"
	gs.reduced_motion=true
	gs.appearance.merge({"hair":"braids","frame":"broad","shadow":"lagoon","lashes":"wing"},true)
	change_scene_to_file("res://scenes/iso/iso_main.tscn")
	await scene_changed
	main=current_scene
	hud=main.hud
	shop=main.shop
	gs.cosmetics_changed.connect(func(): appearance+=1)
	await wait_n(10)
	ok(gs.save_game(),"Checkpoint")
	shop.open()
	await wait_n()
	await _collection()
	if failures>0:return
	await _purchase()
	if failures==0:print("MARKET PASSED")
