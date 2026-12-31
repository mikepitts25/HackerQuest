extends TextureRect
## A small stage with its own camera. The sleeping street gives up its
## GPU draw while the modal is open. No world actors or lights are moved.
const Print := preload("res://scripts/nightline/print.gd")
const Book := preload("res://scripts/nightline/shore/addresses.gd")
const Mail := preload("res://scripts/nightline/shore/mail.gd")
const Street := preload("res://scripts/nightline/shore/street.gd")
const Show := preload("res://scripts/nightline/shore/show.gd")
const Kit := Show.Kit
const DAWN := ["ec6f35","f63849","049daf","9b59d3","db2b86","fb6a2b","fa5745","179487"]
const HALF := ["1f195a","3f0b52","08194f","20205b","260d60","1f1541","222067","061a3a"]
const CUES := ["turnstile","shutter","pump","dispense","breaker","carriage","collar","bloom"]
const BEHIND := ["city","sticker_bomb","conduit","corp","darknet","drowned","third_rail","live_wire"]
const FEATURE := ["Night express","Lantern rain","Bubble tide","Paper storm","Double exposure","High tide","First flight","In bloom"]
const START := [2.91,1.08,4.35,1.06,2.77,2.34,2.64,1.044]
var model: Show
var up := false
var spin := 0.
var _view := SubViewport.new()
var _camera := Camera3D.new()
var _island := Node3D.new()
var _floor := ShaderMaterial.new()
var _sky := ShaderMaterial.new()
var _number: int
var _zone: String
var _small: bool
var _still: bool
var _score: Label
var _records: Array[Button]
var _mixes: Array
var _effect: Button
var _lift := .0
var _now := .0
var _showtime := .0
var _pointer := false
var _stage: Node3D
var _train: Node3D
var _magic: MultiMesh
var _rays: Array[Node3D] = []
var _cloud: Node3D


func mount(wrapper: Control, zone: String, cut: String) -> void:
	name = "Showcase"
	_zone = zone
	_number = Book.CASES.find(zone)
	_mixes = [cut,BEHIND[_number]]
	_still = GameState.reduced_motion
	_small = (OS.has_feature("ios") and OS.has_feature("x86_64")) or "Software Renderer" in RenderingServer.get_video_adapter_name()
	expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	stretch_mode = TextureRect.STRETCH_SCALE
	mouse_filter = Control.MOUSE_FILTER_STOP
	mouse_default_cursor_shape = Control.CURSOR_DRAG
	custom_minimum_size.y = 403.
	size_flags_vertical = Control.SIZE_EXPAND_FILL
	wrapper.add_child(self)
	_view.own_world_3d = true
	_view.gui_disable_input = true
	_view.render_target_update_mode = SubViewport.UPDATE_ONCE if _still else SubViewport.UPDATE_ALWAYS
	if not _small: _view.msaa_3d = Viewport.MSAA_2X
	add_child(_view)
	_view.add_child(_island)
	_view.add_child(_camera)
	_camera.projection = Camera3D.PROJECTION_ORTHOGONAL
	_camera.keep_aspect = Camera3D.KEEP_WIDTH
	_camera.near = .1
	_camera.far = 36.
	_camera.position = Vector3(0,4.13,11.3)
	_camera.look_at(Vector3(0,2.21,0))
	_light()
	_dressing()
	_effects()
	_stage = Show.joint(_island,"Exhibit")
	if zone=="home": _stage.scale = Vector3.ONE*1.713
	model = Street.PLACES[zone].new()
	model.mount(_stage,Mail.ending(GameState.shore,zone))
	texture = _view.get_texture()
	resized.connect(_resize)
	_resize()
	_console(wrapper)
	pose(START[_number] if _still else Audio.record_beat())
	set_process(not _still)


func _light() -> void:
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color(HALF[_number])
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color("98b2ee")
	env.ambient_light_energy = .561
	if not _small and RenderingServer.get_current_rendering_method()!="gl_compatibility":
		env.glow_enabled = true
		env.glow_intensity = .55
		env.glow_bloom = .091
		env.glow_hdr_threshold = .87
	_camera.environment = env
	for i in 2:
		var light := DirectionalLight3D.new()
		light.rotation_degrees = Vector3(-42,-32,0) if not i else Vector3(-16,143,0)
		light.light_color = Color("ffedce") if not i else Book.ink(_zone)
		light.light_energy = 1.241 if not i else 2.118
		_island.add_child(light)


