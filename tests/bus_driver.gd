extends "res://tests/route_driver.gd"
const Bus := preload("res://scripts/nightline/bus/service.gd")
const R := Bus.Roster
const Film := Bus.Film
const Book := Film.Book
const Journey := preload("res://scripts/nightline/journey.gd")
var nav: Node
var snapshots := false


const Seats := Bus.Seats
const Punch := Seats.Punch


func crew_profile(still := true) -> void:
	nav = root.get_node("Navigation")
	snapshots = DisplayServer.get_name()!="headless"
	populate(gs,still)


static func populate(state: Node, still := true) -> void:
	state.line_started = true
	state.last_district = "plaza"
	state.reputation = state.max_reputation()
	state.defeated_crew_bosses.assign(GameData.RIOT_CREW_BY_DISTRICT.values())
	state.status_seen = state.status_index()
	state.tide = {"step":7,"route":"pumps","ending":"broadcast","partner":"paz","together":false,"dials":[]}
	state.street_seed = 13
	state.reduced_motion = still
	state.voice_vol = .0
	for i in Book.STOPS.size(): state.line_history[Book.STOPS[i]] = "$" if i%2 else "V"
	for z in Book.CASES: state.shore[z]={"step":4,"lead":0,"end":Book.CASES.find(z)%2}


func late_game(still := true) -> void:
	crew_profile(still)
	root.size=Vector2i(720,1280)
	ok(gs.save_game(),"Late game checkpoint")
	await load_city()


func load_city() -> void:
	change_scene_to_file("res://scenes/iso/iso_main.tscn")
	await scene_changed
	main = current_scene
	hud = main.hud
	await wait_n(9)


func page() -> Control:
	return main.get_node_or_null("UILayer/Timetable")


func stage(value: String) -> bool:
	return ok(page() and nav.page()==page() and gs._ui_locks==1 and page().page==value,"One input scope, "+value+"   /   "+str(page().page if page() else main.current_district_id))


func open_book() -> bool:
	if not await press("QuestsButton",hud) or not await press("BusJournal",hud): return false
	return stage("stops")


func walk_over() -> bool:
	await wait_n(7)
	var guard := 1240
	while main.player.route.walking and guard>0:
		guard -= 1
		await physics_frame
	await wait_n()
	var dest := Journey.find(main.world_container.get_child(0),Bus.KEY)
	if not ok(not gs.is_ui_locked() and dest and dest==main.player._current,"Arrive at "+str(main.current_district_id)+" "+str(main.player.global_position)): return false
	return await press("ActionButton",hud)


func aboard(who: String, dest: String) -> bool:
	if not await press("Board_"+who): return false
	for i in 205:
		if page() and page().page=="arrived": break
		await process_frame
	await wait_n(5)
	if not stage("arrived"): return false
	return ok(main.current_district_id==dest and gs.last_district==dest and not main.player.crossing and
		main.player.in_reach(main.bus_stop.target) and who in R.pair(dest,Bus.run(gs)),who+" at "+dest)
