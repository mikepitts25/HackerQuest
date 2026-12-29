extends "res://tests/route_driver.gd"
## Real viewport events exercise the same stack as pointer input. This is a
## synthetic controller pass and never assumes a physical gamepad is present.
var nav: Node
var paid := false


func key(code: Key, shift := false) -> void:
	for down in [true,false]:
		var input := InputEventKey.new()
		input.pressed = down
		input.keycode = code
		input.physical_keycode = code
		input.shift_pressed = shift
		root.push_input(input,true)
		await process_frame
	await wait_n(3)


func joy(id: JoyButton) -> void:
	for down in [true,false]:
		var input := InputEventJoypadButton.new()
		input.pressed = down
		input.button_index = id
		root.push_input(input,true)
		await process_frame
	await wait_n(3)


func owner() -> Control:
	return root.gui_get_focus_owner()


func in_page(scope: Control, context: String) -> bool:
	var focused := owner()
	return ok(focused != null and scope.is_ancestor_of(focused) and focused.is_visible_in_tree() and nav.page() == scope,
		context + " expected inside " + str(scope) + ", got " + str(focused))


func _power_keys() -> void:
	var intro := main.get_node_or_null("UILayer/FirstPower")
	if not ok(intro != null and owner()==button(intro,"Read the power log"), "Focus the first home action"):return
	await joy(JOY_BUTTON_A)
	if not await settle_power(intro):return
	if not ok(owner()==button(intro,"Bit1") and owner()!=null, "Focus bit one"):return
	var where: Vector3 = main.player.global_position
	await joy(JOY_BUTTON_DPAD_RIGHT)
	ok(owner()==button(intro,"Bit2") and owner().has_focus(true), "D-pad across signal with visible focus")
	await snap("focus_power")
	await key(KEY_ESCAPE)
	var menu := intro.get_node_or_null("PowerPause")
	if not ok(menu and in_page(menu, "opening menu") and owner()==button(menu,"Resume"), "Pause focuses resume"):return
	await joy(JOY_BUTTON_RIGHT_SHOULDER)
	ok(owner()==button(menu,"Save and return to title"), "Pause contains controller navigation")
	await joy(JOY_BUTTON_B)
	ok(owner()==button(intro,"Bit2") and nav.page()==intro.page, "Cancel restores exact switch")
	await key(KEY_ENTER)
	await key(KEY_LEFT)
	await joy(JOY_BUTTON_A)
	await key(KEY_TAB)
	await key(KEY_TAB)
	if not ok(owner()==button(intro,"Bit3"), "Tab reaches the third switch"):return
	await joy(JOY_BUTTON_A)
	await joy(JOY_BUTTON_DPAD_DOWN)
	ok(owner()==button(intro,"Write signal") and intro.power.draft==10, "Down reaches Write with the intended bits")
	ok(intro.page.console._pattern == 10 and intro.page._signal == 0, "Draft changes without lighting the live display")
	ok(main.player.global_position.distance_to(where)<.001 and gs.is_ui_locked(), "No motion through the power console")
	await key(KEY_ENTER)
	if not ok(owner()==button(intro,"Listen to Train 09"),"Power receipt gets focus"):return
	ok(intro.page._signal == 10 and intro.page._word.text == "LIVE 1010", "Receipt shows the written signal")
	await joy(JOY_BUTTON_A)
	ok(owner()==button(intro,"Bit1") and intro.page.submit.disabled, "Select a blink first")
	await joy(JOY_BUTTON_DPAD_RIGHT)
	ok(owner()==button(intro,"Bit3"), "Skip inactive bits")
	await joy(JOY_BUTTON_DPAD_LEFT)
	await joy(JOY_BUTTON_A)
	await key(KEY_DOWN)
	if not ok(owner()==button(intro,"Send blink"),"Send enabled for one selected bit"):return
	ok(intro.page._signal == 10 and intro.page.console._pattern == 2, "Blink preview leaves the live circuit intact")
	await key(KEY_ENTER)
	if not await settle_power(intro):return
	if not ok(owner()==button(intro,"Let Pix hear the reply"),"Listen after the blink"):return
	await key(KEY_ENTER)
	if not ok(owner()==button(intro,"Take the stairs to the Plaza"),"Final story action"):return
	await joy(JOY_BUTTON_A)
	if not await settle_power(intro):return
	ok(main.current_district_id=="plaza" and not gs.is_ui_locked(),"Controller reaches the first relay")


