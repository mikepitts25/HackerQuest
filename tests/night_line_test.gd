extends "res://tests/route_driver.gd"
## Authoring/settlement contract. No character shortcuts or puzzle solver state
## are passed through to the live transaction. Old boards cover save migration.
const Circuit := preload("res://scripts/nightline/circuit.gd")
const Line := preload("res://scripts/nightline/line.gd")

var layouts := 0
var runs := 0

func scenario() -> void:
	_standby()
	for layout in Circuit.STOPS:
		_layout(layout, 0)
	var layout_ids := []
	var detours := 0
	for layout in Circuit.STOPS:
		layout_ids.append(layout[0])
	for id: String in Circuit.SITES:
		var layout: Array = Circuit.SITES[id]
		ok(id in GameData.TARGETS and not layout[0] in layout_ids,"A distinct layout for "+id)
		layout_ids.append(layout[0])
		detours += _detour(layout,id)
		for flip in 8:
			_layout(layout, flip, id)
	ok(Circuit.SITES.size() == GameData.TARGETS.size(),"One desk layout per job")
	ok(detours>=6,"Spare wiring avoids alarms on at least six jobs, found %d" % detours)
	print("LEGACY COOL DETOURS ",detours)
	_preview_job()
	_laws()
	for choice in ["V", "$"]:
		_ticket(choice)
		_site(choice)
	_endings()
	if failures == 0:
		print("NIGHT LINE PASSED • ", layouts," legacy layouts • ",runs," original routes")


func _layout(layout: Array, flip: int, id := "") -> void:
	var board := Circuit.new()
	board.setup(layout, flip)
	layouts += 1
	var title := str(layout[0]) + " transform " + str(flip)
	ok(board.cells.count("S") == 1 and board.cells.count("E") == 1 and board.cells.count("P") in [0,2],title)
	ok(not board.can_enter(board.cells.find("E")), "No skipping to exit " + title)
	for want in (["V", "$"] if "V" in board.cells else [""]):
		var route := board.best_route(want).duplicate()
		ok(board.rewind_count(want)==0, "Both choices are within reach")
		if not ok(not route.is_empty() and route.size() <= board.budget, "Unsolvable "+want+" "+title):
			continue
		for i: int in route:
			var before := [board.path.duplicate(), board.cargo, board.collected, board.alarms]
			ok(board.suggest(want) == i and board.tap(i), "Hint follows the correct cargo through " + title)
			board.undo()
			ok([board.path, board.cargo, board.collected, board.alarms] == before,"Undo restores switches and tunnels")
			ok(board.tap(i), "Can repeat move")
		ok(board.done() and board.ready_for_exit() and board.cargo == want, "Full delivery")
		if id!="":
			var job := Line.site(gs,id)
			job.flip = flip
			var patch := Line.resume(job,route)
			ok(patch.passed and patch.cargo==want,"Same branch after migrating "+id+str(flip)+want)
			var part := Line.resume(job,route.slice(0,route.size()-1))
			ok(not part.passed and not part.steps.is_empty() and not part.completion().is_empty(),"Resumable old file "+id)
		if want:
			var opposite := "V" if want=="$" else "$"
			var restore_count := board.rewind_count(opposite)
			ok(restore_count > 0 and restore_count <= route.size(),"Opposite cargo needs undo")
			for undo in restore_count - 1: board.undo()
			ok(board.best_route(opposite).is_empty(),"No earlier switch possible")
			board.undo()
			ok(not board.best_route(opposite).is_empty(),"Exact undo count for other cargo")
		ok(board.restore(JSON.parse_string(JSON.stringify(route))) and board.done(), "JSON round trip")
		ok(not board.restore(route + [board.path[-1]]) and board.taps.is_empty(), "Reject taps after exit")
		ok(board.restore(route) and board.tap(board.path[0]) and board.taps.is_empty(), "Rewind to start")
		runs += 1


func _detour(layout: Array, id: String) -> int:
	var base := Circuit.new()
	var upgraded := Circuit.new()
	base.setup(layout)
	upgraded.setup(layout,0,2)
	for goal in ["V","$"]:
		base.reset()
		upgraded.reset()
		base.restore(base.best_route(goal))
		upgraded.restore(upgraded.best_route(goal))
		if base.alarms > upgraded.alarms:
			var job := Line.site(gs,id)
			job.flip = 0
			job.spare = 0
			var translated := Line.resume(job,upgraded.taps)
			ok(translated.passed and translated.cargo==goal and translated.steps.size()<=translated.limit,"Recover long old detour without granting extra slots")
			return 1
	return 0


