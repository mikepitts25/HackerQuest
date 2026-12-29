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
	if current_scene.has_node("UILayer/FirstPower"):
		if not await press("PowerMenu"):return
		if not await press("Save and return to title"):return
		await wait_n(12)
		ok(current_scene.scene_file_path==TITLE and not gs.autosave_enabled,"Opening can save before the Plaza")
		return
	if not await press("MoreButton"):return
	if not await press("SettingsButton"):return
	if not await press("Title"):return
	await wait_n(15)
	ok(current_scene.scene_file_path==TITLE and not gs.autosave_enabled,"Title with autosaves off")


func _fit(handle: String, style: String, background: String) -> void:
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
	ok(audio.on_air=="" and gs.reduced_motion and not gs.has_save(),"Silent setup with no premature save")
	await _fit("Still","Slicker","Coder")
	if failures:return
	if not await press("Go home"):return
	await wait_n(15)
	await _standby_states()
	if failures:return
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
	if not await press("Go home"):return
	await wait_n(12)
	ok(gs.active_slot()==1 and gs.peek_save(1).background=="runner" and gs.handle=="Pulse","Enter slot two")
	ok(gs.peek_save().outfit=="jacket_neon" and gs.owned("hoverboard"),"Correct appearance and class")
	if not await power_home():return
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
	ok(current_scene._reflection == null, "Continuing a reduced-motion profile skips the title reflection")
	var pulse := _file(1)
	if not await press("NewGame"):return
	if not await press("NewSlot3"):return
	await _fit("WWWWWWWWWWWWWWWW","Ember","Face")
	if not await press("gender_fluid"):return
	if not await press("Tab_hair"):return
	if not await press("hair_buns"):return
	if not await press("Tab_style"):return
	if not await press("Beanie"):return
	if not await press("Go home"):return
	await wait_n(15)
	ok(gs.active_slot()==2 and gs.handle.length()==16 and gs.gear.is_empty() and gs.line_history.is_empty(),"Fresh third story")
	ok(gs.peek_save(0).appearance.gender=="unlisted" and gs.peek_save(1).appearance.hair=="waves" and gs.peek_save(2).appearance.hair=="buns","Separate styles in all three slots")
	if not await power_home():return
	if not await press("ActionButton"):return
	await solve(current_scene.get_node("UILayer/Transmission"),"V")
	if not await press("Back to the street"):return
	gs.voice_vol = .8
	gs.reduced_motion = false
	await _save_return()
	if failures:return
	ok(current_scene._latest==2 and gs.peek_save(2).voices==1 and _file(0)==original and _file(1)==pulse,"Independent latest story")
	var third := _file(2)
	for resolution in [Vector2i(360,640),Vector2i(393,852),Vector2i(600,800)]:
		root.size = resolution
		await wait_n(8)
		var bounds: Rect2 = current_scene._menu.get_global_rect()
		ok(root.get_visible_rect().grow(1.).encloses(bounds),"Long returning handle and actions fit "+str(resolution))
		ok(not current_scene._logo.get_global_rect().intersects(bounds),"Returning menu clears the wordmark")
		ok(owner()==button(current_scene,"Continue"),"Continue stays selected through resizing")
		await snap("returning_"+str(resolution.x))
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
	var attempted := await press("Go home")
	ok(DirAccess.remove_absolute(temp)==OK,"Restore writes")
	if not attempted:return
	gs._notification(Node.NOTIFICATION_APPLICATION_PAUSED)
	ok(_file(0)==original and _file(1)==pulse and _file(2)==third and not gs.autosave_enabled,"All slots intact after failed replacement")
	ok(current_scene._error.visible and current_scene._error.text.contains("save"),"Recoverable failure explained")
	if not await press("Go home"):return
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
	if not await press("Go home"):return
	gs._notification(Node.NOTIFICATION_APPLICATION_PAUSED)
	ok(not gs.autosave_enabled and _file(0)==original and _file(1)==pulse and _file(2)==third,"Changed file cannot be silently overwritten")
	if not await press("Back"):return
	await wait_n(14)
	ok(not gs.load_game(5) and gs.load_game(0) and gs.handle=="Old Harbor","Original career still loads")


func _reopen_4b() -> Node:
	await _save_return()
	if not ok(not gs.is_ui_locked() and audio.on_air=="", "Leaving the opening releases controls and audio"):return null
	if not await press("Continue"):return null
	await wait_n(15)
	var intro := current_scene.get_node_or_null("UILayer/FirstPower")
	if not ok(intro and gs.last_district=="home" and gs.is_ui_locked(),"Continue the same 4B draft"):return null
	return intro


