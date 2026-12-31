extends Node3D
## A living signal. The relay and the Trunk share an open, scalloped bell.
## All the threads fit in one surface. Meshes are shared, uniforms per lamp.
const M := preload("res://scripts/nightline/models.gd")
const BELL := preload("res://assets/nightline/bell.gdshader")

static var _cap_shape: ArrayMesh
static var _threads_shape: ArrayMesh
var _canopy: MeshInstance3D
var _threads: MeshInstance3D
var _heart: MeshInstance3D
var _age := 0.0
var _deep := false


func install(parent: Node3D, at: Vector3, size: float, deep := false) -> void:
	parent.add_child(self)
	position = at
	scale = Vector3.ONE*size
	_deep = deep
	if _cap_shape == null:
		_cap_shape = _cap()
		_threads_shape = _frills()
	_canopy = _part(self,_cap_shape,false)
	_threads = _part(_canopy,_threads_shape,true)
	_heart = M.block(_canopy, Vector3(0,.098,0), Vector3(.35,.38,.35), "ffe1b9", .115)
	_heart.rotation.z = PI / 4
	tint("44f6d4")


func tint(hex: String) -> void:
	_heart.material_override = M.finish("ff451c" if _deep else "fff3c8",2.0)
	_canopy.material_override.set_shader_parameter("tint",Color(hex))
	_threads.material_override.set_shader_parameter("tint",Color("ff6d46" if _deep else hex))


func _part(parent: Node3D, shape: ArrayMesh, strand: bool) -> MeshInstance3D:
	var part := MeshInstance3D.new()
	part.mesh = shape
	part.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var paint := ShaderMaterial.new()
	paint.shader = BELL
	paint.set_shader_parameter("threads",strand)
	part.material_override = paint
	parent.add_child(part)
	return part


static func _cap() -> ArrayMesh:
	var surface := SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	const SECTIONS := 60
	const BANDS := 14
	for j in BANDS+1:
		var lat := j*1.72/BANDS
		for i in SECTIONS:
			var a := TAU*i/SECTIONS
			var dir := Vector3(sin(a),0,cos(a))
			var r := .884*sin(lat)*(1.0-.032*sin(lat)*cos(a*12.0))
			var y := .714*cos(lat)
			var n := dir*(sin(lat)/.884)+Vector3.UP*(cos(lat)/.714)
			surface.set_normal(n.normalized())
			surface.set_uv(Vector2(0,float(j)/BANDS))
			surface.add_vertex(dir*r+Vector3.UP*y)
			if j == 0:
				continue
			var p := j*SECTIONS+i
			var q := j*SECTIONS+(i+1)%SECTIONS
			for idx in [p-SECTIONS,p,q]:
				surface.add_index(idx)
			if j > 1:
				for idx in [p-SECTIONS,q,q-SECTIONS]:
					surface.add_index(idx)
	return surface.commit()


static func _frills() -> ArrayMesh:
	var surface := SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in 18:
		var theta := TAU*i/18.0
		var d := Vector3(cos(theta),0,sin(theta))
		var v := Vector3(d.z,0,-d.x)
		var prev := PackedVector3Array()
		for j in 17:
			var t := j / 16.0
			var radius := (.64 if i%2 else .28) * (1.0 - .63*t)
			var pos := d * radius + v * sin(i*1.6 + 8.0*t) * t*.145
			pos.y = .082-t*(.891 + .31*sin(i*1.3))
			var r := (.048 if i%3==0 else .022) * (1.0 - .8*t)
			var pair := PackedVector3Array([pos+v*r,pos-v*r,pos+d*r,pos-d*r])
			if j > 0:
				surface.set_color(Color(float(i)/18.0,0,0))
				surface.set_normal(Vector3.UP)
				for k in [0,2]:
					for p in [prev[k],prev[k+1],pair[k],pair[k],prev[k+1],pair[k+1]]:
						surface.add_vertex(p)
			prev = pair
	return surface.commit()


func _process(delta: float) -> void:
	if GameState.reduced_motion or not is_visible_in_tree() or _canopy == null:
		return
	display_at(_age + delta * (.75 if _deep else 1.0))


func display_at(age: float) -> void:
	_age = age
	_canopy.position.y = .065 * sin(_age * 2.1)
	_canopy.scale.y = .97 + .087 * cos(_age*2.1)
	_threads.rotation.y = _age*.29
	_heart.rotation.y = _age
	_canopy.material_override.set_shader_parameter("age", _age)
	_threads.material_override.set_shader_parameter("age", _age)
