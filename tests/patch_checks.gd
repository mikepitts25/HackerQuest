extends "res://tests/portrait_test.gd"
## Exercise the same offline editor used by every relay and optional desk file.
## Economic tests, old-save migration and full campaigns also use these files.
const Program := preload("res://scripts/nightline/patch_program.gd")
const Previous := preload("res://scripts/nightline/circuit.gd")


func _files() -> void:
	var count := 0
	var cool := {}
	var files := {}
	var keys := Line.ORDER + GameData.TARGETS.keys()
	if not ok(keys.size()==Program.Files.FILES.size(),"One program per station and target"):return
	for id: String in keys:
		var story := id in Line.ORDER
		if not ok(Program.Files.FILES.has(id),"Playable file for "+id):return
		var file: Dictionary = Program.Files.FILES[id]
		ok(not files.has(file.file) and file.voice!=file.fare,"Distinct targets and file for "+id)
		files[file.file] = true
		var variants := []
		for rot in (1 if story else 8):
			var quiet_heat := 0
			for choice: String in ["V","$"]:
				var b := Program.new(id,rot,0)
				b.choose(choice)
				var label := id+" "+str(rot)+" "+choice
				var solution := b.completion()
				if choice=="V":
					var version := [b.source,b.commands]
					ok(version not in variants,"Distinct daily file "+label)
					variants.append(version)
				if not ok(solution.size()>=2,"Solvable "+label): return
				var before := b.record()
				if b.hot>=0:
					var info := Line.ticket(gs,Line.ORDER.find(id)) if story else Line.site(gs,id)
					var base := Line.quote(gs,info,b)
					b.stage(b.hot)
					var louder := Line.quote(gs,info,b)
					ok(louder.heat==base.heat+base.penalty and base.penalty>0,"Alarm preview "+label)
					b.undo()
				for i in solution:
					var state := b.record()
					var previous := b.output
					ok(b.hint().key==i and b.record()==state,"Hint previews without editing "+label)
					if not ok(b.stage(i),"Apply command "+str(i)):return
					b.undo()
					ok(b.record()==state and previous==b.output,"Reversible "+label)
					b.stage(i)
				if not ok(b.run() and b.output==b.goal(),"Match "+label):return
				var load_back := Program.new(id,rot,0)
				ok(load_back.restore(JSON.parse_string(JSON.stringify(b.record()))) and load_back.passed and load_back.output==b.goal(),"Validated draft "+label)
				load_back.choose("$" if choice=="V" else "V")
				ok(not load_back.passed and not load_back.run(),"Review invalidated by new choice "+label)
				load_back.choose(choice)
				ok(load_back.stage(solution[0]) and before==load_back.record(),"A queued key can rewind "+label)
				count += 1
				if story: continue
				var heat: int = Line.quote(gs,Line.site(gs,id),b).heat
				if choice=="V": quiet_heat=heat
				else: ok(quiet_heat<heat,"Low Heat offers a genuinely cooler solution "+label)
				var upgrade := Program.new(id,rot,2)
				upgrade.choose(choice)
				for i in upgrade.completion(): upgrade.stage(i)
				if not ok(upgrade.run() and upgrade.alarms<=b.alarms,"Rig never hurts "+label):return
				if b.alarms>upgrade.alarms:
					cool[id]=true
					ok(b.restore(upgrade.record()) and not b.passed and not b.run(),"Cannot spend slots from an unequipped rig")
					ok(b.hint().undo>0,"Over-budget patch can rewind")
	print("PATCHES ",count," DETOURS ",cool.keys())
	ok(count==204,"Every possible target can be rebuilt")
	for id: String in GameData.TARGETS:
		if GameData.TARGETS[id].has("required_gear"):
			ok(cool.has(id),"Rig can avoid Heat on "+id)


