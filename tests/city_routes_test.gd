extends "res://tests/route_driver.gd"
## Walk with the real character, collisions and interaction sorting. A
## navigable cell alone doesn't establish that the right action is in reach.
const Catalog := preload("res://scripts/work_catalog.gd")
const Line := preload("res://scripts/nightline/line.gd")
const Journey := preload("res://scripts/nightline/journey.gd")
const Visits := preload("res://scripts/iso/job_visits.gd")
var regular := 0
var jobs := 0
var timed := 0
var player: CharacterBody3D
var arrival: Vector3
var micros := PackedInt64Array()
var walks: Array[float] = []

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
		var pickups := {}
		# This walk spans several departures. Separate the fixed addresses
		# before yielding so a departed rider never persists in this list.
		var addresses := get_nodes_in_group("interactable").filter(func(a: Area3D) -> bool:
			return town.is_ancestor_of(a) and not a.has_meta("bus_rider"))
		for action in addresses:
			var prop: Node = action.get_parent()
			if prop.is_in_group("work_source") or prop.is_in_group("crew_boss") or prop.has_meta("waypoint") or prop.is_in_group("night_relay"):
				var arrived := await reach(action)
				if prop.has_meta("source_id"): pickups[prop.get_meta("source_id")] = arrived
				regular += 1
				stops += 1
		# Visit the people who are here now. The street tests exercise
		# all four shifts, including the two side stops.
		if id!="home":
			var stop: Node3D = main.bus_stop
			if not ok(stop and stop.target in addresses,"Public stop in "+id): return
			var service := preload("res://scripts/nightline/bus/service.gd")
			gs.bus.clock = service.BEAT*service.run(gs)+service.WORK
			stop.refresh()
			for rider in stop.riders:
				await reach(rider.area)
				timed += 1
		if id=="market":await crossing(town)
		var count := 0
		# Use the shipping binding and the actual reach areas, including the
		# alternate recipients and the desk in the operator's home.
		for key: String in Catalog.templates():
			var work: Dictionary = Catalog.templates()[key]
			var route: Array = work.stages.duplicate(true)
			for stage: Dictionary in work.stages:
				if stage.has("alternate"): route.append(stage.alternate)
			var last := arrival
			for index in route.size():
				var step: Dictionary = route[index]
				if step.district != id: continue
				var local_start: bool = index==0 and Catalog.sources()[work.source].district==id
				# Use the actual position at the previous counter. Cross-town
				# arrivals begin at the transit point like normal fast travel.
				if local_start: player.global_position = pickups[work.source]
				elif index>0 and index<work.stages.size() and route[index-1].district==id: player.global_position = last
				var sample := {"uid":"sample","target":step.target,"local_work":true,
					"district":id,"puzzle":{},"prompt":step.objective,"step":1,"steps_total":1}
				gs.active_jobs = [sample]
				town.refresh_job_markers()
				for frame in 3: await physics_frame
				var point := Journey.find(town,"sample")
				if not ok(point!=null and Visits.identify(point)==step.target,"Actual contact for "+key+" "+step.target):return
				ok(point.work_action.is_valid() and point.prompt_text==step.objective,"Customer interaction "+key)
				if step.target!="desk": ok(point.get_parent().has_node("Body") or point.get_parent().has_node("Cloak") or point.get_parent().has_node("Coat"),"Visible actor "+step.target)
				var source: Dictionary = Catalog.sources()[work.source]
				if local_start:
					var meters := point.global_position.distance_to(Vector3(source.pos[0],0,source.pos[1]))
					ok(meters>=12.,"Neighbor too near dispatch: "+key+" "+str(meters))
				var then := micros.size()
				last = await reach(point)
				if local_start:
					var seconds := float(micros.size()-then)/Engine.physics_ticks_per_second
					walks.append(seconds)
					ok(seconds>2.0,"First visit should leave the pickup area "+key)
				count += 1
				jobs += 1
				gs.active_jobs = []
				if step.kind=="handoff":
					gs.work_receipts = [{"day":gs.day,"template":key,"recipient":step.target}]
				town.refresh_job_markers()
				await process_frame
				ok(Journey.find(town,"sample")==null,"Work removed after handoff")
				if step.kind=="handoff":
					var prop: Node3D = point.delivered_parcel
					ok(prop and prop.is_visible_in_tree(),"Visible delivery to "+step.target+" on "+key)
					gs.work_receipts[0].day-=1
					town.refresh_job_markers()
					ok(prop and not prop.is_visible_in_tree(),"Customers put items away overnight")
					gs.work_receipts.clear()
		print(id, " • ",stops," destinations • ",count," work stages")
	var expected := 0
	for work: Dictionary in Catalog.templates().values():
		expected += work.stages.size()
		for stage: Dictionary in work.stages:
			if stage.has("alternate"): expected += 1
	ok(regular >= 49 + Line.ORDER.size() and jobs == expected and timed==2*Line.ORDER.size(), "No missing city targets")
	walks.sort()
	if not walks.is_empty():
		print("Same-district first visits • ",walks.size()," walks • base-speed seconds %.2f minimum / %.2f median / %.2f maximum" % [walks.front(),walks[walks.size()/2],walks.back()])
	if not micros.is_empty():
		micros.sort()
		print("Route frame wall time in microseconds • ", ProjectSettings.get_setting("physics/3d/physics_engine"), " • steps ",micros.size(),
			" median ",micros[micros.size()/2]," p95 ",micros[roundi((micros.size()-1)*.95)]," p99 ",micros[roundi((micros.size()-1)*.99)])
	if failures == 0:print("CITY ROUTES PASSED • ",regular," destinations, ",timed," riders and ",jobs," work stages")


func reach(item: Area3D) -> Vector3:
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
	var arrived := player.global_position
	player.global_position = arrival
	player.route.stop()
	for i in 3:await physics_frame
	return arrived


# Regression for a passing worker taking over the pawn counter's action.
# Overlap the two with no route selected, then request the person explicitly.
func crossing(town: Node) -> void:
	var service: Area3D
	var citizen: Area3D
	for action: Area3D in get_nodes_in_group("interactable"):
		if not town.is_ancestor_of(action):continue
		if action.get_parent().is_in_group("work_source") and action.prompt_text.contains("Pawn"):service=action
		if action.is_in_group("passer_by") and not action.has_meta("bus_rider"):citizen=action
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
