extends TextureRect
## A fully modelled carriage in its own world. All cameras, screen hit points
## and the final doorway use the same local coordinates. No travel or rewards.
signal seat_selected(index: int)
signal arrived
const Kit := preload("res://scripts/nightline/scenery.gd")
const Passenger := preload("res://scripts/nightline/passenger.gd")
const Line := preload("res://scripts/nightline/line.gd")
const WINDOW := preload("res://assets/nightline/train_window.gdshader")
const INK := "112437"
const PANEL := "184255"
const TRIM := "357082"
const WINE := "982731"
const RED := "ca3e36"
const OAK := "724232"
const BRASS := "efa448"
const MILK := "fff3cf"
const TEAL := "58f8df"
const DOOR_Z := -2.76
const FROM := Vector3(0,2.035,4.14)
const TO := Vector3(0,1.105,-1.62)
const LENS := 55.0
const STAGE_TIME := 2.45
var actors := {}
var places: Array[Vector3] = []
var _view := SubViewport.new()
var _camera := Camera3D.new()
var _car := Node3D.new()
var _doors: Array[Node3D] = []
var _glass := ShaderMaterial.new()
var _morning := ShaderMaterial.new()
var _sun := DirectionalLight3D.new()
var _highlight := OmniLight3D.new()
var _focus := -1
var _attention: Array[float] = [0.,0.,0.,0.,0.,0.]
var _time := 0.
var _motion := true
var _opening := false
var _progress := 0.
var _start := Vector2(-1,-1)
var _aim := TO
var _small := false
var _window_seat := -1
var _ticket: Node3D


# The line briefly reaches this one seat after a broadcast. Only at the
# terminus can you see the entire train or move between passengers.
func build(window_seat := -1) -> void:
	_window_seat = window_seat
	name = "Cabin" if window_seat<0 else "WindowSeat"
	expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	stretch_mode = TextureRect.STRETCH_SCALE
	mouse_filter = Control.MOUSE_FILTER_STOP if window_seat<0 else Control.MOUSE_FILTER_IGNORE
	mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND if window_seat<0 else Control.CURSOR_ARROW
	_motion = not GameState.reduced_motion
	_small = (OS.has_feature("ios") and OS.has_feature("x86_64")) or "Software Renderer" in RenderingServer.get_video_adapter_name()
	_view.own_world_3d = true
	_view.gui_disable_input = true
	_view.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	if not _small: _view.msaa_3d = Viewport.MSAA_2X
	add_child(_view)
	_view.add_child(_car)
	_car.add_child(_camera)
	_camera.keep_aspect = Camera3D.KEEP_WIDTH
	_camera.fov = LENS
	_camera.position = FROM
	_camera.look_at(TO)
	_camera.near = .035
	_camera.far = 35
	_glass.shader = WINDOW
	_morning.shader = WINDOW
	_morning.set_shader_parameter("dawn",1.)
	_lights()
	var k := Kit.new(_car)
	_floor(k)
	_windows(k)
	_exit(k)
	_travelers(k)
	k.finish()
	texture = _view.get_texture()
	resized.connect(_resize)
	_resize()
	if _window_seat>=0:
		_frame_window()
	set_process(_motion)


func _resize() -> void:
	if size.x>0. and size.y>0.:
		var render_width := 300 if _small else mini(990,maxi(720,roundi(size.x*1.3)))
		_view.size = Vector2i(render_width, maxi(1,roundi(render_width*size.y/size.x)))
		if _window_seat >= 0:
			_frame_window()
			if not _motion: _view.render_target_update_mode = SubViewport.UPDATE_ONCE
			return
		# Keep the closest two seat cushions and all six faces in view.
		_camera.fov = maxf(LENS,rad_to_deg(2.*atan(.365*size.aspect())))


func _lights() -> void:
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color("35a6ae")
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color("93b5de")
	env.ambient_light_energy = .44
	env.tonemap_mode = Environment.TONE_MAPPER_ACES
	if not _small and RenderingServer.get_current_rendering_method() != "gl_compatibility":
		env.glow_enabled = true
		env.glow_intensity = .48
		env.glow_bloom = .04
		env.glow_hdr_threshold = 1.15
	_camera.environment = env
	_sun.rotation_degrees = Vector3(-52,-24,0)
	_sun.light_color = Color("ffe6bc")
	_sun.light_energy = .82
	_car.add_child(_sun)
	_car.add_child(_highlight)
	_highlight.light_color = Color("fff7bc")
	_highlight.omni_range = 1.62
	_highlight.light_energy = 0.0
	var key := Kit.new(_car)
	for z in [-1.57,1.25]:
		key.lamp(Vector3(0,2.1,z),"ffb668",3.1,.531)
		for s in [-1,1]:
			key.lamp(Vector3(s*1.38,1.68,z),"28d7fc",2.,.644)


