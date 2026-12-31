extends Node3D
## A single borrowed umbrella. Each panel has an enamel tip, scalloped
## edge and contrasting lining. Reuse the fabric between districts.
const Kit := preload("res://scripts/nightline/scenery.gd")
const LIGHT := "ffcc3b"
const POLE := "793932"
const BLUE := "178599"
const GOLD := "ffa31c"
const MINT := "73ffdd"
const PANELS := 10
static var _cloth: ArrayMesh
var _vertices := PackedVector3Array()
var _normals := PackedVector3Array()
var _colors := PackedColorArray()


func hang(holder: Node3D, at: Vector3, tilt: float) -> void:
	name = "BorrowedWeather"
	holder.add_child(self)
	position = at
	rotation.z = tilt
	if not _cloth: _cloth = _fabric()
	var silk := MeshInstance3D.new()
	silk.mesh = _cloth
	silk.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(silk)
	var k := Kit.new(self)
	k.line(Vector3(0,-1.426,.0),Vector3.UP*.096,.042,POLE)
	k.line(Vector3(0,-.96,.0),Vector3.UP*.092,.025,LIGHT,true)
	k.pod(Vector3.UP*.075,Vector3(.108,.151,.108),GOLD)
	k.pod(Vector3.UP*.136,Vector3.ONE*.065,MINT,Vector3.ZERO,true)
	var last := Vector3(0,-1.423,.0)
	for j in range(1,7):
		var theta := PI*j/6.
		var step := Vector3((1.-cos(theta))*.117,-1.423-sin(theta)*.12,0.)
		k.line(last,step,.057,POLE)
		last = step
	k.pod(last,Vector3.ONE*.072,LIGHT,Vector3.ZERO,true)
	for i in PANELS:
		var theta := TAU*i/PANELS
		var spoke := Vector3(cos(theta),0,sin(theta))
		var rib := spoke*.558-Vector3.UP*.126
		var cap := spoke*.849-Vector3.UP*.4
		k.line(Vector3.DOWN*.38,rib,.017,POLE)
		k.line(rib,cap,.017,POLE)
		k.pod(cap,Vector3.ONE*.072,LIGHT,Vector3.ZERO,true)
		if i%2==0:
			k.pod(cap-Vector3.UP*.048,Vector3(.043,.112,.043),MINT,Vector3.ZERO,true)
	k.finish(true)


func _face(a: Vector3, b: Vector3, c: Vector3, color: Color) -> void:
	var normal := (c-a).cross(b-a).normalized()
	for pt in [a,b,c]:
		_vertices.append(pt)
		_normals.append(normal)
		_colors.append(color)


func _piece(a: Vector3, b: Vector3, c: Vector3, color: Color, lining: Color) -> void:
	_face(a,b,c,color)
	_face(c,b,a,lining)


func _fabric() -> ArrayMesh:
	# Two half panels per rib so the wet edge curves up between tips.
	var blue := Color(BLUE).srgb_to_linear()
	var trim := Color("09bec2").srgb_to_linear()
	for i in PANELS*2:
		var color := Color(["ffbd1e","ffd44c","ffb315","ffdb43"][i%4]).srgb_to_linear()
		var a := PI*i/PANELS
		var b := PI*(i+1)/PANELS
		var p := Vector3(cos(a),0,sin(a))
		var q := Vector3(cos(b),0,sin(b))
		var left := p*.558-Vector3.UP*.113
		var right := q*.558-Vector3.UP*.113
		var u := p*(.853 if i%2==0 else .798)-Vector3.UP*(.40 if i%2==0 else .31)
		var v := q*(.853 if i%2 else .798)-Vector3.UP*(.40 if i%2 else .31)
		var r := left.lerp(u,.825)
		var s := right.lerp(v,.825)
		_piece(Vector3.ZERO,left,right,color,blue)
		_piece(left,r,s,color,blue)
		_piece(left,s,right,color,blue)
		_piece(r,u,v,trim,trim)
		_piece(r,v,s,trim,trim)
	var arrays := []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = _vertices
	arrays[Mesh.ARRAY_NORMAL] = _normals
	arrays[Mesh.ARRAY_COLOR] = _colors
	var mesh := ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,arrays)
	var mat := StandardMaterial3D.new()
	mat.vertex_color_use_as_albedo = true
	mat.roughness = .394
	mesh.surface_set_material(0,mat)
	_vertices.clear()
	_normals.clear()
	_colors.clear()
	return mesh
