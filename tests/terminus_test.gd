extends "res://tests/route_driver.gd"
## Verify the 3D silhouette, HUD clearance, camera projection and tap target
## together. The same script can be run on the simulator's small viewport.
const Line := preload("res://scripts/nightline/line.gd")
const SIZES := {"compact":Vector2i(360,640),"tall":Vector2i(393,852),"tablet":Vector2i(600,800)}

func scenario() -> void:
	gs.reputation = 124
	gs.status_seen = gs.status_index()
	gs.line_started = true
	gs.last_district = "drowned_quarter"
	gs.equipped.outfit = "raincoat"
	gs.r10t_finale_won = true
	gs.cafe_riot_beaten = true
	gs.completed_contracts.append("bounty_ai")
	gs.inventory["r10t_root_key"]=1
	gs.has_computer = true
	gs.max_cpu = 22
	gs.cpu = 16
	gs.gear = {"rig":"rig_trunkneedle"}
	for k: String in Line.ORDER:
		gs.line_history[k] = "V" if k not in ["market","darknet"] else "$"
		gs.defeated_crew_bosses.append(GameData.RIOT_CREW_BY_DISTRICT[k])
	change_scene_to_file("res://scenes/iso/iso_main.tscn")
	await scene_changed
	main=current_scene
	hud=main.hud
	var cam: Camera3D = main.player.get_node("Camera3D")
	var world: Node = main.world_container.get_child(0)
	var goal: Area3D = world._trunk_action
	var focus := goal.global_position
	await wait_n()
	for device: String in SIZES:
		root.size = SIZES[device]
		var runner: CharacterBody3D = main.player
		runner.route.stop()
		runner.global_position = focus + Vector3(3.24,0,.91)
		runner.reset_proximity()
		await wait_n(12)
		var crown := cam.unproject_position(focus+Vector3.UP*4.68)
		var center := cam.unproject_position(focus+Vector3.UP*3.67)
		var edge: float = hud._guide.get_global_rect().end.y
		var ground := cam.unproject_position(runner.global_position)
		var floor_hit: Variant = Plane(Vector3.UP,0).intersects_ray(cam.project_ray_origin(ground),cam.project_ray_normal(ground))
		print("BAY ",device," top ",crown," HUD ",edge," tap ",center," actor ",ground)
		ok(crown.y>edge+10 and ground.y < root.get_visible_rect().size.y*.77,"Crown and player clear both HUD strips")
		ok(floor_hit!=null and floor_hit.distance_to(runner.global_position)<.02,"Screen coordinates still project onto the correct pavement")
		if main._software_view:
			var small: Camera3D = main._software_view._camera
			ok(is_equal_approx(small.size,cam.size) and is_equal_approx(small.v_offset,cam.v_offset),"Small surface matches main view")
		await snap(device+"_terminus")
		await tap(center)
		for frame in 130:
			if not runner.route.walking:break
			await physics_frame
		await wait_n()
		ok(runner._current==goal and runner.route.focus==goal,"Tap the bell high above the machine to approach")
		ok(not gs.is_ui_locked(),"Arrival does not commit the duel")
	gs.reduced_motion = true
	await wait_n()
	var fixed := Vector2(cam.size,cam.v_offset)
	main.player.global_position = focus+Vector3(9,0,0)
	await wait_n()
	ok(fixed==Vector2(cam.size,cam.v_offset),"Reduced motion keeps one framing for the whole bay")
	main.go_to("plaza","night_line")
	await wait_n()
	ok(cam.v_offset==0. and cam.size==main._street_width,"Restore camera on district change")
	if failures==0:print("TERMINUS PASSED")
