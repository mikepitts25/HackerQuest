extends "res://tests/bus_driver.gd"
const Fight := preload("res://scripts/combat/combat_session.gd")


func scenario() -> void:
	_values()
	if failures: return
	await late_game()
	root.size = Vector2i(360,640)
	var duel: Control = main.combat
	for who: String in Book.VISITORS:
		var zone := "market" if Film.home_of(who)=="plaza" else "plaza"
		if main.current_district_id!=zone: main.go_to(zone,"fast_travel")
		if not ok(Film.bring(gs,who),"Walking with "+who): return
		await wait_n()
		main.start_street_combat("street_hacker")
		await wait_n(7)
		var s: Fight = duel._session
		if not ok(s.helper==who and duel._result.text.begins_with(who.capitalize()),"Friendly voice on the street "+who): return
		if who=="rafi":
			ok(not button(duel,"TeamUp"),"No wasted heal")
			for n in 3:
				if s.player_hp<s.player_max: break
				if not await press("Strike",duel): return
		var summon := button(duel,"TeamUp")
		var t := s.turn
		var offer := Fight.Team.offer(s)
		if not ok(summon and summon.text.contains(offer.title) and summon.text.contains(who.capitalize()),"Actual preview "+who): return
		if snapshots and who in ["rook","paz","rafi","kiko"]: await snap("night_bus_duel_"+who)
		if not await press("TeamUp",duel): return
		if not ok(s.help_used and s.turn==t+1 and not button(duel,"TeamUp") and s.action_text.begins_with(who.capitalize()),"One intervention by "+who): return
		if snapshots and who=="rook": await snap("night_bus_counter")
		for n in 30:
			if s.outcome!=s.ONGOING: break
			if not await press("Surge" if s.charge==3 else "Strike",duel): return
		if not await press("Continue",duel): return
		await wait_n()
		if not ok(not duel.visible and not gs.is_ui_locked(),"Return control"): return
	# A companion at their own post, a scripted fight in the street or a
	# regular duel outside the contact path must not inherit the action.
	ok(Film.bring(gs,"bea"),"Switch friends")
	main.go_to("plaza","fast_travel")
	await wait_n()
	main.start_street_combat("script_kid")
	await wait_n()
	ok(duel._session.helper=="" and not button(duel,"TeamUp"),"No double at clock")
	if not failures: print("NIGHT BUS AMBUSH PASSED")


func _values() -> void:
	var stats := {"attack":5,"defense":2,"integrity":22}
	var s := Fight.new()
	var original: Dictionary = GameData.ENEMIES.duplicate(true)
	for foe: String in ["script_kid","street_hacker"]:
		s.init(stats,foe,13)
		ok(not s.cover("paz",0) and Fight.Team.offer(s).is_empty(),"No automatic assist outside street ambush")
		for who: String in Book.VISITORS:
			s.init(stats,foe,27,who)
			var seed_before := s.rng.state
			s.player_hp = 11
			var hp := s.enemy_hp
			var strike := s.strike
			var atk: int = s.enemy.attack
			var shown := Fight.Team.offer(s)
			if not ok(shown.ready and shown.id==who and not Fight.Team.introduction(who,foe).is_empty(),"Offer "+who): return
			ok(not s.cover("pix",0) and not s.cover(who,1) and s.rng.state==seed_before,"No reroll or stale cover")
			if not ok(s.cover(who,0),"Cover by "+who): return
			ok(s.help_used and s.turn==1 and not s.cover(who,1) and Fight.Team.offer(s).is_empty(),"Cannot repeat")
			ok(s.player_hp>=11 and (s.reply_text=="Interrupted" or s.outcome==s.FLED),"No counter hit")
			match who:
				"bea": ok(s.charge==1 and s.enemy_hp==hp-4,"Bea")
				"rook": ok(s.enemy_hp==hp-8,"Rook")
				"paz": ok(s.outcome==s.FLED,"Paz")
				"sena": ok(s.charge==2,"Sena")
				"min": ok(s.charge==1 and s.player_hp==17,"Min")
				"rafi": ok(s.player_hp==22,"Rafi")
				"vera": ok(s.enemy.attack==atk-2,"Vera")
				"kiko": ok(s.enemy_hp==hp-strike,"Kiko")
				"alma": ok(s.def==6,"Alma")
				"moss": ok(s.atk==7,"Moss")
		for who in ["sena","min","rafi"]:
			s.init(stats,foe,38,who)
			s.charge=3
			ok(not Fight.Team.offer(s).ready and not s.cover(who,0) and s.turn==0 and not s.help_used,"Hold "+who)
	s.init(stats,"script_kid",7,"rook")
	s.enemy_hp = 2
	ok(s.cover("rook",0) and s.outcome==s.WIN,"A winning assist")
	for foe: String in GameData.ENEMIES:
		if foe in ["street_hacker","script_kid"]: continue
		s.init(stats,foe,14,"paz")
		ok(s.helper=="" and not s.cover("paz",0),"No help against "+foe)
	ok(original==GameData.ENEMIES,"No persistent enemy changes")