func _preview_job() -> void:
	gs.new_game()
	gs.add_cash(200)
	ok(gs.buy_upgrade("used_laptop"),"Preview starts with a desk")
	var id := "coffee_shop_router"
	var info := Line.site(gs,id)
	var original := Circuit.new()
	original.setup(Circuit.PREVIEW_SITES[0],info.flip)
	var path := original.best_route("V")
	gs.line_drafts[id] = path.slice(0,3)
	ok(gs.save_game(),"Write draft fixture")
	var data: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(gs.SAVE_PATH))
	data.erase("legacy_desk_drafts")
	var file := FileAccess.open(gs.SAVE_PATH,FileAccess.WRITE)
	file.store_string(JSON.stringify(data))
	file.close()
	ok(gs.load_game() and gs.legacy_desk_drafts.has(id),"Identify unfinished earlier preview job")
	var old_info := Line.site(gs,id)
	var resume := Line.resume(old_info,gs.line_drafts[id])
	ok(resume.cargo=="V" and resume.steps.size()==1 and not resume.passed,"Transform the unfinished paid preview into useful progress")
	ok(gs.save_game() and gs.load_game() and gs.legacy_desk_drafts.has(id),"Draft stays recoverable across restarts")
	var completed := Line.resume(old_info,path)
	ok(completed.passed,"A complete preview opens ready to confirm")
	var payment := Line.send(gs,old_info,completed.record())
	ok(payment.get("funds")==25 and not gs.legacy_desk_drafts.has(id),"Finishing preview job retires its old wiring")
	gs.sleep()
	ok(Line.site(gs,id).layout==Circuit.SITES[id],"Tomorrow uses the new board")


func _laws() -> void:
	var board := Circuit.new()
	board.setup([["S>.",".!E"],3])
	ok(board.tap(1) and not board.can_enter(4) and board.can_enter(2), "A diode only admits its own exit")
	board.reset()
	ok(board.tap(3) and board.tap(4) and board.alarms == 1, "Heat is live")
	ok(board.tap(1) and not board.tap(2) and board.tip.contains("links"), "Link budget enforced")
	ok(board.tap(3) and board.alarms == 0 and board.taps == [3], "Rewind refunds a hot link")
	for bad in [[-1], [1.25], [0], [1,1], [5], ["1"], [true], [null], [[]], [{}], [1,4], [99]]:
		ok(not board.restore(bad) and board.taps.is_empty(), "Invalid draft ignored "+str(bad))
	board.setup([["SV$E","..D."],6])
	ok(board.tap(1) and not board.tap(2) and board.cargo == "V","Can't take both fares")
	ok(board.suggest("$") == -1, "No hint through an impossible branch")
	board.setup([["SP#E","#P.D"],4])
	ok(board.tap(1) and board.path == [0,1,5] and board.taps == [1], "A tunnel consumes a single link")
	ok(board.tap(6) and board.tap(1) and board.path == [0,1,5], "Rewind to tunnel mouth")
	board.undo()
	ok(board.path == [0] and not board.done(), "Tunnel rewinds as one unit")


func _ticket(choice: String) -> void:
	gs.new_game()
	gs.apply_background("face")
	var info := Line.ticket(gs,0)
	var board := Line.program(info)
	board.choose(choice)
	for i in board.completion(): board.stage(i)
	if not ok(board.run(),"Patch validated for "+choice):return
	var path := board.record()
	ok(Line.block(gs,1) != "" and Line.block(gs,0) == "", "No skipping stops")
	var cash: int = gs.cash
	var rep: int = gs.reputation
	info.spare = 50
	info.index = 5
	ok(Line.send(gs,info,path.slice(0,1)).has("error") and cash == gs.cash,"No partial payout")
	gs.line_drafts.plaza = path.slice(0,1)
	var q := Line.send(gs,info,path)
	if not ok(not q.has("error"), "Delivery succeeds"): return
	ok(q.funds == (42 if choice == "V" else 107) and gs.cash == cash + q.funds, "No tampered payout")
	ok(q.rep == 2 and gs.reputation == rep + q.rep and q.heat == gs.heat, "Face perk and heat quoted exactly")
	ok(gs.line_history.get("plaza") == choice and gs.line_drafts.is_empty(), "Draft committed")
	ok(gs.total_integrity() == gs.base_integrity() + (2 if choice == "V" else 0), "Voice affects real combat")
	ok(gs.owned_gear.count("rig_script") == 1 and Line.block(gs,1).contains("Byte Bully"), "Starter gear, then gate")
	ok(Line.send(gs,info,path).has("error") and gs.cash == cash + q.funds, "Double press cannot pay twice")
	ok(gs.load_game() and gs.line_history.get("plaza") == choice and gs.line_started, "Ticket survives reload")


