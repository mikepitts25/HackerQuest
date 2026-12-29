extends RefCounted
## Local route finding on the same static collision boxes that stop manual
## movement. Build lazily, once per visited district. A route ends within reach
## of a selection and never spends, fights or presses the action button itself.
const CELL := .32
const EDGE := .37
const SNAPS := 8
const FOREGROUND := Vector3(.571,0,.571)

var grid := AStarGrid2D.new()
var district: Node3D
var stops := PackedVector3Array()
var walking := false
var focus: Area3D
var cursor := 0
var _slow := 0.0
var _distance := INF
var _guide: MultiMeshInstance3D
var _destination: MeshInstance3D
var _target := Vector3.ZERO
var _phase := 0.0


func reset(area: Node3D) -> void:
	district = area
	grid.clear()
	_guide = null
	_destination = null
	stop()


func _build() -> void:
	var size: Vector2 = district.area_size
	grid.region = Rect2i(0,0,int(size.x/CELL),int(size.y/CELL))
	grid.cell_size = Vector2.ONE * CELL
	grid.offset = Vector2.ONE * CELL * .5
	grid.diagonal_mode = AStarGrid2D.DIAGONAL_MODE_ONLY_IF_NO_OBSTACLES
	grid.default_compute_heuristic = AStarGrid2D.HEURISTIC_OCTILE
	grid.default_estimate_heuristic = AStarGrid2D.HEURISTIC_OCTILE
	grid.update()
	for hit in district.find_children("*","CollisionShape3D",true,false):
		if hit.disabled or not hit.get_parent() is StaticBody3D or not hit.shape is BoxShape3D:
			continue
		var half: Vector3 = hit.shape.size * .5
		var world: Transform3D = hit.global_transform
		if world.origin.y - half.y > .93 or world.origin.y + half.y < .095:
			continue
		var inv := world.affine_inverse()
		var bounds := world * AABB(-half,half*2.0)
		var border := _cell(bounds.position - Vector3.ONE*EDGE).maxi(0)
		var end := _cell(bounds.end + Vector3.ONE*EDGE).min(grid.region.end - Vector2i.ONE)
		for y in range(border.y,end.y+1):
			for x in range(border.x,end.x+1):
				var tile := Vector2i(x,y)
				var local := inv*_at(tile)
				if absf(local.x) <= half.x + EDGE and absf(local.z) <= half.z + EDGE:
					grid.set_point_solid(tile)


# Only the shared pedestrian map reserves space around customers and
# vendors. Leave the corresponding tiles walkable for the operator.
func reserve(p: Vector3, radius: float) -> void:
	if not grid.region.has_area(): _build()
	var edge := ceili(radius/CELL)
	for dx in range(-edge,edge+1):
		for dy in range(-edge,edge+1):
			var cell := _cell(p)+Vector2i(dx,dy)
			if _free(cell) and _at(cell).distance_squared_to(p)<radius*radius:
				grid.set_point_solid(cell)


# Reuse the pedestrian grid for one short diversion. Restore only previously
# free tiles before anyone else can request a walk. There is no frame yield.
func pass_around(here: Vector3, there: Vector3, person: Vector3, keep_in_view := false) -> PackedVector3Array:
	var changes: Array[Vector2i] = []
	var center := _cell(person)
	# In this isometric view a resident can obscure the player while
	# physically standing a full meter away, between them and the camera.
	var end := 6 if keep_in_view else 4
	for x in range(-3,end):
		for y in range(-3,end):
			var cell := center+Vector2i(x,y)
			if not _free(cell): continue
			var offset := _at(cell)-person
			if offset.length_squared()<1.07 or (keep_in_view and offset.distance_squared_to(FOREGROUND)<.675):
				grid.set_point_solid(cell)
				changes.append(cell)
	var path := preview(here,there)
	for cell in changes: grid.set_point_solid(cell,false)
	# A fast pedestrian may already be inside the margin. Check the step
	# back to the pavement against the real walls, including tight corners.
	if not path.is_empty() and _cell(here) in changes:
		var first := preview(here,path[0])
		if first.is_empty(): return first
		path.remove_at(0)
		first.append_array(path)
		return first
	return path


func landing(p: Vector3) -> Vector3:
	if not grid.region.has_area(): _build()
	var candidate := _snap(p,p)
	return _at(candidate) if candidate.x>=0 else Vector3.INF


func _cell(p: Vector3) -> Vector2i:
	return Vector2i(floori(p.x/CELL),floori(p.z/CELL))


func _at(cell: Vector2i) -> Vector3:
	var p := grid.get_point_position(cell)
	return Vector3(p.x,0,p.y)


func _free(cell: Vector2i) -> bool:
	return grid.region.has_point(cell) and not grid.is_point_solid(cell)


func _snap(here: Vector3, prefer: Vector3) -> Vector2i:
	var cell := _cell(here).maxi(0).min(grid.region.end - Vector2i.ONE)
	if _free(cell):
		return cell
	var best := Vector2i(-1,-1)
	var dist := INF
	for step in range(1,SNAPS+1):
		for y in range(-step,step+1):
			for x in range(-step,step+1):
				var candidate := cell+Vector2i(x,y)
				if maxi(absi(x),absi(y)) != step or not _free(candidate):
					continue
				var p := _at(candidate)
				var score := p.distance_to(here) + p.distance_to(prefer)*.44
				if score < dist:
					best = candidate
					dist = score
		if best.x >= 0:
			return best
	return best


