extends TextureRect
## A return ride saved as an animated souvenir. This camera sees only the
## interior. The street stays covered, and a still frame needs one draw.
const Seats := preload("res://scripts/nightline/bus/seats.gd")
const Coach := preload("res://scripts/nightline/bus/coach.gd")
const Kit := Coach.Kit
const M := Coach.M
const Glass := preload("res://assets/nightline/train_window.gdshader")
const Street := preload("res://scripts/nightline/tide/street.gd")
const DARK := Coach.DARK
const GOLD := Coach.GOLD
const CREAM := Coach.CREAM
const RED := Coach.RED
const MINT := Coach.MINT
var _target := SubViewport.new()
var _camera := Camera3D.new()
var _car := Node3D.new()
var _glass := ShaderMaterial.new()
var _badge := Node3D.new()
var _figures: Array[Node3D] = []
var _grips: Array[Node3D] = []
var _time := 1.7
var _still := false
var _driver := ""
var _small := false


func mount(on: Control, friend: String, chosen: int) -> void:
	name = "PassengerCar"
	_driver = friend
	_still = GameState.reduced_motion
	_small = (OS.has_feature("ios") and OS.has_feature("x86_64")) or "Software Renderer" in RenderingServer.get_video_adapter_name()
	expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	stretch_mode = TextureRect.STRETCH_SCALE
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	on.add_child(self)
	var guest := Seats.passenger(friend)
	accessibility_name = friend.capitalize()+" and "+guest.capitalize()+" on the night bus"
	_target.own_world_3d = true
	_target.gui_disable_input = true
	_target.size = Vector2i(462,251) if _small else Vector2i(924,502)
	_target.render_target_update_mode = SubViewport.UPDATE_ONCE if _still else SubViewport.UPDATE_WHEN_VISIBLE
	if not _small and RenderingServer.get_current_rendering_method()=="mobile": _target.msaa_3d = Viewport.MSAA_2X
	add_child(_target)
	_target.add_child(_car)
	_target.add_child(_camera)
	_camera.fov = 39.9
	_camera.position = Vector3(.048,1.174,3.16)
	_camera.look_at(Vector3(0,.993,.0))
	_camera.near = .1
	_camera.far = 10.
	_light()
	_interior()
	_gift(chosen)
	_seat(friend,-1)
	_seat(guest,1)
	texture = _target.get_texture()
	resized.connect(_fit)
	_fit()
	_pose()
	set_process(not _still)


func _fit() -> void:
	if size.x>0.: custom_minimum_size.y = roundf(size.x*502./924.)


func _light() -> void:
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color(DARK)
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color("bed6ff")
	env.ambient_light_energy = .615
	_camera.environment = env
	for j in 2:
		var light := DirectionalLight3D.new()
		light.rotation_degrees = Vector3(-38,-26,0) if not j else Vector3(-12,169,0)
		light.light_color = Color("ffe6bf") if not j else Color("69edff")
		light.light_energy = 1.214 if not j else 2.283
		_car.add_child(light)


func _interior() -> void:
	var k := Kit.new(_car)
	_glass.shader = Glass
	_glass.set_shader_parameter("dawn",1. if GameState.daybreak else .0)
	var glass := MeshInstance3D.new()
	var quad := QuadMesh.new()
	quad.size = Vector2(6.7,2.284)
	glass.mesh = quad
	glass.material_override = _glass
	glass.position = Vector3(0,1.146,-.852)
	_car.add_child(glass)
	k.box(Vector3(0,.0,0),Vector3(5.,.13,3.),DARK)
	k.box(Vector3(0,.471,-.597),Vector3(5.,.907,.273),Coach.BLUE)
	for i in 12:
		k.box(Vector3(0,.068,.134+i*.086),Vector3(5.,.017,.041),"36435e")
	for s in [-1,1]:
		var p := Vector3(s*.888,.0,-.041)
		k.box(p+Vector3(0,.267,-.074),Vector3(1.166,.212,.864),DARK)
		M.block(_car,p+Vector3(0,.37,.012),Vector3(1.22,.184,.922),RED,.076)
		M.block(_car,p+Vector3(0,.752,-.368),Vector3(1.201,.875,.194),RED,.088)
		k.box(p+Vector3(0,.417,.454),Vector3(1.099,.028,.034),GOLD)
		for j in 7:
			k.box(p+Vector3((j-3)*.153,.733,-.263),Vector3(.013,.635,.019),"ae253a")
		k.box(p+Vector3(.673*s,1.29,-.606),Vector3(.129,1.785,.136),GOLD)
		k.box(p+Vector3(.713*s,1.291,-.576),Vector3(.043,1.77,.122),CREAM,Vector3.ZERO,true)
		k.box(p+Vector3(.627*s,.514,.074),Vector3(.109,.151,.708),Coach.BLUE)
		k.box(p+Vector3(.627*s,.629,.04),Vector3(.123,.078,.796),GOLD)
		_strap(s)
	k.box(Vector3(0,2.007,-.49),Vector3(5.1,.307,.397),RED)
	k.box(Vector3(0,1.861,-.271),Vector3(4.91,.068,.095),CREAM,Vector3.ZERO,true)
	k.box(Vector3(0,1.368,-.637),Vector3(.16,1.38,.146),GOLD)
	k.box(Vector3(0,.59,-.116),Vector3(.587,.056,.733),GOLD)
	k.box(Vector3(0,.565,-.164),Vector3(.62,.096,.771),DARK)
	for side in [-1,1]:
		k.pod(Vector3(side*.154,.679,.004),Vector3(.156,.184,.156),CREAM)
		k.pod(Vector3(side*.154,.748,.004),Vector3(.124,.02,.124),"67312b")
		k.box(Vector3(side*.234,.711,.004),Vector3(.077,.037,.036),CREAM)
	k.finish(true)


