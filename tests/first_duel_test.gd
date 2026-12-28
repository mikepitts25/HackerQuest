extends "res://tests/route_driver.gd"
## Verify the first rival's free rematch with physical controls and the
## on-disk stake. Later fights should still charge the advertised penalty.

func scenario() -> void:
	gs.line_started = true
	gs.last_district = "plaza"
	gs.line_history = {"plaza":"$"}
	gs.reputation = 3
	gs.status_seen = gs.status_index()
	gs.gear = {"rig":"rig_script"}
	gs.cash = 62
	gs.inventory = {"stolen_data":1, "patch_kit":1}
	gs.has_computer = true
	change_scene_to_file("res://scenes/iso/iso_main.tscn")
	await scene_changed
	main = current_scene
	await wait_n()
	var song: String = audio.current_track()
	main.show_challenge("byte_bully")
	await wait_n()
	var panel := main.get_node_or_null("UILayer/Showdown")
	if not ok(panel and panel._risk.text.contains("Free rematches"),"Free retry disclosed"): return
	await snap("first_risk")
	if not await press("Challenge",panel): return
	var c: Node = main.combat
	var original = c._session
	if not ok(c.visible and gs._ui_locks==1,"Single combat lock"): return
	ok(c._guide.text.contains("Save Catch") and original.following=="ddos","First move teaches the follow-up")
	if not await press("Strike",c): return
	ok(original.intent=="ddos" and original.can_catch() and original.charge==1,"Flood arrives after a normal hit")
	if not await press("Programs",c): return
	if not await press("Use_patch_kit",c): return
	await mash(c)
	if not ok(original.outcome=="lose" and button(c,"Rematch")!=null,"First defeat offers another attempt"): return
	ok(c._guide.text.contains("Turn "),"Identifies a missed defense")
	var disk: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(gs.SAVE_PATH))
	ok(disk.inventory.get("patch_kit",0)==0 and disk.inventory.stolen_data==1 and disk.cash==62,"Used kit consumed and stake protected on disk")
	await snap("first_loss")
	var stale: Callable = c._once.bind(c._token,c._rematch)
	if not await press("Rematch",c):return
	var s = c._session
	stale.call()
	ok(c._session==s and s!=original and s.turn==0 and s.player_hp==s.player_max and c._lesson=="","New duel ignores the old callback")
	ok(gs._ui_locks==1 and root.get_node("Navigation").page()==c and audio.current_track()=="riot_boss","No second music or focus stack")
	ok(button(c,"Programs")==null,"Spent kit stays gone")
	# Take the intended opening, then deliberately overuse Strike.
	if not await press("Strike",c):return
	if not await press("Catch",c):return
	ok(s.charge==3,"Catch fills Surge")
	await snap("first_interrupt")
	if not await press("Surge",c):return
	ok(s.charge==0 and s.reply_text=="Interrupted","Used charge to stop the reply")
	# Outcome can vary with the second draw. Leave through the same receipt.
	await mash(c)
	if not ok(s.outcome!="ongoing","Finish the rematch"):return
	if not await press("Continue",c):return
	await wait_n(18)
	ok(not gs.is_ui_locked() and not c.visible and audio.current_track()==song,"Street and normal audio restored")
	var before: int = gs.cash
	gs.gear = {}
	main.start_combat("packet_jackal")
	await wait_n()
	await mash(c)
	disk = JSON.parse_string(FileAccess.get_file_as_string(gs.SAVE_PATH))
	ok(c._session.outcome=="lose" and button(c,"Rematch")==null and disk.inventory.get("stolen_data",0)==0 and disk.cash==before,"Later defeats take data first")
	if not await press("Continue",c):return
	await wait_n(18)
	main.start_combat("packet_jackal")
	await wait_n()
	await mash(c)
	disk = JSON.parse_string(FileAccess.get_file_as_string(gs.SAVE_PATH))
	ok(disk.cash==before-int(before*.25),"Later defeats still cost a quarter of the purse without data")
	if not await press("Continue",c):return
	await wait_n(18)
	ok(gs.cash==disk.cash and not gs.is_ui_locked(),"No duplicate penalty or lock")
	if failures==0:print("FIRST DUEL PASSED")


func mash(c: Node) -> void:
	for i in 28:
		if c._session.outcome!="ongoing": return
		if not await press("Strike",c):return
