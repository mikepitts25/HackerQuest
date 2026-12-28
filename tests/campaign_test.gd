extends "res://tests/route_driver.gd"
## Play through all six stations. Random encounters resolve with the same
## actions as crew fights. Every purchased upgrade comes from in-game earnings.
var fights := 0
var losses := 0
var sites := 0
var steps := 0
var captures := {}

func once(key: String) -> void:
	if not captures.has(key):
		captures[key] = true
		await snap(key)


func scenario() -> void:
	await super.scenario()
	if failures or main == null: return
	for count in 90:
		await wait_n(9)
		if failures:break
		if gs.game_beaten:break
		steps += 1
		var overlay := main.get_node_or_null("UILayer/Showdown")
		var t: Dictionary = hud._task
		print("STEP ",count," ",main.current_district_id," > ",t.key," $",gs.cash," day ",gs.day," rep ",gs.reputation," CPU ",gs.cpu," energy ",gs.energy," heat ",gs.heat," locks ",gs._ui_locks)
		if overlay:
			if button(overlay,"Prepare"):
				await once("prepare")
				if not await press("Prepare",overlay):return
			await once("challenge_"+overlay._key)
			if not await press("Challenge",overlay):return
			await wait_n(18)
		elif main.combat.visible:
			await fight()
		elif main.terminal.visible:
			await link()
		elif main.shop.visible:
			await upgrade()
		elif hud._contracts_modal.root.visible:
			await once("oracle")
			if not await press("Take_bounty_ai"):return
			ok(gs.active_contract == "bounty_ai","Accepted the final bounty")
			if not await press("Back to city"):return
		elif main.has_node("UILayer/Transmission"):
			var tr := main.get_node("UILayer/Transmission")
			await once("board_"+tr.info.key)
			await solve(tr,itinerary[tr.info.index])
			if gs.trace_active:
				await hot_receipt(tr)
				continue
			await once("broadcast_"+tr.info.key)
			if not await press("Back to the street"):return
		elif main.has_node("UILayer/LostProperty"):
			await lost(main.get_node("UILayer/LostProperty"))
		elif main.has_node("UILayer/Nightstand"):
			await once("tomorrow")
			if not await press("NextDay"):return
		elif gs.is_ui_locked():
			await snap("blocked")
			ok(false,"Unexpected UI lock "+str(gs._ui_locks))
			break
		elif t.key == "escape":
			await once("trace")
			await press("FollowRoute",hud)
			await wait_n()
			ok(not gs.trace_active,"Escaped trace")
		else:
			if t.key == "bed":await once("rest")
			await follow()
			await wait_n(3)
		if steps > 85:
			ok(false,"Campaign stalled at "+str(t))
			break
	await wait_n(25)
	print("RUN ",itinerary," ",backstory," journey=",gs.line_history," day=",gs.day," fights=",fights," lost=",losses," sites=",sites," level=",gs.level," gear=",gs.gear," cash=",gs.cash)
	ok(gs.game_beaten and gs.line_history.size()==6,"City completed")
	if not gs.game_beaten:return
	var train := main.get_node_or_null("UILayer/LastTrain")
	if not ok(train != null and gs.is_ui_locked(),"Boarding lock"): return
	ok(train._cabin.actors.size()==itinerary.count("V"),"Real seat count matches decisions")
	for i in itinerary.length():
		ok(gs.line_history[load("res://scripts/nightline/line.gd").ORDER[i]]==itinerary[i],"Station %d matches intended choice" % i)
	await snap("last_car" if cargo=="V" else "empty_car")
	if not await press("Seat6",train):return
	await wait_n(36)
	ok(train._selection==5,"Visit Lio’s seat")
	await snap("window_seat" if cargo=="V" else "window_fare")
	if not await press("Doors",train):return
	await wait_n(70)
	await snap("doors_open")
	await wait_n(114)
	await snap("ending")
	if not await press("Keep exploring"):return
	await wait_n()
	ok(gs.line_ending_seen and not gs.is_ui_locked(),"Returned from ending to free roam")
	var keep: Dictionary = gs.line_history.duplicate(true)
	gs.new_game(false)
	gs.load_game()
	ok(gs.line_history == keep and gs.game_beaten and gs.line_ending_seen,"Ending persists")
	print("CAMPAIGN ROUTE COMPLETE")


