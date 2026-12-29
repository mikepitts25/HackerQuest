extends RefCounted
## Small shared chamfered pieces. One indexed mesh per shape, one material per
## finish. Kept in model space so the animation rig's pivots are unchanged.

static var _forms := {}
static var _finishes := {}


static func finish(hex: String, light := 0.0) -> StandardMaterial3D:
	var key := "%s@%.2f" % [hex, light]
	if not _finishes.has(key):
		var mat := StandardMaterial3D.new()
		mat.albedo_color = Color(hex)
		mat.roughness = 0.68
		if light > 0.0:
			mat.emission_enabled = true
			mat.emission = mat.albedo_color
			mat.emission_energy_multiplier = light
		_finishes[key] = mat
	return _finishes[key]


static func block(holder: Node3D, at: Vector3, size: Vector3, hex: String, radius := 0.025, angle := 0.0, light := 0.0) -> MeshInstance3D:
	var piece := MeshInstance3D.new()
	holder.add_child(piece)
	piece.position = at
	piece.rotation.z = angle
	return shape(piece, size, hex, radius, light)


static func shape(piece: MeshInstance3D, size: Vector3, hex: String, radius := 0.025, light := 0.0) -> MeshInstance3D:
	piece.mesh = bevel(size, radius)
	piece.material_override = finish(hex, light)
	return piece


static func bevel(size: Vector3, radius: float) -> Mesh:
	var key := Vector4(size.x, size.y, size.z, radius)
	if _forms.has(key):
		return _forms[key]
	if radius == 0:
		var b := BoxMesh.new()
		b.size = size
		_forms[key] = b
		return b
	var mesh := ArrayMesh.new()
	var vertex := PackedVector3Array()
	var normal := PackedVector3Array()
	var index := PackedInt32Array()
	var h := size * 0.5
	var r := minf(radius, h[h.min_axis_index()] * 0.98)
	var core := h - Vector3.ONE * r
	for axis in 3:
		var u := (axis + 1) % 3
		var v := (axis + 2) % 3
		for side in [-1, 1]:
			for y in [-h[v], -core[v], core[v], h[v]]:
				for x in [-h[u], -core[u], core[u], h[u]]:
					var p := Vector3.ZERO
					p[axis] = h[axis] * side
					p[u] = x
					p[v] = y
					var anchor := p.clamp(-core, core)
					var n := (p - anchor).normalized()
					var i := vertex.size()
					vertex.append(anchor + r * n)
					normal.append(n)
					if x < h[u] and y < h[v]:
						if side > 0:
							index.append_array([i, i+4, i+1, i+1, i+4, i+5])
						else:
							index.append_array([i, i+1, i+4, i+1, i+5, i+4])
	var arrays := []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = vertex
	arrays[Mesh.ARRAY_NORMAL] = normal
	arrays[Mesh.ARRAY_INDEX] = index
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	# Keep the tiny source arrays with the shared bevel. Reading each
	# uploaded buffer back while assembling the crowd stalls mobile draws.
	mesh.set_meta("bevel_arrays",arrays)
	_forms[key] = mesh
	return mesh


# These keys only describe built-in costume variants and permanent props.
# Never add a user handle, instance ID or random color to the cache.
static var _rigid := {}
static var _paint: StandardMaterial3D


## Bake the opaque, rigid children of one animation pivot to one surface.
## Emissive pieces, animated joints and non-mesh children stay independent.
## Omit the key for custom combinations whose lifetime belongs to the rig.
static func combine(holder: Node3D, key := "") -> void:
	var pieces: Array[MeshInstance3D] = []
	for child in holder.get_children():
		if not child is MeshInstance3D or not child.mesh is ArrayMesh:continue
		if child.get_child_count()!=0 or not child.visible:continue
		var material := child.material_override as StandardMaterial3D
		if material and not material.emission_enabled:
			pieces.append(child)
	if pieces.size()<2:return
	var result := MeshInstance3D.new()
	result.name = "Trim"
	if key.is_empty():
		result.mesh = _combine_mesh(pieces)
	else:
		if not _rigid.has(key):
			_rigid[key] = _combine_mesh(pieces)
		result.mesh = _rigid[key]
	for piece in pieces:piece.free()
	holder.add_child(result)


## Keep animated limbs and their original pivots. A hand and its sleeve
## can share a draw, as can the eyes and hair of a rigid head.
static func join_trim(joint: MeshInstance3D, shared: ArrayMesh = null) -> ArrayMesh:
	var pieces: Array[MeshInstance3D] = [joint]
	for part in joint.get_children():
		if not part is MeshInstance3D or not part.visible or part.get_child_count()!=0: continue
		if not part.mesh is ArrayMesh: continue
		var material := part.material_override as StandardMaterial3D
		if not material or material.emission_enabled: continue
		pieces.append(part)
		part.hide()
	var combined := shared if shared else _combine_mesh(pieces,joint)
	joint.material_override = null
	joint.mesh = combined
	return combined


static func _combine_mesh(pieces: Array[MeshInstance3D], joint: MeshInstance3D = null) -> ArrayMesh:
	var vertices := PackedVector3Array()
	var normals := PackedVector3Array()
	var colors := PackedColorArray()
	var indices := PackedInt32Array()
	for piece in pieces:
		var data: Array = piece.mesh.get_meta("bevel_arrays") if piece.mesh.has_meta("bevel_arrays") else piece.mesh.surface_get_arrays(0)
		var offset := vertices.size()
		var tint: Color = piece.material_override.albedo_color
		var local := Transform3D.IDENTITY if piece==joint else piece.transform
		var points: PackedVector3Array = data[Mesh.ARRAY_VERTEX]
		vertices.append_array(local*points)
		var fill := PackedColorArray()
		fill.resize(points.size())
		fill.fill(tint)
		colors.append_array(fill)
		if local.basis==Basis.IDENTITY:
			normals.append_array(data[Mesh.ARRAY_NORMAL])
		else:
			var normal_frame := local.basis.inverse().transposed()
			for vec: Vector3 in data[Mesh.ARRAY_NORMAL]:
				normals.append((normal_frame * vec).normalized())
		for i: int in data[Mesh.ARRAY_INDEX]:
			indices.append(offset+i)
	var result := ArrayMesh.new()
	var arrays := []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = vertices
	arrays[Mesh.ARRAY_NORMAL] = normals
	arrays[Mesh.ARRAY_COLOR] = colors
	arrays[Mesh.ARRAY_INDEX] = indices
	result.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,arrays)
	if _paint==null:
		_paint = StandardMaterial3D.new()
		_paint.vertex_color_use_as_albedo = true
		_paint.vertex_color_is_srgb = true
		_paint.roughness = .68
	result.surface_set_material(0,_paint)
	return result
