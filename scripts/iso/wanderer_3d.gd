extends Node3D
## Ambient wanderer for the iso city: the 3D cousin of wanderer.gd.
## Public pedestrians share the district pavement map. Patrols and street
## encounters keep their original independent steering. Drive the character’s
## built-in idle/walk animations. Idle moments sometimes produce a speech
## bubble — generic muttering, sweep-nerves when your heat is up, and
## starstruck recognition when somebody notorious walks past.

@export var area_center := Vector3.ZERO
@export var area_size := Vector2(5, 3)
@export var speed := 0.9
# Hoverboarder mode (G7): rides a glowing deck, glides (legs still) instead of
# walking, banks into turns, and barely pauses between trips.
@export var rider := false

var _map: RefCounted
var _operator: Node3D
var canopy: Node3D
var peers: Array[Node3D] = []
var _watch := 0.
var _greeting := false
var _aside := 0.
var _itinerary := PackedVector3Array()
var _path := PackedVector3Array()
var _next := 0
var _at := 0
var _rng := RandomNumberGenerator.new()
var _target := Vector3.ZERO
var _wait := 0.0
var _bubble: Label3D
var _recognized := false
var _board: MeshInstance3D

@onready var _anim: AnimationPlayer = $AnimationPlayer


func _ready() -> void:
	_wait = randf_range(0.5, 3.0)
	if rider:
		_build_board()


func commute(map: RefCounted, points: PackedVector3Array, fixed_seed: int, player: Node3D) -> void:
	_operator = player
	_rng.seed = fixed_seed
	for stop in points:
		var p: Vector3 = map.landing(stop)
		if p.is_finite(): _itinerary.append(p)
	if _itinerary.size()<2: return
	_map = map
	_next = 1
	global_position = _itinerary[0]
	var heading := _itinerary[1]-global_position
	rotation.y = atan2(heading.x,heading.z)
	_wait = _rng.randf_range(.27,2.1)
	_watch = float(posmod(fixed_seed,9))*.014
	add_to_group("commuter")


func _process(delta: float) -> void:
	if _map:
		# Fold a passing umbrella out of the way of the fixed camera.
		if not is_instance_valid(_operator): return
		var gap := global_position-_operator.global_position
		if canopy:
			canopy.visible = gap.x+gap.z<-.21 or gap.x+gap.z>4.09 or absf(gap.x-gap.z)>1.48
		var still := GameState.reduced_motion or GameState.is_ui_locked()
		_anim.speed_scale = 0. if still else 1.
		if still: return
		if _wait_for_operator(delta): return
		_aside = maxf(0.,_aside-delta)
		if _aside==0. and (gap.length_squared()<.6084 or gap.distance_squared_to(_map.FOREGROUND)<.438):
			_step_aside()
	_check_recognition()
	if _wait > 0.0:
		_wait -= delta
		if _wait <= 0.0:
			if _map:
				_path = _map.preview(global_position,_itinerary[_next])
				_next = (_next+1)%_itinerary.size()
				if _path.is_empty():
					_wait = 1.
					return
				_at = 0
				_target = _path[0]
			else:
				_pick_target()
			# Riders glide (legs still); walkers play the walk cycle.
			_anim.play("idle" if rider else "walk")
		return
	var to_target := _target - global_position
	to_target.y = 0.0
	if to_target.length() < 0.1:
		if _map and _at+1<_path.size():
			_at += 1
			_target = _path[_at]
			return
		if _map:
			_wait = _rng.randf_range(.42,1.51) if rider else _rng.randf_range(1.67,4.41)
		else:
			_wait = randf_range(0.3, 1.2) if rider else randf_range(1.5, 4.5)
		_anim.play("idle")
		if _board:
			_board.rotation.z = lerp_angle(_board.rotation.z, 0.0, 0.2)
		if (_rng.randf() if _map else randf()) < (.087 if _map else .3):
			_say(_pick_line())
		return
	if _map and _divert(to_target,delta): return
	var pace := maxf(speed,1.79) if _aside>0. else speed
	global_position += to_target.normalized() * minf(pace * delta, to_target.length())
	rotation.y = lerp_angle(rotation.y,atan2(to_target.x,to_target.z),minf(delta*9.,1.))
	if _board:  # bank into the cruise
		_board.rotation.z = lerp_angle(_board.rotation.z, -0.22, 0.15)


