extends "res://tests/route_driver.gd"
## Choosing a label only previews a route, including the return to a paused
## walk. The same real Map button and release events exercise every place.
const Line := preload("res://scripts/nightline/line.gd")
var visits := 0
var show_all := false
var visible_pins := 0


func scenario() -> void:
	show_all = DisplayServer.get_name()!="headless"
	gs.reputation = 113
	gs.status_seen = gs.status_index()
	gs.line_started = true
	gs.last_district = "home"
	change_scene_to_file("res://scenes/iso/iso_main.tscn")
	await scene_changed
	main = current_scene
	hud = main.hud
	var guide: Node = root.get_node("Navigation")
	for zone in ["home"]+Line.ORDER+GameData.SIDE_STOPS.keys():
		main.current_district_id = ""
		main.go_to(zone,"fast_travel")
		for i in 8:await physics_frame
		if not ok(main.current_district_id==zone and not gs.is_ui_locked(),"Visit "+zone):return
		var town: Node = main.world_container.get_child(0)
		var player: CharacterBody3D = main.player
		var at := player.global_position
		var cash: int = gs.cash
		var energy: int = gs.energy
		if not await press("MapButton",hud):return
		if not await press("LocalMap",hud):return
		await wait_n()
		var page := hud.get_node_or_null("WalkingMap")
		if not ok(page and guide.page()==page and gs._ui_locks==1,"Local map retains one lock"):return
		ok(page._book.has("Places") or page._book.has("Line"),"Local destinations "+zone)
		if zone in Line.ORDER: ok(page._book.has("Work") and page._book.has("Line"),"Sources and relay "+zone)
		var pairs := {}
		var categories := 0
		for group: String in page._book:
			categories += 1
			if page._book.size()>1 and not await press("Map"+group,page):return
			await wait_n(3)
			var panel: Control = page._plan
			var rect := Rect2(Vector2.ZERO,panel.size)
			var occupied := [panel._player]
			ok(not panel._pins.is_empty(),"Pins for "+group)
			for i in panel._pins.size():
				var pin: Button = panel._pins[i]
				var marker: Dictionary = page._book[group][i]
				var id: String = marker.key
				ok(not pairs.has(id) and not "bell" in id and not "cache" in id,"Unique public location "+zone+" "+id)
				pairs[id] = true
				var bounds := pin.get_rect()
				ok(rect.encloses(bounds) and bounds.size.x>=78. and bounds.size.y>=78.,"Fits "+id+" in "+str(rect)+" "+str(bounds))
				for placed: Rect2 in occupied:
					ok(not bounds.grow(3).intersects(placed), "Avoids overlaps "+zone+" "+group+" "+id)
				occupied.append(bounds)
				if not await press("Pin%d"%i,page):return
				if not ok(page._current.key==id and not page._walk.disabled,"Preview available "+id):return
				var area: Area3D = page._current.area
				ok(town.is_ancestor_of(area) and panel._selected==i,"Selected "+id)
				ok(player.global_position.distance_to(at)<.03 and gs.cash==cash and gs.energy==energy,"No movement or spending "+id)
				ok(player.in_reach(area) or panel._points.size()>0,"Reachable "+id)
				if show_all:
					ok(panel._view.render_target_update_mode in [SubViewport.UPDATE_ONCE,SubViewport.UPDATE_DISABLED],"Never in continuous mode")
				visible_pins += 1
			if show_all:
				await snap("walkmap_"+zone+"_"+group)
				if categories == 1: await _check_idle(panel)
			if failures:return
		if zone=="plaza":
			if not await press("StationList",page):return
			await wait_n(3)
			ok(guide.page()==hud._map_modal.root and gs._ui_locks==1 and not hud.has_node("WalkingMap"),"Nested back returns to route list")
			if not await press("LocalMap",hud):return
			await wait_n()
			page=hud.get_node("WalkingMap")
			if not await press("MapPlaces",page):return
			for i in page._book.Places.size():
				if page._book.Places[i].key=="pet_shop":
					if not await press("Pin%d"%i,page):return
			ok(page._current.key=="pet_shop","Pet shop destination")
		var target: Area3D = page._current.area
		var path: PackedVector3Array = page._plan._points.duplicate()
		if not await press("StartWalk",page):return
		await wait_n()
		if not ok(not hud.has_node("WalkingMap") and not hud._map_modal.root.visible and not gs.is_ui_locked(),"Walk closes both pages"):return
		if player.route.walking:
			ok(player.route.stops==path,"Preview and live path match "+zone)
			if zone=="plaza":
				if not await press("MapButton",hud):return
				var paused := player.global_position
				if not await press("LocalMap",hud):return
				page=hud.get_node("WalkingMap")
				if not await press("MapPeople",page):return
				ok(player.global_position.distance_to(paused)<.03 and player.route.stops==path,"Inspecting another destination preserves the walk")
				if not await press("StationList",page):return
				if not await press("Back to city",hud):return
		var guard := 1150
		while player.route.walking and guard>0 and not gs.is_ui_locked():
			guard-=1
			await physics_frame
		await wait_n()
		ok(guard>0 and player._current==target and gs.cash==cash and gs.energy==energy and not gs.is_ui_locked(),"Arrive without payment or activation "+zone)
		print("LOCAL ",zone," categories ",categories," places ",pairs.size()," destination ",target.prompt_text)
		visits += 1
		if failures:return
	ok(visits==9 and visible_pins>55,"Meaningful coverage")
	if failures==0:print("WALKING MAP PASSED • ",visible_pins," points across ",visits," neighborhoods")


# The rendering server can consume UPDATE_ONCE without updating the cached
# property. Move the survey camera off the city. If the view renders again,
# the pixels change. The normal gameplay camera and the player never move.
func _check_idle(panel: Control) -> void:
	var image: Image = panel._view.get_texture().get_image()
	var before := image.get_data()
	var camera: Camera3D = panel._camera
	var here := camera.position
	var center := image.get_pixel(image.get_width()/2,image.get_height()/2)
	var detail := false
	for x in range(1,image.get_width(),50):
		if image.get_pixel(x,image.get_height()/2)!=center: detail = true
	ok(detail,"The survey actually rendered a neighborhood")
	camera.position.x += 2000.
	await wait_n(3)
	await RenderingServer.frame_post_draw
	var after: PackedByteArray = panel._view.get_texture().get_image().get_data()
	camera.position = here
	ok(before==after,"Map texture stays frozen between layout changes")
