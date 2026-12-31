extends RefCounted
## A piece of kinetic street furniture. Fixed trims share batches.
## All moving parts are posed from the record, never a wall timer.
const Kit := preload("res://scripts/nightline/scenery.gd")
const Model := preload("res://scripts/nightline/models.gd")
const INK := "11152c"
const BRASS := "c76a30"
const GOLD := "ffbf47"
const MINT := "52ffe2"
const MILK := "ffe6ba"
const STEEL := "445875"
const RED := "ed3e48"
var stage: Node3D
var side := -1
var light: OmniLight3D
var glaze: ShaderMaterial
var _shine := 0.
var _flare := 0.
var _shape: SurfaceTool


func mount(parent: Node3D, outcome: int) -> void:
	stage = parent
	side = outcome
	var k := Kit.new(stage)
	build(k)
	k.finish()


func build(_k: Kit) -> void:
	pass


func pose(_beat: float) -> void:
	pass


func play(beat: float, lift := 0.) -> void:
	_flare = lift
	if light: light.light_energy = _shine*(1.+lift*.34)
	if glaze:
		glaze.set_shader_parameter("phase",beat)
		glaze.set_shader_parameter("accent",lift)
	pose(beat)


static func joint(parent: Node3D, title: String, p := Vector3.ZERO) -> Node3D:
	var part := Node3D.new()
	part.name = title
	part.position = p
	parent.add_child(part)
	return part


func lit(at: Vector3, color: String, radius: float, energy: float) -> void:
	light = OmniLight3D.new()
	light.position = at
	light.light_color = Color(color)
	_shine = energy
	light.light_energy = energy
	light.omni_range = radius
	light.omni_attenuation = 1.4
	stage.add_child(light)


func screen(p: Vector3, dim: Vector2, program: Shader) -> MeshInstance3D:
	var view := MeshInstance3D.new()
	var glass := QuadMesh.new()
	glass.size = dim
	view.position = p
	glaze = ShaderMaterial.new()
	glaze.shader = program
	glaze.set_shader_parameter("edition",side)
	glass.material = glaze
	view.mesh = glass
	view.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	stage.add_child(view)
	return view


static func rim(k: Kit, p: Vector3, r: float, width: float, paint: String, glow := false, count := 32, start := .0, arc := TAU) -> void:
	var last := p+Vector3(cos(start),sin(start),0)*r
	for i in range(1,count+1):
		var a := start+arc*i/count
		var point := p+Vector3(cos(a),sin(a),0)*r
		k.line(last,point,width,paint,glow)
		last = point


static func disc(k: Kit, p: Vector3, r: float, shade: String, glow := false) -> void:
	k.pod(p,Vector3(2*r,2*r,.068),shade,Vector3.ZERO,glow)
	rim(k,p,r*.915,r*.159,shade,glow,36)


static func wheels(k: Kit, p: Vector3, r: float, ink: String, count := 12) -> void:
	rim(k,p,r,r*.18,ink,false,28)
	for i in count:
		var a := i*TAU/count
		k.box(p+Vector3(cos(a),sin(a),0)*r*1.1,Vector3(r*.289,r*.177,r*.158),ink,Vector3(0,0,a))
		if i%2==0: k.line(p,p+Vector3(cos(a),sin(a),0)*r,r*.092,ink)
	k.pod(p,Vector3(r*.57,r*.57,r*.363),GOLD)


# Single surface for folded paper, sail cloth and curved metalwork.
func triangle(a: Vector3, b: Vector3, c: Vector3, ink: String) -> void:
	if not _shape:
		_shape = SurfaceTool.new()
		_shape.begin(Mesh.PRIMITIVE_TRIANGLES)
	_shape.set_color(Color(ink).srgb_to_linear())
	_shape.set_normal((c-a).cross(b-a).normalized())
	for point in [a,b,c]: _shape.add_vertex(point)


func panel(a: Vector3, b: Vector3, c: Vector3, d: Vector3, ink: String) -> void:
	triangle(a,b,c,ink)
	triangle(a,c,d,ink)


func surface(glow := true) -> ArrayMesh:
	var mat := StandardMaterial3D.new()
	mat.vertex_color_use_as_albedo = true
	mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	if glow: mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_shape.set_material(mat)
	var mesh := _shape.commit()
	_shape = null
	return mesh


func finish(parent: Node3D, glow := true) -> MeshInstance3D:
	var piece := MeshInstance3D.new()
	piece.mesh = surface(glow)
	parent.add_child(piece)
	piece.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return piece
