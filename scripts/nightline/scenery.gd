extends RefCounted
## Assemble groups of small rigid props as up to four draw batches per block.
## Coordinates are in the parent's space. Decorative randomness has a private seed.
const Print := preload("res://scripts/nightline/print.gd")
const DARK := "112234"
const CLAY := "c85b3c"
const BRASS := "f7af48"
const JADE := "39eed5"
const CREAM := "ffe0a3"

var host: Node3D
var rng := RandomNumberGenerator.new()
var _groups := [[],[],[],[]]


func _init(container: Node3D, fixed_seed := 927) -> void:
	host = container
	rng.seed = fixed_seed


func box(at: Vector3, size: Vector3, color: String, rot := Vector3.ZERO, glow := false, round_piece := false) -> void:
	var basis := Basis.from_euler(rot) * Basis.from_scale(size)
	_groups[int(glow) + 2 * int(round_piece)].append([Transform3D(basis, at), Color(color)])


func pod(at: Vector3, size: Vector3, color: String, rot := Vector3.ZERO, glow := false) -> void:
	box(at, size, color, rot, glow, true)


func line(a: Vector3, b: Vector3, width: float, color: String, glow := false) -> void:
	var v := b - a
	var basis := Basis.looking_at(v.normalized(), Vector3.RIGHT if absf(v.normalized().y) > .97 else Vector3.UP)
	_groups[int(glow)].append([Transform3D(basis * Basis.from_scale(Vector3(width,width,v.length())), (a+b)*.5),Color(color)])


func lamp(p: Vector3, color: String, radius: float, energy: float) -> void:
	var l := OmniLight3D.new()
	l.position = p
	l.light_color = Color(color)
	l.light_energy = energy
	l.omni_range = radius
	l.omni_attenuation = 1.42
	host.add_child(l)


func banner(text: String, p: Vector3, scale: float, color := CREAM, yaw := 0.0) -> Label3D:
	var title := Label3D.new()
	title.text = text
	title.font = UITheme.HEAD
	title.font_size = 64
	title.pixel_size = scale / 64.0
	title.position = p
	title.rotation.y = yaw
	title.modulate = Color(color)
	title.outline_size = 0
	host.add_child(title)
	return title


func poster(i: int, p: Vector3, dim: Vector2, yaw := 0.0, brightness := 1.0, portrait := false) -> MeshInstance3D:
	var source := Print.face(Print.FACES.keys()[i]) if portrait else Print.scene(i)
	return print_quad(source,p,dim,yaw,brightness)


func print_quad(source: AtlasTexture, p: Vector3, dim: Vector2, yaw := 0.0, brightness := 1.0) -> MeshInstance3D:
	var panel := MeshInstance3D.new()
	panel.mesh = _panel_mesh(source,dim,brightness)
	panel.position = p
	panel.rotation.y = yaw
	panel.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	host.add_child(panel)
	return panel


# Screens on the same row show the same image and share a single draw.
func screen_row(source: AtlasTexture, points: Array[Vector3], dim: Vector2, brightness: float) -> void:
	var batch := MultiMesh.new()
	batch.transform_format = MultiMesh.TRANSFORM_3D
	batch.mesh = _panel_mesh(source,dim,brightness)
	batch.instance_count = points.size()
	for i in points.size():
		batch.set_instance_transform(i,Transform3D(Basis.IDENTITY,points[i]))
	var group := MultiMeshInstance3D.new()
	group.multimesh = batch
	group.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	host.add_child(group)


static func _panel_mesh(source: AtlasTexture, dim: Vector2, brightness: float) -> QuadMesh:
	var quad := QuadMesh.new()
	quad.size = dim
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.albedo_texture = source.atlas
	mat.albedo_color = Color(brightness,brightness,brightness)
	var uv := source.region.position / source.atlas.get_size()
	var span := source.region.size / source.atlas.get_size()
	mat.uv1_scale = Vector3(span.x, span.y, 1)
	mat.uv1_offset = Vector3(uv.x, uv.y, 0)
	quad.material = mat
	return quad


func garland(a: Vector3,b: Vector3,drop: float,count: int,color: String) -> void:
	var last := a
	for i in range(1,count+1):
		var t := float(i)/count
		var point := a.lerp(b,t) - Vector3.UP * 4.0*t*(1.0-t)*drop
		line(last,point,.027,DARK)
		last = point
		if i >= count:
			continue
		box(point+Vector3(0,-.071,0),Vector3(.06,.15,.06),DARK)
		pod(point+Vector3(0,-.161,0),Vector3(.115,.166,.115),color,Vector3.ZERO,true)


func plant(p: Vector3, height: float, autumn := false) -> void:
	pod(p+Vector3(0,.15,0)*height,Vector3(.54,.44,.54)*height,CLAY)
	for leaf in 10:
		var theta := leaf * 2.4
		var length := rng.randf_range(.44,.94)*height
		var tilt := rng.randf_range(.17,1.08)
		var rot := Vector3(tilt,theta,0)
		var c: String = ["196860","44a06f","81bc69","10957d"][leaf%4]
		if autumn:
			c = ["f67a29","ef452a","ffbf40","b43a23"][leaf%4]
		pod(p+Vector3.UP*.28*height+Basis.from_euler(rot)*Vector3.UP*length*.38,Vector3(.18*height,length,.08*height),c,rot)


