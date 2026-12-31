extends Node3D
## Motion follows the chassis in world space. Two tapered ribbons share
## one surface and a fixed distance / lifetime budget. They never span a
## teleport, a pause in motion, a changed board or a district boundary.
const Kit := preload("res://scripts/nightline/scenery.gd")
const Model := preload("res://scripts/nightline/models.gd")
const IONS := preload("res://assets/nightline/tide/ion.gdshader")
const PAINT := {
	"loan":["ff7028","ffd77c","14fcde"],
	"hoverboard":["16595d","62ff91","9bff9a"],
	"maglev_board":["372562","c694ff","50e2ff"],
	"rook":["411845","ff9cc5","ff2682"],
	"paz":["1f4559","ff9733","ff8a30"],
	"sena":["184e61","ffe064","ffe760"],
	"bea":["783221","ffd47e","ffbd45"],
	"min":["822531","fff2bd","ff6344"],
	"rafi":["204c6e","ff873e","47e9ff"],
	"vera":["523887","fff0e4","cf8eff"],
	"kiko":["511761","ffd876","ff42cb"],
	"alma":["124346","ffe06e","ff6e54"],
	"moss":["3e5466","4affb8","97fcdb"],
	"traffic":["224a59","a7ffcc","39eac9"]
}
const MAX_SAMPLES := 25
const INK := "11172c"
var model := ""
var _material := ShaderMaterial.new()
var _path := ImmediateMesh.new()
var _trail := MeshInstance3D.new()
var _points := PackedVector3Array()
var _axes := PackedVector3Array()
var _age := PackedFloat32Array()
var _last := Vector3.INF
var _heading := Vector3.ZERO
var _pool: MeshInstance3D
var _jet: Node3D
var _height := .0
var _bank := .0
var _timer := .0
var _traffic := false
var _life := .0


func equip(which: String) -> void:
	model = which
	_traffic = model=="traffic"
	name = "IonDeck"
	_life = .255 if _traffic else (.391 if model=="maglev_board" else .318)
	var palette: Array = PAINT[model]
	var base: String = palette[0]
	var edge: String = palette[1]
	var light: String = palette[2]
	var shell := Node3D.new()
	add_child(shell)
	Model.block(shell,Vector3.ZERO,Vector3(.504,.102,1.173),base,.051)
	Model.block(shell,Vector3(0,.04,0),Vector3(.404,.061,.809),INK,.03)
	Model.block(shell,Vector3(0,.011,.526),Vector3(.427,.106,.428),base,.051).rotation.x = -.216
	Model.block(shell,Vector3(0,.012,-.481),Vector3(.478,.09,.316),INK,.043).rotation.x = .162
	Model.combine(shell,"ion_"+model)
	var k := Kit.new(self)
	_jet = Node3D.new()
	add_child(_jet)
	var glow := Kit.new(_jet)
	for s in [-1,1]:
		var x: float = .268*s
		k.box(Vector3(x,.004,0),Vector3(.057,.061,1.084),light,Vector3.ZERO,true)
		k.box(Vector3(x,.022,-.42),Vector3(.143,.132,.481),INK)
		k.box(Vector3(x,.079,-.406),Vector3(.129,.058,.324),base)
		k.box(Vector3(x,.119,-.397),Vector3(.067,.029,.238),edge,Vector3.ZERO,true)
		k.pod(Vector3(x,.013,-.639),Vector3(.146,.146,.271),light,Vector3.ZERO,true)
		glow.pod(Vector3(x,.019,-.768),Vector3(.106,.092,.454),light,Vector3.ZERO,true)
		glow.pod(Vector3(x,.021,-.782),Vector3(.062,.076,.524),"fff5e0",Vector3.ZERO,true)
		k.line(Vector3(x,.029,.428),Vector3(s*.138,.104,.71),.054,edge,true)
		if model=="maglev_board":
			k.box(Vector3(x*1.29,.109,-.528),Vector3(.061,.154,.463),base,Vector3(.47,0,0))
			k.box(Vector3(x*1.31,.207,-.532),Vector3(.067,.038,.472),edge,Vector3(.47,0,0),true)
	for i in 3:
		k.box(Vector3(0,.113-.018*i,.624-.083*i),Vector3(.236+.036*i,.024,.035),light,Vector3.ZERO,true)
	k.finish()
	glow.finish()
	_effects(light)
	position.y = .116 if _traffic else -.069
	if _traffic: scale = Vector3.ONE*.846
	set_process(_traffic)


