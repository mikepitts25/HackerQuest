extends "res://tests/portrait_test.gd"
const DATA := preload("res://scripts/game_data.gd")
## Verify the day transition and forecast against actual saved values, across
## rank boundaries, a temporary CPU boost and a partially used café rental.


func scenario() -> void:
	for rank in range(1,DATA.STATUS_RANKS.size()):
		gs.new_game()
		gs.quest_index = DATA.QUESTS.size()
		gs.background = "face"
		gs.cash = 305
		gs.has_computer = true
		gs.max_cpu = 12
		gs.cpu = 2
		gs.wired_cpu = 3
		gs.energy = 1
		gs.heat = 98
		gs.reputation = DATA.STATUS_RANKS[rank].rep-1
		gs.status_seen = gs.status_index()
		gs.upgrades.append("desk_setup")
		gs.owned_furniture.assign(DATA.FURNITURE.keys())
		gs.botnet_size = 27
		var quote: Dictionary = gs.overnight()
		var rep: int = gs.reputation
		var balance: int = gs.cash
		ok(quote.rep>0 and quote.bonus>0,"Night crosses rank %d" % rank)
		gs.sleep()
		ok(gs.reputation==rep+quote.rep and gs.cash==balance+quote.income+quote.bonus,"Real income + style + rank")
		ok(gs.energy==quote.energy and gs.cpu==quote.cpu and gs.heat==quote.heat,"Attribute forecast after rank %d" % rank)
		ok(gs.day==quote.day and gs.daily_modifier()==quote.news,"Day and modifier match")
		var calm: Dictionary = gs.overnight()
		ok(calm.income==0 and calm.rep==0 and calm.bonus==0,"Can't farm by sleeping continuously")
		ok(gs.load_game() and gs.cash==balance+quote.income+quote.bonus and gs.wired_cpu==0,"Actual saved day")
	gs.new_game()
	root.size = SIZES.compact
	_device = "rest"
	gs.last_district="home"
	gs.has_computer=true
	gs.upgrades.append("used_laptop")
	gs.heat=81
	gs.max_cpu=11
	gs.wired_cpu=2
	gs.cpu=1
	gs.energy=3
	gs.reputation=24
	gs.owned_furniture.assign(DATA.FURNITURE.keys())
	gs.status_seen=gs.status_index()
	gs.botnet_size=6
	gs.cafe_rig_rented=true
	gs.cafe_hacked={"cafe_pc_0":true}
	gs.line_drafts={"plaza":[0],str(DATA.TARGETS.keys()[0]):[0,1]}
	gs.line_started=true
	change_scene_to_file("res://scenes/iso/iso_main.tscn")
	await scene_changed
	await wait_n(24)
	main=current_scene
	hud=main.hud
	var destination: Dictionary={"zone":"home","key":"bed"}
	main.follow(destination)
	await wait_n(6)
	for i in 200:
		if not main.player.route.walking:break
		await physics_frame
	await wait_n(6)
	if not gs.is_ui_locked(): main.follow(destination)
	await wait_n(6)
	var menu := main.get_node_or_null("UILayer/Nightstand")
	if not ok(menu!=null and gs.is_ui_locked(),"Bed opens a forecast"):return
	await view(menu,"before_sleep")
	if not await press("Stay"):return
	ok(gs.day==1 and gs.heat==81 and gs.line_drafts.size()==2 and gs.cafe_rig_rented and gs.wired_cpu==2,"Cancellation costs nothing")
	ok(hud.modulate.a==1. and not gs.is_ui_locked(),"HUD and movement restored")
	main.follow(destination)
	await wait_n(6)
	var tomorrow: Dictionary=gs.overnight()
	if not await press("NextDay"):return
	ok(gs.day==2 and gs.cpu==tomorrow.cpu and gs.heat==tomorrow.heat,"Sleep once")
	ok(gs.cafe_hacked.is_empty() and not gs.cafe_rig_rented and gs.wired_cpu==0,"Rental, echoes and temporary CPU expired")
	ok(gs.line_drafts=={"plaza":[0]},"Only daily desk links expire")
	ok(not gs.is_ui_locked() and hud.modulate.a==1.,"Back to room")
	if failures==0:print("NIGHTSTAND PASSED")
