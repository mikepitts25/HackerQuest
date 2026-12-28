extends "res://tests/route_driver.gd"
## Resize the actual window through phone and tablet aspect ratios. Route
## through real Controls using projected pointer positions at each size.
const Line := preload("res://scripts/nightline/line.gd")
const SIZES := {"compact":Vector2i(360,640),"tall":Vector2i(393,852),"tablet":Vector2i(600,800)}
var _device := ""


func scenario() -> void:
	for device: String in SIZES:
		_device = device
		root.size = SIZES[device]
		await wait_n()
		var rect := root.get_visible_rect()
		print("PORTRAIT ",device," window ",root.size," logical ",rect.size)
		if not ok(absf(rect.size.aspect()-Vector2(SIZES[device]).aspect())<.015, "Aspect ratio "+device):
			return
		gs.new_game()
		change_scene_to_file("res://scenes/ui/title_screen.tscn")
		await scene_changed
		await view(current_scene,"title")
		if not await press("TitleSettings"):return
		var panel := current_scene.get_node("Preferences")
		await view(panel,"preferences")
		if not await press("Credits",panel):return
		var notices := panel.get_node("CreditsPage")
		await view(notices,"credits")
		if not await press("Godot",notices):return
		ok(notices._notice.text.contains("Godot") and notices._notice.text.length()>800,"Engine notice")
		if not await press("Fonts",notices):return
		ok(notices._notice.text.contains("SIL OPEN FONT LICENSE") and notices._scroll.scroll_vertical==0,"Font notices")
		await view(notices,"font")
		if not await press("Page down",notices):return
		ok(notices._scroll.scroll_vertical>0,"Scroll the license with a button")
		if not await press("Game",notices):return
		ok(notices._scroll.scroll_vertical==0,"Reset credits after the license")
		if not await press("CloseCredits",notices):return
		if not await press("SettingsDone",panel):return
		if not await press("Answer the call"):return
		var intro := current_scene.get_node("Transmission")
		await view(intro,"call")
		await solve(intro,"")
		if not await press("Choose your operator"):return
		await wait_n(9)
		await view(current_scene,"coat")
		for tab: String in ["hair", "features", "makeup", "style", "profile"]:
			if not await press("Tab_"+tab):return
			await view(current_scene,"creator_"+tab)
			var choices: ScrollContainer = current_scene._scroll
			ok(choices.get_v_scroll_bar().max_value<=choices.size.y+1.,device+" "+tab+" fits without scrolling")
			var rotate := button(current_scene,"TurnLeft").get_global_rect()
			ok(not rotate.intersects(button(current_scene,"Zoom").get_global_rect()),"Distinct rotation and zoom targets "+device+" "+tab)
		if not await press("Enter the Plaza"):return
		await wait_n(12)
		main = current_scene
		hud = main.hud
		await view(hud,"street")
		if not await press("MapButton"):return
		await view(hud._map_modal.root,"map")
		if not await press("LocalMap"):return
		var area := hud.get_node("WalkingMap")
		if not await press("MapWork",area):return
		if not await press("Pin2",area):return
		await view(area,"walking")
		if not await press("StationList",area):return
		if not await press("Back to city"):return
		if not await press("ActionButton"):return
		await wait_n()
		var board := main.get_node("UILayer/Transmission")
		await view(board,"first")
		if not await press("FareHint",board):return
		ok(board.rail.hint==8 and board.circuit.taps.is_empty(),"Fare hint before any edits")
		for target in [8,9]:
			await tap(board.rail.global_position+board.rail.center(target))
		if not await press("Hint",board):return
		ok(board.circuit.cargo=="$" and board.rail.hint==-1 and board._guide.text.contains("Undo 2 links"),"Voice hint respects the current route")
		await view(board,"rewind")
		for i in 2:
			if not await press("Undo",board):return
		if not await press("Hint",board):return
		ok(board.rail.hint==0 and board.circuit.taps.is_empty(),"Voice hint on the other branch")
		await solve(board,"V")
		await view(board,"reward")
		if not await press("Back to the street"):return
		# Also inspect the most crowded puzzle and ending without replaying
		# every gate. The campaign tests earn these screens without fixtures.
		gs.reputation = 144
		gs.status_seen = gs.status_index()
		gs.game_beaten = true
		gs.line_ending_seen = true
		for i in 5: gs.line_history[Line.ORDER[i]] = "V"
		main.current_district_id = ""
		main.go_to("drowned_quarter","night_line")
		await wait_n()
		main.open_relay(5)
		await wait_n()
		var last := main.get_node_or_null("UILayer/Transmission")
		if not ok(last!=null,"Last board available"):return
		await view(last,"deep")
		await solve(last,"V")
		await view(last,"final_receipt")
		if not await press("Back to the street"):return
		main._check_ending(true)
		await view(main.get_node("UILayer/LastTrain"),"carriage")
		if not await press("Doors"):return
		if button(main,"Doors") and not await press("Doors"):return
		await wait_n(44)
		await view(main.get_node("UILayer/LastTrain"),"end")
		if not await press("Keep exploring"):return
		await wait_n()
		if not await press("FollowRoute"):return
		await view(main.get_node("UILayer/BellBook"),"trail")
		if not await press("Back to the street"):return
		gs.cash = 30000
		main.open_relay(5)
		await wait_n()
		var office := main.get_node("UILayer/StationOffice")
		await view(office,"office")
		if not await press("WireBoard"):return
		await view(office,"switches")
		if not await press("BackToPlan"):return
		if not await press("ReviewBill"):return
		await view(office,"bill")
		if not await press("PayBill"):return
		await view(office,"reopened")
		if not await press("ExploreStation"):return
		if not ok(not gs.is_ui_locked(),"All panels release input"):return
		if failures:break
	if failures==0:print("PORTRAIT LAYOUTS PASSED")


func view(page:Node,key:String) -> void:
	await wait_n(9)
	audit(page,key)
	if key in ["call","first","deep"]:
		var rail: Node = page.rail
		ok(rail.spacing()>=65.,"Board touch spacing "+key+" "+str(rail.spacing()))
		var frame: Rect2 = rail.get_global_rect()
		ok(root.get_visible_rect().encloses(frame),"Board fits "+key)
	if DisplayServer.get_name()!="headless":
		await snap(_device+"_"+key)


func audit(page:Node,key:String) -> void:
	var screen:=root.get_visible_rect().grow(1.)
	for item: Node in page.find_children("*","Control",true,false):
		if not item is Button and not item is Label and not item is LineEdit:continue
		if not item.is_visible_in_tree() or item.get_viewport()!=root:continue
		var bounds:Rect2=item.get_global_rect()
		if item is Button or item is LineEdit:
			ok(bounds.size.x>=76. and bounds.size.y>=76.,"%s %s undersized %s %s" % [_device,key,item.text.left(30),bounds.size])
		var up:=item.get_parent()
		while up and up!=page and not up is ScrollContainer:
			up=up.get_parent()
		if up is ScrollContainer:
			if not up.get_global_rect().intersects(bounds):continue
			# Overflow along a scroll axis is expected. Clipping width is not.
			var clip:Rect2=up.get_global_rect()
			if up.horizontal_scroll_mode==ScrollContainer.SCROLL_MODE_DISABLED:
				ok(bounds.position.x>=clip.position.x-1. and bounds.end.x<=clip.end.x+1.,"%s %s clipped row %s" % [_device,key,item.text.left(34)])
			continue
		ok(screen.encloses(bounds),"%s %s overflow %s %s" % [_device,key,item.text.left(36),bounds])
