extends "res://tests/portrait_test.gd"
## Real tall/compact/tablet controls. Exercise safe margins, enlarged
## responses, a silent radio, the ten different punch strips and cabin.
const Driver := preload("res://tests/bus_driver.gd")
const Bus := Driver.Bus
const Seats := Bus.Seats
var nav: Node
var page: Control


func scenario() -> void:
	nav = root.get_node("Navigation")
	Driver.populate(gs)
	audio.apply_volumes()
	change_scene_to_file("res://scenes/iso/iso_main.tscn")
	await scene_changed
	main = current_scene
	hud = main.hud
	await wait_n()
	for device: String in SIZES:
		_device = device
		root.size = SIZES[device]
		await wait_n()
		var rect := root.get_visible_rect()
		if not ok(absf(rect.size.aspect()-Vector2(SIZES[device]).aspect())<.015, "Aspect ratio "+device): return
		await _guide()
		if failures: return
		await _tickets()
		if failures: return
		await _ending()
		if failures: return
	if not failures: print("NIGHT BUS PORTRAITS PASSED")


func _fit() -> void:
	await wait_n(5)
	page = main.get_node("UILayer/Timetable")
	if _device=="tall":
		var frame: MarginContainer = page._head.get_parent()
		frame.add_theme_constant_override("margin_top",126)
		frame.add_theme_constant_override("margin_bottom",79)
		await wait_n()


func _look(id: String, capture := false) -> void:
	await wait_n()
	var scroll: ScrollContainer = page.body.get_parent()
	var area: Rect2 = page._head.get_global_rect()
	var focus := root.gui_get_focus_owner()
	if _device=="tall": ok(area.position.y>=126 and area.end.y<=root.get_visible_rect().end.y-78,"Clear cutouts "+id+" "+str(area)+" "+str(root.get_visible_rect()))
	ok(root.get_visible_rect().grow(1.).encloses(area),"Inside window "+id)
	ok(scroll.get_h_scroll_bar().max_value<=scroll.size.x+1.,"No horizontal scroll "+id)
	ok(nav.page()==page and page.is_ancestor_of(focus),"Modal focus "+id)
	if scroll.is_ancestor_of(focus):
		ok(scroll.get_global_rect().grow(1.).encloses(focus.get_global_rect()),"Read selected action "+_device+" "+id)
	if id.begins_with("pass_"):
		var keys: Control = button(page,"PunchHint")
		var strip: Control = page.dispatch.desk.strip
		ok(scroll.get_global_rect().grow(1.).encloses(strip.get_global_rect().merge(keys.get_global_rect())),"See the whole puzzle and hint "+_device+" "+id)
	audit(page,id)
	if capture: await snap(_device+"_bus_"+id)


func _guide() -> void:
	gs.bus = {"clock":36.}
	main.go_to("plaza",Bus.KEY)
	await wait_n()
	main.open_bus()
	await _fit()
	await _look("stops",true)
	if not await press("BusRiders"): return
	await _look("riders",_device=="compact")
	if not await press("Rider_punch"): return
	await _look("route",_device=="tall")
	var key := page.find_child("Radio_shelter_punch",true,false)
	if not ok(key and key.disabled and audio.on_air=="","Read captions with speech muted"): return
	if not await press("BusBack") or not await press("BusCrew"): return
	await _look("crew",_device=="tablet")
	if not await press("Weather") or not await press("Lead_sky"): return
	await _look("list",_device=="compact")
	if not await press("Find_oona"): return
	if button(page,"SwapCaller") and not await press("SwapCaller"): return
	await _look("friends",_device=="tall")
	if not await press("Bring_vera"): return
	await _look("call")
	if not await press("Call_remy"): return
	if not ok(page.find_child("UseClues",true,false).disabled,"Disabled answer"): return
	await _look("compare",_device=="tall")
	if not await press("Part0_2") or not await press("Part1_1") or not await press("UseClues"): return
	await _look("wrong",_device!="tablet")
	if not await press("Part0_1") or not await press("Part1_0") or not await press("UseClues"): return
	await _look("solved",_device=="tablet")
	page.close_book()
	await wait_n()
	main.open_bus(main.bus_stop.target)
	await _fit()
	await _look("hello",true)
	var first := button(page,"Reply0")
	first.text += " and bring the old conductor’s suitcase down from the winding staircase"
	for l: Label in page.body.find_children("*","Label",true,false):
		if l.text.length()>32: l.text += " "+l.text.left(28)
	await wait_n()
	page.body.get_parent().ensure_control_visible(first)
	await _look("expanded",_device=="tall")
	if not await press("Reply0"): return
	await _look("thanks")
	if not await press("Departures"): return
	await _look("board",_device=="compact")
	page.close_book()
	await wait_n()


func _tickets() -> void:
	for who: String in Seats.JOBS:
		var plan := Seats.origin(who)
		gs.bus = {"clock":Bus.BEAT*plan.run+Bus.MEET}
		main.go_to(plan.zone,Bus.KEY)
		await wait_n(6)
		if not ok(Bus.Film.bring(gs,who),"Recruit "+who): return
		main.open_bus(main.bus_stop.target)
		await _fit()
		if not await press("Local_"+who): return
		await _look("trip_"+who,who=="moss")
		if not await press("StartPass") or not await press("PunchHint"): return
		await _look("pass_"+who,who in ["sena","kiko"] or _device=="compact")
		page.close_book()
		await wait_n()
		if failures: return


func _ending() -> void:
	gs.bus = {"clock":Bus.MEET,"trips":{}}
	for who: String in Seats.JOBS: gs.bus.trips[who]={"step":4,"end":1}
	main.go_to("drowned_quarter",Bus.KEY)
	await wait_n(6)
	main.open_bus(main.bus_stop.target)
	await _fit()
	if not await press("WithCrew") or not await press("Trip_alma"): return
	await _look("salon",true)
	if not await press("Vote"): return
	await _look("vote",_device=="compact")
	if not await press("Mandate1"): return
	await _look("outcome",_device=="tall")
	if not await press("Express") or not await press("NextExpress"): return
	await _look("express",_device=="tablet")
	page.close_book()
	await wait_n()
	ok(not gs.is_ui_locked(),"Street after final vote")