func tree(p: Vector3, h: float, autumn := false) -> void:
	var bark := "68443c"
	var colors := ["11695f","1b8261","37a072","157879","36886b"]
	if autumn:
		colors = ["9c3732","e34c25","ef762e","ffb637","ed5635"]
	line(p, p+Vector3(.05,1.87,.08)*h,.205*h,bark)
	for j in 9:
		var theta := j*2.35
		var height := 1.8 + .107*j
		var offset := 1.04 - .116*j
		var mid := p+Vector3(sin(theta)*offset,height,cos(theta)*offset)*h
		line(p+Vector3.UP*height*.52*h, mid, .071*h,bark)
		for k in 4:
			var r := rng.randf_range(.51,.91)*h
			var shift := Vector3(rng.randf_range(-.43,.43),rng.randf_range(-.15,.22),rng.randf_range(-.43,.43))*h
			pod(mid+shift,Vector3(1.02,.76,1.1)*r,colors[rng.randi_range(0,4)],Vector3(j,.75*k,j*.55))
	for j in 35:
		var p2 := p + Vector3(rng.randf_range(-1.6,1.6),.046,rng.randf_range(-1.5,1.5))
		box(p2, Vector3(.11,.009,.05), colors[j%5], Vector3(0,j*7,0))


# Lit and luminous versions of boxes, round props and small foliage.
# Transforms and colors stay local to each MultiMesh, including the meters.
static var _primitives: Array[Mesh] = [null,null,null,null,null,null]


static func _primitive(i: int) -> Mesh:
	if _primitives[i]: return _primitives[i]
	var mat := StandardMaterial3D.new()
	mat.vertex_color_use_as_albedo = true
	mat.vertex_color_is_srgb = true
	mat.roughness = .62
	if i % 2:
		mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		mat.emission_enabled = true
		mat.emission_operator = BaseMaterial3D.EMISSION_OP_MULTIPLY
		mat.emission = Color.WHITE
		mat.emission_energy_multiplier = .75
	if i>=4:
		var leaf := _foliage()
		leaf.surface_set_material(0,mat)
		_primitives[i] = leaf
		return leaf
	var mesh: PrimitiveMesh
	if i >= 2:
		var fruit := SphereMesh.new()
		fruit.radial_segments = 8
		fruit.rings = 4
		mesh = fruit
	else:
		mesh = BoxMesh.new()
	mesh.material = mat
	_primitives[i] = mesh
	return mesh


# A small icosahedron. Stagger the two belts of five so there are no
# collapsed faces at the poles. Smooth normals keep the original shading.
static func _foliage() -> ArrayMesh:
	var mesh := ArrayMesh.new()
	var points := PackedVector3Array()
	var normals := PackedVector3Array()
	var indices := PackedInt32Array()
	for i in 10:
		var angle := TAU*i/10.
		points.append(Vector3(.5*sin(angle),.25 if i%2==0 else -.25,.5*cos(angle)))
		var a := i if i%2==0 else (i+2)%10
		var b := (i+2)%10 if i%2==0 else i
		indices.append_array(PackedInt32Array([a,b,(i+1)%10,a,10+i%2,b]))
	points.append(Vector3.UP*.54)
	points.append(Vector3.DOWN*.54)
	for point in points: normals.append(point.normalized())
	var arrays := []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = points
	arrays[Mesh.ARRAY_NORMAL] = normals
	arrays[Mesh.ARRAY_INDEX] = indices
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,arrays)
	return mesh


func finish(small_foliage := false) -> void:
	for i in _groups.size():
		var parts: Array = _groups[i]
		if parts.is_empty():
			continue
		var batch := MultiMesh.new()
		batch.transform_format = MultiMesh.TRANSFORM_3D
		batch.use_colors = true
		batch.mesh = _primitive(i+2 if small_foliage and i>=2 else i)
		batch.instance_count = parts.size()
		for j in parts.size():
			batch.set_instance_transform(j, parts[j][0])
			batch.set_instance_color(j, parts[j][1])
		var group := MultiMeshInstance3D.new()
		group.multimesh = batch
		if i % 2:
			group.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		host.add_child(group)
		parts.clear()

# Ground silhouettes stay readable between the pools of light, including on
# devices without sun shadows. One shared plane and one shared material.
static var _shadow: PlaneMesh
static func contact(parent: Node3D, width: float, depth: float, p := Vector3.ZERO) -> void:
	if parent.has_node("Contact"):
		return
	if _shadow == null:
		var effect := ShaderMaterial.new()
		effect.shader = preload("res://assets/nightline/contact.gdshader")
		_shadow = PlaneMesh.new()
		_shadow.size = Vector2.ONE
		_shadow.material = effect
	var blob := MeshInstance3D.new()
	blob.name = "Contact"
	blob.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	blob.position = p + Vector3.UP*.064
	blob.mesh = _shadow
	blob.scale = Vector3(width,1,depth)
	parent.add_child(blob)