func scenario() -> void:
	nav = root.get_node("Navigation")
	change_scene_to_file("res://scenes/ui/title_screen.tscn")
	await scene_changed
	await wait_n(6)
	if not ok(owner() == button(current_scene,"NewGame") and owner()!=null,"initial title focus"): return
	await joy(JOY_BUTTON_DPAD_RIGHT)
	if not ok(owner()==button(current_scene,"TitleSettings"),"D-pad reaches first-run options"):return
	await joy(JOY_BUTTON_A)
	var prefs := current_scene.get_node_or_null("Preferences")
	if not ok(prefs!=null and in_page(prefs,"mix") and owner()==button(prefs,"MuteAll"),"Focus mute on entry"):return
	await joy(JOY_BUTTON_A)
	ok(prefs._silent(),"Controller mutes all three channels")
	await joy(JOY_BUTTON_A)
	ok(not prefs._silent(),"Restore the mix")
	await key(KEY_TAB)
	ok(owner() is HSlider,"Reach music with keyboard")
	var start_music: float = gs.music_vol
	await key(KEY_LEFT)
	ok(gs.music_vol<start_music,"Adjust volume before playing")
	await key(KEY_RIGHT)
	await snap("focus_mixer")
	await joy(JOY_BUTTON_LEFT_SHOULDER)
	await joy(JOY_BUTTON_LEFT_SHOULDER)
	if not ok(owner()==button(prefs,"Credits"),"Back to credits"):return
	await joy(JOY_BUTTON_A)
	var credits := prefs.get_node_or_null("CreditsPage")
	if not ok(credits!=null and in_page(credits,"notices"),"Nested credits"):return
	await key(KEY_ESCAPE)
	ok(owner()==button(prefs,"Credits"),"Escape closes only the notices")
	await joy(JOY_BUTTON_B)
	ok(owner()==button(current_scene,"TitleSettings") and is_equal_approx(gs.music_vol,start_music),"Cancel back to settings trigger")
	await key(KEY_LEFT)
	ok(owner()==button(current_scene,"NewGame"),"Return to new game")
	await key(KEY_ENTER)
	await wait_n(10)
	if not ok(current_scene.has_method("_select_skin"),"controller enters setup"): return
	ok(owner()==current_scene._swatches[1],"skin selected initially")
	await joy(JOY_BUTTON_DPAD_RIGHT)
	ok(owner()==current_scene._swatches[2],"directional traversal across choices")
	await key(KEY_ENTER)
	ok(current_scene._skin==2,"submit changed skin")
	ok(current_scene._swatches[2].icon != null and current_scene._swatches[1].icon == null,
		"A visible check follows the selected swatch")
	await snap("focus_operator")
	var enter := button(current_scene,"Go home")
	for i in 25:
		if owner()==enter: break
		await key(KEY_TAB)
	if not ok(owner()==enter,"Tab through operator form"):return
	await key(KEY_ENTER)
	await wait_n(14)
	main=current_scene
	if not ok(main.has_node("UILayer/HUD"),"street reached"): return
	hud=main.hud
	await _power_keys()
	if failures:return
	ok(not nav.browsing and owner()==null,"movement by default")
	await key(KEY_TAB)
	ok(nav.browsing and owner()==hud._guide,"Tab selects guide first")
	var start: Vector3 = main.player.global_position
	await key(KEY_ENTER)
	await wait_n(4)
	var station := main.get_node_or_null("UILayer/Transmission")
	if not ok(station != null and owner()==station._keys[0],"Guide opens the patch console"):return
	await key(KEY_ENTER)
	ok(station.patch.steps==[0],"Enter queues a command")
	await key(KEY_BACKSPACE)
	ok(station.patch.steps.is_empty(),"Backspace rolls it back")
	await key(KEY_TAB)
	ok(in_page(station,"relay controls") and owner()==station._keys[1],"Tab reaches next command")
	await key(KEY_TAB,true)
	ok(owner() == station._keys[0],"Shift Tab to first key")
	await joy(JOY_BUTTON_RIGHT_SHOULDER)
	ok(owner()==station._keys[1] and station.is_ancestor_of(owner()),"controller reaches next key")
	await joy(JOY_BUTTON_LEFT_SHOULDER)
	ok(owner()==station._keys[0],"controller to first key")
	await snap("focus_incoming")
	await joy(JOY_BUTTON_DPAD_UP)
	ok(owner()==station._modes[0] and gs.line_history.is_empty(),"Target is reversible")
	await joy(JOY_BUTTON_DPAD_RIGHT)
	ok(owner()==station._modes[1],"Controller can request a fare")
	await joy(JOY_BUTTON_A)
	ok(station.patch.cargo=="$" and station.patch.steps.is_empty(),"Choice alone does not run code")
	for i in 3: await joy(JOY_BUTTON_DPAD_DOWN)
	ok(owner()==station._hint,"D-pad reaches Hint without disabled controls")
	await joy(JOY_BUTTON_A)
	ok(owner()==station._keys[2] and station._mark==2,"Hint follows the fare target")
	await joy(JOY_BUTTON_A)
	await joy(JOY_BUTTON_DPAD_RIGHT)
	await key(KEY_ENTER)
	ok(station.patch.output=="FARE" and gs.line_history.is_empty(),"Keyboard and pad build one program")
	await joy(JOY_BUTTON_DPAD_DOWN)
	if not ok(owner()==station._run,"Right column reaches Run"):return
	await joy(JOY_BUTTON_A)
	ok(station.patch.passed and owner()==station._edit,"Review defaults to harmless Edit")
	await key(KEY_ENTER)
	ok(not station.patch.passed and gs.line_history.is_empty(),"Double submit cannot commit the fare")
	await key(KEY_BACKSPACE)
	await key(KEY_BACKSPACE)
	ok(station.patch.steps.is_empty() and gs.line_history.is_empty(),"Undo without a purchase")
	await key(KEY_ESCAPE)
	ok(owner()==hud._guide and nav.browsing and gs.line_history.is_empty(),"Close without committing")
	await key(KEY_TAB)
	var map := button(hud,"MapButton")
	if not ok(owner()==map,"Tab reaches Map, got "+str(owner())): return
	await key(KEY_ENTER)
	if not in_page(hud._map_modal.root,"map"):return
	ok(map.get_focus_mode_with_override()==Control.FOCUS_NONE,"map isolates HUD")
	if not ok(owner()==button(hud,"LocalMap"),"First map focus is a reversible preview"):return
	await joy(JOY_BUTTON_A)
	var neighborhood := hud.get_node_or_null("WalkingMap")
	if not ok(neighborhood and owner()==neighborhood._tabs.Line and nav.page()==neighborhood,"Controller opens walking map"):return
	await joy(JOY_BUTTON_DPAD_RIGHT)
	await joy(JOY_BUTTON_A)
	if not ok(neighborhood._group=="Work" and owner()==neighborhood._tabs.Work,"Focus switches categories"):return
	for i in 12:
		if owner() in neighborhood._plan._pins: break
		await key(KEY_TAB)
	ok(owner() in neighborhood._plan._pins and owner().has_focus(true),"Keyboard can reach a map pin")
	await key(KEY_ENTER)
	ok(owner()==neighborhood._plan._pins[neighborhood._plan._selected],"Map preview follows the focused pin")
	ok(main.player.global_position.distance_to(start)<.03 and not main.player.route.walking,"No input bleed while previewing")
	await snap("focus_neighborhood")
	await joy(JOY_BUTTON_B)
	ok(nav.page()==hud._map_modal.root and owner()==button(hud,"LocalMap"),"Back restores map button")
	for i in 13:
		await key(KEY_TAB)
		in_page(hud._map_modal.root,"map loop %s" % i)
	await snap("focus_map")
	await joy(JOY_BUTTON_B)
	ok(owner()==map and nav.browsing,"Back restores Map")
	await joy(JOY_BUTTON_DPAD_RIGHT)
	ok(owner()==button(hud,"QuestsButton"),"D-pad across dock")
	await joy(JOY_BUTTON_A)
	in_page(hud._quests_modal.root,"quests")
	await key(KEY_ESCAPE)
	ok(owner()==button(hud,"QuestsButton"),"Escape restores Quests")
	await key(KEY_ESCAPE)
	ok(not nav.browsing and not gs.is_ui_locked(),"leave HUD")
	ok(start.distance_to(main.player.global_position) < .01,"navigation did not move player")
	await key(KEY_ESCAPE)
	if not in_page(hud._more_modal.root,"operator menu"): return
	await joy(JOY_BUTTON_DPAD_RIGHT)
	ok(owner()==button(hud,"GearButton"),"grid horizontal")
	await joy(JOY_BUTTON_A)
	in_page(hud._loadout_modal.root,"loadout")
	await joy(JOY_BUTTON_B)
	ok(not gs.is_ui_locked() and not nav.browsing,"leave non-browsing screen")
	gs.reduced_motion = true
	hud.show_confirm_dialog(["A price is coming.","Pay $80 for the lamp?"],"Pay $80","Leave",func(): paid=true)
	await wait_n(4)
	ok(owner()==hud._dialog_ok_btn,"first line can advance")
	await key(KEY_ENTER)
	ok(owner()==hud._dialog_cancel_btn,"new price defaults to decline")
	await key(KEY_ENTER)
	ok(not paid and not gs.is_ui_locked(),"double enter never buys")
	hud.show_confirm_dialog(["Pay $80 for the lamp?"],"Pay $80","Leave",func(): paid=true)
	await wait_n(4)
	await joy(JOY_BUTTON_DPAD_RIGHT)
	await joy(JOY_BUTTON_A)
	ok(paid and not gs.is_ui_locked(),"intentional purchase")
	main.terminal.open()
	await wait_n(4)
	in_page(main.terminal,"desk")
	await key(KEY_ENTER)
	ok(owner() is LineEdit,"command entry focused")
	await key(KEY_ESCAPE)
	in_page(main.terminal,"return from command entry")
	await key(KEY_ESCAPE)
	ok(not main.terminal.visible and not gs.is_ui_locked(),"exit desk")
	main.shop.open()
	await wait_n(6)
	in_page(main.shop,"shop")
	await key(KEY_ESCAPE)
	ok(not main.shop.visible and not gs.is_ui_locked(),"exit shop")
	await press("MoreButton")
	await press("SettingsButton")
	ok(not nav.browsing,"pointer switches directly")
	await key(KEY_ESCAPE)
	ok(not gs.is_ui_locked() and nav.page()==hud,"keyboard exit after pointer")
	await key(KEY_E)
	await wait_n(6)
	var relay := main.get_node_or_null("UILayer/Transmission")
	if not ok(relay != null and owner()==relay._keys[0],"press E near relay"): return
	await joy(JOY_BUTTON_B)
	ok(not gs.is_ui_locked(),"cancel relay")
	if not await platform_controls(): return
	main.combat.start("byte_bully")
	await wait_n(8)
	if not in_page(main.combat,"duel"): return
	await key(KEY_ENTER)
	in_page(main.combat,"rebuilt action tray")
	await key(KEY_ESCAPE)
	ok(gs.is_ui_locked() and main.combat.visible,"Escape cannot skip fight")
	await snap("focus_rival")
	if failures==0: print("NAVIGATION PASSED")