func _late_rig() -> void:
	gs.new_game()
	gs.reputation=120
	gs.status_seen=gs.status_index()
	gs.has_computer=true
	gs.max_cpu=30
	gs.cpu=30
	var id := "ai_datacenter"
	var site := Line.site(gs,id)
	var base := Line.program(site)
	base.choose("$")
	for k in base.completion(): base.stage(k)
	if not ok(base.run() and base.alarms==1 and base.limit==4,"Stock rig can take the shortcut"):return
	var quick := Line.quote(gs,site,base)
	gs.grant_gear("rig_ghostroot",true)
	var upgraded := Line.site(gs,id)
	var b := Line.program(upgraded)
	b.choose("$")
	for k in b.completion(): b.stage(k)
	if not ok(b.run() and b.steps.size()==5 and not b.alarms and b.limit==6,"Ghostroot makes room for a quiet fifth command"):return
	var quote := Line.quote(gs,upgraded,b)
	ok(quote.funds==quick.funds and quote.heat==quick.heat-quick.penalty,"Identical pay, lower Heat")
	gs.line_drafts[id]=b.record()
	gs.grant_gear("rig_script",true)
	if not ok(gs.load_game(),"Resume after switching rigs"):return
	var over := Line.resume(Line.site(gs,id),gs.line_drafts[id])
	ok(not over.passed and over.steps==b.steps and over.hint().undo>0,"Keep excess commands without verification")
	ok(Line.send(gs,upgraded,b.record()).has("error") and not gs.exploited.has(id),"Unequipped gear cannot grant extra commands")
	gs.equip_gear("rig_ghostroot")
	var restored := Line.resume(Line.site(gs,id),gs.line_drafts[id])
	if not ok(restored.passed,"Equipping the matching rig restores the verified patch"):return
	var saved := Line.send(gs,upgraded,restored.record())
	ok(not saved.has("error") and saved.funds==quote.funds and gs.heat==quote.heat,"Final bill respects the cooler solution")


func _bad_drafts() -> void:
	var info := Line.ticket(gs,0)
	var b := Line.program(info)
	for invalid in [[], ["x"], ["a","b","c","d","e","f"], [1,2,3,4,5,6],
			[Program.VERSION,"market",0,"V",[0,3],true],[Program.VERSION,"plaza",1,"V",[0,3],true],
			[Program.VERSION,"plaza",0,"?",[0,3],true],[Program.VERSION,"plaza",0,"V",[0,3],"ok"]]:
		ok(not b.restore(invalid),"Reject malformed draft "+str(invalid))
	for steps in [[0,0],[0,9],[0,"3"],[0,true],[0,-1],[0,2.1],[[1],3],[{},3],[null],[0,1,2,3,4]]:
		ok(not b.restore([Program.VERSION,"plaza",0,"V",steps,true]),"Reject bad opcodes")
	for trial in [[[],true],[[0],true],[[0,3],false],[[1,2,3],true]]:
		var bad := [Program.VERSION,"plaza",0,"V",trial[0],trial[1]]
		ok(Line.send(gs,info,bad).has("error") and gs.line_history.is_empty(),"No untested or mismatched claim")
	for i in Line.ORDER.size():
		var old := Previous.new()
		old.setup(Previous.STOPS[i])
		for mode in ["V","$"]:
			var route := old.best_route(mode)
			var full := Line.resume(Line.ticket(gs,i),JSON.parse_string(JSON.stringify(route)))
			ok(full.passed and full.cargo==mode,"Ready legacy branch "+str(i)+mode)
			var part := Line.resume(Line.ticket(gs,i),route.slice(0,route.size()-1))
			ok(not part.passed and not part.steps.is_empty() and not part.completion().is_empty(),"Old work remains useful")
	ok(Line.resume(info,[false]).steps.is_empty(),"Junk route is discarded")


func _insets(page: Node, name: String) -> void:
	var frame: MarginContainer = page._col.get_parent()
	frame.add_theme_constant_override("margin_top",118)
	frame.add_theme_constant_override("margin_bottom",74)
	await wait_n(9)
	var scroller: ScrollContainer = page._scroll
	ok(page._tools.get_global_rect().end.y<=root.get_visible_rect().end.y-74+1,"Home indicator clear on "+name)
	ok(scroller.global_position.y>=118,"Notch clear on "+name)
	ok(scroller.get_v_scroll_bar().max_value<=scroller.size.y+1,"Whole patch visible with cutouts "+name)
	print("CUTOUT ",name," content ",scroller.get_v_scroll_bar().max_value," space ",scroller.size.y)
	audit(page,name)
	await snap("patch_"+name)