func _site(choice: String) -> void:
	var id := "parking_meter_node"
	gs.new_game()
	ok(Line.site_block(gs,id) != "", "Can't operate the desk without a laptop")
	gs.add_cash(100)
	ok(gs.buy_upgrade("used_laptop"),"Desk setup buys the real upgrade")
	# Cross the level threshold before sending, so the refill can't hide a double cost.
	gs.add_xp(10)
	var info := Line.site(gs,id)
	var board := Line.program(info)
	board.choose(choice)
	for i in board.completion(): board.stage(i)
	if not ok(board.run(),"Patch validated for "+choice):return
	var path := board.record()
	var paid: int = gs.cash
	var cpu: int = gs.cpu
	var food: int = gs.energy
	gs.day += 1
	ok(Line.send(gs,info,path).has("error") and not gs.exploited.has(id), "Yesterday's board has expired")
	gs.day -= 1
	gs.trace_active = true
	ok(Line.send(gs,info,path).has("error"), "An active chase interrupts delivery")
	gs.trace_active = false
	var q := Line.send(gs,info,path)
	if not ok(not q.has("error"),"Laptop accepts a new available link"): return
	ok(q.funds == (10 if choice == "V" else 20) and gs.cash == paid + q.funds + 25, "Site pays the selected rate plus the first connection goal")
	ok(q.bonus_cash == 25 and q.bonus_xp == 25 and not q.refill, "Bonus is visible on the receipt")
	ok(gs.cpu == cpu-1 and gs.energy == food-1 and gs.heat == q.heat, "Exactly one cost and correct heat")
	ok(gs.exploited.has(id) and gs.hacked_ever.has(id) and gs.line_history.is_empty(), "Site advances work without adding passengers")
	ok(Line.send(gs,info,path).has("error") and gs.cpu == cpu-1, "No duplicate site settlement")
	gs.sleep()
	ok(Line.site_block(gs,id) == "" and Line.site(gs,id).flip != info.flip, "New layout after sleep")


func _endings() -> void:
	gs.new_game()
	for flags in 64:
		var n := 0
		for i in 6:
			var keep := bool(flags & (1 << i))
			gs.line_history[Line.ORDER[i]] = "V" if keep else "$"
			n += int(keep)
		var summary := Line.ending(gs)
		ok(Line.next_stop(gs) == 6 and Line.count_voices(gs) == n, "Count every combination")
		ok(summary.title == ("All stations" if n == 6 else ("An empty carriage" if n == 0 else "The night shift")), "Ending reflects " + str(flags))
		ok(summary.art == (0 if n == 6 else (2 if n == 0 else 1)), "Distinct illustration for each outcome")
		if n > 0 and n < 6:
			ok(("Lio asks" in summary.text) == bool(flags & 32), "Last call changes the epilogue")
		ok(gs.combat_stats().integrity == gs.base_integrity() + n*2,"Only voices count toward integrity")

func _standby() -> void:
	const Power := preload("res://scripts/nightline/power_signal.gd")
	var panel := Power.new()
	panel.submit()
	ok(panel.draft == 4 and panel.live == 0, "The captured pulse is editable and off")
	ok((Power.LOG["Vending"] ^ Power.LOG["Vending + radio"]) == Power.RADIO, "The first pair identifies the radio")
	ok((Power.LOG["Clock"] ^ Power.LOG["Clock + platform"]) == Power.LAMP, "The second pair identifies the lamp")
	var wins := 0
	for pattern in 16:
		panel = Power.new()
		panel.submit()
		for bit in [1,2,4,8]:
			if (pattern ^ panel.draft) & bit: panel.tap(bit)
		ok(panel.live == 0 and panel.draft == pattern, "Only Write changes power")
		panel.submit()
		var overload := pattern in [7,11,13,14,15]
		ok(panel.tripped == overload and panel.live == (0 if overload else pattern),"Actual load for " + str(pattern))
		var copy := panel.snapshot()
		panel.restore(JSON.parse_string(JSON.stringify(copy)))
		ok(panel.snapshot() == copy, "Reload pattern " + str(pattern))
		if overload:
			panel.tap(Power.RADIO)
			ok(panel.snapshot() == copy, "Tripped switches cannot change")
			panel.submit()
			ok(not panel.tripped and panel.live == 0 and panel.draft == pattern, "Reset keeps the draft only")
		if panel.stage == Power.Stage.ONLINE:
			wins += 1
			ok(pattern == 10, "Only the lamp and radio advance")
			panel.submit()
			for bit in [0,1,4,2]:
				panel.tap(bit)
				panel.submit()
				ok(panel.live==10 and panel.stage==Power.Stage.BLINK and panel.missed==(bit==2),"Only the lamp acknowledges the train")
			panel.tap(8)
			panel.submit()
			ok(panel.stage==Power.Stage.REPLY and panel.live==10, "Blink restores both devices before the reply")
	ok(wins == 1, "Exactly one solution")
	panel.restore(["bad", 94, 15, true, true, "radio"])
	ok(panel.stage == Power.Stage.ARRIVAL and panel.live == 0, "Damaged draft can restart the opening")
