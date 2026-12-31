extends Node3D
## A clock-driven scene at each public stop. Keep the platform available
## even between departures. Only the two people who are here have bodies.
const Bus := preload("res://scripts/nightline/bus/service.gd")
const Coach := preload("res://scripts/nightline/bus/coach.gd")
const Rider := preload("res://scripts/nightline/bus/rider.gd")
const Street := Rider.Street
const Parcel := preload("res://scripts/nightline/bus/parcel.gd")
const Path := preload("res://scripts/nightline/footpath.gd")
const R := Bus.Roster
const STANDS := {
	"plaza":Vector2(11.68,44.32), "low_tide":Vector2(3.574,10.369),
	"kite_pier":Vector2(4.64,9.76), "market":Vector2(59.68,26.4),
	"underpass":Vector2(44.32,6.56), "corp_row":Vector2(4.64,26.4),
	"darknet":Vector2(16.72,14.11), "drowned_quarter":Vector2(21.92,17.44),
}
# Destinations are in district metres. Workers leave opposite ends of
# their stop for a shop, the pavement or the stage, then return to talk.
const AT := {
	"plaza":[Vector2(6.56,44.81),Vector2(11.13,36.98)],
	"low_tide":[Vector2(3.394,13.987),Vector2(4.82,7.939)],
	"kite_pier":[Vector2(3.2,14.31),Vector2(10.4,7.52)],
	"market":[Vector2(54.12,28.19),Vector2(61.63,22.26)],
	"underpass":[Vector2(39.9,4.23),Vector2(46.74,7.79)],
	"corp_row":[Vector2(4.21,32.94),Vector2(12.55,27.52)],
	"darknet":[Vector2(14.03,20.07),Vector2(21.3,10.32)],
	"drowned_quarter":[Vector2(17.25,18.64),Vector2(24.12,13.67)],
}
var boarding := false
var zone := ""
var shift := -1
var here: Node3D
var target: Area3D
var coach := Coach.new()
var riders: Array[Rider] = []
var roads: Array[PackedVector3Array] = []
var visits := PackedVector3Array()
var _leader: CharacterBody3D
var _parcel: Parcel
var _topic := ""
var _canopy: Node3D
var _words: Label3D
var _last_line := ""
var _spoken := -1
var _names := ""
var _delay := .0
var _change := -1.
var _still := false
var _tapped: Area3D
var _grace := .0
var _work_id := ""
var _hello := .0
var _companion: Node3D
var _duty: Rider


func install(street: Node3D, place: String) -> void:
	zone = place
	here = street
	_leader = street.main.player
	name = "NightBus"
	var p: Vector2 = STANDS[place]
	position = Vector3(p.x,0,p.y)
	rotation.y = PI*.25
	street.add_child(self)
	set_meta("waypoint",Bus.KEY)
	coach.build(self,zone,Bus.Film.Book.ink(zone).to_html(false),R.STOPS.find(zone))
	Street.solid(self,Vector3(2.491 if coach.lift else 4.568,1.63,1.354),Coach.BASE)
	target = street._interact(self,"Night bus",Vector3(1.87,1.66,.958),talk.bind(null))
	target.set_meta("approach",global_basis*Vector3(0,0,1.362))
	var half := 1.37 if coach.lift else 2.45
	target.tap_surfaces(coach,[AABB(Vector3(-half,.0,-.766),Vector3(half*2.,2.658,1.72))])
	var step := to_global(Vector3(0,0,1.367))
	street._mark(Bus.KEY,Vector2(step.x,step.z))
	_paths()
	_words = Label3D.new()
	_words.name = "Overheard"
	_words.font = UITheme.STRONG
	_words.font_size = 42
	_words.pixel_size = .00693
	_words.outline_size = 18
	_words.no_depth_test = true
	_words.outline_modulate = Color("101328")
	_words.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	_words.line_spacing = 1.
	add_child(_words)
	GameState.stats_changed.connect(refresh)
	refresh()


func _paths() -> void:
	var map := Path.new()
	map.reset(here)
	for point: Area3D in get_tree().get_nodes_in_group("interactable"):
		if not here.is_ancestor_of(point) or point==target or point.is_in_group("passer_by"): continue
		var place: Node = point.get_parent()
		if place.has_meta("passage"):
			map.reserve(point.global_position+place.global_basis.z*1.527,1.499)
		map.reserve(point.global_position,1.285)
		map.reserve(point.global_position+Path.FOREGROUND,1.28)
	for i in 2:
		var handoff := Vector3((i*2-1)*.893,0,.423)
		var walk := PackedVector3Array([handoff])
		var p: Vector2 = AT[zone][i]
		var line: PackedVector3Array = map.preview(to_global(handoff),Vector3(p.x,0,p.y))
		for point in line: walk.append(to_local(point))
		roads.append(walk)
		var desk := to_global(walk[-1])
		var side := 1. if i==0 else -1.
		var greeting := _visiting_spot(map,desk,side)
		if greeting==Vector3.ZERO:
			# At a narrow corner a customer can share another counter's
			# forecourt. Keep physical obstacles, relax queue spacing.
			var pavement := Path.new()
			pavement.reset(here)
			greeting = _visiting_spot(pavement,desk,side)
		visits.append(greeting)