func _dressing() -> void:
	var ground := MeshInstance3D.new()
	var slab := PlaneMesh.new()
	slab.size = Vector2(20,31)
	_floor.shader = preload("res://assets/nightline/shore/tidal_stage.gdshader")
	_floor.set_shader_parameter("water",_zone=="drowned_quarter")
	slab.material = _floor
	ground.mesh = slab
	ground.position = Vector3(0,-.058,4.26)
	_island.add_child(ground)
	var far := MeshInstance3D.new()
	var scrim := QuadMesh.new()
	scrim.size = Vector2(20.,13.)
	_sky.shader = preload("res://assets/nightline/shore/afterdark.gdshader")
	_sky.set_shader_parameter("high",Color(HALF[_number]))
	_sky.set_shader_parameter("low",Color(DAWN[_number]))
	for layer: ShaderMaterial in [_sky,_floor]:
		layer.set_shader_parameter("ink",Book.ink(_zone))
		layer.set_shader_parameter("seed",.71+_number)
	scrim.material = _sky
	far.mesh = scrim
	far.position = Vector3(0,6.45,-8.858)
	_island.add_child(far)
	var city := Kit.new(_island,813+_number)
	preload("res://scripts/nightline/shore/wings.gd").dress(city,_zone)
	if _zone in ["plaza","market","corp_row","home"]:
		_rail(city)
	if _zone!="drowned_quarter":
		for sign_x in [-1,1]:
			for j in 10:
				var p := Vector3(sign_x*(3.351+.103*j),0.,-2.84+.611*j)
				city.box(p,Vector3(.141,.239,.131),Show.INK)
				city.box(p+Vector3.UP*.152,Vector3(.123,.067,.124),Book.INK[_number],Vector3.ZERO,true)
	city.finish()


func _rail(city: Kit) -> void:
	var rail := Vector3(0,1.626,-5.414)
	for i in 15:
		var x := (i-7)*.903
		var h := city.rng.randf_range(.43,1.93)
		city.box(Vector3(x,h*.468,-7.3),Vector3(.854,h,.749),Show.INK)
		for j in 4:
			city.box(Vector3(x,.23+h*j*.189,-6.899),Vector3(.595,.042,.029),Show.MINT if i%2 else Show.GOLD,Vector3.ZERO,true)
		if i%2==0:
			city.box(Vector3(x,.711,-5.43),Vector3(.173,1.794,.194),Show.INK)
			city.line(Vector3(x,.818,-5.441),Vector3(x+.733,1.62,-5.441),.099,Show.INK)
	city.box(rail,Vector3(16.,.128,.391),Show.INK)
	city.box(rail+Vector3(0,-.076,.221),Vector3(16.,.023,.053),Book.INK[_number],Vector3.ZERO,true)
	_train = Show.joint(_island,"TrainNine",rail)
	var train := Kit.new(_train)
	for i in 3:
		var p := Vector3(i*1.493,.253,0.)
		train.box(p,Vector3(1.452,.319,.416),"7b293d")
		train.box(p+Vector3(0,.177,0),Vector3(1.456,.061,.428),Show.INK)
		for j in 8:
			train.box(p+Vector3(-.571+.161*j,.04,.214),Vector3(.111,.136,.024),Show.MILK,Vector3.ZERO,true)
	train.finish()


func _effects() -> void:
	_cloud = Show.joint(_island,"Encore")
	var sparks := Kit.new(_cloud)
	for i in 72:
		var shade: String = [Book.INK[_number],Show.MILK,Show.GOLD,Show.MINT][i%4]
		sparks.box(Vector3.ZERO,Vector3.ONE,shade,Vector3.ZERO,true,_number in [2,5,7])
	sparks.finish()
	_magic = _cloud.get_child(0).multimesh
	_magic.custom_aabb = AABB(Vector3(-5.,-.2,-4.),Vector3(10.,8.,8.))
	_cloud.hide()
	for i in 2:
		var column := Show.joint(_island,"Fan",Vector3((i*2-1)*3.041,.214,-1.093))
		var fan := Kit.new(column)
		for j in 5:
			var v := Vector3((i*2-1)*(-.51+.187*j),1.,0.)
			fan.line(Vector3.ZERO,v*6.4,.022,Book.INK[_number] if j%2 else Show.MILK,true)
		fan.finish()
		_rays.append(column)
		column.hide()


func _console(wrapper: Control) -> void:
	var turn := Print.row(wrapper)
	for i in 3:
		var b := Print.button(turn,["Turn left","Front","Turn right"][i],_rotate.bind(i-1))
		b.name = "Turn%d"%i
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	Navigation.horizontal(turn)
	_effect = Print.button(wrapper,FEATURE[_number],_encore,true,92)
	_effect.name = "Encore"
	_score = Print.label(wrapper,"",24,UITheme.MINT,UITheme.HEAD,true)
	_score.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	var row := Print.row(wrapper)
	for i in 2:
		var track: String = _mixes[i]
		var b := Print.button(row,track.capitalize(),_play.bind(track),false,86)
		b.name = "Track%d"%i
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		_records.append(b)
	Navigation.horizontal(row)
	Audio.track_changed.connect(_refresh)
	_refresh(Audio.current_track(),false)