func _floor(k: Kit) -> void:
	k.box(Vector3(0,-.061,.6),Vector3(3.43,.101,7.9),INK)
	for j in 17:
		k.box(Vector3((j-8)*.194,0,.7),Vector3(.188,.025,7.2),["674139","593736","824b38","764438"][j%4])
	k.box(Vector3(0,.015,.7),Vector3(1.11,.018,7.2),PANEL)
	for s in [-1,1]:
		k.box(Vector3(.505*s,.027,.7),Vector3(.027,.009,7.2),BRASS)
		k.box(Vector3(.443*s,.028,.7),Vector3(.008,.009,7.2),BRASS)
		for z in 6:
			k.box(Vector3(.081*s,.029,-2.16+1.04*z),Vector3(.031,.01,.217),TEAL,Vector3(0,-s*.85,0),true)
	k.box(Vector3(0,2.81,.7),Vector3(3.4,.15,7.5),PANEL)
	for s in [-1,1]:
		k.box(Vector3(1.2*s,2.55,.7),Vector3(.912,.18,7.4),INK,Vector3(0,0,-s*.39))
		k.box(Vector3(.876*s,2.5,.7),Vector3(.14,.08,7.35),BRASS)
		k.box(Vector3(.883*s,2.459,.7),Vector3(.085,.021,7.35),MILK,Vector3.ZERO,true)
		k.box(Vector3(.665*s,2.216,.7),Vector3(.036,.038,7.4),BRASS)
		for z in [-2.235,-.7,.73,2.16,3.54]:
			k.box(Vector3(.665*s,2.46,z),Vector3(.044,.478,.04),BRASS)
			k.box(Vector3(.665*s,2.079,z),Vector3(.024,.25,.033),INK)
			k.line(Vector3(.665*s,1.979,z),Vector3(.586*s,1.841,z),.026,BRASS)
			k.line(Vector3(.665*s,1.979,z),Vector3(.744*s,1.841,z),.026,BRASS)
			k.box(Vector3(.665*s,1.841,z),Vector3(.169,.031,.029),BRASS)
	for j in 5:
		var p := Vector3(0,2.728,-2.05+j*1.33)
		k.box(p,Vector3(1.43,.077,.068),BRASS)
		k.box(p+Vector3(0,-.048,.54),Vector3(.273,.083,.814),INK)
		k.box(p+Vector3(0,-.1,.54),Vector3(.193,.028,.726),MILK,Vector3.ZERO,true)


func _window(at: Vector3, dim: Vector2, angle: float, surface: ShaderMaterial) -> void:
	var panel := MeshInstance3D.new()
	var shape := QuadMesh.new()
	shape.size = dim
	panel.mesh = shape
	panel.material_override = surface
	panel.position = at
	panel.rotation.y = angle
	panel.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_car.add_child(panel)


func _windows(k: Kit) -> void:
	for s in [-1,1]:
		k.box(Vector3(s*1.628,.511,.65),Vector3(.14,1.044,7.6),INK)
		k.box(Vector3(s*1.628,2.426,.65),Vector3(.14,.89,7.6),INK)
		k.box(Vector3(s*1.526,.992,.65),Vector3(.113,.071,7.6),BRASS)
		k.box(Vector3(s*1.526,2.093,.65),Vector3(.113,.068,7.6),BRASS)
		for j in 5:
			var z := -1.55+1.43*j
			var x: float = s*1.54
			k.box(Vector3(x,1.596,z-.718),Vector3(.149,1.456,.197),PANEL)
			k.box(Vector3(x,1.62,z+.683),Vector3(.16,1.69,.041),BRASS)
			k.box(Vector3(x,2.261,z),Vector3(.073,.24,1.244),WINE)
			_window(Vector3(x,1.54,z),Vector2(1.343,1.082),-s*PI/2.,_glass)
			for sy in [-1,1]:
				k.box(Vector3(x-s*.04,1.534+sy*.49,z),Vector3(.077,.048,1.363),TRIM)
			k.box(Vector3(x-s*.041,1.772,z),Vector3(.064,.037,1.351),INK)
			k.box(Vector3(x-s*.046,1.038,z),Vector3(.053,.018,1.289),TEAL,Vector3.ZERO,true)
			k.box(Vector3(x-s*.011,1.706,z+.65),Vector3(.163,1.98,.034),INK)