# A visitor belongs beside a worker. Ending the walk on a conventional
# interaction radius can put the operator's head right over the work.
func _visiting_spot(map: Path, desk: Vector3, side: float) -> Vector3:
	var best := INF
	var facing := Vector3.ZERO
	for s in [side,-side]:
		for z in [.227,-.227,.453,-.453,.0]:
			var aim := desk+global_basis*Vector3(1.11*s,0,z)
			var p := map.landing(aim)
			if not p.is_finite(): continue
			var across := absf((p-desk).dot(global_basis.x))
			if p.distance_to(desk)>1.24 or across<.82: continue
			var score := p.distance_to(aim)+absf(z)*.29+(.16 if s!=side else .0)
			if score>=best: continue
			facing = p-desk
			best = score
	return facing


func _arrivals(n: int) -> void:
	for rider in riders:
		rider.hide()
		remove_child(rider)
		rider.queue_free()
	riders.clear()
	if _parcel:
		remove_child(_parcel)
		_parcel.queue_free()
	_topic = R.key(zone,n)
	_parcel = Parcel.new()
	add_child(_parcel)
	_parcel.make(Bus.Scenes[_topic].prop)
	var pair := R.pair(zone,n)
	_names = pair[0].capitalize()+" & "+pair[1].capitalize()
	for i in 2:
		var person := Rider.new()
		person.mount(self,pair[i],i,roads[i])
		person.approach = visits[i]
		riders.append(person)
	shift = n
	_last_line = ""
	_duty = null
	_work_id = ""
	_spoken = -1
	_change = -1.


func talk(person: Rider) -> void:
	if person and (not person in riders or not person.is_visible_in_tree()): return
	here.main.open_bus(person.area if person else target)


func refresh() -> void:
	if not is_inside_tree() or boarding: return
	_still = GameState.reduced_motion
	coach.seats(GameState.bus)
	if zone=="underpass":
		var here_now: bool = GameState.bus.get("loan",-1)==0
		if here_now and not _canopy:
			_canopy = preload("res://scripts/nightline/bus/canopy.gd").new()
			_canopy.hang(self,Vector3(-2.586,2.139,.037),.227)
		if _canopy: _canopy.visible = here_now
	_pose()


# A tapped walker is a moving destination. Let them acknowledge the tap,
# wait until the operator arrives, then leave time for the action button.
func waiting(delta: float) -> bool:
	var focus: Area3D = _leader.route.focus
	if not is_instance_valid(focus) or (focus!=target and not focus.has_meta("bus_rider")):
		_tapped = null
		return false
	if focus!=_tapped or _leader.route.walking:
		_tapped = focus
		_grace = 3.2
	_grace -= delta
	return _grace>.0


func _physics_process(delta: float) -> void:
	if not is_instance_valid(_leader) or GameState.is_ui_locked(): return
	_hello += delta
	_delay -= delta
	if _delay>.0 and shift==Bus.run(GameState): return
	# Don't skin two rigs and update a label every frame across town.
	var distance := global_position.distance_squared_to(_leader.global_position)
	var close := distance<169. or riders.any(func(r: Rider) -> bool: return r.global_position.distance_squared_to(_leader.global_position)<121.)
	_delay = .0 if close and not _still else .18
	_pose()


func _pose() -> void:
	var lens := _leader.get_node("Camera3D") as Camera3D
	# Match legibility at the two wider side stops as well as downtown.
	_words.pixel_size = lens.size*.000877
	var n := Bus.run(GameState)
	if shift!=n: _arrivals(n)
	var t := Bus.street_time(GameState)
	var speaking := floori((t-36.)/5.6)
	var active := speaking%2 if speaking>=0 and speaking<4 else -1
	var moving := t<3. or t>68.
	var words := "Night bus" if moving else _names
	if target.prompt_text!=words: target.prompt_text = words
	if _change!=t or (_duty and not _still):
		coach.pose(t,_still)
		for person in riders: person.pose(t,active,_still)
		_parcel.pass_across(t)
		_change = t
	if not _work_talk(): _caption(t,speaking)


func _work_talk() -> bool:
	var closest := 2.71*2.71
	var visitor: Rider
	if not GameState.trace_active:
		for person in riders:
			if not person.working: continue
			var d := _leader.global_position.distance_squared_to(person.global_position)
			if d<closest:
				visitor = person
				closest = d
	_duty = visitor
	if not visitor:
		_work_id = ""
		return false
	var chat: Array = Bus.Breaks[visitor.who][shift]
	if not is_instance_valid(_companion): _companion = here.get_node_or_null("Company")
	var together: bool = _companion and _companion.visible and _companion._ally==chat[0] and _companion.global_position.distance_squared_to(visitor.global_position)<20.
	var id := visitor.who+("+" if together else "")
	if id!=_work_id:
		_work_id = id
		_hello = .0
	var answering := together and not _still and _hello>=3.26
	# Keep the speaker still in the mobile reading mode. The full,
	# untimed transcript is on the actor’s own page.
	if not _still: visitor.acknowledge(_companion.global_position if answering else _leader.global_position,answering,_hello)
	var line: String = visitor.name+"\n"+(R.JOBS[visitor.who] if _still else chat[1])
	var at := visitor.position+Vector3.UP*2.164
	if answering:
		line = chat[0].capitalize()+"\n"+chat[2]
		at = to_local(_companion.global_position)+Vector3.UP*2.444
	# Center a wide caption over the pavement, even when the speaker is
	# at the edge of a narrow display.
	var eye := to_local(_leader.global_position)
	at.x = clampf(at.x,eye.x-1.216,eye.x+1.216)
	_words.position = at
	_words.visible = _still or _hello<(7.68 if together else 4.783)
	if _last_line!=line:
		_last_line = line
		_spoken = -2
		_words.text = line
		_words.modulate = Color(Coach.MINT if answering else Coach.CREAM)
	return true