func _refresh(track: String, _requested: bool) -> void:
	for i in 2: Print.select(_records[i],_mixes[i]==track,Book.ink(_zone))
	var words := "MUSIC MUTED" if GameState.music_vol<=.01 else "NOW PLAYING"
	_score.text = "%s     /     %s     ·     %d BPM"%[words,track.capitalize().to_upper(),Audio.SCORES.get(track,0.)]


func _play(track: String) -> void:
	if not is_visible_in_tree() or track==Audio.current_track(): return
	Audio.music(track,true)
	if _zone=="home":
		var city := get_tree().current_scene
		var cabinet := city.find_child("Jukebox",true,false) if city else null
		if cabinet and cabinet.has_method("display"): cabinet.display(track)


func _resize() -> void:
	if size.x<=0 or size.y<=0: return
	var width := 332 if _small else mini(1050,maxi(720,roundi(size.x*1.418)))
	width = mini(width,maxi(1,roundi(1536.*size.aspect())))
	_view.size = Vector2i(width,mini(1536,maxi(1,roundi(width/size.aspect()))))
	_camera.size = maxf(7.43,6.78*size.aspect())
	if _still: _view.render_target_update_mode = SubViewport.UPDATE_ONCE


func _rotate(direction: int) -> void:
	_turn(0. if not direction else spin+direction*.362)


func _turn(angle: float) -> void:
	spin = clampf(angle,-.99,.99)
	_stage.rotation.y = spin
	if _still: _view.render_target_update_mode = SubViewport.UPDATE_ONCE


func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.button_index==MOUSE_BUTTON_LEFT:
		_pointer = event.pressed
		accept_event()
	elif _pointer and event is InputEventMouseMotion:
		_turn(spin+event.relative.x*.0062)
		accept_event()


func _encore() -> void:
	up = not up
	_effect.text = "End "+str(FEATURE[_number]).to_lower() if up else FEATURE[_number]
	if up: Audio.sfx(CUES[_number],.0)
	if _still:
		_lift = 1. if up else 0.
		pose(START[_number]+(4.5 if up else .0))
		_view.render_target_update_mode = SubViewport.UPDATE_ONCE


func _process(delta: float) -> void:
	_lift = move_toward(_lift,1. if up else .0,delta*1.95)
	# The express runs a second lap while the player holds the line open.
	# Keep the extra laps separate from the audio playhead.
	var now := Audio.record_beat()
	var step := maxf(.0,now-_now) if _now>0. else .0
	_now = now
	if _zone=="plaza": _showtime += minf(.25,step)*_lift*2.33
	pose(now)


func pose(beat: float) -> void:
	if _train: _train.position.x = 6.4-fposmod(.821*beat+5.881,21.)
	_sky.set_shader_parameter("beat",beat)
	_floor.set_shader_parameter("beat",beat)
	_sky.set_shader_parameter("lifted",_lift)
	_floor.set_shader_parameter("lifted",_lift)
	model.play(beat+_showtime,_lift)
	_cloud.visible = _lift>.01
	for i in 2:
		_rays[i].visible = _cloud.visible and _zone in ["darknet","plaza","corp_row"]
		_rays[i].scale.y = maxf(.01,_lift)
		_rays[i].rotation.z = (-1. if not i else 1.)*(.126+.23*cos(beat*.68))
	if not _cloud.visible: return
	for i in _magic.instance_count:
		var a := i*2.387+beat*.263
		var t := fposmod(.041*beat+i*.371,1.)
		var h := 6.297*t
		var x := sin(a)*(2.376+.999*sin(3.4*i))
		var z := cos(a)*2.591-.243
		var g := (.085+.046*cos(i))*sin(t*PI)*_lift
		var v := Vector3(1.,.51,.051)
		match _number:
			0:
				x = cos(a)*3.21
				h = .526+t*4.672
				v = Vector3(1.634,.782,.067)
			1:
				h = 6.5-h
				v = Vector3(1.,1.462,.63)
			2,5:
				v = Vector3.ONE*(1.873 if _number==2 else 1.02)
			3:
				h = 6.551-h
				v = Vector3(1.34,.864,.043)
			4:
				x = roundf(x*5.)*.2
				v = Vector3(1.6,.716,.801)
			6:
				x = 2.954*sin(t*PI)*sin(a)
				v = Vector3(1.27,.44,.33)
			7:
				h = 1.55+t*4.42
				v = Vector3(.772,1.435,.573)
		var rot := Basis.from_euler(Vector3(cos(a),sin(a),.713*a))
		_magic.set_instance_transform(i,Transform3D(rot*Basis.from_scale(v*g),Vector3(x,h,z)))
