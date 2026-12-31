extends Node3D
## A stitched, bowed spar with a tensioned wing either side. The three
## streamers are separate strips of silk. The rig also scales to a keepsake.
const ShaderPaper := preload("res://assets/nightline/tide/manta.gdshader")
const Kit := preload("res://scripts/nightline/scenery.gd")
static var _wings: ArrayMesh
static var _silk: ArrayMesh
var _cloth: Array[ShaderMaterial] = []
var _phase := .0
var _home := Vector3.ZERO
var _angle := .0


func fly(parent: Node3D, at: Vector3, span: float, yaw: float) -> void:
	name = "PaperRay"
	_home = at
	_angle = yaw
	parent.add_child(self)
	position = at
	scale = Vector3.ONE*span/5.86
	if not _wings:
		_wings = _canopy()
		_silk = _ribbons()
	for mesh: ArrayMesh in [_wings,_silk]:
		var part := MeshInstance3D.new()
		part.mesh = mesh
		part.extra_cull_margin = 1.
		part.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		var m := ShaderMaterial.new()
		m.shader = ShaderPaper
		m.set_shader_parameter("ribbon",mesh==_silk)
		part.material_override = m
		add_child(part)
		_cloth.append(m)
	var spars := Kit.new(self)
	for s in [-1,1]:
		var ear := Vector3(.37*s,.77,.24)
		spars.line(Vector3(.23*s,.475,.288),ear,.057,"fd741f",true)
		spars.line(ear,Vector3(.485*s,1.052,.404),.036,"ffd92c",true)
		spars.pod(Vector3(.464*s,.359,.381),Vector3(.132,.082,.05),"6f311a")
		spars.pod(Vector3(.461*s,.362,.412),Vector3(.046,.039,.023),"fff187",Vector3.ZERO,true)
	spars.finish()
	GameState.stats_changed.connect(_motion)
	_motion()


static func _canopy() -> ArrayMesh:
	var surface := SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	const ROWS := 16
	const COLS := 48
	for i in COLS+1:
		var s := float(i)/COLS*2.-1.
		var u := absf(s)
		var front := .579+.94*u-1.024*u*u+.135*cos(u*4.39)
		var rear := -1.285+1.79*pow(u,.63)-.32*sin(u*PI)
		for j in ROWS+1:
			var v := float(j)/ROWS
			var x := 2.93*s-.498*s*sin(PI*v)*(1.-u)
			var y := lerpf(front,rear,v)+.207*sin(PI*u)*sin(PI*v)
			var z := .529*sin(v*PI+.17)*(1.-u*.5)+.307*u*u-.303*v+.042*cos(u*42.6)
			surface.set_uv(Vector2(.5+s*.5,v))
			surface.set_normal(Vector3.BACK)
			surface.add_vertex(Vector3(x,y,z))
			if i==0 or j==0: continue
			var p := i*(ROWS+1)+j
			for corner in [p-ROWS-2,p-1,p,p-ROWS-2,p,p-ROWS-1]:
				surface.add_index(corner)
	return surface.commit()


static func _ribbons() -> ArrayMesh:
	var surface := SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	for ribbon in 3:
		var channel := float(ribbon-1)
		for j in 35:
			var t := j/34.
			var y := -.842-(1.341-channel*.568)*t+.242*sin(t*9.74+channel)*t
			var pos := Vector3(.169*channel-t*(3.348+channel*.556),y,-.201+.337*sin(t*10.4)*t)
			for s in [-1,1]:
				var w: float = .067*s*(1.+.25*sin(t*21.35))*(1.-pow(t,8.))
				surface.set_uv(Vector2(float(s+1)*.5,t))
				surface.set_color(Color(ribbon*.5,0,0))
				surface.set_normal(Vector3.BACK)
				surface.add_vertex(pos+Vector3(-w,w,w*sin(t*13.4)))
			if j==0: continue
			var p := ribbon*70+j*2
			for corner in [p-2,p-1,p,p-1,p+1,p]:
				surface.add_index(corner)
	return surface.commit()


func _motion() -> void:
	set_process(not GameState.reduced_motion)
	_sway(1.3 if GameState.reduced_motion else _phase)


func _process(delta: float) -> void:
	if not is_visible_in_tree(): return
	_phase += delta
	_sway(_phase)


func _sway(wind: float) -> void:
	var heave := sin(wind*1.221)
	position = _home+scale.x*Vector3(.16*sin(wind*.81),.14*heave,.081*heave)
	rotation = Vector3(-.571+.064*heave,_angle+.09*sin(wind*.82),.238+.091*sin(wind*1.163))
	for mat in _cloth: mat.set_shader_parameter("wind",wind)