func _strap(s: int) -> void:
	var loop := Node3D.new()
	_car.add_child(loop)
	loop.position = Vector3(s*1.418,1.91,.141)
	_grips.append(loop)
	var k := Kit.new(loop)
	k.box(Vector3(0,-.077,0),Vector3(.056,.241,.043),Coach.BLUE)
	for edge in [-1,1]:
		k.line(Vector3(0,-.198,0),Vector3(.093*edge,-.382,0),.035,GOLD)
	k.box(Vector3(0,-.382,0),Vector3(.219,.059,.054),CREAM)
	k.finish()


func _gift(choice: int) -> void:
	_car.add_child(_badge)
	_badge.position = Vector3(0,1.329,-.17)
	var k := Kit.new(_badge)
	k.box(Vector3(0,.238,-.078),Vector3(.057,.604,.042),GOLD)
	if choice>=0:
		k.pod(Vector3.ZERO,Vector3(.744,.744,.142),GOLD)
		k.pod(Vector3(0,0,.034),Vector3(.667,.667,.169),DARK)
		Coach.Livery.new(k,Vector3(0,.0,.151),.664).souvenir(_driver,choice)
	else:
		k.box(Vector3.ZERO,Vector3(.449,.289,.068),CREAM,Vector3(0,0,.088))
		k.box(Vector3(-.158,-.011,.036),Vector3(.064,.288,.021),RED,Vector3(0,0,.088))
		for s in [-1,1]:
			k.pod(Vector3(.032+s*.084,.0,.031),Vector3(.108,.11,.08),DARK)
	k.finish(true)


func _seat(id: String, s: int) -> void:
	var person := Street.resident(_car,id,Vector3(s*.846,.258,.019),-.317*s,false)
	person.scale = Vector3.ONE*1.142
	person.get_node("Contact").hide()
	_figures.append(person)
	var k := Kit.new(person)
	for h in [-1,1]:
		var leg: Node3D = person.get_node("LegL" if h<0 else "LegR")
		for old_shoe in leg.get_children():
			if old_shoe is MeshInstance3D: old_shoe.hide()
		leg.rotation.x = -1.49
		leg.position = Vector3(.129*h,.221,.142)
		leg.scale.y = 1.56
		k.box(Vector3(.132*h,.109,.334),Vector3(.166,.25,.169),DARK)
		k.box(Vector3(.132*h,-.029,.401),Vector3(.188,.109,.319),Coach.TYRE)
		k.box(Vector3(.132*h,-.074,.418),Vector3(.189,.032,.311),CREAM)
	k.finish(true)


func _pose() -> void:
	var sway := sin(_time*1.43)
	_glass.set_shader_parameter("clock",_time*4.76)
	_badge.rotation.z = .04*sway
	for i in 2:
		var s := 1 if i else -1
		_grips[i].rotation.z = .138*sway+s*.023
		var active := smoothstep(-.12,.46,s*sin(_time*1.35))
		var fig := _figures[i]
		var body: Node3D = fig.get_node("Body")
		var head: Node3D = fig.get_node("Body/Head")
		var blink := absf(fmod(_time+i*1.382,3.97)-2.5)
		for eye in ["EyeL","EyeR"]: head.get_node(eye).scale.y = .167+.833*smoothstep(.016,.117,blink)
		var nod := .08*active*sin(_time*8.)+.032*cos(_time*3.1)
		body.rotation.z = .032*sway+s*.044*(1.-active)
		head.rotation = Vector3(nod,-s*(.254+active*.182),s*(.05+.032*sway))
		for h in [-1,1]:
			var arm: Node3D = body.get_node("ArmL" if h<0 else "ArmR")
			var pitch := -.781-active*(.711+nod) if h==-s else -.814
			arm.rotation = Vector3(pitch,.29*s if h==-s else .0,h*.14)
			arm.position = Vector3(.32*h,.193,.0)-arm.basis.y*.173


func _process(delta: float) -> void:
	if not is_visible_in_tree(): return
	_time += minf(.05,delta)
	_pose()
