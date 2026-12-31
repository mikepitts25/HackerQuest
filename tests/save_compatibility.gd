extends "res://tests/route_driver.gd"
## Synthetic fixture exported by the unmodified GameState at 6f7a02e.
## Everything below runs in the isolated QA profile enforced by route_driver.
const TITLE := "res://scenes/ui/title_screen.tscn"
const FIXTURE := "res://tests/fixtures/legacy_6f7a02e.json"
const Appearance := preload("res://scripts/nightline/appearance.gd")

func _write(bytes: PackedByteArray) -> void:
	var file := FileAccess.open(gs.SAVE_PATH,FileAccess.WRITE)
	file.store_buffer(bytes)
	file.close()


func _title() -> void:
	change_scene_to_file(TITLE)
	await scene_changed
	await wait_n(15)


func scenario() -> void:
	var original := FileAccess.get_file_as_bytes(FIXTURE)
	var retired: Dictionary = JSON.parse_string(original.get_string_from_utf8())
	retired.skin_tone = "retired"
	retired.appearance = {"hair":"locs", "gender":"retired", "lips":null}
	_write(JSON.stringify(retired).to_utf8_buffer())
	var card: Dictionary = gs.peek_save()
	ok(card.skin==Appearance.COLORS.skin.peach and card.appearance.hair=="locs" and card.appearance.gender=="unlisted" and card.appearance.lips=="none","Recover retired appearance values independently")
	_write(original)
	await _title()
	await snap("continue")
	if not await press("NewGame"):return
	await snap("old_operator")
	if not await press("ReplaceSlot1"):return
	await snap("keep")
	if not await press("Keep save"):return
	ok(FileAccess.get_file_as_bytes(gs.SAVE_PATH)==original,"Cancelled replacement preserves every byte")
	if not await press("ReplaceSlot1"):return
	if not await press("Start over"):return
	await wait_n(11)
	gs._notification(Node.NOTIFICATION_APPLICATION_PAUSED)
	if not await press("Back"):return
	await wait_n(11)
	ok(FileAccess.get_file_as_bytes(gs.SAVE_PATH)==original,"Suspended creation and Back preserve every byte")
	gs.line_history = {"underpass":"$"}
	gs.tide = {"step":2,"partner":"rook","together":true}
	gs.street_stories = {"jin":{"day":1,"choice":0}}
	gs.street_seed = 145
	gs.appearance.hair = "buns"
	gs.appearance.gender = "woman"
	gs.voice_vol = 0.02
	gs.reduced_motion = true
	if not await press("Continue"):return
	await wait_n(18)
	main = current_scene
	hud = main.hud
	ok(gs.handle=="Old Harbor" and gs.apartment=="studio_loft" and gs.cash==5060 and gs.max_cpu==10,"Identity, housing and balance restored")
	ok(gs.platform_stage()==1 and gs.platform_clean and gs.rail_parts.is_empty() and gs.max_energy==12,
			"Original loft opens as a dry stop without re-awarding energy or inventing parts")
	ok(gs.appearance == Appearance.DEFAULT and gs.peek_save().appearance == Appearance.DEFAULT,"Original style restored without inheriting another operator’s choices")
	ok(not main.has_node("UILayer/FirstPower"),"Legacy operators bypass the home opening")
	ok(not gs.line_started and gs.line_history.is_empty(),"No stale progress injected")
	ok(gs.tide.is_empty() and gs.street_stories.is_empty() and gs.street_seed==0,"No visitor history or companion from another operator")
	ok(gs.gear.rig=="rig_script" and gs.inventory.old_gpu==5,"Equipment restored")
	ok(is_equal_approx(gs.music_vol,.36) and is_equal_approx(gs.sfx_vol,.27) and gs.voice_vol==1 and not gs.reduced_motion,"Sound and motion defaults")
	ok(gs.active_jobs.size()==1 and int(gs.active_jobs[0].cash)==74,"Existing work offer intact")
	ok(hud._task.key==gs.tracked_job,"Old job is still tracked")
	await follow()
	if not await press("START"):return
	for step in 6:
		if gs.active_jobs.is_empty():break
		var b: Dictionary = gs.active_jobs[0].puzzle
		if not await press(b.labels[b.answer[b.progress]]):return
	ok(gs.cash==5134 and gs.active_jobs.is_empty(),"Pays the agreed price")
	if not await press("QuestsButton"):return
	if not await press("Answer the Plaza relay"):return
	for frame in 1300:
		if not main.player.route.walking:break
		await physics_frame
	await wait_n(8)
	if not main.has_node("UILayer/Transmission"):
		if not await press("ActionButton"):return
	if not ok(main.has_node("UILayer/Transmission"),"Old operator can start Night Line"):return
	var page: Node = main.get_node("UILayer/Transmission")
	var solution: Array = page.patch.completion()
	for i in solution.slice(0,1):
		if not await press("Op%d" % i,page):return
	gs._notification(Node.NOTIFICATION_APPLICATION_PAUSED)
	var raw: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(gs.SAVE_PATH))
	ok(raw.line_drafts.plaza[4].size()==1 and raw.line_history.is_empty(),"Suspending saves a draft without collecting")
	await _title()
	if not await press("Continue"):return
	await wait_n(12)
	main = current_scene
	hud = main.hud
	ok(main.current_district_id=="plaza" and not gs.is_ui_locked(),"Resumed in Plaza without a stale lock")
	if not await press("ActionButton"):return
	page = main.get_node("UILayer/Transmission")
	await snap("resume")
	ok(page.patch.steps==solution.slice(0,1),"Draft restored into interactive puzzle")
	for i in solution.slice(1):
		if not await press("Op%d" % i,page):return
	if not await press("RunPatch",page):return
	if not await press("Send",page):return
	ok(gs.line_history.get("plaza")=="V" and not gs.line_drafts.has("plaza"),"Delivery consumes the draft")
	ok(gs.owned_gear.count("rig_script")==1,"No duplicate starter rig")
	if not await press("Back to the street"):return
	var old_cash: int = gs.cash
	for bad in ["{partial","{}",'{"version":42,"day":3,"cash":320}', '{"day":3,"cash":3,"line_history":"broken"}','{"day":3,"cash":3,"line_drafts":{"plaza":false}}']:
		_write(bad.to_utf8_buffer())
		await _title()
		ok(button(current_scene,"Continue")==null and not gs.load_game(),"Refuses damaged or newer file")
		gs._notification(Node.NOTIFICATION_APPLICATION_PAUSED)
		ok(FileAccess.get_file_as_string(gs.SAVE_PATH)==bad and gs.cash==old_cash,"Invalid data does not alter disk or session")
	var sample: Dictionary = JSON.parse_string(original.get_string_from_utf8())
	var job: Dictionary = sample.active_jobs[0].duplicate(true)
	var problems: Array = [
		{"gear":{"rig":"not_an_item"}},{"equipped":{"hat":"raincoat"}},
		{"owned_furniture":["broken"]},{"known_networks":[{"ssid":"Sun"}]},
		{"ambient":[{"name":false}]},{"skills":{"stealth":"easy"}},
		{"active_jobs":[{"uid":"unknown"}]},{"active_jobs":[{"uid":false}]},
		{"apartment":"unknown"},{"inventory":{"old_gpu":[]}},{"mastery":{"market":{}}},
		{"rail_parts":{"wharf":true}},{"rail_parts":{"plaza":"yes"}},{"rail_parts":{"market":false}},
		{"rail_parts":["plaza"]},{"platform_clean":32},
		{"tide":{"step":3,"route":"tape"}},{"street_seed":-1},{"street_stories":{"jin":{"day":1,"choice":9}}},
		{"daybreak":true},{"line_projects":{"plaza":"wired"}},{"active_pet":"missing"},
		{"quest_index":-1},{"cash":2.5},{"day":-2},{"version":1.5},
	]
	for changes: Dictionary in [{"step":0},{"step":9},{"stages":[null]},{"pos":[2,true]},
			{"cash":"74"},{"started":true,"puzzle":{"answer":[1],"labels":["A"],"progress":4}},
			{"started":true,"puzzle":{}},{"stages":[{"kind":"signal","district":"plaza","pos":[2],"energy":2}]}]:
		var broken := job.duplicate(true)
		broken.merge(changes,true)
		problems.append({"active_jobs":[broken]})
	for changes in problems:
		var corrupted := sample.duplicate(true)
		corrupted.merge(changes,true)
		var data := JSON.stringify(corrupted).to_utf8_buffer()
		_write(data)
		ok(gs.peek_save().is_empty() and not gs.load_game(),"Invalid nested data "+str(changes.keys()))
		ok(gs.cash==old_cash and FileAccess.get_file_as_bytes(gs.SAVE_PATH)==data,"No mutation on rejected save")
	# Older arrays of job ids still normalize. A real, started puzzle with
	# one successful step can be closed and reopened without burning energy.
	var legacy: Dictionary = sample.duplicate(true)
	legacy.known_networks = [{"ssid":"Sun","enc":2,"district":"plaza"}]
	legacy.active_jobs = [GameData.JOBS.keys().front()]
	_write(JSON.stringify(legacy).to_utf8_buffer())
	ok(gs.load_game() and gs.active_jobs.front() is Dictionary,"Older board job migrated")
	ok(gs.known_networks.size()==1 and gs.known_networks.front().enc is int and gs.known_networks.front().enc==2,"Saved network index restored")
	_write(original)
	ok(gs.load_game(),"Restore original data")
	var work := preload("res://scripts/work_system.gd")
	ok(work.start(gs,job.uid,1),"Begin an old signal job")
	var p: Dictionary = gs.active_jobs.front().puzzle
	ok(work.submit(gs,job.uid,1,p.answer[0],0),"Make progress")
	var left: int = gs.energy
	ok(gs.load_game() and gs.active_jobs.size()==1 and int(gs.active_jobs.front().puzzle.progress)==1 and gs.energy==left,"Resume in-progress puzzle")
	for tier in 4:
		var old := sample.duplicate(true)
		old.apartment = ["apt_4b","studio_loft","safehouse","penthouse"][tier]
		old.max_energy = 15+[0,2,3,5][tier]
		old.owned_furniture = ["smart_bed","arcade_cab","shag_rug"]
		_write(JSON.stringify(old).to_utf8_buffer())
		ok(gs.load_game() and gs.platform_stage()==tier and gs.platform_clean==(tier>0),"Legacy home "+old.apartment)
		ok(gs.max_energy==old.max_energy and gs.owned_furniture==old.owned_furniture,"Keep fittings and cap "+old.apartment)
		gs.save_game()
		ok(gs.load_game() and gs.max_energy==old.max_energy and gs.cash==old.cash,"Migration is repeatable "+old.apartment)
	_write(original)
	if failures==0:print("SAVE COMPATIBILITY PASSED")
