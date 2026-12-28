extends "res://tests/route_driver.gd"
## Give the player enough inventory to exercise every named service. This test
## covers costs, cancellation, settlement and save integrity outside the story.

func scenario() -> void:
	gs.handle = "Echo"
	gs.reduced_motion = true
	gs.last_district = "plaza"
	gs.line_started = true
	gs.line_history = {"plaza":"V"}
	for boss: String in GameData.RIOT_CREW_BY_DISTRICT.values():
		gs.defeated_crew_bosses.append(boss)
	gs.cash = 1300
	gs.heat = 60
	gs.inventory = {"old_gpu":9,"stolen_data":2}
	change_scene_to_file("res://scenes/iso/iso_main.tscn")
	await scene_changed
	main = current_scene
	hud = main.hud
	await wait_n()
	main._travels_since_combat = -90
	for id in ["tess","marlowe","vex","ozark","sparks"]:
		var invoice: int
		match id:
			"tess": invoice = -gs.train_skill_quote().cost
			"marlowe": invoice = -gs.bribe_fixer_quote().cost
			"vex": invoice = gs.fence_stolen_data_quote().total
			"ozark": invoice = gs.scrap_bounty_quote().reward
			"sparks": invoice = gs.bulk_sell_loot_quote().total
		var before: int = gs.cash
		var prev: Dictionary = gs.inventory.duplicate(true)
		if not await press("MoreButton"):return
		if not await press("PhoneButton"):return
		await wait_n()
		if id=="tess":await snap("phone_offers")
		var note := button(current_scene,"Visit_"+id)
		if not ok(is_instance_valid(note),id+" in phone"):return
		var amount_present := false
		for label: Label in note.get_parent().find_children("*","Label",true,false):
			if label.text.contains("$%d"%absi(invoice)):amount_present = true
		ok(amount_present,id+" phone matches actual quote")
		if not await press("Visit_"+id):return
		await wait_n(5)
		for frame in 1400:
			if not main.player.route.walking:break
			await physics_frame
		await wait_n()
		if not ok(main.player._current and main.player._current.get_parent().get_meta("waypoint","")=="contact_"+id,"Walk from phone to "+id):return
		ok(gs.cash==before and not gs.is_ui_locked() and gs.inventory==prev,"Contact trip free")
		for buy in [false,true]:
			if not await press("ActionButton"):return
			await wait_n(9)
			ok(not hud._dialog_cancel_btn.visible and hud._dialog_ok_btn.text=="Continue",id+" no early confirmation")
			if not await press("Advance"):return
			ok(hud._dialog_cancel_btn.visible,id+" offers choice")
			ok(hud._speaker_image.visible and hud._dialog_label.text.contains("$%d"%absi(invoice)),id+" displays exact amount")
			ok(gs.cash == before and gs.inventory == prev,id+" preview free")
			if not buy:
				await snap("quote_"+id)
				if not await press("Decline"):return
				ok(gs.cash == before and gs.inventory == prev and not gs.is_ui_locked(),id+" cancel free, cash %d / %d, inventory same %s, locks %d, quote visible %s" % [gs.cash,before,gs.inventory==prev,gs._ui_locks,hud._dialog_panel.visible])
			else:
				if not await press("Advance"):return
				for count in 6:
					if not hud._dialog_panel.visible: break
					if not await press("Advance"):return
				ok(gs.cash == before+invoice,"%s settles exact quote, got %d expected %d" % [id,gs.cash-before,invoice])
				ok(not gs.is_ui_locked(),id+" unlocked")
	ok(gs.skill_points==1 and gs.heat==20 and gs.inventory.is_empty(),"Outcomes applied")
	var final_cash: int = gs.cash
	gs.new_game(false)
	gs.load_game()
	ok(gs.cash==final_cash and gs.heat==20 and gs.skill_points==1 and gs.inventory.is_empty(),"Trades persisted")
	if failures==0:print("SERVICES TEST PASSED")
