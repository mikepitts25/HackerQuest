extends "res://tests/portrait_test.gd"
## Beyond the front door. Exercise the longest controls in full inventories,
## input feedback and substitute strings on the compact supported window.
const DATA := preload("res://scripts/game_data.gd")


func _with_insets(frame: MarginContainer) -> void:
	frame.add_theme_constant_override("margin_top",118)
	frame.add_theme_constant_override("margin_bottom",74)
	await wait_n()


func scenario() -> void:
	_device = "readability"
	root.size = SIZES.compact
	gs.new_game()
	gs.reduced_motion = true
	await wait_n()
	change_scene_to_file("res://scenes/ui/title_screen.tscn")
	await scene_changed
	await wait_n(9)
	ok(current_scene._reflection == null,"Reduce motion keeps the title lettering still")
	await _with_insets(current_scene._frame)
	await view(current_scene,"title_insets")
	var logo: Rect2 = current_scene._logo.get_global_rect()
	ok(logo.position.y >= 118. and logo.end.y + 42. < root.get_visible_rect().size.y * .30,
		"The title and subtitle fit between the sensor and the jellyfish")
	var start := button(current_scene,"NewGame")
	ok(start.get_global_rect().end.y <= 1206.,"New game clears the home indicator")
	var touch := InputEventMouseButton.new()
	touch.button_index=MOUSE_BUTTON_LEFT
	touch.pressed=true
	touch.position=start.get_global_rect().get_center()
	touch.global_position=touch.position
	root.push_input(touch,true)
	await process_frame
	ok(start.get_draw_mode()==BaseButton.DRAW_PRESSED,"Immediate pressed state")
	# Capture this frame. A long wait with a live mouse press lets a desktop
	# window activation cancel the release before the test can deliver it.
	if DisplayServer.get_name()!="headless":
		RenderingServer.force_draw(false)
		ok(root.get_texture().get_image().save_png(QA.output("pressed.png"))==OK,"Pressed state captured")
	touch.pressed=false
	root.push_input(touch,true)
	await wait_n(7)
	if not ok(current_scene.has_method("_select_skin"), "Releasing New Game opens the operator editor"):return
	await wait_n(10)
	var edit: LineEdit = current_scene._handle_edit
	edit.text="WWWWWWWWWWWWWWWW"
	ok(edit.text.length()==16,"Maximum-length handle")
	await _with_insets(current_scene._scroll.get_parent().get_parent())
	current_scene._buttons.gender.unlisted.text = "Sans mention"
	current_scene._buttons.gender.nonbinary.text = "Non binaire"
	current_scene._buttons.gender.fluid.text = "Genre fluide"
	current_scene._perk.text = "Gagnez un point de réputation supplémentaire à chaque fois que vous faites vos preuves."
	await view(current_scene,"operator")
	var begin := button(current_scene,"Go home")
	ok(button(current_scene,"Shuffle").global_position.y>=118. and begin.get_global_rect().end.y<=1206.,"Editor clears the sensor and home indicator")
	if not await press("Tab_makeup"):return
	await view(current_scene,"makeup_insets")
	if not await press("Tab_profile"):return
	if not await press("Go home"): return
	await wait_n(12)
	main=current_scene
	hud=main.hud
	if not await power_home(_power_insets):return
	gs.cash=12345678
	gs.day=12345
	gs.reputation=12345
	gs.status_seen=gs.status_index()
	gs.skill_points=123
	gs.has_computer=true
	gs.upgrades.append("used_laptop")
	gs.cpu=28
	gs.max_cpu=28
	gs.botnet_size=12
	for id: String in DATA.COSMETICS:
		if not gs.owns_cosmetic(id): gs.owned_cosmetics.append(id)
	for k: String in DATA.CONSUMABLES: gs.inventory[k]=25
	for k: String in DATA.ITEMS: gs.inventory[k]=12
	gs.stats_changed.emit()
	hud._apply_hud_insets(118.,74.)
	await view(hud,"counters")
	var status := hud.get_node("StatusCard")
	var dock := hud.get_node("NavigationDock")
	ok(status.position.y>=118. and dock.get_global_rect().end.y<=1206.,"Injected sensor and home-indicator margins")
	ok(hud.get_node("ActionButton").get_global_rect().end.y<dock.get_global_rect().position.y,"Separate action and navigation targets")
	for meter: Dictionary in hud._bars.values():
		ok(meter.bar.accessibility_name == meter.label.text and meter.label.text != "", "Gauge exposes its visible value")
		ok(meter.label.get_visible_line_count() == 1, "Vital fits a single line")
	hud._layout_safe_hud()
	gs.notify("SIGNAL FOUND    /    A message with enough space for an extra explanation.",Color.WHITE)
	await wait_n(6)
	ok(hud._reward_panel.visible and hud._reward_panel.mouse_filter==Control.MOUSE_FILTER_IGNORE,"Non-blocking reward")
	await view(hud,"banner")
	hud.show_confirm_dialog(["Pix: Tu es sur le point de quitter le quartier. Tu peux reprendre ton travail ici demain, après la fermeture du marché."],"D’accord, allons-y","Rester ici",func(): pass)
	await view(hud._dialog_panel,"offer")
	if not await press("Decline"): return
	for menu in ["MoreButton","MapButton","QuestsButton","BagButton","show_loadout","show_goods","show_favors","_open_phone","_open_skills","show_furnish","show_apartments","show_pet_shop","show_contracts","show_settings","_open_wifi"]:
		if menu.ends_with("Button"):
			if not await press(menu,hud):return
		else:
			hud.call(menu)
		await wait_n(6)
		var parent: Control = root.get_node("Navigation").page()
		if not ok(parent!=hud and gs.is_ui_locked(),"Open "+menu): continue
		audit(parent,menu)
		if menu=="_open_phone": ok(hud._phone_modal.scroll.scroll_vertical==0,"First message stays visible above travel offers")
		if menu in ["show_goods","_open_wifi","show_settings","MoreButton","_open_phone"]: await snap("test_"+menu)
		if menu=="MoreButton":
			if not await press("EditLook",parent):return
			var mirror := hud.get_node("EditOperator")
			await view(mirror,"edit")
			if not await press("Tab_style",mirror):return
			if not await press("outfit_jacket_arcade",mirror):return
			if not await press("hat_hat_conductor",mirror):return
			if not await press("headphones_ice",mirror):return
			await view(mirror,"wardrobe")
			ok(mirror._choice.hat=="hat_conductor" and mirror._choice.headphones=="ice" and mirror._choice.outfit=="jacket_arcade","Full wardrobe including station and arcade rewards")
			if not await press("Cancel",mirror):return
		if not await press("Back to city",parent):return
	main.shop.open()
	await wait_n(8)
	for dept: String in main.shop.DEPTS:
		if not await press(dept,main.shop):return
		await wait_n(5)
		audit(main.shop,dept)
	await snap("test_shop")
	if not await press("Back to city",main.shop):return
	main.terminal.open()
	await wait_n(8)
	await view(main.terminal,"desktop")
	if not await press("Commands"):return
	await view(main.terminal,"terminal")
	main.terminal.close_terminal()
	main.combat.start("ghost_admin")
	await wait_n(18)
	await view(main.combat,"rival")
	if not await press("Programs",main.combat):return
	await view(main.combat,"programs")
	ok(Engine.time_scale==1.0,"Normal clock throughout")
	if failures==0:print("READABILITY PASSED")

func _power_insets(screen: Control, beat: String) -> void:
	await _with_insets(screen.frame)
	ok(screen.pause.global_position.y>=118. and screen.submit.get_global_rect().end.y<=1206., "Sensor and home indicator clear at "+beat)
	await view(screen, "insets_"+beat)
	ok(screen.scroll.get_v_scroll_bar().max_value<=screen.scroll.size.y+1., "One view with cutouts at "+beat)
	if beat in ["power","blink"]:
		for b: Button in screen.console.keys:
			ok(b.size.x>=86. and b.size.y>=86. and screen.scroll.get_global_rect().encloses(b.get_global_rect()),"Signal switch on screen "+beat)
	if beat=="power":
		var old: String = screen.instruction.text
		screen.instruction.text="Rallumez la lampe du quai et la radio. Chaque chiffre 1 alimente un appareil. La réserve peut en alimenter deux."
		screen.submit.text="Écrire le signal sur le circuit de nuit"
		await view(screen,"translated")
		screen.submit.text="Write signal"
		screen.instruction.text=old
		await wait_n()
	elif beat=="blink":
		ok(screen.submit.disabled and screen.submit.get_draw_mode()==BaseButton.DRAW_DISABLED,"Blink disabled without a selection")