func _caption(t: float, index: int) -> void:
	var local := to_local(_leader.global_position)
	var show_dialogue := absf(local.x)<2.477 and local.z>-.26 and local.z<5.55 and not GameState.trace_active
	_words.visible = false
	if not show_dialogue: return
	var speaker := -1
	var line := ""
	if index>=0 and index<4:
		speaker = index%2
		line = _names if _still else Bus.lines(GameState,_topic)[index]
	elif (t>57. and t<63.) or (t>3. and t<8.):
		line = _names
	if line=="" or not coach.visible: return
	_words.visible = true
	if _spoken==speaker and _last_line==line: return
	_spoken = speaker
	_last_line = line
	_words.position = Vector3(0,2.183,.582)
	_words.modulate = Color(Coach.CREAM)
	if speaker!=-1 and not _still:
		_words.modulate = Color(Coach.CREAM if speaker==0 else Coach.MINT)
		line = riders[speaker].name+"\n"+line
	_words.text = line


# Keep the focus on the threshold while the player walks through it.
func _close_up(u: float, lens: Camera3D) -> void:
	var here_now := to_global(Vector3(.0,.54,.217))-_leader.global_position
	lens.h_offset = lens.global_basis.x.dot(here_now)
	lens.v_offset = lens.global_basis.y.dot(here_now)
	lens.size = lerpf(5.825,5.417,u)+smoothstep(.59,.79,get_viewport().get_visible_rect().size.aspect())*.74


func _ride_frame(t: float) -> void:
	_words.hide()
	_parcel.hide()
	coach.pose(t,false)
	for person in riders: person.pose(t,-1,false)


func board(player: CharacterBody3D, veil: ColorRect) -> void:
	# The profile already contains the new street and run. Wait for the
	# regulars to file in before the operator and their walking friend.
	player.approach_door(-global_basis.z)
	var friend: Node3D = here.get_node("Company")
	var walking: bool = friend.join_ride(self,false)
	var last := 2.013 if walking else 1.76
	var lens: Camera3D = player.get_node("Camera3D")
	var prior := Vector3(lens.h_offset,lens.v_offset,lens.size)
	_close_up(.0,lens)
	var motion := create_tween().set_parallel(true)
	motion.tween_method(_close_up.bind(lens),.0,1.,last)
	motion.tween_method(_ride_frame,61.,66.43,1.173)
	motion.tween_method(_ride_frame,66.43,67.48,.296).set_delay(last-.297)
	var wait_at := to_global(Vector3(0,0,1.01))
	motion.tween_property(player,"global_position",wait_at,.323)
	motion.tween_callback(player._anim.play.bind("idle")).set_delay(.323)
	motion.tween_callback(player._anim.play.bind("walk")).set_delay(1.015)
	motion.tween_property(player,"global_position",to_global(Vector3(0,.27,-.78)),.48).from(wait_at).set_delay(1.015)
	if walking: motion.tween_method(friend.ride_step,.0,1.,.809).set_delay(1.176)
	motion.tween_property(veil,"modulate:a",1.,.286).set_delay(last-.286)
	await motion.finished
	lens.h_offset = prior.x
	lens.v_offset = prior.y
	lens.size = prior.z


func land(player: CharacterBody3D, veil: ColorRect) -> void:
	player.approach_door(global_basis.z)
	var friend: Node3D = here.get_node("Company")
	var walking: bool = friend.join_ride(self,true)
	var end := player.global_position
	player.global_position = to_global(Vector3(0,.217,-.796))
	var lens: Camera3D = player.get_node("Camera3D")
	var prior := Vector3(lens.h_offset,lens.v_offset,lens.size)
	_close_up(1.,lens)
	var motion := create_tween().set_parallel(true)
	motion.tween_method(_close_up.bind(lens),1.,.0,.851 if walking else .641)
	motion.tween_method(_ride_frame,2.935,3.54,.768 if walking else .64)
	motion.tween_property(player,"global_position",end,.438).set_delay(.411 if walking else .181)
	motion.tween_property(veil,"modulate:a",0.,.236)
	if walking: motion.tween_method(friend.ride_step,.0,1.,.764)
	await motion.finished
	lens.h_offset = prior.x
	lens.v_offset = prior.y
	lens.size = prior.z
	if walking: friend.finish_ride()
