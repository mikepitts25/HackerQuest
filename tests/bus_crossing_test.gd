extends "res://tests/bus_driver.gd"
## Follow both feet over the threshold and interrupt at each side. The
## trip is already punched before the animation can be backgrounded.
var _zone := "low_tide"
var _next := "kite_pier"


func scenario() -> void:
	await late_game(false)
	if not await _ready_to_leave(): return
	var old: Node3D = _ally()
	if not ok(old and old.visible and old._board and old._board.visible,"Board with Bea"): return
	if not await press("RideTogether"): return
	var t := 0
	var last := old.global_position
	var in_count := 0
	var out_count := 0
	var gap := INF
	var boarded := false
	var landed := false
	while not page() and t<217:
		var actor := _ally()
		if not ok(actor and actor._ally=="bea" and actor.visible and actor._board,"A friend at the threshold"): return
		var point := actor.global_position
		var departing: bool = main.current_district_id==_zone
		if not actor._steps.is_empty():
			if not ok(not actor._board.visible and gs._ui_locks==1 and main.bus_stop.coach.is_visible_in_tree() and hud.modulate.a==0.,"Keep the door and hold input"): return
			var p: Vector3 = main.bus_stop.to_local(point)
			var q: Vector3 = main.bus_stop.to_local(main.player.global_position)
			if p.z>-.28 and q.z>-.28: gap = minf(gap,p.distance_to(q))
			if departing:
				in_count+=1
				boarded = boarded or p.z<-.5
			else:
				out_count+=1
				landed = landed or p.z>1.
			if actor==old or out_count>1:
				if not ok(point.distance_to(last)<.48,"Steady movement "+str(point)+" from "+str(last)): return
		if snapshots and (t==24 or t==86 or out_count==28):
			RenderingServer.force_draw(false)
			var file := QA.output("night_bus_walk"+str(t)+".png")
			ok(root.get_texture().get_image().save_png(file)==OK,"Capture crossing")
			print("SHOT night_bus_walk",t)
		last = point
		t+=1
		await process_frame
	await wait_n(6)
	if not stage("arrived"): return
	print("WALK threshold ",in_count," / ",out_count," clear ",snappedf(gap,.001))
	ok(boarded and landed and in_count>75 and out_count>30 and gap>.58,"Board in order")
	ok(_ally().visible and _ally()._board.visible and _ally()._steps.is_empty() and hud.modulate.a==1. and not main.has_node("UILayer/RideStrip"),"Back on a board")
	ok(main.current_district_id==_next and not main._on_bus and not main.player.crossing,"Arrive together")
	if not await press("OffTheBus"): return
	for stop in ["leave","arrive","still"]:
		if not await _interrupt(stop): return
	if not failures: print("NIGHT BUS CROSSINGS PASSED")


func _ally() -> Node3D:
	return main.world_container.get_child(0).get_node("Company")


func _ready_to_leave(still := false) -> bool:
	gs.reduced_motion = still
	gs.bus={"clock":Bus.MEET,"trips":{"bea":{"step":2}}}
	main.go_to(_zone,Bus.KEY)
	if not ok(Film.bring(gs,"bea"),"Bring Bea"): return false
	await wait_n(9)
	main.open_bus(main.bus_stop.target)
	await wait_n(6)
	if not stage("meeting") or not await press("Local_bea"): return false
	return stage("trip")


func _interrupt(when: String) -> bool:
	if not await _ready_to_leave(when=="still"): return false
	page().ride_together("bea")
	if when=="arrive":
		for n in 180:
			if main.current_district_id==_next: break
			await process_frame
	if not ok(main._on_bus and gs._ui_locks==1 and gs.last_district==_next and (main.current_district_id==_zone)==(when=="leave"),"During "+when): return false
	var old := main
	root.remove_child(old)
	old.queue_free()
	await wait_n()
	if not ok(not gs.is_ui_locked() and gs.load_game() and gs.last_district==_next and Seats.stage(gs.bus,"bea")==Seats.ARRIVE,"Stay on the right side after "+when): return false
	await load_city()
	return ok(main.current_district_id==_next and not gs.is_ui_locked() and Film.active(gs)=="bea","Crew on restored street")
