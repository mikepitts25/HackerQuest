extends CharacterBody3D
## Isometric 3D player. Same input scheme as the 2D player (WASD/arrows or
## the HUD virtual joystick via GameState.touch_vector), moving on the ground
## plane in camera-relative space. The visual is the blocky char_player scene;
## only it rotates to face travel, the body itself never turns.
## Interaction mirrors player.gd: a reach volume tracks nearby Interactable3D
## areas. Explicit picks take priority, then fixtures, then passing citizens.

# Big City pass: districts are ~10x larger, so the base walk is faster to keep
# traversal from feeling tedious (boards still multiply on top, see _move_speed).
const SPEED := 5.0
const InteractableScript := preload("res://scripts/iso/interactable_3d.gd")

# The iso camera yaw is fixed at 45 deg; these map screen-space input axes
# onto the ground plane so "up" on the stick walks up the screen.
const SCREEN_RIGHT := Vector3(0.707107, 0, -0.707107)
const SCREEN_DOWN := Vector3(0.707107, 0, 0.707107)

var route := preload("res://scripts/nightline/footpath.gd").new()
var _tap := Vector2.ZERO
var _can_tap := false
var crossing := false
var _manual := false
var _near: Array = []          # Interactable3Ds currently in reach
var _current: Area3D = null
var _last_prompt := ""

@onready var _visual: Node3D = $Visual
@onready var _anim: AnimationPlayer = $Visual/AnimationPlayer
const Glider := preload("res://scripts/nightline/tide/glider.gd")
var _board: Glider
var _focus_ring: MeshInstance3D
var _pet: Node3D
var _delivery: Node3D


func _ready() -> void:
	add_to_group("player")  # wanderers look you up for recognition
	tree_exiting.connect(Audio.park_board)
	var reach := Area3D.new()
	var cs := CollisionShape3D.new()
	var shape := SphereShape3D.new()
	shape.radius = 1.0
	cs.shape = shape
	cs.position.y = 0.5
	reach.add_child(cs)
	add_child(reach)
	reach.area_entered.connect(_on_reach_entered)
	reach.area_exited.connect(_on_reach_exited)
	GameState.interact_requested.connect(try_interact)
	GameState.cosmetics_changed.connect(_apply_cosmetics)
	GameState.jobs_changed.connect(_update_delivery)
	_apply_cosmetics()
	GameState.stats_changed.connect(_update_pet)
	_update_pet()


func approach_door(facing: Vector3) -> void:
	crossing = true
	_can_tap = false
	route.stop()
	velocity = Vector3.ZERO
	_visual.rotation.y = atan2(facing.x,facing.z)
	_anim.play("walk")
	_anim.speed_scale = 1.49
	if _focus_ring: _focus_ring.hide()
	if _board: _dismount()


func _physics_process(delta: float) -> void:
	if crossing: return
	var dir := Vector2.ZERO
	if not GameState.is_ui_locked() and not Navigation.browsing:
		dir = Input.get_vector("move_left", "move_right", "move_up", "move_down")
		if dir == Vector2.ZERO:
			dir = GameState.touch_vector
		dir = dir.limit_length(1.0)
	var world := SCREEN_RIGHT * dir.x + SCREEN_DOWN * dir.y
	var spd := _move_speed()
	if dir.length() > .01:
		if not _manual:
			route.stop()
			_manual = true
	else:
		_manual = false
		if GameState.is_ui_locked():
			# Inspecting the walking map pauses a route until the player
			# picks a different place. Other encounters still cancel it.
			if route.walking:
				var overlay := Navigation.page()
				if not overlay or not overlay.is_in_group("route_preview"):
					route.stop()
		elif route.walking:
			world = route.direction(global_position,delta,spd)
	velocity = Vector3(world.x * spd, 0.0, world.z * spd)
	move_and_slide()
	var moving := world.length() > 0.05
	if moving:
		_visual.rotation.y = lerp_angle(_visual.rotation.y, atan2(world.x, world.z), minf(1, delta*19.0))
	elif is_instance_valid(route.focus) and route.focus in _near and not GameState.is_ui_locked():
		# A final sidestep along a counter can leave us facing past the
		# shopkeeper. Turn to the chosen speaker once the path is complete.
		var face := route.focus.global_position-global_position
		if face.length_squared()>.01:
			var amount := 1. if GameState.reduced_motion else minf(1.,delta*16.)
			_visual.rotation.y = lerp_angle(_visual.rotation.y,atan2(face.x,face.z),amount)
	_update_board(moving,delta)
	# On a board you glide (legs still) instead of walking.
	if moving and not _on_board():
		if _anim.current_animation != "walk":
			_anim.play("walk")
	elif _anim.current_animation != "idle":
		_anim.play("idle")
	_anim.speed_scale = 0.0 if GameState.reduced_motion and not moving else (1.34 if moving else 1.0)
	_update_nearest()
	_update_focus_ring()


