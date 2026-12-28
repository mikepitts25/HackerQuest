extends "res://tests/navigation_test.gd"
## Start in slot 1 with a literal save made by the original build, use the
## other slots from the real front door, then exercise cancel and disk errors.
const TITLE := "res://scenes/ui/title_screen.tscn"
const FIXTURE := "res://tests/fixtures/legacy_6f7a02e.json"


func _file(slot: int) -> PackedByteArray:
	return FileAccess.get_file_as_bytes(gs.SAVE_SLOTS[slot]) if gs.has_save(slot) else PackedByteArray()


func _write(slot: int, data: PackedByteArray) -> void:
	var f := FileAccess.open(gs.SAVE_SLOTS[slot],FileAccess.WRITE)
	f.store_buffer(data)
	f.close()


func _title() -> void:
	change_scene_to_file(TITLE)
	await scene_changed
	await wait_n(10)


func _save_return() -> void:
	if not await press("MoreButton"):return
	if not await press("SettingsButton"):return
	if not await press("Title"):return
	await wait_n(15)
	ok(current_scene.scene_file_path==TITLE and not gs.autosave_enabled,"Title with autosaves off")


func _fit(handle: String, style: String, background: String) -> void:
	await solve(current_scene.get_node("Transmission"),"")
	if not await press("Choose your operator"):return
	await wait_n(12)
	current_scene._handle_edit.text=handle
	if not await press("Tab_style"):return
	if not await press(style):return
	if not await press("Tab_profile"):return
	if not await press(background):return


func _clear_extra() -> void:
	if not _test_profile(): return
	for target in [1,2]:
		var path: String = gs.SAVE_SLOTS[target]
		if FileAccess.file_exists(path): DirAccess.remove_absolute(ProjectSettings.globalize_path(path))


func scenario() -> void:
	nav = root.get_node("Navigation")
	_clear_extra()
	await _quiet_start()
	if failures==0:await _slots()
	_clear_extra()
	if failures==0:print("OPERATOR SLOTS PASSED")


func _quiet_start() -> void:
	gs.music_vol = 0.
	await _title()
	if not await press("TitleSettings"):return
	var panel := current_scene.get_node("Preferences")
	if not await press("MuteAll",panel):return
	if not await press("reduced_motion",panel):return
	ok(current_scene._edits.has("music_vol") and panel._silent(),"All includes an already muted channel")
	if not await press("SettingsDone",panel):return
	if not await press("NewGame"):return
	ok(audio.on_air=="" and gs.reduced_motion and not gs.has_save(),"Silent first call with no premature save")
	await _fit("Still","Slicker","Coder")
	if failures:return
	if not await press("Enter the Plaza"):return
	await wait_n(15)
	var opts:Dictionary = gs.peek_save(0).prefs
	ok(opts.reduced_motion and opts.music_vol==0. and opts.sfx_vol==0. and opts.voice_vol==0.,"First save starts with the title choices")