func platform_controls() -> bool:
	var before: int = gs.cash
	gs.cash = 30000
	main.go_to("home","start")
	await wait_n()
	var world: Node3D = main.world_container.get_child(0)
	main.player.position = world.get_node("repairs").position+Vector3.BACK*1.01
	await wait_n()
	var here: Vector3 = main.player.global_position
	await key(KEY_TAB)
	for i in 12:
		if owner()==hud._interact_btn: break
		await key(KEY_TAB)
	if not ok(owner()==hud._interact_btn,"Reach the repair bench from the HUD"): return false
	await joy(JOY_BUTTON_A)
	if not in_page(hud._apt_modal.root,"repairs"): return false
	ok(owner()==button(hud,"Sweep") and owner().has_focus(true),"Visible free cleanup on entry")
	await joy(JOY_BUTTON_DPAD_DOWN)
	ok(in_page(hud._apt_modal.root,"Repair navigation") and owner()!=button(hud,"Sweep"),"Move past locked repair")
	await snap("focus_repairs")
	await joy(JOY_BUTTON_B)
	ok(owner()==hud._interact_btn and nav.browsing and not gs.platform_clean,"Back restores bench")
	await key(KEY_ENTER)
	await key(KEY_ENTER)
	ok(not gs.is_ui_locked() and gs.platform_clean and gs.cash==30000,"One free cleanup")
	ok(main.player.global_position.distance_to(here)<.02 and not main.player.route.walking,"No input bleed while repairing")
	await key(KEY_ESCAPE)
	world = main.world_container.get_child(0)
	main.player.position = world.get_node("furnish").position+Vector3.BACK*1.01
	await wait_n()
	await key(KEY_E)
	if not in_page(hud._furnish_modal.root,"fittings"): return false
	ok(owner()==button(hud,"Install_smart_bed"),"First available fitting")
	for i in 11:
		await joy(JOY_BUTTON_RIGHT_SHOULDER)
		in_page(hud._furnish_modal.root,"fitting loop")
	await key(KEY_ESCAPE)
	ok(not gs.is_ui_locked() and not nav.browsing and gs.cash==30000 and gs.owned_furniture.is_empty(),"Cancel without purchase")
	gs.cash = before
	main.go_to("plaza","night_line")
	await wait_n()
	return true
