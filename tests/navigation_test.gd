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
	ok(owner()==button(current_scene,"NewGame"),"Return to call")
	await key(KEY_ENTER)
	var call := current_scene.get_node_or_null("Transmission")
	if not ok(call != null and owner() == call.rail,"keyboard opens and selects grid"): return
	await key(KEY_UP)
	ok(call.circuit.taps.size()==1,"arrow edits the wire")
	await key(KEY_BACKSPACE)
	ok(call.circuit.taps.is_empty(),"Backspace rolls it back")
	await key(KEY_TAB)
	ok(in_page(call,"relay controls") and owner()!=call.rail,"Tab reaches tools")
	await key(KEY_TAB,true)
	ok(owner() == call.rail,"Shift Tab to grid")
	await joy(JOY_BUTTON_RIGHT_SHOULDER)
	ok(owner()!=call.rail and call.is_ancestor_of(owner()),"controller reaches tools")
	await joy(JOY_BUTTON_LEFT_SHOULDER)
	ok(owner()==call.rail,"controller to rail")
	await snap("focus_incoming")
	for id in [JOY_BUTTON_DPAD_UP,JOY_BUTTON_DPAD_RIGHT,JOY_BUTTON_DPAD_RIGHT,JOY_BUTTON_DPAD_RIGHT,JOY_BUTTON_DPAD_DOWN]:
		await joy(id)
	if not ok(call.circuit.done(),"D-pad joins the call"):return
	await joy(JOY_BUTTON_A)
	if not ok(owner() == button(call,"Continue") and owner()!=null,"receipt gets focus"): return
	await joy(JOY_BUTTON_A)
	await wait_n(10)
	if not ok(current_scene.has_method("_select_skin"),"controller enters setup"): return
	ok(owner()==current_scene._swatches[1],"skin selected initially")
	await joy(JOY_BUTTON_DPAD_RIGHT)
	ok(owner()==current_scene._swatches[2],"directional traversal across choices")
	await key(KEY_ENTER)
	ok(current_scene._skin==2,"submit changed skin")
	await snap("focus_operator")
	var enter := button(current_scene,"Enter the Plaza")
	for i in 25:
		if owner()==enter: break
		await key(KEY_TAB)
	if not ok(owner()==enter,"Tab through operator form"):return
	await key(KEY_ENTER)
	await wait_n(14)
	main=current_scene
	if not ok(main.has_node("UILayer/HUD"),"street reached"): return
	hud=main.hud
	ok(not nav.browsing and owner()==null,"movement by default")
	await key(KEY_TAB)
	ok(nav.browsing and owner()==hud._guide,"Tab selects guide first")
	var start: Vector3 = main.player.global_position
	await key(KEY_ENTER)
	await wait_n(4)
	var station := main.get_node_or_null("UILayer/Transmission")
	if not ok(station != null and owner()==station.rail,"Guide opens the station board"):return
	await joy(JOY_BUTTON_A)
	ok(owner() == station._hint and station.rail.hint==-1,"No automatic cargo decision")
	await joy(JOY_BUTTON_DPAD_RIGHT)
	ok(owner() == station._fare_hint,"Controller can request a specific fare")
	await joy(JOY_BUTTON_A)
	ok(owner()==station.rail and station.rail.hint==8 and station.circuit.taps.is_empty(),"Hint returns to editable grid")
	await joy(JOY_BUTTON_DPAD_DOWN)
	await joy(JOY_BUTTON_DPAD_RIGHT)
	await key(KEY_ENTER)
	ok(station.circuit.cargo=="$" and station.rail.hint==10,"Continuation respects chosen route")
	await key(KEY_BACKSPACE)
	await key(KEY_BACKSPACE)
	await key(KEY_ENTER)
	await key(KEY_ENTER)
	ok(owner()==station.rail and station.rail.hint==0 and station.circuit.taps.is_empty(),"Switch sides without a purchase")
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
	if not ok(relay != null and owner()==relay.rail,"press E near relay"): return
	await joy(JOY_BUTTON_B)
	ok(not gs.is_ui_locked(),"cancel relay")
	main.combat.start("byte_bully")
	await wait_n(8)
	if not in_page(main.combat,"duel"): return
	await key(KEY_ENTER)
	in_page(main.combat,"rebuilt action tray")
	await key(KEY_ESCAPE)
	ok(gs.is_ui_locked() and main.combat.visible,"Escape cannot skip fight")
	await snap("focus_rival")
	if failures==0: print("NAVIGATION PASSED")
