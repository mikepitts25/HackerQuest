extends Node
## A small cutaway for static scenery in front of the runner. Use the fixed
## camera's 45 degree yaw and 30 degree pitch. The target and collision stay.
const SLANT := .70710678
const DEPTH := 1.7320508

var _runner: Node3D
var _items: Array[Dictionary] = []
var _last := Vector3.INF


static func mark(piece: Node3D, half_width: float, top: float, bottom := 0.0) -> void:
	piece.add_to_group("street_cutaway")
	piece.set_meta("bounds",Vector3(half_width,top,bottom))


# Deep buildings need a ray through their actual footprint. A very wide
# screen rectangle otherwise removes the facade while approaching its door.
static func mark_box(piece: Node3D, size: Vector3) -> void:
	piece.add_to_group("street_cutaway")
	var box := AABB(Vector3(-size.x*.5,0,-size.z*.5),size)
	piece.set_meta("solid_bounds",box)


func install(district: Node3D, runner: Node3D) -> void:
	if not is_instance_valid(runner):
		free()
		return
	district.add_child(self)
	_runner = runner
	for part: Node3D in get_tree().get_nodes_in_group("street_cutaway"):
		if not district.is_ancestor_of(part):
			continue
		if part.has_meta("solid_bounds"):
			# Test the ray in local space. An axis-aligned box around an
			# angled counter can put its customer inside the false corner.
			var local := part.global_transform.affine_inverse()
			_items.append({"part":part,"box":part.get_meta("solid_bounds"),"to_local":local,
				"toward_camera":local.basis*Vector3(14,11.44,14)})
			continue
		var b: Vector3 = part.get_meta("bounds")
		_items.append({"part":part,"at":part.global_position, "width":b.x+.28,
			"near":maxf(.04,(b.z-1.42)*DEPTH),"far":(b.y-.31)*DEPTH})


func _physics_process(_dt: float) -> void:
	if not is_instance_valid(_runner):
		return
	var p := _runner.global_position
	if p.distance_squared_to(_last) < .001:
		return
	_last = p
	for item in _items:
		if item.has("box"):
			var head: Vector3 = item.to_local*(p+Vector3.UP*.892)
			item.part.visible = item.box.intersects_segment(head,head+item.toward_camera)==null
			continue
		var delta: Vector3 = item.at - p
		var depth := (delta.x+delta.z)*SLANT
		var across := absf(delta.x-delta.z)*SLANT
		var part: Node3D = item.part
		var occluded: bool = depth > item.near and depth < item.far and across < item.width
		if part.visible == occluded:
			part.visible = not occluded