func _exit(k: Kit) -> void:
	# Two lacquered leaves slide separately, revealing the quay at first light.
	k.box(Vector3(0,2.466,DOOR_Z),Vector3(3.37,.68,.193),INK)
	k.box(Vector3(0,2.384,DOOR_Z+.105),Vector3(1.622,.348,.037),"091821")
	k.banner("0 9     /     D A Y B R E A K",Vector3(0,2.394,DOOR_Z+.13),.154,"ffc54d")
	for s in [-1,1]:
		k.box(Vector3(1.19*s,1.16,DOOR_Z),Vector3(1.022,2.39,.182),PANEL)
		k.box(Vector3(.699*s,1.09,DOOR_Z+.122),Vector3(.051,2.19,.084),BRASS)
		k.box(Vector3(.749*s,1.091,DOOR_Z+.122),Vector3(.021,2.18,.042),TEAL,Vector3.ZERO,true)
		k.poster(0 if s<0 else 4,Vector3(1.147*s,1.329,DOOR_Z+.105),Vector2(.58,.8),0,.87)
		k.box(Vector3(1.147*s,.761,DOOR_Z+.119),Vector3(.54,.048,.04),BRASS)
		var leaf := Node3D.new()
		_car.add_child(leaf)
		leaf.position = Vector3(.334*s,0,DOOR_Z)
		var gate := Kit.new(leaf)
		gate.box(Vector3(0,.487,0),Vector3(.658,.958,.126),RED)
		gate.box(Vector3(0,1.948,0),Vector3(.658,.4,.126),RED)
		gate.box(Vector3(0,.691,.068),Vector3(.657,.155,.023),MILK)
		gate.box(Vector3(0,.537,.064),Vector3(.657,.038,.023),BRASS)
		gate.box(Vector3(0,.33,.069),Vector3(.314,.162,.045),WINE)
		for j in 3:
			gate.box(Vector3(0,.283+.047*j,.091),Vector3(.248,.021,.014),INK)
		for t in [-1,1]:
			gate.box(Vector3(.281*t,1.336,0),Vector3(.089,.903,.12),RED)
			gate.box(Vector3(.233*t,1.392,.069),Vector3(.031,.794,.03),INK)
			gate.box(Vector3(0,1.364+.393*t,.069),Vector3(.501,.045,.03),INK)
			gate.box(Vector3(.249*t,.72,.127),Vector3(.026,.37,.025),BRASS)
		gate.finish()
		_doors.append(leaf)
	_window(Vector3(0,1.33,DOOR_Z-1.6),Vector2(5.2,3.78),0.,_morning)
	k.box(Vector3(0,-.043,DOOR_Z-1.),Vector3(4.5,.101,2.07),"c58e71")


func _travelers(k: Kit) -> void:
	for index in Line.ORDER.size():
		var s := -1. if index<3 else 1.
		var row := index if index<3 else 5-index
		var point := Vector3((.983+.046*row)*s,0,1.31-1.43*row)
		places.append(point)
		var kept: bool = GameState.line_history.get(Line.ORDER[index])=="V"
		var cover: String = "206974" if kept else "6f3640"
		k.box(point+Vector3(s*.219,.246,0),Vector3(.544,.344,1.25),INK)
		k.box(point+Vector3(s*.137,.433,0),Vector3(.609,.121,1.254),cover)
		k.box(point+Vector3(s*.341,.76,0),Vector3(.177,.639,1.256),cover,Vector3(0,0,-s*.116))
		k.box(point+Vector3(-s*.169,.386,0),Vector3(.033,.039,1.244),BRASS)
		k.box(point+Vector3(-s*.066,.275,0),Vector3(.04,.023,1.145),TEAL if kept else BRASS,Vector3.ZERO,true)
		for dz in [-.63,.63]:
			k.box(point+Vector3(s*.015,.458,dz),Vector3(.835,.361,.068),OAK)
			k.box(point+Vector3(s*.03,.659,dz),Vector3(.855,.057,.086),BRASS)
		for j in 6:
			k.box(point+Vector3(s*.25,.827,-.478+j*.19),Vector3(.028,.37,.015),PANEL)
		if _window_seat >= 0 and index != _window_seat:
			continue
		if kept:
			k.pod(point+Vector3(0,.488,0),Vector3(.453,.028,.653),INK)
			k.pod(point+Vector3(-s*.244,.021,.135),Vector3(.431,.032,.529),"251e2b")
			var actor := Passenger.new()
			actor.position = point
			_car.add_child(actor)
			actor.sit(index,s)
			actors[index] = actor
		else:
			var parent := _car
			var left := point+Vector3(-s*.096,.501,.04)
			if _window_seat>=0:
				_ticket = Node3D.new()
				parent.add_child(_ticket)
				parent = _ticket
				_ticket.position = left
				left = Vector3.ZERO
			var slip := Kit.new(parent)
			slip.box(left,Vector3(.246,.013,.381),MILK,Vector3.ZERO,true)
			slip.box(left+Vector3(0,.009,-.079),Vector3(.239,.006,.056),RED)
			for j in 6:
				slip.box(left+Vector3(.058-j*.023,.009,.112),Vector3(.012,.006,.084),INK)
			slip.finish()


