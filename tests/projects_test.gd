extends "res://tests/route_driver.gd"
## Real switches, confirmation, UI locks, payment, optional perks and reload.
const Board := preload("res://scripts/nightline/switchboard.gd")
const Works := preload("res://scripts/nightline/construction.gd")
const Line := preload("res://scripts/nightline/line.gd")
const Combat := preload("res://scripts/combat/combat_session.gd")


func scenario() -> void:
	var all_parts := 0
	var all_crew := 0
	var count := 0
	for i in 6:
		var b := Board.new(i)
		var fresh := b.tiles.duplicate()
		ok(not b.solved() and not b.rotate(b.source) and not b.rotate(-1) and not b.rotate(b.tiles.size()),"Valid switches only")
		var bad := fresh.duplicate()
		bad[b.source] = 1 if fresh[b.source]!=1 else 2
		ok(not b.restore(bad) and not b.restore([0]) and b.tiles==fresh,"Invalid restore is atomic")
		ok(b.restore(JSON.parse_string(JSON.stringify(fresh))),"JSON numbers accepted")
		var moves := 0
		while not b.solved() and moves < 120:
			if not ok(b.rotate(b.hint()),"A hint is playable"):return
			moves+=1
		ok(b.solved() and b.hint()<0 and not b.rotate(0),"Every station connects")
		ok(moves == [4,8,13,21,27,42][i],"Minimum turns, station %d" % (i+1))
		count+=moves
		all_parts+=Works.PROJECTS[i].parts
		all_crew+=Works.PROJECTS[i].crew
	print("STATIONS   /   parts ",all_parts,"   crew ",all_crew,"   total turns ",count)
	if OS.get_cmdline_user_args().has("--panels-only"):return
	gs.line_started = true
	gs.reputation = 124
	gs.status_seen = gs.status_index()
	gs.cash = 60000
	gs.has_computer = true
	gs.max_cpu = 10
	gs.cpu = 6
	gs.last_district = "plaza"
	ok(not gs.buy_cosmetic(Works.COAT),"Coat cannot be bought")
	for i in 6:
		var zone: String = Line.ORDER[i]
		ok(Works.quote(gs,i,false).error!="","Missing signal")
		gs.line_history[zone] = "V" if i%2==0 else "$"
		ok(Works.quote(gs,i,false).error!="","Station guarded")
		gs.defeated_crew_bosses.append(GameData.RIOT_CREW_BY_DISTRICT[zone])
		gs.night_bells[zone] = true
	gs.game_beaten = true
	gs.r10t_finale_won = true
	gs.cafe_riot_beaten = true
	gs.line_ending_seen = true
	gs.trace_active = true
	ok(Works.settle(gs,1,false,gs.cash)!="" and gs.line_projects.is_empty(),"No work on a trace")
	gs.trace_active = false
	var original: int = gs.cash
	for i in 6:
		ok(Works.settle(gs,i,true,gs.cash)!="","Unsolved discount rejected")
		ok(Works.settle(gs,i,false,original-1)!="","Stale bill rejected")
	ok(gs.cash==original,"Nothing spent")
	gs.cash = 30
	ok(Works.settle(gs,0,false,30)!="","No debt")
	gs.cash = original
	var choices: Dictionary = gs.line_history.duplicate(true)
	var hp: int = gs.total_integrity()
	var cooling: int = gs.heat_cooldown_per_day()
	var energy: int = gs.max_energy
	var cpu: int = gs.max_cpu
	change_scene_to_file("res://scenes/iso/iso_main.tscn")
	await scene_changed
	main = current_scene
	hud = main.hud
	await wait_n()
	var spent := 0
	for i in 6:
		var zone: String = Line.ORDER[i]
		main.go_to(zone,"night_line")
		await wait_n(9)
		await snap("before_project%d" % i)
		ok(hud._task.key=="projects","Active objective "+str(hud._task))
		if i == 0:
			main.open_relay(i)
			await wait_n()
			await snap("station_office")
			if not await press("AllStations"):return
			await snap("city_works")
		else:
			if not await press("FollowRoute"):return
		if not await press("Project%d" % i):return
		if not await press("ReviewBill"):return
		ok(root.gui_get_focus_owner()==button(current_scene,"CancelBill"),"Default to declining")
		if not await press("CancelBill"):return
		ok(gs.cash == original-spent and not gs.line_projects.has(zone),"Cancel free")
		if not await press("WireBoard"):return
		var rack: Node = current_scene.find_child("Rack",true,false)
		if not ok(is_instance_valid(rack),"Board mounted"):return
		await snap("panel%d" % i)
		if i==0:
			if not await press("HintSwitch"):return
			var first: int = rack.board.hint()
			if not await press("Switch%d" % first):return
			var draft: Array = rack.board.tiles.duplicate()
			if not await press("UndoSwitch"):return
			ok(rack.board.tiles != draft,"Undo rotated")
			if not await press("Switch%d" % first):return
			if not await press("BackToPlan"):return
			if not await press("OfficeBack"):return
			if not await press("OfficeBack"):return
			ok(not gs.is_ui_locked() and gs.load_game(),"Draft survives a normal close")
			if not await press("FollowRoute"):return
			if not await press("Project0"):return
			if not await press("WireBoard"):return
			rack = current_scene.find_child("Rack",true,false)
			ok(rack.board.tiles==draft,"Returned to saved panel")
		var moves := 0
		while not rack.board.solved() and moves < 100:
			if not await press("Switch%d"%rack.board.hint(),rack):return
			moves+=1
		if not ok(rack.board.solved(),"Power flows on "+zone):return
		ok(Works.quote(gs,i,false).error!="","Never overpay for solved work")
		if i==5:await snap("fully_lit")
		if not await press("ReviewParts"):return
		if i==0:await snap("project_confirm")
		if not await press("PayBill"):return
		spent += Works.PROJECTS[i].parts
		ok(gs.cash==original-spent and gs.line_projects.get(zone)=="wired","Discount applied once")
		ok(not gs.workbench_drafts.has(zone) and Works.settle(gs,i,true,gs.cash)!="","No duplicate awards")
		ok(gs.line_history==choices,"Station voices preserved")
		ok(main.current_district_id==zone and gs.is_ui_locked(),"Reopened stop visible")
		var stage: Node = main.world_container.get_child(0).get_node("Platform")
		ok(stage.get("reopened")==true,"Physical reopening")
		if i==5:
			await wait_n(76)
			await snap("firstlight")
			if not await press("Coat"):return
		if not await press("ExploreStation"):return
		ok(not gs.is_ui_locked(),"Street regained control")
		await snap("after_project%d" % i)
	ok(gs.total_integrity()==hp+2 and gs.heat_cooldown_per_day()==cooling+10,"Shelter and air exchange applied")
	ok(gs.max_energy==energy+2 and gs.energy==energy+2 and gs.max_cpu==cpu+3 and gs.cpu==9,"Kitchen and archive perks")
	var session := Combat.new()
	session.init(gs.combat_stats(),"byte_bully",117)
	ok(session.charge==1,"Actual combat charge")
	ok(gs.equipped.outfit==Works.COAT and gs.owns_cosmetic(Works.COAT),"Trophy worn")
	ok(gs.daybreak and main.rain.strength==0 and main._sunrise,"Dawn world")
	main.go_to("plaza","night_line")
	await wait_n(18)
	await snap("morning_plaza")
	main.go_to("drowned_quarter","night_line")
	await wait_n(7)
	ok(gs.load_game() and gs.cash==original-all_parts and gs.daybreak and gs.line_projects.size()==6 and gs.equipped.outfit==Works.COAT,"All changes in save")
	hud.show_settings()
	await wait_n()
	hud._toggle_daybreak()
	await wait_n(80)
	ok(main.rain.strength>0 and not gs.daybreak and not main._sunrise,"Return to rain")
	if not await press("Back to city"):return
	await snap("restored_at_night")
	ok(gs.load_game() and not gs.daybreak and gs.max_cpu==cpu+3,"No double stats on load")
	gs.new_game()
	ok(gs.line_projects.is_empty() and gs.workbench_drafts.is_empty() and not gs.owns_cosmetic(Works.COAT),"Fresh start")
	gs.cash = all_crew
	gs.line_history = choices
	gs.game_beaten = true
	for id in GameData.RIOT_CREW_BY_DISTRICT.values():gs.defeated_crew_bosses.append(id)
	# Block the temporary save path inside the throwaway profile. A failed
	# transaction must not consume payroll, drafts or the one-time bonus.
	var temp: String = gs.SAVE_PATH + ".new"
	if ok(DirAccess.make_dir_absolute(temp)==OK,"Set up failed save"):
		var old_energy: int = gs.max_energy
		gs.workbench_drafts.market = Board.new(1).tiles
		var bytes: PackedByteArray = FileAccess.get_file_as_bytes(gs.SAVE_PATH)
		ok(Works.settle(gs,1,false,gs.cash)!="","Write error reported")
		ok(gs.line_projects.is_empty() and gs.workbench_drafts.has("market") and gs.max_energy==old_energy and gs.cash==all_crew,"Full rollback")
		ok(FileAccess.get_file_as_bytes(gs.SAVE_PATH)==bytes,"Previous save unchanged")
		ok(DirAccess.remove_absolute(temp)==OK,"Unblock save")
	for i in 6:ok(Works.settle(gs,i,false,gs.cash)=="","Crew can do all work")
	ok(gs.cash==0 and gs.line_projects.values().count("crew")==6 and gs.owns_cosmetic(Works.COAT),"Exact crew budget and coat")
	if failures==0:print("STATION PROJECTS PASSED")