# The active companion trails the player; it stays top-level so it is not yanked
# around by the player's own facing rotation.
func _update_pet() -> void:
	if not GameState.has_pet():
		if _pet != null:
			_pet.queue_free()
			_pet = null
		return
	if _pet != null and str(_pet.get_meta("pet_id", "")) != GameState.active_pet:
		_pet.queue_free()
		_pet = null
	if _pet == null and is_inside_tree():
		_pet = Node3D.new()
		_pet.set_script(preload("res://scripts/iso/pet_3d.gd"))
		_pet.set_meta("pet_id", GameState.active_pet)  # before add_child: _build reads it
		add_child(_pet)
		_pet.top_level = true  # ignore the player's transform; follow in world space
		_pet.global_position = global_position - Vector3(0.9, 0, 0.9)


func _on_board() -> bool:
	return GameState.owned("hoverboard") or GameState.owned("maglev_board") or GameState.tide.get("partner","")=="paz"


func _move_speed() -> float:
	return SPEED * GameState.street_speed_multiplier()


func _dismount() -> void:
	Audio.park_board()
	_visual.position.y = 0.
	_visual.rotation.z = 0.
	_board.reset()
	_board.hide()


func _update_board(moving: bool, delta: float) -> void:
	if not _on_board():
		if _board and _board.visible: _dismount()
		return
	var model := "maglev_board" if GameState.owned("maglev_board") else ("hoverboard" if GameState.owned("hoverboard") else "loan")
	if not _board or _board.model!=model:
		if _board:
			_dismount()
			_board.queue_free()
		_board = Glider.new()
		_visual.add_child(_board)
		_board.equip(model)
	_board.show()
	var speed := get_real_velocity().length() if moving else .0
	Audio.board_speed(speed,delta)
	_board.ride(delta,speed>.25,_visual)


func _unhandled_input(event: InputEvent) -> void:
	if GameState.is_ui_locked() or Navigation.browsing:
		_can_tap = false
		return
	if event.is_action_pressed("interact"):
		try_interact()
		get_viewport().set_input_as_handled()
	# Touch is mapped to mouse by the project. Count the release only once.
	elif event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		if event.pressed:
			_can_tap = true
			_tap = event.position
		else:
			if _can_tap and _tap.distance_to(event.position) < 20.0:
				_walk_tap(event.position)
			_can_tap = false


func _walk_tap(point: Vector2) -> void:
	var camera := $Camera3D as Camera3D
	var eye := camera.project_ray_origin(point)
	var ray := camera.project_ray_normal(point)
	var aim: Variant = Plane(Vector3.UP,0).intersects_ray(eye,ray)
	if aim == null:
		return
	var preferred: Area3D
	var nearest := 67.0
	var depth := INF
	var end := eye+ray*camera.far
	for candidate: Area3D in get_tree().get_nodes_in_group("interactable"):
		if not candidate.is_visible_in_tree() or not route.district.is_ancestor_of(candidate):
			continue
		# Pick the visible face of overlapping props (e.g. the drinks
		# machine in front of the bottom step), independent of build order.
		if candidate is InteractableScript:
			var hit: float = candidate.tap_depth(eye,end)
			if hit < depth:
				preferred = candidate
				depth = hit
		if is_finite(depth): continue
		var loc := candidate.global_position
		var foot := camera.unproject_position(loc)
		var height := 2.45 if candidate.get_parent().is_in_group("night_relay") else 1.34
		if candidate.get_parent().has_meta("passage"): height = 2.66
		if candidate.get_parent().get_meta("waypoint","") == "trunk" and not GameState.game_beaten:
			height = 4.65
		var top := camera.unproject_position(loc + Vector3.UP*height)
		var gap := point.distance_to(Geometry2D.get_closest_point_to_segment(point,foot,top))
		if gap < nearest:
			preferred = candidate
			nearest = gap
	if preferred:
		walk_to(preferred)
	else:
		route.plot(global_position,aim)