func _effects(light: String) -> void:
	_material.shader = IONS
	_material.set_shader_parameter("tint",Color(light))
	_trail.name = "Wake"
	_trail.mesh = _path
	_trail.material_override = _material
	_trail.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(_trail)
	_trail.top_level = true
	_trail.global_transform = Transform3D.IDENTITY
	_pool = MeshInstance3D.new()
	var shape := PlaneMesh.new()
	shape.size = Vector2(1.47,2.526)*(.74 if _traffic else 1.)
	var m: ShaderMaterial = _material.duplicate()
	m.set_shader_parameter("floor_pool",true)
	shape.material = m
	_pool.mesh = shape
	_pool.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(_pool)
	_pool.top_level = true


func reset() -> void:
	_last = Vector3.INF
	_heading = Vector3.ZERO
	_bank = 0.
	_height = 0.
	_timer = 0.
	_clear()


func _clear() -> void:
	if _path.get_surface_count(): _path.clear_surfaces()
	_points.clear()
	_axes.clear()
	_age.clear()
	_jet.hide()


func _process(delta: float) -> void:
	# Riders share their parents' street hitboxes. Raise only the three
	# visual joints, leaving the crowd map on the same ground plane.
	var rider := get_parent() as Node3D
	var travelled := _last.is_finite() and rider.global_position.distance_squared_to(_last)>.000015
	rider.get_node("LegL").position.y = .301
	rider.get_node("LegR").position.y = .301
	rider.get_node("Body").position.y = .654
	tick(delta,travelled)
	rotation.z = _bank
	rider.get_node("Body").rotation.z = _bank*.85


func ride(delta: float, moving: bool, rig: Node3D) -> void:
	_timer = fmod(_timer+delta,TAU*10.)
	var target := .211
	if not GameState.reduced_motion: target += (.053 if moving else .0)+.017*sin(_timer*3.1)
	_height = target if _height==0. or GameState.reduced_motion else lerpf(_height,target,1.-exp(-delta*12.))
	rig.position.y = _height
	tick(delta,moving)
	rig.rotation.z = _bank


func tick(delta: float, moving: bool) -> void:
	var p := global_position
	p.y = 0.
	var heading := global_basis.z.normalized()
	_pool.global_transform = Transform3D(Basis(Vector3.UP,atan2(heading.x,heading.z)),p+Vector3.UP*.072)
	var travel := _last.distance_squared_to(p)
	var jumping := travel>1.62 or delta>.125
	var turn := .0 if jumping else _heading.cross(heading).y
	_heading = heading
	_last = p
	var tilt := clampf(-turn*2.174,-.235,.235) if moving else .0
	_bank = .0 if GameState.reduced_motion or jumping else lerpf(_bank,tilt,1.-exp(-delta*17.))
	if jumping or GameState.reduced_motion:
		_clear()
		return
	var cruise := moving and travel>.000016
	_jet.visible = cruise
	if _points.is_empty() and not cruise: return
	for i in _age.size(): _age[i] += delta
	while not _age.is_empty() and (_age[0]>_life or _age.size()>=MAX_SAMPLES):
		_age.remove_at(0)
		_points.remove_at(0)
		_axes.remove_at(0)
	if cruise:
		var nozzle := to_global(Vector3(0,.007,-.704))
		if _points.is_empty() or nozzle.distance_squared_to(_points[-1])>.00156:
			_points.append(nozzle)
			_axes.append(global_basis.x)
			_age.append(.0)
	_redraw()


func _redraw() -> void:
	_path.clear_surfaces()
	if _points.size()<2: return
	# A single triangle strip with a degenerate bridge between its edges.
	_path.surface_begin(Mesh.PRIMITIVE_TRIANGLE_STRIP)
	for s in [-1,1]:
		for i in _points.size():
			var fade := clampf(1.-_age[i]/_life,0.,1.)*minf(1.,i*.34)
			var radius := (.031+.109*fade)*(.721 if _traffic else 1.)
			var center: Vector3 = _points[i]+_axes[i]*s*.265
			if s==1 and i==0: _vertex(center-_axes[i]*radius,0.,0.)
			_vertex(center-_axes[i]*radius,0.,fade)
			_vertex(center+_axes[i]*radius,1.,fade)
			if s==-1 and i==_points.size()-1: _vertex(center+_axes[i]*radius,1.,0.)
	_path.surface_end()


func _vertex(pos: Vector3, u: float, opacity: float) -> void:
	_path.surface_set_uv(Vector2(u,opacity))
	_path.surface_add_vertex(pos)