func _touch(point: Vector2, drag := Vector2.ZERO, hold: Node = null) -> void:
	var pixel := root.get_screen_transform() * point
	var target := root.get_screen_transform() * (point + drag)
	for down in [true,false]:
		var f := InputEventScreenTouch.new()
		f.index = 0
		f.position = pixel if down else target
		f.pressed = down
		Input.parse_input_event(f)
		await wait_n(2)
		if down and hold:
			await wait_n(20)
			ok(hold._previewing and hold.patch.steps.is_empty(),"Finger hold only previews")
		if down and not drag.is_zero_approx():
			var move := InputEventScreenDrag.new()
			move.index = 0
			move.position = target
			move.relative = target - pixel
			Input.parse_input_event(move)
			await wait_n(2)
	await wait_n(5)


func _inspect_command(t: Node, i: int, name: String) -> void:
	var record: Array = t.patch.record()
	var balance: String = t._price.text
	var drafts: Dictionary = gs.line_drafts.duplicate(true)
	var down := InputEventMouseButton.new()
	down.button_index=MOUSE_BUTTON_LEFT
	down.position=t._keys[i].get_global_rect().get_center()
	down.global_position=down.position
	down.pressed=true
	root.push_input(down,true)
	await wait_n(21)
	ok(t._previewing and t._console._result.text=="PREVIEW","Holding previews a command")
	ok(t._console._word==t.patch.apply(t.patch.output,i) and t.patch.record()==record,"Projected output has no side effects")
	if i==t.patch.hot: ok(t._price.text!=balance,"Heat preview follows held command")
	await snap("patch_hold_"+name)
	var drag := InputEventMouseMotion.new()
	drag.position=t._price.get_global_rect().get_center()
	drag.global_position=drag.position
	drag.relative=drag.position-down.position
	drag.button_mask=MOUSE_BUTTON_MASK_LEFT
	root.push_input(drag,true)
	await process_frame
	var up := InputEventMouseButton.new()
	up.button_index=MOUSE_BUTTON_LEFT
	up.position=drag.position
	up.global_position=drag.position
	root.push_input(up,true)
	await wait_n()
	ok(not t._previewing and t._console._word==t.patch.output and t.patch.record()==record,"Canceled hold restores the program")
	ok(t._price.text==balance and drafts==gs.line_drafts,"Canceled hold restores the cost and saved work")


func _plaza() -> void:
	main.open_relay(0)
	await wait_n(9)
	var t:Node=main.get_node("UILayer/Transmission")
	await snap("patch_idle")
	await _inspect_command(t,0,"ticket")
	await _insets(t,"plaza")
	if DisplayServer.get_name()=="headless":
		var start: Vector2 = t._keys[1].get_global_rect().get_center()
		await _touch(start,Vector2(0,-153),t)
		ok(not t._previewing and t.patch.steps.is_empty(),"Real touch drag cancels a key")
		await _touch(start,Vector2.ZERO,t)
		ok(not t._previewing and t.patch.steps==[1],"Held touch releases to a single command")
	else:
		if not await press("Op1",t):return
	if not await press("RunPatch",t):return
	ok(t._failed and not t.patch.passed and gs.line_history.is_empty(),"Rejection without consequences")
	await snap("patch_reject")
	if not await press("Undo",t):return
	if not await press("Op0",t):return
	await snap("patch_write")
	var old_run: Rect2 = t._run.get_global_rect()
	if not await compile_patch(t,"V"):return
	ok(not t._send.get_global_rect().intersects(old_run),"A second Run tap can never send")
	await snap("patch_review")
	await tap(old_run.get_center())
	ok(not t.patch.passed and gs.line_history.is_empty(),"Two quick presses return to edit")
	if not await compile_patch(t,"V"):return
	if not await press("Leave",t):return
	ok(gs.load_game() and gs.line_history.is_empty(),"Leave verified without paying")
	main.open_relay(0)
	await wait_n(8)
	t=main.get_node("UILayer/Transmission")
	ok(t.patch.passed and t._edit.has_focus(),"Verified program opens on Edit")
	if not await press("Send",t):return
	ok(gs.line_history.get("plaza")=="V","Paid Plaza")
	await snap("patch_rescued")
	if not await press("Continue",t):return
	await wait_n()