func in_reach(area: Area3D) -> bool:
	return is_instance_valid(area) and area.is_visible_in_tree() and area in _near


func walk_to(area: Area3D) -> bool:
	if not is_instance_valid(area):
		return false
	# A large reach volume may extend round the back of a machine. A
	# deliberate tap should still bring its controls into view.
	var goal := area.global_position
	if area.has_meta("approach"): goal += area.get_meta("approach")
	var tolerance := .16 if area.has_meta("bus_rider") else .865
	if in_reach(area) and (not area.has_meta("approach") or global_position.distance_to(goal)<tolerance):
		route.stop()
		route.focus = area
		_update_nearest()
		return true
	return route.plot(global_position,area.global_position,area)


func refresh_prompt() -> void:
	_last_prompt = _current.prompt_text if is_instance_valid(_current) else ""
	GameState.prompt_changed.emit(_last_prompt)


func try_interact() -> void:
	if GameState.is_ui_locked():
		return
	if route.walking:
		route.stop()
		return
	if in_reach(_current):
		_current.interact()


# Called by the router when the district changes out from under us.
func reset_proximity() -> void:
	if _board:
		Audio.park_board()
		_board.reset()
	if is_instance_valid(_pet):
		_pet.global_position = global_position + Vector3(-.83,0,.52)
	_can_tap = false
	route.stop()
	if _focus_ring:
		_focus_ring.hide()
	_near.clear()
	_current = null
	refresh_prompt()


func _apply_cosmetics() -> void:
	preload("res://scripts/nightline/scenery.gd").contact(self,1.53,1.18)
	preload("res://scripts/nightline/operator.gd").dress(_visual, GameState.skin_tone,
			GameState.equipped.get("outfit", ""), GameState.equipped.get("hat", ""), GameState.appearance)
	_update_delivery()


func _update_delivery() -> void:
	const Props := preload("res://scripts/iso/job_props.gd")
	var item := Props.carried(GameState.active_jobs,GameState.tracked_job)
	_delivery = Props.hold(_visual,item,true,_delivery)


func _on_reach_entered(area: Area3D) -> void:
	if area is InteractableScript:
		_near.append(area)


func _on_reach_exited(area: Area3D) -> void:
	_near.erase(area)
	if route.focus == area and not route.walking:
		route.focus = null


func _update_nearest() -> void:
	# A bus door can open while the rider is already inside this sphere.
	# Visibility changes do not fire another area_entered signal.
	_near = _near.filter(func(a) -> bool:
		return is_instance_valid(a) and not a.is_queued_for_deletion() and a.is_inside_tree())
	var best: Area3D = null
	var best_dist := INF
	var passing := true
	for a in _near:
		if not a.is_visible_in_tree(): continue
		var d: float = global_position.distance_squared_to(a.global_position)
		# Someone crossing the counter must not replace a work or shop
		# prompt under the player's thumb. They can still be tapped directly.
		var ambient: bool = a.is_in_group("passer_by")
		if (passing and not ambient) or (passing==ambient and d<best_dist):
			passing = ambient
			best_dist = d
			best = a
	if in_reach(route.focus):
		best = route.focus
	# A freed Node can compare equal to null. The text is an independent
	# change detector for consumed targets and in-place changes such as gates.
	var changed := best != _current
	_current = best
	var next_text: String = best.prompt_text if best else ""
	if changed or next_text != _last_prompt:
		refresh_prompt()


# A single shared ring follows the current target without changing its materials.
func _update_focus_ring() -> void:
	if _focus_ring == null:
		_focus_ring = MeshInstance3D.new()
		var mesh := TorusMesh.new()
		mesh.inner_radius = 0.48
		mesh.outer_radius = 0.53
		mesh.rings = 24
		mesh.ring_segments = 6
		var mat := StandardMaterial3D.new()
		mat.albedo_color = Color("75f4d4")
		mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		mat.emission_enabled = true
		mat.emission = mat.albedo_color
		mesh.material = mat
		_focus_ring.mesh = mesh
		add_child(_focus_ring)
		_focus_ring.top_level = true
	_focus_ring.visible = is_instance_valid(_current) and not GameState.is_ui_locked() and not _current.get_parent().has_meta("passage")
	if _focus_ring.visible:
		_focus_ring.global_position = Vector3(_current.global_position.x, 0.065, _current.global_position.z)