func _slots() -> void:
	var original := FileAccess.get_file_as_bytes(FIXTURE)
	_write(0,original)
	await _title()
	ok(gs.active_slot()==0 and gs.peek_save().handle=="Old Harbor","Original slot path")
	ok(not gs.reserve_operator(0,false) and not gs.reserve_operator(-1,true) and not gs.reserve_operator(3,false),"Never fall through to a different file")
	if not await press("NewGame"):return
	if not await press("NewSlot2"):return
	await _fit("Pulse","Neon","Runner")
	if not await press("gender_agender"):return
	if not await press("Tab_hair"):return
	if not await press("hair_waves"):return
	if failures:return
	ok(not gs.save_game() and not gs.has_save(1) and _file(0)==original,"Creation has not touched either file")
	if not await press("Enter the Plaza"):return
	await wait_n(12)
	ok(gs.active_slot()==1 and gs.peek_save(1).background=="runner" and gs.handle=="Pulse","Enter slot two")
	ok(gs.peek_save().outfit=="jacket_neon" and gs.owned("hoverboard"),"Correct appearance and class")
	if not await press("ActionButton"):return
	await solve(current_scene.get_node("UILayer/Transmission"),"$")
	if not await press("Back to the street"):return
	gs.voice_vol = .42
	gs.reduced_motion = true
	gs._notification(Node.NOTIFICATION_APPLICATION_PAUSED)
	ok(_file(0)==original and gs.peek_save(1).stops==1 and gs.peek_save(1).cash==122,"Fare and autosave isolated")
	await _save_return()
	if failures:return
	ok(current_scene._latest==1 and current_scene._info.handle=="Pulse","Most recent saved operator")
	var pulse := _file(1)
	if not await press("NewGame"):return
	if not await press("NewSlot3"):return
	await _fit("WWWWWWWWWWWWWWWW","Ember","Face")
	if not await press("gender_fluid"):return
	if not await press("Tab_hair"):return
	if not await press("hair_buns"):return
	if not await press("Tab_style"):return
	if not await press("Beanie"):return
	if not await press("Enter the Plaza"):return
	await wait_n(15)
	ok(gs.active_slot()==2 and gs.handle.length()==16 and gs.gear.is_empty() and gs.line_history.is_empty(),"Fresh third story")
	ok(gs.peek_save(0).appearance.gender=="unlisted" and gs.peek_save(1).appearance.hair=="waves" and gs.peek_save(2).appearance.hair=="buns","Separate styles in all three slots")
	if not await press("ActionButton"):return
	await solve(current_scene.get_node("UILayer/Transmission"),"V")
	if not await press("Back to the street"):return
	gs.voice_vol = .8
	gs.reduced_motion = false
	await _save_return()
	if failures:return
	ok(current_scene._latest==2 and gs.peek_save(2).voices==1 and _file(0)==original and _file(1)==pulse,"Independent latest story")
	var third := _file(2)
	if not await press("NewGame"):return
	var book := current_scene.get_node("Operators")
	for resolution in [Vector2i(360,640),Vector2i(393,852),Vector2i(600,800)]:
		root.size=resolution
		await wait_n(12)
		for index in 3:
			for prefix in ["ResumeSlot","ReplaceSlot"]:
				var action := button(book,prefix+str(index+1))
				if not ok(action!=null and action.size.y>=78. and action.size.x>=78.,"Three usable slots"):return
				var bounds:=action.get_global_rect()
				ok(bounds.position.x>=0 and bounds.end.x<=root.get_visible_rect().end.x,"Fits horizontally")
		await snap("operators_"+str(resolution.x))
	root.size=Vector2i(720,1280)
	await wait_n(10)
	if not await press("ReplaceSlot1",book):return
	ok(owner()==button(book,"Keep save"),"Replacement focuses safe choice")
	await key(KEY_TAB)
	ok(owner()==button(book,"Start over"),"Confirm action reachable")
	await joy(JOY_BUTTON_B)
	ok(owner()==button(book,"ReplaceSlot1") and nav.page()==book,"Cancel returns to selected slot")
	if not await press("ResumeSlot2",book):return
	await wait_n(14)
	ok(gs.active_slot()==1 and gs.handle=="Pulse" and gs.reduced_motion and is_equal_approx(gs.voice_vol,.42) and gs.line_history.plaza=="$","Switch back with personal preferences")
	ok(gs.appearance.gender=="agender" and gs.appearance.hair=="waves","Restored that operator’s identity and style")
	await _save_return()
	if failures:return
	ok(current_scene._latest==1 and _file(0)==original and _file(2)==third,"Replaying advances only its own slot")
	var checkpoint := _file(1)
	if not await press("TitleSettings"):return
	var access := current_scene.get_node("Preferences")
	if not await press("MuteAll",access):return
	ok(access._silent(),"Preview silence on the title")
	if not await press("MuteAll",access):return
	ok(is_equal_approx(gs.voice_vol,.42),"Keep the exact personal volume after a mute and restore")
	if not await press("relaxed_trace",access):return
	if not await press("SettingsDone",access):return
	ok(_file(0)==original and _file(1)==checkpoint and _file(2)==third,"Changing the title mixer never writes to a save")
	if not await press("Continue"):return
	await wait_n(14)
	ok(gs.active_slot()==1 and gs.handle=="Pulse","Quick Continue follows last operator")
	ok(gs.relaxed_trace and gs.reduced_motion and is_equal_approx(gs.voice_vol,.42),"The next run gets the selected timing and keeps other options")
	await _save_return()
	if failures:return
	pulse = _file(1)
	if not await press("NewGame"):return
	if not await press("ReplaceSlot3"):return
	if not await press("Start over"):return
	await _fit("Reef","Slicker","Coder")
	if failures:return
	var temp: String=gs.SAVE_SLOTS[2]+".new"
	if not ok(DirAccess.make_dir_absolute(temp)==OK,"Block staged write"):return
	var attempted := await press("Enter the Plaza")
	ok(DirAccess.remove_absolute(temp)==OK,"Restore writes")
	if not attempted:return
	gs._notification(Node.NOTIFICATION_APPLICATION_PAUSED)
	ok(_file(0)==original and _file(1)==pulse and _file(2)==third and not gs.autosave_enabled,"All slots intact after failed replacement")
	ok(current_scene._error.visible and current_scene._error.text.contains("save"),"Recoverable failure explained")
	if not await press("Enter the Plaza"):return
	await wait_n(15)
	ok(gs.handle=="Reef" and gs.active_slot()==2 and gs.line_history.is_empty() and _file(2)!=third,"Retry on same slot")
	await _save_return()
	if failures:return
	ok(_file(0)==original and _file(1)==pulse,"Unrelated profiles untouched")
	var corrupt := "unreadable".to_utf8_buffer()
	_write(2,corrupt)
	await _title()
	if not await press("NewGame"):return
	ok(button(current_scene,"ResumeSlot3")==null and current_scene._latest==1,"Damaged file does not shadow a playable save")
	await snap("operators_bad")
	if not await press("ReplaceSlot3"):return
	if not await press("Start over"):return
	await _fit("Beacon","Ash","Scrapper")
	_write(2,third)
	if not await press("Enter the Plaza"):return
	gs._notification(Node.NOTIFICATION_APPLICATION_PAUSED)
	ok(not gs.autosave_enabled and _file(0)==original and _file(1)==pulse and _file(2)==third,"Changed file cannot be silently overwritten")
	if not await press("Back"):return
	await wait_n(14)
	ok(not gs.load_game(5) and gs.load_game(0) and gs.handle=="Old Harbor","Original career still loads")
