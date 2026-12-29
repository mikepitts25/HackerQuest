extends "res://tests/route_driver.gd"
## Simulate a failed disk write without touching permissions or exhausting
## storage. A blocked temp filename leaves the old save readable.
const Line := preload("res://scripts/nightline/line.gd")
const Lost := preload("res://scripts/nightline/lost_property.gd")
var old_bytes: PackedByteArray
var before := {}
var events: Array[String] = []
var notices: Array[String] = []

func profile() -> Dictionary:
	var result := {}
	for key: String in gs.PERSISTED: result[key] = gs.get(key)
	return result.duplicate(true)


func block() -> bool:
	if not ok(gs.save_game(),"Checkpoint before failure"):return false
	old_bytes = FileAccess.get_file_as_bytes(gs.SAVE_PATH)
	before = profile()
	events.clear()
	notices.clear()
	return ok(DirAccess.make_dir_absolute(gs.SAVE_PATH+".new")==OK,"Block temp file")


func check_block(tag: String) -> void:
	ok(DirAccess.remove_absolute(gs.SAVE_PATH+".new")==OK,"Restore writes")
	ok(FileAccess.get_file_as_bytes(gs.SAVE_PATH)==old_bytes,"Old save preserved "+tag)
	ok(profile()==before and not gs.trace_active,"No changes to live profile "+tag)
	ok(events.is_empty(),"No HUD, XP, or chase callbacks "+tag+" "+str(events))
	ok(notices.size()==1 and notices[0].contains("save"),"Only a storage warning "+tag)


func scenario() -> void:
	gs.stats_changed.connect(func() -> void: events.append("hud"))
	gs.quest_changed.connect(func() -> void: events.append("quest"))
	gs.toast.connect(func(message: String,_ink: Color) -> void: notices.append(message))
	gs.leveled_up.connect(func() -> void: events.append("level"))
	gs.trace_started.connect(func(_reason:String,_seconds:float) -> void: events.append("chase"))
	gs.line_started = true
	gs.last_district = "plaza"
	gs.heat = 95
	gs.xp = gs.xp_needed()-1
	gs.reputation = 2
	change_scene_to_file("res://scenes/iso/iso_main.tscn")
	await scene_changed
	main=current_scene
	hud=main.hud
	await wait_n(9)
	if not await press("ActionButton"): return
	var t:=main.get_node("UILayer/Transmission")
	if not await compile_patch(t,"$"): return
	if not block():return
	if not await press("Send",t):return
	check_block("first fare and rank")
	ok(not t._sent and t.patch.passed and t._guide.text.contains("save") and not t.is_in_group("line_receipt"),"Error is visible and route still editable")
	ok(not gs.owns_gear("rig_script") and gs.line_history.is_empty(),"No deck or ticket from failed send")
	await snap("send_retry")
	if not await press("Send",t):return
	ok(t._sent and gs.line_history.get("plaza")=="$" and gs.owns_gear("rig_script"),"Successful retry")
	ok(events.count("level")==1 and events.count("chase")==1 and gs.trace_active and gs.status_seen==gs.status_index(),"Publish rank, level and chase once on retry")
	var record: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(gs.SAVE_PATH))
	ok(record.cash==gs.cash and record.level==gs.level and record.line_history==gs.line_history and record.heat==100,"Complete reward visible on disk")
	if not await press("Continue",t):return
	await wait_n(7)
	gs.escape_trace()
	await wait_n(8)
	gs.add_cash(120)
	if not ok(gs.buy_upgrade("used_laptop"),"Buy a real laptop"):return
	gs.heat = 0
	var link:=Line.site(gs,"parking_meter_node")
	var program:=Line.program(link)
	for i in program.completion(): program.stage(i)
	if not ok(program.run(),"Validated before blocking IO"):return
	var taps:=program.record()
	if not block():return
	ok(Line.send(gs,link,taps).has("error"),"Desk reports failure")
	check_block("daily site")
	if not ok(not Line.send(gs,link,taps).has("error") and gs.total_hacks==1,"Desk retry credits once"):return
	gs.line_history.market="V"
	gs.line_history.underpass="V"
	gs.night_bells={"plaza":true,"market":true}
	if not block():return
	ok(not gs.recover_bell("underpass"),"No collection confirmation")
	check_block("third bell")
	ok(gs.recover_bell("underpass") and gs.owned_pets.count("cat")==1,"One companion after retry")
	gs.energy=gs.max_energy
	if not block():return
	ok(not Lost.rent(gs),"No rental on error")
	check_block("café rent")
	if not ok(Lost.rent(gs),"Rental succeeds after space is free"):return
	var item:=Lost.answer(gs)
	if not block():return
	var failure:=Lost.return_item(gs,gs.day,item)
	ok(failure.get("retry",false),"Correct object remains selectable on error")
	check_block("lost property")
	var done:=Lost.return_item(gs,gs.day,item)
	ok(done.get("gain",0)==70 and gs.cafe_hacked.size()==2,"Exactly two booths on retry")
	if failures==0:print("REWARD CHECKPOINTS PASSED")