func fight() -> void:
	var c: Node = main.combat
	var s = c._session
	await wait_n(15)
	await once(s.enemy_id)
	var k: String = s.enemy_id
	var input: String
	fights += 1
	for turn in 65:
		if s.outcome != "ongoing":break
		if s.form() != k:await once("phase_"+s.form())
		if s.charge==3:await once("surge")
		elif s.intent=="ddos":await once("flood")
		if s.strike >= s.enemy_hp:input = "Strike"
		elif s.charge == 3:input = "Surge"
		elif s.can_catch() and (s.hijack() or s.siphon() or s.draining() or s.faded or s.intent=="ddos" or s.critical or s.charge==2 or s._enemy_guard or s.incoming>=s.player_hp):input = "Catch"
		else:input = "Strike"
		if not await press(input,c):return
		await wait_n(3)
	print("DUEL ",s.enemy_id," ",s.outcome," ",s.turn," turns / ",s.player_max," HP / ",s.atk," ATK / ",s.def," DEF")
	if s.outcome=="lose":
		losses+=1
		await once("defeat")
	if s.outcome=="win":await once("loot")
	if button(c,"EquipDrop"):await press("EquipDrop")
	if not await press("Continue",c):return
	await wait_n(25)
	if s.outcome == "win":
		var d: Node = main.world_container.get_child(0)
		ok(d._crew_boss_id != k,"Defeated crew despawned "+k)
		if k == "r10t_final":
			ok(gs.crew_boss_defeated("deep_marrow") and gs.owns_gear("rig_trunkneedle") and d._crew_boss_id.is_empty(), "Gauntlet retires the guardian and awards his rig")
		if k in ["r10t_final","trunk"]:
			ok(d._trunk_action.prompt_text == gs.trunk_prompt(),"Updated Trunk prompt after "+k)
	if losses >= 7:ok(false,"Repeated losses "+k)


func link() -> void:
	var desk: Node = main.terminal.desk
	var key: String = desk.selected
	if not await press("DrawRoute"):return
	await wait_n()
	if not ok(is_instance_valid(desk._story),"Route available for "+key):return
	sites += 1
	await once("signal_"+key)
	await solve(desk._story,"$" if "--full-pay" in OS.get_cmdline_user_args() else "V")
	ok(gs.exploited.has(key),"Paid site "+key)
	if gs.trace_active:
		await hot_receipt(desk._story)
		ok(not main.terminal.visible, "The desk closes on escape")
		return
	if not await press("Back to desk"):return
	if not await press("Exit",main.terminal):return


func hot_receipt(page: Node) -> void:
	if not ok(is_instance_valid(page) and page.is_visible_in_tree(),"Read the hot delivery"):return
	await once("hot_receipt")
	await wait_n(15)
	ok(is_equal_approx(gs.trace_seconds_left,gs.trace_duration()),"Time doesn't run while reading")
	if not await press("Continue",page):return
	await wait_n(5)
	ok(gs.trace_active and gs.trace_seconds_left < gs.trace_duration() and not gs.is_ui_locked(),"Chase begins after the receipt")


func lost(page: Node) -> void:
	var service := load("res://scripts/nightline/lost_property.gd")
	var room: Node = main.world_container.get_child(0)
	if not ok(room._booths.size()==8,"Eight physical booths for the recordings"):return
	if button(page,"Rent"):
		await once("rental")
		if not await press("Rent",page):return
	if not ok(gs.cafe_rig_rented,"Rented one rig"):return
	var count := 0
	while count < 4 and not service.remaining(gs).is_empty():
		var right: int = service.answer(gs)
		await once("keepsakes")
		if count == 0:
			var energy: int = gs.energy
			if not await press("Object_%d" % ((right+1)%9),page):return
			if not await press("ReturnObject",page):return
			ok(energy == gs.energy and gs.cafe_hacked.is_empty(),"Miss is free")
		if not await press("Object_%d" % right,page):return
		if not await press("ReturnObject",page):return
		count += 1
		ok(gs.cafe_hacked.size()==count*2,"Recovered two echoes")
		for id: String in room._booths:
			var trigger: Area3D = room._booths[id]
			var desk := trigger.get_parent()
			var returned: bool = gs.cafe_hacked.has(id)
			ok(desk.get_node("Full").visible!=returned and desk.get_node("Searched").visible==returned,"Only the appropriate pair leaves the café")
			ok((trigger.prompt_text=="Lost & Found")==returned,"Prompt agrees with booth "+id)
		await once("recovered")
		if count < 4:
			if not await press("Next recording",page):return
	await once("cafe_quiet")
	if not await press("Back to the café",page):return
	ok(gs.combat_stats().echoes_recovered,"Café prepares combat benefit")


func upgrade() -> void:
	await once("pawn")
	var k := ""
	for option in ["ram_upgrade","workstation","server_rack","quantum_rig"]:
		if not gs.owned(option):
			k = option
			break
	if not await press("Buy_"+k,main.shop):return
	ok(gs.owned(k),"Purchased "+k)
	if not await press("Back to city",main.shop):return