func _standby_states() -> void:
	const Power := preload("res://scripts/nightline/power_signal.gd")
	var intro := current_scene.get_node_or_null("UILayer/FirstPower")
	if not ok(intro and current_scene.current_district_id=="home" and gs.line_started,"Home starts at Platform 4B"):return
	var original: Dictionary = JSON.parse_string(_file(0).get_string_from_utf8())
	var initial: Vector3 = current_scene.player.global_position
	var camera: Camera3D = current_scene.player.get_node("Camera3D")
	var side := Vector3.RIGHT if root.get_visible_rect().size.x > 1080. else Vector3.LEFT
	await tap(camera.unproject_position(initial + side * 1.35))
	await wait_n(38)
	ok(current_scene.player.global_position.distance_to(initial)>.5 and intro.power.stage==Power.Stage.ARRIVAL and gs.is_ui_locked(),"Floor tap walks without activating a fixture")
	var bench: Node3D = current_scene.world_container.get_child(0).get_node("repairs")
	var tap_point := camera.unproject_position(bench.global_position + Vector3.UP*.8)
	ok(intro.page.room.get_global_rect().has_point(tap_point), "Visible repairs bench is tappable beyond the text column")
	await tap(tap_point)
	if not await settle_power(intro):return
	if not ok(intro.power.stage==Power.Stage.LOG_OPEN and current_scene.player.global_position.distance_to(bench.global_position)<1.9, "Tap the repair bench to walk up and open the log"):return
	var log_page: Control = intro.page
	for i in 3:
		if not await press("PowerHint", intro):return
		ok(intro.power.live==0 and intro.power.draft==4 and not intro.power.written,"Hint leaves the switches alone")
	ok("1010" in log_page.feedback.text,"Final hint explains the write")
	if not await power_action("Write signal"):return
	ok(intro.power.live==4 and "Vending machine" in log_page.feedback.text,"The unedited pulse lights only the machine")
	if not await press("Bit3",intro):return
	ok(intro.power.live==4 and intro.power.draft==6,"Live and edited words are distinct")
	if not await power_action("Write signal"):return
	ok(intro.power.live==6 and "Radio" in log_page.feedback.text and "lamp" in log_page.feedback.text,"Wrong circuit names its devices")
	await snap("power_partial")
	for key in ["Bit2","Bit3"]:
		if not await press(key,intro):return
	if not await power_action("Write signal"):return
	ok(intro.power.live==0 and "NO POWER" in log_page.heading.text,"Writing zero cuts power")
	for key in ["Bit1","Bit2","Bit3"]:
		if not await press(key,intro):return
	ok("OVERLOAD" in log_page.heading.text and not intro.power.tripped,"Overload warning before Write")
	if not await power_action("Write signal"):return
	ok(intro.power.tripped and intro.power.live==0 and not button(intro,"Bit1"), "Breaker trips and locks the switches")
	await snap("power_trip")
	intro = await _reopen_4b()
	if not intro:return
	ok(intro.power.tripped and intro.power.draft==14, "The failed attempt survives a reload")
	if not await power_action("Reset breaker"):return
	ok(intro.power.draft==14 and intro.power.live==0,"Reset keeps edits without applying them")
	if not await press("Bit2",intro):return
	gs._notification(Node.NOTIFICATION_APPLICATION_PAUSED)
	var paused: Dictionary = JSON.parse_string(_file(0).get_string_from_utf8())
	var recovered := Power.new()
	recovered.restore(paused.line_drafts[Power.KEY])
	ok(recovered.snapshot()==intro.power.snapshot(),"Suspend saves the unsent draft %s -> %s" % [intro.power.snapshot(),recovered.snapshot()])
	var before := _file(0)
	var temp: String=gs.SAVE_SLOTS[0]+".new"
	if not ok(DirAccess.make_dir_absolute(temp)==OK, "Block the standby save in the QA profile"):return
	var attempted := await power_action("Write signal")
	ok(DirAccess.remove_absolute(temp)==OK, "Re-enable standby saves")
	if not attempted:return
	ok(_file(0)==before and intro.page._error.visible and intro.power.live==0 and intro.power.draft==10, "A failed save can retry without losing the switches or revealing Pix")
	if not await power_action("Write signal"):return
	ok(intro.power.live==10 and audio.on_air=="" and not button(intro,"Radio_call"),"Muted Pix still has captions")
	intro = await _reopen_4b()
	if not intro:return
	ok(intro.power.stage==Power.Stage.ONLINE and intro.power.live==10, "Resuming a powered home never asks for power again")
	if not await power_action("Listen to Train 09"):return
	ok(intro.page.submit.disabled and not button(intro,"Bit2") and not button(intro,"Bit4"),"Only live bits can blink")
	if not await press("Bit3",intro):return
	if not await power_action("Send blink"):return
	ok(intro.power.missed and intro.power.live==10 and intro.page.submit.disabled and "still here" in intro.page.feedback.text,"Radio returns, lamp stays on, passenger waits")
	await snap("power_missed")
	if not await press("Bit1",intro):return
	intro = await _reopen_4b()
	if not intro:return
	ok(intro.power.selected==8 and intro.power.live==10, "Unsent blink survives")
	if not await power_action("Send blink"):return
	intro = await _reopen_4b()
	if not intro:return
	ok(intro.power.stage==Power.Stage.REPLY and intro.power.live==10 and not button(intro,"Radio_sister"), "Read the reply before Pix recognizes Lio")
	if not await power_action("Let Pix hear the reply"):return
	intro = await _reopen_4b()
	if not intro:return
	ok(intro.power.stage==Power.Stage.PIX, "Resume after Pix before leaving")
	if not await power_action("Take the stairs to the Plaza"):return
	var after: Dictionary = JSON.parse_string(_file(0).get_string_from_utf8())
	for key: String in original:
		if not key in ["last_district","revision","line_drafts"]:
			ok(after[key]==original[key],"Opening did not change "+key)
	ok(after.last_district=="plaza" and not after.line_drafts.has(Power.KEY) and not Power.pending(gs),"Close only the 4B draft")
	current_scene.go_to("home","start")
	await wait_n()
	ok(gs.save_game(),"Save on returning to Platform 4B")
	await _save_return()
	if not await press("Continue"):return
	await wait_n(14)
	ok(gs.last_district=="home" and gs.line_history.is_empty() and not current_scene.has_node("UILayer/FirstPower") and not gs.is_ui_locked(),"Home stays lit without a ticket or a repeat puzzle")
