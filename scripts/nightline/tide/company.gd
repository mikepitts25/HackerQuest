extends Node3D
## An invited ally keeps to the operator's flank. Sample the walking map
## without calling plot(), so following a friend can never cancel the
## player's route, buy something, or trigger a fight. No collision layer.
const Story := preload("res://scripts/nightline/tide/story.gd")
const Street := preload("res://scripts/nightline/tide/street.gd")
const Glider := preload("res://scripts/nightline/tide/glider.gd")
const Path := preload("res://scripts/nightline/footpath.gd")
const RIGHT := Vector3(.707107,0,-.707107)
const DOWN := Vector3(.707107,0,.707107)

var _operator: CharacterBody3D
var _path: Path
var _zone := ""
var _ally := ""
var _rig: Node3D
var _anim: AnimationPlayer
var _board: Glider
var _course := PackedVector3Array()
var _next := 0
var _sample := Vector3.INF
var _delay := 0.
var _side := -1.
var _focus: Area3D
var _fixtures := PackedVector3Array()


func join_street(district: Node3D, leader: CharacterBody3D, zone: String) -> void:
	name = "Company"
	_operator = leader
	_path = leader.route
	_zone = zone
	hide()
	district.add_child(self)
	# Work kiosks and relay holograms stand above their interaction areas.
	# Their fixed screen footprint matters even on a clear pavement tile.
	for kind in ["work_source","night_relay"]:
		for prop: Node3D in get_tree().get_nodes_in_group(kind):
			if district.is_ancestor_of(prop): _fixtures.append(prop.global_position)
	GameState.stats_changed.connect(_refresh)
	_refresh()


func _refresh() -> void:
	if not is_inside_tree(): return
	var id := Story.walking_with(GameState.tide,_zone)
	if id=="": id = preload("res://scripts/nightline/shore/mail.gd").walking_with(GameState.shore,_zone)
	if _ally!=id:
		if _rig:
			_rig.hide()
			_rig.queue_free()
			_rig = null
			_board = null
		_ally = id
		visible = false
		_course.clear()
		_delay = 0.
		_sample = Vector3.INF
		_side = -1.
		if id!="":
			_rig = Node3D.new()
			add_child(_rig)
			var model := Street.resident(_rig,id,Vector3.ZERO,0.,false)
			_anim = model.get_node("AnimationPlayer")
	set_physics_process(id!="")
	if not _rig: return
	if _operator._on_board():
		if not _board:
			_board = Glider.new()
			_rig.add_child(_board)
			_board.equip(id)
	elif _board:
		_board.hide()
		_board.queue_free()
		_board = null
		_rig.position.y = 0.
		_rig.rotation.z = 0.
	_motion(false,0.)


func _motion(moving: bool, speed: float) -> void:
	var walking := moving and not _board
	var mode := "walk" if walking else "idle"
	if _anim.current_animation!=mode: _anim.play(mode)
	_anim.speed_scale = clampf(speed*.303,.93,2.1) if walking else (0. if GameState.reduced_motion else 1.)


func _behind_fixture(end: Vector3) -> bool:
	for prop in _fixtures:
		var offset := prop-end
		var depth := offset.dot(DOWN)
		if depth>-.68 and depth<2.64 and absf(offset.dot(RIGHT))<1.246: return true
	return false


func _choose(leader: Vector3, arrive: bool) -> void:
	_sample = leader
	_focus = _operator._current
	_delay = .137
	var origin := leader if arrive else global_position
	var best := INF
	var facing := _side
	# Snap to a clear pavement tile. Keep the centre lane for the player
	# and their pet, switching sides only for a wall or a nearby contact.
	var gap := 1.626 if _board else 1.472
	for slot: Vector2 in [Vector2(_side,-.417),Vector2(-_side,-.417),Vector2(_side,.81),Vector2(-_side,.81),
			Vector2(_side*1.561,.473),Vector2(-_side*1.561,.473),Vector2(0.,-gap)]:
		var signum := signf(slot.x)
		var aim := leader+RIGHT*gap*slot.x+DOWN*slot.y
		var crossing := (origin-leader).dot(RIGHT)*signum<-.39
		var path := _path.pass_around(origin,aim,leader,true) if not arrive and crossing else _path.preview(origin,aim)
		if path.is_empty(): continue
		var end := path[-1]
		if end.distance_to(leader)<1.02: continue
		var length := 0.
		var at := origin
		for point in path:
			length += at.distance_to(point)
			at = point
		if length>origin.distance_to(leader)+3.64: continue
		var score := end.distance_to(aim)+length*.15+(.0 if _side==signum else .562)
		if slot.y>0.: score += .33
		if absf(slot.x)>1.: score += .73
		if _behind_fixture(end): score += 6.4
		# A station is often set back from the final step of the route.
		# Protect the projected face too, even a metre in front of it.
		if is_instance_valid(_focus):
			var offset := end-_focus.global_position
			if absf(offset.dot(RIGHT))<1.173 and absf(offset.dot(DOWN))<2.39: score += 4.2
		if absf((end-leader).dot(RIGHT))<.972: score += 1.3
		if score>=best: continue
		best = score
		facing = signum if signum!=0. else _side
		_course = path
		_next = 0
		if score<.672: break
	if best==INF: return
	_side = facing
	if arrive:
		global_position = _course[-1]
		_next = _course.size()
		var look := leader-global_position
		_rig.rotation.y = atan2(look.x,look.z)
		if _board: _board.reset()
		show()


func _physics_process(delta: float) -> void:
	if _operator.crossing or not _operator.is_visible_in_tree():
		if visible and _board: _board.reset()
		hide()
		_delay = 0.
		return
	var leader := _operator.global_position
	leader.y = 0.
	_delay -= delta
	var far := not visible or global_position.distance_squared_to(leader)>49.
	if _delay<=0. and (far or leader.distance_squared_to(_sample)>.025 or _operator._current!=_focus):
		_choose(leader,far)
	if not visible: return
	var pace := maxf(_operator.velocity.length()*1.14,5.25)
	var steps := delta*pace
	var before := global_position
	while _next<_course.size() and steps>0.:
		var step := global_position.distance_to(_course[_next])
		global_position = global_position.move_toward(_course[_next],steps)
		if step<=steps: _next += 1
		steps -= step
	var travel := global_position-before
	var moving := travel.length_squared()>.0001
	var dir := travel if moving else leader-global_position
	if dir.length_squared()>.001:
		_rig.rotation.y = lerp_angle(_rig.rotation.y,atan2(dir.x,dir.z),1.-exp(-delta*(16. if moving else 6.)))
	_motion(moving,pace)
	if _board: _board.ride(delta,moving,_rig)
