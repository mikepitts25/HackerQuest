extends "res://tests/route_driver.gd"
## Walk with the real character, collisions and interaction sorting. A
## navigable cell alone doesn't establish that the right action is in reach.
const Catalog := preload("res://scripts/work_catalog.gd")
const Line := preload("res://scripts/nightline/line.gd")
var regular := 0
var jobs := 0
var player: CharacterBody3D
var arrival: Vector3
var micros := PackedInt64Array()

func scenario() -> void:
	gs.reputation = 113
	gs.line_started = true
	gs.last_district = "home"
	change_scene_to_file("res://scenes/iso/iso_main.tscn")
	await scene_changed
	main = current_scene
	player = main.player
	# Each origin is an independent fixture. No reputation or transit
	# shortcuts are used by the campaign tests that exercise the same paths.
	for id in ["home"] + Line.ORDER:
		main.current_district_id = ""
		main.go_to(id,"fast_travel")
		for frame in 8:await physics_frame
		var town: Node = main.world_container.get_child(0)
		if not ok(main.current_district_id == id, "Arrived in "+id):return
		arrival = player.global_position
		var stops := 0
		for action in get_nodes_in_group("interactable"):
			var prop: Node = action.get_parent()
			if not town.is_ancestor_of(action):continue
			if prop.is_in_group("work_source") or prop.is_in_group("crew_boss") or prop.has_meta("waypoint") or prop.is_in_group("night_relay"):
				await reach(action)
				regular += 1
				stops += 1
		if id=="market":await crossing(town)
		var count := 0
		# Place one real work marker at a time as in normal play.
		for work: Dictionary in Catalog.templates().values():
			for step: Dictionary in work.stages:
				if step.district != id:continue
				town._job_marker(Vector2(step.pos[0],step.pos[1]), Color.GOLD, work.name, step.objective, "sample", 1, true)
				await physics_frame
				var marker := get_first_node_in_group("job_marker")
				if not ok(marker != null, "Placed marker for "+work.name):return
				for action: Node in marker.get_children():
					if action is Area3D:
						await reach(action)
						count += 1
						jobs += 1
				marker.queue_free()
				await process_frame
		print(id, " • ",stops," destinations • ",count," work stages")
	var expected := 0
	for work: Dictionary in Catalog.templates().values():
		expected += work.stages.size()
	ok(regular >= 49 and jobs == expected, "No missing city targets")
	if not micros.is_empty():
		micros.sort()
		print("Route frame wall time in microseconds • ", ProjectSettings.get_setting("physics/3d/physics_engine"), " • steps ",micros.size(),
			" median ",micros[micros.size()/2]," p95 ",micros[roundi((micros.size()-1)*.95)]," p99 ",micros[roundi((micros.size()-1)*.99)])
	if failures == 0:print("CITY ROUTES PASSED • ",regular," destinations and ",jobs," work stages")


func reach(item: Area3D) -> void:
	var start: bool = player.walk_to(item)
	var guard := 1550
	while player.route.walking and guard > 0 and not gs.is_ui_locked():
		guard -= 1
		var began := Time.get_ticks_usec()
		await physics_frame
		micros.append(Time.get_ticks_usec()-began)
	for i in 2:await physics_frame
	var other: String = player._current.prompt_text if player._current else "none"
	ok(start and guard > 0 and player._current == item,
		"%s expected %s at %s. Reached %s with %s" % [main.current_district_id,item.prompt_text,item.global_position,player.global_position,other])
	player.global_position = arrival
	player.route.stop()
	for i in 3:await physics_frame


# Regression for a passing worker taking over the pawn counter's action.
# Overlap the two with no route selected, then request the person explicitly.
func crossing(town: Node) -> void:
	var service: Area3D
	var citizen: Area3D
	for action: Area3D in get_nodes_in_group("interactable"):
		if not town.is_ancestor_of(action):continue
		if action.get_parent().is_in_group("work_source") and action.prompt_text.contains("Pawn"):service=action
		if action.is_in_group("passer_by"):citizen=action
	if not ok(citizen!=null and service!=null,"Market has a worker and a desk"):return
	var person := citizen.get_parent() as Node3D
	var was := person.global_position
	person.set_process(false)
	player.route.stop()
	player.global_position = service.global_position+Vector3.BACK*.7
	person.global_position = player.global_position
	for i in 5:await physics_frame
	ok(player.in_reach(citizen) and player.in_reach(service),"Both prompts are possible")
	ok(player._current==service,"Someone crossing the desk cannot take its prompt")
	ok(player.walk_to(citizen) and player._current==citizen,"An explicit selection can still greet them")
	player.route.stop()
	person.global_position = was
	person.set_process(true)
	player.global_position = arrival
	for i in 4:await physics_frame
