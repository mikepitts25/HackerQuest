extends Control
## A single reusable mesh for the outdoor rain and the motes after sunrise.
## Only the resolution and weather settings need updates from the CPU.
static var _particles: ArrayMesh
const OUTDOORS := ["plaza","market","corp_row","drowned_quarter","kite_pier"]


static func intensity(zone: String) -> float:
	if GameState.daybreak or zone not in OUTDOORS: return 0.
	var time := 1.-GameState.energy/maxf(1.,GameState.max_energy)
	var forecast := .542+.162*sin(GameState.day*3.864+time*4.116)
	var front := .274*smoothstep(.03,.46,time)*(1.-smoothstep(.774,1.,time))
	return clampf(forecast+front+(.109 if zone=="kite_pier" else 0.),.4,1.)


var strength := 1.0:
	set(value):
		strength = value
		if is_node_ready(): _apply()
var _sun := ColorRect.new()
var _field := MeshInstance2D.new()
var _air := ShaderMaterial.new()


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	if not _particles:
		_particles = _build()
	_air.shader = preload("res://assets/nightline/weather.gdshader")
	_field.mesh = _particles
	_field.material = _air
	add_child(_field)
	_sun.mouse_filter = MOUSE_FILTER_IGNORE
	var glow := ShaderMaterial.new()
	glow.shader = preload("res://assets/nightline/daybreak.gdshader")
	_sun.material = glow
	_sun.hide()
	add_child(_sun)
	_sun.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	GameState.stats_changed.connect(_apply)
	resized.connect(_resize)
	_resize()
	_apply()


static func _build() -> ArrayMesh:
	var rng := RandomNumberGenerator.new()
	rng.seed = 13098
	var vertices := PackedVector2Array()
	var properties := PackedVector2Array()
	var elements := PackedInt32Array()
	for i in 128:
		var at := Vector2(rng.randf()*720.,rng.randf()*1280.)
		var style := Vector2(rng.randf_range(.35,1.),rng.randf_range(.05,.22))
		for j in 4:
			vertices.append(at)
			properties.append(style)
		for index in [0,1,2,2,3,0]:
			elements.append(4*i+index)
	var arrays := []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = vertices
	arrays[Mesh.ARRAY_TEX_UV] = properties
	arrays[Mesh.ARRAY_INDEX] = elements
	var mesh := ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,arrays)
	return mesh


func _resize() -> void:
	_air.set_shader_parameter("area",size.max(Vector2.ONE))


func sunrise(on: bool) -> void:
	_sun.visible = on
	_apply()


func _apply() -> void:
	_sun.material.set_shader_parameter("still",GameState.reduced_motion)
	_field.visible = not GameState.reduced_motion and (_sun.visible or strength > 0.0)
	_air.set_shader_parameter("strength",strength)
	_air.set_shader_parameter("morning",_sun.visible)
