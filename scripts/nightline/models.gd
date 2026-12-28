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
	_forms[key] = mesh
	return mesh


# These keys only describe built-in costume variants and permanent props.
# Never add a user handle, instance ID or random color to the cache.
static var _rigid := {}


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


static func _combine_mesh(pieces: Array[MeshInstance3D]) -> ArrayMesh:
	var vertices := PackedVector3Array()
	var normals := PackedVector3Array()
	var colors := PackedColorArray()
	var indices := PackedInt32Array()
	for piece in pieces:
		var data := piece.mesh.surface_get_arrays(0)
		var offset := vertices.size()
		var tint: Color = piece.material_override.albedo_color
		var normal_frame := piece.transform.basis.inverse().transposed()
		for position: Vector3 in data[Mesh.ARRAY_VERTEX]:
			vertices.append(piece.transform * position)
			colors.append(tint)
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
	var mat := StandardMaterial3D.new()
	mat.vertex_color_use_as_albedo = true
	mat.vertex_color_is_srgb = true
	mat.roughness = .68
	result.surface_set_material(0,mat)
	return result