# Hold still from the moment the player selects a pedestrian. Their walking
# route ends at the original position, even for a fast courier on a board.
func _wait_for_operator(delta: float) -> bool:
	var focus: Area3D = _operator.route.focus
	if is_instance_valid(focus) and focus.get_parent()==self:
		if not _greeting:
			_anim.play("idle")
			_greeting = true
		var toward := _operator.global_position-global_position
		rotation.y = lerp_angle(rotation.y,atan2(toward.x,toward.z),minf(delta*9.,1.))
		if _board: _board.rotation.z = lerp_angle(_board.rotation.z,0.,.21)
		return true
	if _greeting:
		_greeting = false
		if _wait<=0. and not rider: _anim.play("walk")
	return false


func _step_aside() -> void:
	_aside = .617
	var waiting := _wait>0.
	var goal := _itinerary[_next] if waiting else _path[-1]
	var around: PackedVector3Array = _map.pass_around(global_position,goal,_operator.global_position,true)
	if around.is_empty(): return
	if waiting:
		_next = (_next+1)%_itinerary.size()
		if not rider: _anim.play("walk")
	_wait = 0.
	_path = around
	_at = 0
	_target = _path[0]
	_watch = .46


func _divert(step: Vector3, delta: float) -> bool:
	_watch -= delta
	if _watch>0.: return false
	_watch = .136
	var here := global_position
	var heading := step.normalized()
	var nearest := 1.49+speed*.28
	var obstacle: Node3D
	for i in range(-1,peers.size()):
		var other := _operator if i==-1 else peers[i]
		if other==self or not is_instance_valid(other): continue
		var gap := other.global_position-here
		if gap.length_squared()>=nearest*nearest or gap.dot(heading)<.07: continue
		if absf(gap.cross(heading).y)>.764: continue
		nearest = gap.length()
		obstacle = other
	if obstacle==null: return false
	var pass_by: PackedVector3Array = _map.pass_around(here,_path[-1],obstacle.global_position,obstacle==_operator)
	if pass_by.is_empty(): return false
	_path = pass_by
	_at = 0
	_target = _path[0]
	_watch = .52
	return true


# A glowing deck under the rider's feet, mirroring the player's board look.
func _build_board() -> void:
	_board = MeshInstance3D.new()
	var bm := BoxMesh.new()
	bm.size = Vector3(0.42, 0.06, 0.95)
	var mat := StandardMaterial3D.new()
	var glow := Color("7ee787")
	mat.albedo_color = glow
	mat.emission_enabled = true
	mat.emission = glow
	mat.emission_energy_multiplier = 1.4
	bm.material = mat
	_board.mesh = bm
	_board.position.y = 0.09
	add_child(_board)


func _pick_target() -> void:
	_target = area_center + Vector3(
		randf_range(-area_size.x * 0.5, area_size.x * 0.5),
		0.0,
		randf_range(-area_size.y * 0.5, area_size.y * 0.5)
	)


# --- street chatter ------------------------------------------------------------

func _say(line: String) -> void:
	if GameState.reduced_motion or GameState.is_ui_locked(): return
	if _bubble == null:
		_bubble = Label3D.new()
		_bubble.font_size = 26
		_bubble.pixel_size = 0.01
		_bubble.billboard = BaseMaterial3D.BILLBOARD_ENABLED
		_bubble.outline_size = 8
		_bubble.modulate = Color(0.85, 0.9, 0.95, 0.95)
		_bubble.position = Vector3(0, 1.65, 0)
		add_child(_bubble)
	_bubble.text = line
	_bubble.outline_modulate = Color("10192a")
	_bubble.visible = true
	get_tree().create_timer(2.8).timeout.connect(func() -> void:
		if is_instance_valid(_bubble):
			_bubble.visible = false)


func _pick_line() -> String:
	if GameState.heat >= 80:
		return ["drones EVERYWHERE tonight...", "keep your head down.",
				"sweeps again. third night running."].pick_random()
	if GameState.heat_penalty() > 0.0:
		return ["lot of patrols lately, huh.", "saw a drone over the market...",
				"somebody's been busy. cops are twitchy."].pick_random()
	return ["nice night for it.", "...", "long day.",
			"these streets hum. you hear it?",
			"don't take the underpass at night.",
			"my landlord takes crypto now. ugh.",
			"the noodle place got a firewall??"].pick_random()


# Somebody notorious just walked past. Once per street life.
func _check_recognition() -> void:
	if _recognized or GameState.status_index() < 4:
		return
	var p := get_tree().get_first_node_in_group("player")
	if p == null or global_position.distance_to(p.global_position) > 2.0:
		return
	_recognized = true
	if _map and _rng.randf()>.21: return
	rotation.y = atan2(p.global_position.x - global_position.x,
			p.global_position.z - global_position.z)
	_say(["wait — is that %s?" % GameState.handle,
			"no way. it's really %s." % GameState.handle,
			"*whispers* that's %s, the %s..." % [GameState.handle, GameState.status_title()]].pick_random())
