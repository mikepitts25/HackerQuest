extends "res://tests/route_driver.gd"
## Keyboard and controller transitions between the main plot, street and
## neighbours. Pointer route and film coverage live in the other drivers.
const Mail := preload("res://scripts/nightline/shore/mail.gd")
const Book := Mail.Book
const Rounds := preload("res://scripts/nightline/shore/rounds.gd")
const Talks := preload("res://scripts/nightline/shore/walks.gd")
const Solver := preload("res://tests/shore_solver.gd")
const Journey := preload("res://scripts/nightline/journey.gd")
var nav: Node


func scenario() -> void:
	nav = root.get_node("Navigation")
	gs.line_started = true
	gs.last_district = "plaza"
	gs.reduced_motion = true
	gs.voice_vol = .75
	gs.music_vol = .25
	audio.apply_volumes()
	change_scene_to_file("res://scenes/iso/iso_main.tscn")
	await scene_changed
	main = current_scene
	hud = main.hud
	await wait_n(9)
	await _first_stop()
	if failures: return
	await _confirmation()
	if failures: return
	await _friends()
	if failures: return
	await _passers()
	if not failures: print("RETURN MAIL INPUT PASSED")


func _page() -> Control:
	return main.get_node_or_null("UILayer/PostOffice")


func _key(code: Key) -> void:
	for down in [true,false]:
		var k := InputEventKey.new()
		k.keycode = code
		k.physical_keycode = code
		k.pressed = down
		root.push_input(k,true)
		await process_frame
	await wait_n(3)


func _pad(id: JoyButton) -> void:
	for down in [true,false]:
		var joy := InputEventJoypadButton.new()
		joy.button_index = id
		joy.pressed = down
		root.push_input(joy,true)
		await process_frame
	await wait_n(3)


func _has_focus(key: String) -> bool:
	return ok(nav.page()==_page() and root.gui_get_focus_owner()==button(_page(),key),"Focus belongs to "+key+" got "+str(root.gui_get_focus_owner()))


func _first_stop() -> void:
	main.open_relay(0)
	await wait_n(9)
	var t := main.get_node_or_null("UILayer/Transmission")
	if not ok(t!=null,"First call"): return
	await solve(t)
	if not ok(gs.line_history.get("plaza")=="V" and root.gui_get_focus_owner()==button(t,"Continue"),"Ordinary exit stays selected"): return
	await _pad(JOY_BUTTON_DPAD_RIGHT)
	if not ok(button(t,"MeetKeeper")!=null and button(t,"MeetKeeper").has_focus(true),"Shortcut after conversation"): return
	await _pad(JOY_BUTTON_A)
	var guard := 950
	while main.player.route.walking and guard>0:
		guard -= 1
		await physics_frame
	await wait_n(8)
	var dest := Journey.find(main.world_container.get_child(0),"post_bea")
	if not ok(dest!=null and dest==main.player._current and not gs.is_ui_locked() and not _page(),"Reach the counter without spending or accepting"): return
	if not await press("ActionButton",hud): return
	if not _has_focus("AcceptLetter"): return
	var start: Vector3 = main.player.global_position
	await _key(KEY_TAB)
	if not _has_focus("AskMore"): return
	await _pad(JOY_BUTTON_A)
	if not _has_focus("ResumeStory"): return
	await _key(KEY_ESCAPE)
	if not _has_focus("AcceptLetter"): return
	await _key(KEY_ENTER)
	if not _has_focus("ToWitness"): return
	await _pad(JOY_BUTTON_B)
	ok(not _page() and gs._ui_locks==0 and Mail.step(gs.shore,"plaza")==1,"One press accepts and one exits")
	ok(main.player.global_position.distance_to(start)<.03,"No walking under modal")


func _confirmation() -> void:
	gs.shore.plaza = {"step":2,"lead":0,"draft":Mail.Hands.fresh("plaza",0)}
	main.open_mail("post_bea")
	await wait_n()
	if not _has_focus("Operate"): return
	await _key(KEY_ENTER)
	for action in Solver.actions("plaza",0,gs.shore.plaza.draft):
		if not await press("Adjust%d"%action): return
	if not await press("ReadFinding"): return
	if not ok(audio.on_air=="bea_find" and audio._voice.playing,"First discovery speaks"): return
	if not _has_focus("ReadChoices"): return
	await _pad(JOY_BUTTON_A)
	if not _has_focus("Reply0"): return
	ok(audio.on_air=="" and not audio._voice.playing,"Leaving the page stops the recording")
	await _pad(JOY_BUTTON_DPAD_DOWN)
	if not _has_focus("Reply1"): return
	await _key(KEY_ENTER)
	if not _has_focus("NotYet"): return
	await _key(KEY_ENTER)
	if not _has_focus("Reply0"): return
	ok(Mail.ending(gs.shore,"plaza")==-1,"A repeated confirm button cannot send a letter")
	await _key(KEY_ENTER)
	await _pad(JOY_BUTTON_DPAD_UP)
	if not _has_focus("SendLetter"): return
	await _pad(JOY_BUTTON_A)
	if not _has_focus("JoinCrew"): return
	ok(Mail.ending(gs.shore,"plaza")==0,"Intentional selection")
	await _key(KEY_ESCAPE)
	await _key(KEY_ESCAPE)
	ok(not gs.is_ui_locked() and not _page(),"Esc returns to street")


func _friends() -> void:
	gs.reputation = gs.max_reputation()
	gs.defeated_crew_bosses.assign(GameData.RIOT_CREW_BY_DISTRICT.values())
	for z in Book.STOPS: gs.line_history[z]="V"
	for z in Book.CASES: gs.shore[z]={"step":4,"lead":0,"end":0}
	if not await press("QuestsButton",hud) or not await press("MailJournal",hud): return
	if not _has_focus("MailLetters"): return
	await _pad(JOY_BUTTON_DPAD_RIGHT)
	await _pad(JOY_BUTTON_DPAD_RIGHT)
	if not _has_focus("MailCrew"): return
	await _key(KEY_ENTER)
	for zone: String in Rounds.ASSISTS:
		var who := Book.host(zone)
		if not await press("Invite_"+who): return
		if not _has_focus("TalkAlong"): return
		await _pad(JOY_BUTTON_A)
		if not _has_focus("AskAlong"): return
		ok(button(_page(),"AskAlong").text==Talks.TALKS[who].plaza[1],"Local question from "+who)
		await _key(KEY_ENTER)
		if not _has_focus("EndWalk"): return
		await _pad(JOY_BUTTON_B)
		if not _has_focus("TalkAlong"): return
	for i in 16:
		await _pad(JOY_BUTTON_RIGHT_SHOULDER)
		var focus := root.gui_get_focus_owner()
		ok(focus!=null and _page().is_ancestor_of(focus) and focus.has_focus(true) and not focus.disabled,"Visible focus stays in crew")
	await _key(KEY_ESCAPE)
	ok(not _page() and not gs.is_ui_locked() and nav.page()!=null,"Book released")


func _passers() -> void:
	var commuters := load("res://scripts/nightline/commute.gd")
	for zone: String in commuters.AFTER_POST:
		for branch in 2:
			gs.shore[zone].end=branch
			commuters._chat(main,zone,"Commuter",1)
			await wait_n()
			ok(hud._dialog_label.text.ends_with(commuters.AFTER_POST[zone][branch]),zone+" remembered choice")
			await _key(KEY_ENTER)
			ok(not gs.is_ui_locked(),"Dialog closed")
