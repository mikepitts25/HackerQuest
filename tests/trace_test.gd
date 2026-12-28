extends "res://tests/route_driver.gd"
## Escape from the chase, read tactical risk without a timer, exercise a real
## win/loss, and inspect the saved outcome BEFORE the player taps Continue.
func scenario() -> void:
	gs.reduced_motion = true
	gs.line_started = true
	gs.line_history = {"plaza":"V"}
	gs.last_district = "plaza"
	gs.cash = 501
	gs.botnet_size = 3
	change_scene_to_file("res://scenes/iso/iso_main.tscn")
	await scene_changed
	main = current_scene
	hud = main.hud
	await wait_n()
	if not await press("QuestsButton"):return
	if not await press("BellSearch"):return
	if not await press("Bell_plaza"):return
	ok(main.trail.tracking(),"Optional trail in progress")
	var outfit: Dictionary = gs.appearance.duplicate()
	if not await press("MoreButton"):return
	if not await press("EditLook"):return
	if not await press("Shuffle"):return
	gs.force_trace("heat_max")
	await wait_n(15)
	ok(not hud.has_node("EditOperator") and gs.appearance==outfit and not gs.is_ui_locked(),"A chase closes an uncommitted edit and releases the street")
	ok(hud._task.key=="escape" and hud._guide.text=="Travel","Trace takes priority")
	ok(gs.trace_duration()==30. and gs.trace_seconds_left<30. and gs.trace_seconds_left>29.,"Clock live")
	await snap("pursuit")
	if not await press("ReviewTrace"):return
	var remaining: float = gs.trace_seconds_left
	await snap("trace_warning")
	var page := main.get_node_or_null("UILayer/TraceReview")
	if not ok(page and gs.is_ui_locked(),"Briefing mounted"):return
	ok(root.gui_get_focus_owner()==button(page,"LeaveNow"),"Escape is the default")
	ok(remaining==gs.trace_seconds_left and gs.bust_cost().stake=="$251 and 2 bots","Paused during review and exact odd split")
	if not await press("BackToChase"):return
	ok(gs.trace_active and not gs.is_ui_locked() and gs.trace_seconds_left<remaining,"Return to chase")
	if not await press("FollowRoute"):return
	ok(main.current_district_id=="home" and not gs.trace_active and gs.heat==75 and gs.cash==501 and gs.botnet_size==3,"Direct escape")
	gs.relaxed_trace = true
	gs.force_trace("high_risk_fail")
	await wait_n()
	ok(gs.trace_seconds_left>89.,"Extended escape mode")
	if not await press("ReviewTrace"):return
	if not await press("LeaveNow"):return
	ok(main.current_district_id=="plaza" and not gs.trace_active and gs.heat==75 and gs.cash==501,"Escape from review")
	for strong in [false,true]:
		if strong:
			gs.gear = {"rig":"rig_trunkneedle","firewall":"fw_black","implant":"imp_ghost"}
		var xp: int = gs.xp
		var level: int = gs.level
		var threshold: int = gs.xp_needed()
		var money: int = gs.cash
		var bots: int = gs.botnet_size
		gs.force_trace("heat_max")
		await wait_n()
		if not await press("ReviewTrace"):return
		if not await press("StandGround"):return
		var duel: Node = main.combat
		var s = duel._session
		if not ok(duel.visible and s.enemy_id=="tracker_unit","Live trace duel"):return
		remaining = gs.trace_seconds_left
		for i in 45:
			if s.outcome!="ongoing":break
			ok(remaining==gs.trace_seconds_left,"No lost time during duel")
			if not await press("Strike",duel):return
			await wait_n()
		ok(not gs.trace_active and not hud._dialog_panel.visible,"No second penalty dialog")
		var disk: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(gs.SAVE_PATH))
		if strong:
			ok(s.outcome=="win" and gs.heat==0 and gs.cash==money and gs.botnet_size==bots,"Win and retain balance")
			ok(gs.xp==(xp+45)%threshold and disk.heat==0 and disk.xp==gs.xp and disk.level==level+int(xp+45>=threshold),"Win and level carry paid on disk")
			await snap("patrol_won")
		else:
			ok(s.outcome=="lose" and gs.heat==50 and gs.cash==250 and gs.botnet_size==1,"Lose the stated stake")
			ok(disk.heat==50 and disk.cash==250 and disk.botnet_size==1,"Loss on disk before Continue")
			await snap("patrol_lost")
		if not await press("Continue",duel):return
		await wait_n()
		ok(gs.cash==disk.cash and gs.xp==disk.xp and not gs.is_ui_locked(),"No duplicate settlement")
	gs.force_trace("heat_max")
	gs.trace_seconds_left = .05
	await wait_n(10)
	ok(hud._dialog_panel.visible and gs.heat==50 and gs.cash==125 and not gs.trace_active,"Timeout still busts once")
	if failures==0:print("TRACE CHOICES PASSED")