func _relays() -> void:
	# Use the real overlay for every full-length call at compact dimensions.
	# Gate progression and every actual settlement are covered by the campaigns.
	root.size = SIZES.compact
	await wait_n()
	for i in range(1,Line.ORDER.size()):
		var t: Node = load("res://scripts/nightline/transmission.gd").new()
		main.get_node("UILayer").add_child(t)
		t.open(Line.ticket(gs,i))
		await wait_n(9)
		if i==1 or i==3 or i==5: await snap("patch_station%d" % (i+1))
		await _insets(t,Line.ORDER[i])
		if not await compile_patch(t,"$"):return
		if not await press("Edit",t):return
		if not await press("Reset",t):return
		if not await press("Keep",t):return
		if not await press("Leave",t):return
		ok(not gs.line_drafts.has(Line.ORDER[i]) and not gs.is_ui_locked(),"Reset and leave "+Line.ORDER[i])


func _desks() -> void:
	gs.reputation=120
	gs.status_seen=gs.status_index()
	gs.energy=24
	gs.max_energy=24
	gs.max_cpu=30
	gs.cpu=30
	gs.has_computer=true
	gs.reduced_motion=true
	for clue in GameData.CRYPTOGRAM_CLUES: gs.solve_cryptogram(clue.id)
	main.terminal.open()
	await wait_n(8)
	var desk: Node = main.terminal.desk
	await snap("patch_desk")
	var n := 0
	for id: String in GameData.TARGETS:
		var window: String = ["compact","tall","tablet"][n%3]
		_device = id+" "+window
		root.size = SIZES[window]
		await wait_n(8)
		if desk.selected!=id and not await press("Select_"+id,desk):return
		if not await press("HackFile",desk):return
		await wait_n(8)
		var t: Node = desk._story
		if not ok(is_instance_valid(t) and t.patch.key==id,"Correct patch page for "+id):return
		await view(t,"deep")
		if window=="tall" or id in ["smart_billboard","darknet_market","motherlode_vault"]:
			await _insets(t,id)
		if id=="old_nas_box":
			await _inspect_command(t,t.patch.hot,"alarm")
			var rule: Label = t.find_child("Rule",true,false)
			rule.text="La commande COPIER remplace la deuxième case par le contenu de la première. La commande ÉCHANGER intervertit le contenu des deux cases."
			t._run.text="Tester la mise à jour"
			await wait_n(10)
			audit(t,"translation")
			await snap("patch_expanded")
			t._run.text="Run patch"
			rule.text=t.patch.instruction()
			await wait_n()
		var cost := [gs.cash,gs.heat,gs.cpu,gs.energy]
		var before: Rect2 = t._run.get_global_rect()
		if not await compile_patch(t,"$" if n%2==1 else "V"):return
		ok(not before.intersects(t._send.get_global_rect()),"Safe double tap "+id)
		ok(not t._console._pulse or not t._console._pulse.is_valid(),"Reduced motion "+id)
		if not await press("Edit",t):return
		if not await press("Leave",t):return
		await wait_n(6)
		ok(not gs.exploited.has(id) and [gs.cash,gs.heat,gs.cpu,gs.energy]==cost,"Editing costs nothing "+id)
		ok(main.terminal.visible and root.get_node("Navigation").page()==main.terminal,"Restore desk focus "+id)
		var returned := button(desk,"HackFile")
		ok(returned!=null and returned.text=="Resume patch" and root.gui_get_focus_owner()==returned,"Resume exact file "+id)
		n += 1
	ok(n==GameData.TARGETS.size(),"Every site was operated on screen")
	main.terminal.close_terminal()
	await wait_n(6)
	ok(not gs.is_ui_locked(),"All locks released")


func scenario() -> void:
	_files()
	_bad_drafts()
	_late_rig()
	if failures:return
	gs.new_game()
	gs.line_started = true
	gs.last_district = "plaza"
	change_scene_to_file("res://scenes/iso/iso_main.tscn")
	await scene_changed
	main = current_scene
	hud = main.hud
	await wait_n(9)
	await _plaza()
	if failures:return
	await _relays()
	if failures:return
	await _desks()
	if failures==0:print("PATCH CHECKS PASSED")
