extends "res://tests/bus_driver.gd"
## Walk the actual pavement with all 16 regulars. Check that actors can
## be found with the street camera, waited for and spoken to on every run.
var player: CharacterBody3D
var lens: Camera3D
var stop: Node3D
var jobs := {}


func scenario() -> void:
	await late_game(false)
	player = main.player
	lens = player.get_node("Camera3D")
	for zone: String in R.STOPS:
		if zone!="plaza": main.go_to(zone,"fast_travel")
		await wait_n()
		stop = main.bus_stop
		if not ok(stop and stop.zone==zone,"Stop in "+zone): return
		var point: Area3D = stop.target
		var track: PackedVector3Array = player.route.preview(player.global_position,point.global_position,point)
		if not ok(not track.is_empty(),"Reach "+zone): return
		var stand := track[-1]+.06*Vector3.UP
		_move(stand)
		await wait_n()
		if not ok(player.in_reach(point),"Get to the door in "+zone): return
		for n in 4:
			await _run(n,stand)
			if failures>20: return
		if snapshots and zone in ["plaza","low_tide","corp_row","drowned_quarter"]:
			_seek(1,45.62)
			await snap("night_bus_dock_"+zone)
	gs.reduced_motion = true
	gs.stats_changed.emit()
	_seek(0,.1)
	var before: Vector3 = stop.riders[0].position
	var hand: Transform3D = stop.riders[0]._arms[0].transform
	_seek(0,68.)
	ok(stop.riders[0].visible and stop.riders[0].position==before and stop.riders[0]._arms[0].transform==hand and
		not stop._parcel.visible and stop._words.text==stop._names,"Still mode has no motion and no timed lines")
	ok(jobs.size()==64,"All 64 visits")
	if not failures: print("NIGHT BUS STREETS PASSED")


func _move(where: Vector3) -> void:
	player.route.stop()
	player.global_position = where


func _seek(n: int, t: float) -> void:
	main.set_physics_process(false)
	gs.bus.clock = Bus.BEAT*n+t
	stop.refresh()


func _run(n: int, stand: Vector3) -> void:
	_move(stand)
	var label := "%s %d "%[stop.zone,n]
	_seek(n,.0)
	await wait_n(3)
	var pair := R.pair(stop.zone,n)
	for i in 2:
		var r: Node3D = stop.riders[i]
		var visit := R.route(pair[i],n)
		ok(r.who==pair[i] and not r.visible and not player.in_reach(r.area),label+"leave "+r.who)
		ok(visit.zone==stop.zone and visit.other==pair[1-i] and r.length>2.,label+"route "+r.who)
		jobs[r.who+str(n)]=true
	_look_for_clipping(n,label)
	var prop: Node3D = stop._parcel
	ok(prop.item==Bus.Scenes[R.key(stop.zone,n)].prop and prop.get_child_count()>0 and prop.get_child_count()<=4,label+"small exchange object")
	_seek(n,7.23)
	await wait_n()
	for r in stop.riders:
		ok(r.visible and player.in_reach(r.area) and r.position.is_equal_approx(r.bend),label+"exit within reach "+r.who)
	_seek(n,20.)
	await wait_n()
	for r in stop.riders:
		ok(r.prop.visible and r.position.is_equal_approx(r.desk),label+"at work "+r.who+" "+str(r.position)+" / "+str(r.desk)+" "+str(r.prop.visible)+" "+str(gs.bus.clock))
		await _find(n,r,label)
		if page():
			await press("BusBack")
			return
	_move(stand)
	for i in 4:
		_seek(n,37.+i*5.6)
		var person: String = pair[i%2]
		var words: String = Bus.Scenes[R.key(stop.zone,n)].talk[i]
		ok(stop._words.visible and stop._words.text==person.capitalize()+"\n"+words,label+"hear "+person)
		ok(stop._parcel.visible==(i==1 or i==2 or i==3),label+"transfer "+str(i))
	gs.bus.chats={R.key(stop.zone,n):n%2}
	for i in 4:
		_seek(n,37.+i*5.6)
		var next: String = Bus.Scenes[R.key(stop.zone,n)].again[n%2][i]
		ok(stop._words.text==pair[i%2].capitalize()+"\n"+next,label+"tell the story after helping")
	gs.bus.erase("chats")
	_seek(n,67.)
	await wait_n()
	for r in stop.riders: ok(not r.visible and not player.in_reach(r.area),label+"all aboard "+r.who)
	_seek(n,71.94)
	main.set_physics_process(true)
	await wait_n(11)
	ok(Bus.run(gs)==(n+1)%4 and stop.shift==Bus.run(gs) and stop.riders[0].who==R.pair(stop.zone,Bus.run(gs))[0],label+"handoff")


func _look_for_clipping(n: int, label: String) -> void:
	var worst := INF
	var at := .0
	var speed := .0
	var last := [Vector3.INF,Vector3.INF]
	# Sample the path from the door to both jobs and back to the exchange.
	for i in range(70,357):
		var t := i*.1
		_seek(n,t)
		var gap: float = stop.riders[0].position.distance_to(stop.riders[1].position)
		if gap<worst:
			at = t
			worst = gap
		for j in 2:
			var r: Node3D = stop.riders[j]
			if last[j]!=Vector3.INF: speed = maxf(speed,10.*r.position.distance_to(last[j]))
			last[j] = r.position
	ok(worst>.76,label+"room to pass "+str(worst)+" at "+str(at))
	ok(speed<2.8,label+"no jumps "+str(speed))


func _find(n: int, r: Node3D, label: String) -> void:
	var track: PackedVector3Array = player.route.preview(r.global_position,stop.target.global_position,stop.target)
	if not ok(not track.is_empty(),label+"path from "+r.who): return
	var origin := r.global_position
	for node in track:
		if node.distance_to(r.global_position)>2.38:
			origin = origin.move_toward(node,maxf(0.,2.38-origin.distance_to(r.global_position)))
			break
		origin = node
	_move(origin+.06*Vector3.UP)
	await wait_n(4)
	main.set_physics_process(true)
	var xy := lens.unproject_position(r.global_position+.961*Vector3.UP)
	if snapshots and n==0 and r.who in ["kit","oona","punch","dex"]: await snap("night_bus_shift_"+r.who)
	await tap(xy)
	if not ok(player.route.focus==r.area,label+"tap "+r.who+" "+str(xy)+" found "+str(player.route.focus)): return
	var stamp := Bus.time(gs)
	var cap := 130
	while player.route.walking and cap>0:
		await physics_frame
		cap -= 1
	await wait_n(7)
	if not ok(cap>0 and player._current==r.area and Bus.time(gs)==stamp,label+"hold "+r.who): return
	if not await press("ActionButton",hud): return
	if not ok(page() and page().page=="rider" and button(page(),"MeetAt%d"%n),label+"show job "+r.who+" "+(page().page if page() else "")): return
	await wait_n()
	ok(Bus.time(gs)==stamp,label+"read at leisure")
	await press("BusBack")
	_seek(n,20.)