func plot(here: Vector3, there: Vector3, item: Area3D = null) -> bool:
	stop()
	stops = preview(here,there,item)
	if stops.is_empty(): return false
	here.y = 0.
	there.y = 0.
	focus = item
	_target = there
	walking = not stops.is_empty() and (stops.size() > 1 or stops[-1].distance_to(here) > .15)
	if walking:
		_draw(here)
	return true


# Let a player inspect a destination without cancelling their previous walk.
# Use the same collision grid, corners and interaction range as travel.
func preview(here: Vector3, there: Vector3, item: Area3D = null) -> PackedVector3Array:
	var result := PackedVector3Array()
	if not is_instance_valid(district):
		return result
	if not grid.region.has_area():
		_build()
	here.y = 0
	there.y = 0
	# Doors, faceplates and counters have a public side. Route to that
	# side even if a shorter route stops behind the object.
	var directed := item!=null and item.has_meta("approach")
	var goal := there
	if directed: goal += item.get_meta("approach")
	var start := _snap(here,goal)
	var last := _snap(goal,here)
	if start.x < 0 or last.x < 0:
		return result
	var path := grid.get_id_path(start,last)
	if path.is_empty():
		return result
	if item and _at(last).distance_to(there) > 1.77:
		return result
	# A person has a narrower reach volume than a shop counter.
	var reach := .785 if item and item.is_in_group("passer_by") else 1.045
	var prev := Vector2i.ZERO
	for index in path.size():
		var p := _at(path[index])
		if item and not directed and p.distance_to(there) <= reach:
			result.append(p)
			break
		if index > 0:
			var heading := path[index] - path[index-1]
			if heading != prev and index > 1:
				result.append(_at(path[index-1]))
			prev = heading
		if index == path.size()-1:
			result.append(p)
	if path.size() > 1 and _at(start).distance_to(here) > .244:
		result.insert(0,_at(start))
	return result


func stop(keep_target := false) -> void:
	if not keep_target:
		focus = null
	walking = false
	stops.clear()
	cursor = 0
	_distance = INF
	_slow = 0.0
	if is_instance_valid(_guide):
		_guide.hide()
		_destination.hide()


func direction(p: Vector3, delta: float, speed: float) -> Vector3:
	if not walking:
		return Vector3.ZERO
	p.y = 0
	var epsilon := maxf(.075,speed*delta*.82)
	while cursor < stops.size() and p.distance_to(stops[cursor]) < epsilon:
		cursor += 1
		_distance = INF
		_slow = 0.0
	if cursor == stops.size():
		stop(true)
		return Vector3.ZERO
	var vector := stops[cursor] - p
	if vector.length() > _distance-.012:
		_slow += delta
		if _slow > .54:
			stop()
			return Vector3.ZERO
	else:
		_distance = vector.length()
		_slow = 0.0
	_phase += delta
	if _phase > .095:
		_draw(p)
		_phase = 0
	return vector.normalized() * minf(1.0,vector.length() / (speed*delta))


func _markers() -> void:
	_guide = MultiMeshInstance3D.new()
	_guide.name = "WalkingRoute"
	_guide.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var stamp := CylinderMesh.new()
	stamp.top_radius = .074
	stamp.bottom_radius = .074
	stamp.height = .029
	stamp.radial_segments = 8
	stamp.rings = 0
	var ink := StandardMaterial3D.new()
	ink.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	ink.albedo_color = Color("ffcb58")
	stamp.material = ink
	var multi := MultiMesh.new()
	multi.transform_format = MultiMesh.TRANSFORM_3D
	multi.mesh = stamp
	multi.instance_count = 64
	_guide.multimesh = multi
	district.add_child(_guide)
	_destination = MeshInstance3D.new()
	var ring := TorusMesh.new()
	ring.inner_radius = .36
	ring.outer_radius = .42
	ring.rings = 32
	ring.ring_segments = 6
	ring.material = ink
	_destination.mesh = ring
	_destination.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	district.add_child(_destination)


func _draw(p: Vector3) -> void:
	if not is_instance_valid(_guide):
		_markers()
	_guide.show()
	_destination.show()
	_destination.position = (_target if is_instance_valid(focus) else stops[-1]) + Vector3.UP*.11
	var points := _guide.multimesh
	var count := 0
	for j in range(cursor,stops.size()):
		var end := stops[j]
		var step := (end-p).normalized()
		var n := ceili((end-p).length()/.45)
		for i in range(1,n+1):
			var point := end-step*(n-i)*.45
			if point.distance_to(p) < .24:
				continue
			points.set_instance_transform(count,Transform3D(Basis.IDENTITY,point+Vector3.UP*.102))
			count += 1
			if count == points.instance_count:
				break
		if count == points.instance_count:
			break
		p = end
	points.visible_instance_count = count