func _frame_window() -> void:
	var p := places[_window_seat]
	var side := signf(p.x)
	var occupied := actors.has(_window_seat)
	var ease := smoothstep(.18,2.1,_time) if _motion else 1.
	var target := p*Vector3(.899,1.,1.) + Vector3.UP*(1.105 if occupied else .554)
	var eye := Vector3(-side*.16,1.396,p.z+1.034)
	if occupied:
		actors[_window_seat].pose(_time,ease,_motion)
	else:
		eye = Vector3(-side*.21,1.646,p.z+.73)
		var fall := clampf(_time/.773,0.,1.) if _motion else 1.
		_ticket.position.y = .501 + .657*(1.-fall*fall)
		_ticket.rotation.x = .33*sin(8.15*fall)*(1.-fall)
		_ticket.rotation.y = side*(.22+.75*(1.-fall))
	var sway := .014*sin(_time*1.52) if _motion else 0.
	_camera.position = eye + Vector3(0,sway,(1.-ease)*.117)
	_camera.look_at(target)
	var height := 1.65 if occupied else 1.045
	var ratio := maxf(.5,_view.size.aspect())
	# Frame the face and the object from a constant vertical angle, widening
	# the lens on a tall display so that both shoulders stay visible.
	_camera.keep_aspect = Camera3D.KEEP_HEIGHT
	_camera.fov = rad_to_deg(2.*atan(maxf(height,1.27/ratio)*.5/eye.distance_to(target)))
	_highlight.position = p*Vector3(.56,0.,1.)+Vector3(0,1.37,.52)
	_highlight.light_energy = (.146+.028*ease) if occupied else .066


func _gui_input(event: InputEvent) -> void:
	if _opening: return
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		if event.pressed:
			_start = event.position
		elif _start.distance_to(event.position) <= 23.:
			var nearest := -1
			var distance := 126.
			for i in 6:
				var p := places[i]+Vector3.UP*(1.051 if actors.has(i) else .62)
				if _camera.is_position_behind(p): continue
				var d: float = event.position.distance_to(project(p))
				if d < distance:
					distance = d
					nearest = i
			seat_selected.emit(nearest)
		accept_event()


func project(p: Vector3) -> Vector2:
	return _camera.unproject_position(p)*size/Vector2(_view.size)


func focus_seat(i: int) -> void:
	if _opening: return
	_focus = i
	if not _motion:
		_highlight.light_energy = .2 if i>=0 else 0.
		if i>=0: _highlight.position = places[i]*Vector3(.58,0.,1.)+Vector3(0,1.31,.53)


func depart() -> void:
	if _opening: return
	_opening = true
	_focus = -1
	_progress = 0.
	if not _motion:
		arrived.emit()
	else:
		Audio.sfx("carriage",0.0)


func _process(delta: float) -> void:
	_time += delta
	_glass.set_shader_parameter("clock",_time)
	if _window_seat>=0:
		_frame_window()
		return
	var travel := 0.
	var doors := 0.
	if _opening:
		_progress = minf(STAGE_TIME,_progress+delta)
		doors = smoothstep(.34,1.27,_progress)
		travel = smoothstep(.58,STAGE_TIME,_progress)
		for index in 2:
			_doors[index].position.x = (-1. if index==0 else 1.)*(.334+.693*doors)
		_sun.light_energy = .82+.73*doors
	var blend := 1.-exp(-delta*5.8)
	var target := TO
	var eye := FROM
	for i: int in actors:
		_attention[i] = lerpf(_attention[i],1. if i==_focus else 0.,blend)
		actors[i].pose(_time,_attention[i],true)
	if _focus>=0:
		var p := places[_focus]
		var side := signf(p.x)
		target = p*Vector3(.85,1.,1.)+Vector3.UP*(1.003 if actors.has(_focus) else .585)
		eye = Vector3(-side*.11,1.452,p.z+1.308)
		_highlight.position = p*Vector3(.55,0.,1.)+Vector3(0,1.33,.528)
	_highlight.light_energy = lerpf(_highlight.light_energy,0.174 if _focus>=0 else 0.,blend)
	if _opening and _progress>.58:
		eye = FROM.lerp(Vector3(0,1.428,DOOR_Z-.302),travel)
		target = Vector3(0,1.31,DOOR_Z-2.)
	_camera.position = _camera.position.lerp(eye,blend)
	_aim = _aim.lerp(target,blend)
	_camera.look_at(_aim)
	_camera.rotation.z = .004*sin(_time*1.72)*(1.-doors)
	if _progress>=STAGE_TIME:
		set_process(false)
		arrived.emit()
