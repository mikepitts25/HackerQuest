extends "res://scripts/iso/district_3d.gd"
## Low Tide. A disused station with a permanent dance floor over the rails.
## The whole performance shares one playback clock. No gameplay timing gates.
const Street := preload("res://scripts/nightline/tide/street.gd")
const Dancers := preload("res://scripts/nightline/tide/dancers.gd")
const Kit := preload("res://scripts/nightline/scenery.gd")
const Print := preload("res://scripts/nightline/print.gd")
const Bell := preload("res://scripts/nightline/bell.gd")
const FloorShow := preload("res://scripts/nightline/tide/performance.gd")
const ROSE := "ff257d"
const CYAN := "38ecff"
const PEARL := "ffdfde"
const VIOLET := "a069ff"
const STEEL := "384362"
const INK := "0e1026"
const CENTER := Vector2(9.3,9.3)
var _shaders: Array[ShaderMaterial] = []
var _fans: Array[ShaderMaterial] = []
var _tiles: ShaderMaterial
var _crowd := Dancers.new()
var _rook: Node3D
var _halo: Node3D
var _keepsake: Node3D
var _stage: Node3D
var _floor: Node3D
var _turntables: Array[Node3D] = []
var _bell: Bell
var _show: FloorShow
var _move := 0


func _build() -> void:
	area_size = CENTER*2.
	ambient_life_enabled = false
	_border(.17)
	var tiles := PlaneMesh.new()
	tiles.size = area_size
	var surface := _screen(self,tiles,preload("res://assets/nightline/tide/dance_floor.gdshader"),Vector3(CENTER.x,.002,CENTER.y))
	_tiles = surface.material_override
	surface.name = "GlassDanceFloor"
	_station()
	_stage = Street.anchor(self,"Backline",Vector2(4.27,4.27))
	_bandstand()
	_floor = Street.anchor(self,"DanceFloor",CENTER)
	_crowd.fill(_floor)
	_floor.set_meta("waypoint","tide_floor")
	_floor.set_meta("tide_entry",{"face":"","tag":"Dance","title":"Dance floor","note":"Choose a record, lead the lights and invite friends."})
	var spot := _interact(_floor,"Dance",Vector3(1.34,.4,1.34),_dance)
	spot.tap_surfaces(_floor,[AABB(Vector3(-.75,0,-.75),Vector3(1.5,.15,1.5))])
	_bar()
	_lounge()
	_exit("Plaza",Vector2(.94,13.21),"plaza","from_low_tide",90)
	_exit("Kite Pier",Vector2(13.21,.94),"kite_pier","from_low_tide")
	_mark("fast_travel",CENTER-Vector2.ONE*.64)
	_mark("from_plaza",Vector2(3.21,13.21))
	_mark("from_kite_pier",Vector2(13.21,3.21))
	GameState.stats_changed.connect(_refresh)
	_refresh()


func _screen(parent: Node3D, mesh: Mesh, shader: Shader, at: Vector3) -> MeshInstance3D:
	var part := MeshInstance3D.new()
	part.mesh = mesh
	part.position = at
	var mat := ShaderMaterial.new()
	mat.shader = shader
	part.material_override = mat
	part.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(part)
	_shaders.append(mat)
	return part


func _station() -> void:
	# Two blind tunnels. Their lining and masonry continue behind the
	# cutaway, so crossing to the boundary never exposes an empty void.
	for end in 2:
		var wall := Street.anchor(self,"Viaduct"+str(end),Vector2.ZERO,0 if not end else PI*.5)
		var k := Kit.new(wall,231+end)
		var dir := 1. if not end else -1.
		k.box(Vector3(dir*9.3,-.24,-3.62),Vector3(26,.42,8.1),INK)
		k.box(Vector3(dir*9.3,3.76,-1.16),Vector3(22,8.27,1.58),"131632")
		for i in 12:
			var x := dir*(.742+i*1.582)
			k.box(Vector3(x,2.4,-.314),Vector3(1.539,4.92,.201),"262447" if i%2 else "222238")
			k.box(Vector3(x+.776*dir,2.67,-.129),Vector3(.158,5.51,.279),STEEL)
			k.box(Vector3(x+.776*dir,3.41,.016),Vector3(.037,2.34,.039),VIOLET,Vector3.ZERO,true)
			if i in [3,4,5,11]:
				k.print_quad(Print.tile(Print.Venues,2 if i%2 else 3,2),Vector3(x,1.52,-.122),Vector2(1.38,1.98),0.,.676)
		for j in 5:
			k.box(Vector3(dir*9.29,3.93+.37*j,-.076),Vector3(20,.208,.23),INK)
			k.box(Vector3(dir*9.29,4.02+.37*j,.04),Vector3(20,.036,.066),ROSE if j%2 else STEEL,Vector3.ZERO,j%2==1)
		for i in 3:
			k.box(Vector3(dir*9.34,.068+i*.097,.081),Vector3(18.9,.068,.142),CYAN if i==1 else STEEL,Vector3.ZERO,i==1)
		k.finish()
	var trim := Kit.new(self)
	trim.box(Vector3(9.3,-.334,9.3),Vector3(54,.576,54),"0a0c1f")
	for side in 2:
		for i in 16:
			var coord := .64+i*1.151
			var p := Vector3(coord,.193,18.42) if side else Vector3(18.42,.193,coord)
			trim.box(p,Vector3(.138,.41,.138),STEEL)
			trim.box(p+Vector3.UP*.206,Vector3(.147,.044,.147),CYAN if i%3 else ROSE,Vector3.ZERO,true)
		var rot := Vector3(0,0 if side else PI*.5,0)
		var base := Vector3(9.3,0,18.43) if side else Vector3(18.43,0,9.3)
		trim.box(base+Vector3.UP*.28,Vector3(18.6,.129,.15),INK,rot)
		trim.box(base+Vector3.UP*.335,Vector3(18.6,.042,.154),ROSE,rot,true)
		for i in 3:
			var dir := Vector3.BACK if side else Vector3.RIGHT
			trim.box(base+dir*(1.6+i*.838)+Vector3.DOWN*.023,Vector3(29,.111,.077),VIOLET if i==0 else STEEL,rot,i==0)
	trim.finish()


func _bandstand() -> void:
	var k := Kit.new(_stage,889)
	_lighting_rig(k)
	var projection := QuadMesh.new()
	projection.size = Vector2(8.43,6.43)
	_screen(_stage,projection,preload("res://assets/nightline/tide/backline.gdshader"),Vector3(0,3.217,-2.272))
	# Ribbed station arch, centre back projection and close-set LED strips.
	for j in 4:
		var radius := 3.28+.245*j
		var deep := -2.202+j*.177
		for i in 30:
			var a := PI*i/30.
			var b := PI*(i+1)/30.
			var p := Vector3(radius*cos(a),2.13+radius*sin(a),deep)
			var q := Vector3(radius*cos(b),2.13+radius*sin(b),deep)
			k.line(p,q,.149 if j%2 else .068,STEEL if j%2 else (ROSE if not j else VIOLET),j%2==0)
		for s in [-1,1]:
			k.box(Vector3(s*radius,1.097,deep),Vector3(.112,2.19,.114),STEEL if j%2 else ROSE,Vector3.ZERO,j%2==0)
	k.box(Vector3(0,.271,-.172),Vector3(9.7,.542,3.27),"191733")
	k.box(Vector3(0,.519,-.167),Vector3(9.74,.097,3.29),"443058")
	k.box(Vector3(0,.423,1.49),Vector3(9.58,.044,.093),CYAN,Vector3.ZERO,true)
	k.box(Vector3(0,.104,1.477),Vector3(9.58,.055,.093),ROSE,Vector3.ZERO,true)
	# The back corners are backstage. Keep the public side in reach.
	Street.solid(_stage,Vector3(10.03,1.34,7.99),Vector3(0,0,-2.62))
	for s in [-1,1]:
		_speakers(k,s)
		k.lamp(Vector3(3.31*s,1.58,2.48),ROSE if s==1 else CYAN,5.86,3.65)
		k.lamp(Vector3(2.87*s,1.62,6.15),CYAN if s==1 else ROSE,3.664,2.17)
		var lens := Vector3(3.86*s,3.513,1.15)
		k.pod(lens,Vector3(.569,.439,.503),INK)
		k.pod(lens+Vector3(.0,-.106,.151),Vector3(.376,.326,.372),CYAN if s==1 else ROSE,Vector3.ZERO,true)
		var quad := QuadMesh.new()
		quad.size = Vector2(5.,1.)
		var beam := _screen(_stage,quad,preload("res://assets/nightline/tide/light_fan.gdshader"),lens)
		_fans.append(beam.material_override)
		beam.custom_aabb = AABB(Vector3(-7,-5,-.05),Vector3(14,6,9))
		beam.material_override.set_shader_parameter("tint",Color(CYAN if s==1 else ROSE))
		beam.material_override.set_shader_parameter("side",-float(s))
	k.lamp(Vector3(0,3.142,1.),"ff679b",4.87,2.44)
	k.box(Vector3(0,1.036,1.238),Vector3(4.678,.916,1.07),INK)
	k.box(Vector3(0,1.438,1.243),Vector3(4.726,.119,1.09),"2b2c51")
	k.box(Vector3(0,1.478,1.79),Vector3(4.684,.057,.058),ROSE,Vector3.ZERO,true)
	k.box(Vector3(0,.811,1.824),Vector3(3.598,.651,.194),INK)
	k.banner("L O W   T I D E",Vector3(0,.819,1.937),.437,PEARL)
	var panel := QuadMesh.new()
	panel.size = Vector2(4.59,.833)
	_screen(_stage,panel,preload("res://assets/nightline/tide/equalizer.gdshader"),Vector3(0,1.023,1.794))
	for i in 8:
		var x := -.489+i*.141
		k.box(Vector3(x,1.516,1.24),Vector3(.052,.031,.684),"9793af")
		k.box(Vector3(x,1.543,1.+k.rng.randf()*.46),Vector3(.093,.047,.093),ROSE if i%2 else CYAN,Vector3.ZERO,true)
	for s in [-1,1]:
		var desk := Vector3(1.36*s,1.528,1.238)
		k.box(desk,Vector3(1.192,.076,.866),INK)
		var record := Street.anchor(_stage,"Vinyl",Vector2(desk.x,desk.z),0.)
		record.position.y = desk.y+.056
		var disk := Kit.new(record)
		disk.pod(Vector3.ZERO,Vector3(.817,.064,.817),"59507f")
		disk.pod(Vector3(.0,.022,.0),Vector3(.739,.064,.739),INK)
		disk.pod(Vector3(.0,.044,.0),Vector3(.298,.03,.298),CYAN if s==1 else ROSE,Vector3.ZERO,true)
		disk.box(Vector3(.0,.044,.265),Vector3(.024,.03,.147),PEARL)
		disk.finish()
		_turntables.append(record)
		k.line(desk+Vector3(.513*s,.125,-.314),desk+Vector3(.245*s,.134,.103),.029,PEARL)
	k.finish()
	var host := Street.anchor(_stage,"Rook",Vector2(0,1.504),0.)
	_rook = Street.resident(host,"rook",Vector3(0,.585,-.923),0.,false)
	_rook.scale = Vector3.ONE*1.471
	var booth := Street.contact(self,host,"rook","Rook’s booth","Low Tide   /   Ask about the knock in Afterimage.",Vector3(4.263,2.12,.926))
	booth.tap_surfaces(host,[AABB(Vector3(-2.39,.13,-.855),Vector3(4.78,1.397,1.274)),AABB(Vector3(-.69,.55,-1.39),Vector3(1.395,2.29,1.14))])
	_bell = Bell.new()
	_bell.install(_stage,Vector3(0,4.197,-.476),1.926)
	_bell.tint("ff359e")
	_bell.set_process(false)
	_bell._threads.scale.y = 1.17
	_halo = Street.anchor(_stage,"LightCrown",Vector2(0,-.476))
	_halo.position.y = 4.197
	var rings := Kit.new(_halo)
	for i in 80:
		var a := i*TAU/80.
		var p := Vector3(cos(a),0,sin(a))
		rings.line(p*2.15,p*2.294,.037 if i%4==0 else .019,CYAN if i%4==0 else ROSE,true)
		if i%10==0: rings.pod(p*2.476,Vector3.ONE*.064,PEARL,Vector3.ZERO,true)
	rings.finish()
	_keepsake = Street.anchor(_stage,"PazRecord",Vector2(1.963,.573))
	_keepsake.position.y = 2.58
	preload("res://scripts/nightline/tide/ray.gd").new().fly(_keepsake,Vector3.ZERO,1.394,-.42)


func _lighting_rig(k: Kit) -> void:
	# The lighting bridge is carried by the old platform piers. Keep the
	# lower rail above the moving bell in both camera projections.
	var rail := Vector3(0,6.724,-.667)
	for s in [-1,1]:
		var foot := rail+Vector3(4.645*s,0,0)
		k.box(foot+Vector3.DOWN*3.04,Vector3(.229,6.58,.306),INK)
		k.box(foot+Vector3(0,-1.827,.163),Vector3(.071,2.947,.064),CYAN,Vector3.ZERO,true)
		k.line(foot+Vector3.DOWN*1.72,foot+Vector3(-1.648*s,.071,0),.14,STEEL)
		for j in 4:
			var can := rail+Vector3((1.296+.91*j)*s,-.31,.0)
			k.line(can,can+Vector3.UP*.43,.089,STEEL)
			k.box(can,Vector3(.436,.37,.398),INK,Vector3(.45,0,0))
			k.pod(can+Vector3(0,-.116,.141),Vector3(.355,.135,.355),STEEL,Vector3(-1.,0,0))
			k.pod(can+Vector3(0,-.164,.196),Vector3(.283,.085,.283),VIOLET if j%2 else (ROSE if s==1 else CYAN),Vector3(-1.,0,0),true)
	for y in [0.,.438]:
		for z in [-.244,.191]:
			k.box(rail+Vector3(0,y,z),Vector3(9.64,.089,.092),STEEL)
	k.box(rail+Vector3(.0,.451,.236),Vector3(9.42,.044,.058),VIOLET,Vector3.ZERO,true)
	for i in 24:
		var p := rail+Vector3(-4.74+i*.395,0,.191)
		k.line(p+Vector3.UP*(.438*(i%2)),p+Vector3(.395,.438*(1-i%2),0),.055,STEEL)
		if i%2: k.box(p+Vector3(.182,0,.057),Vector3(.224,.058,.021),ROSE if i%4==1 else CYAN,Vector3.ZERO,true)


func _speakers(k: Kit, s: int) -> void:
	for j in 2:
		var x := s*(2.988+1.191*j)
		var h := 3.296-j*.603
		k.box(Vector3(x,h*.5+.573,.73),Vector3(1.201,h,1.047),INK)
		k.box(Vector3(x,h+.624,.73),Vector3(1.162,.059,1.006),STEEL)
		k.box(Vector3(x,h+.647,1.188),Vector3(1.137,.044,.123),ROSE if j==0 else VIOLET,Vector3.ZERO,true)
		for i in 12:
			k.box(Vector3(x-.483+.088*i,h+.679,.69),Vector3(.034,.051,.741),INK)
		for tier in 3:
			var at := Vector3(x,.591+h*(tier+.5)/3.,1.271)
			var span := .957-.113*j-.073*tier
			for i in 4:
				var c: String = [STEEL,VIOLET if j else ROSE,INK,"434266"][i]
				var diam: float = span*[1.,.883,.821,.35][i]
				k.pod(at+Vector3.BACK*i*.033,Vector3(diam,diam,.117),c,Vector3.ZERO,i==1)
		for offset in [-1,1]:
			k.box(Vector3(x+offset*.557,h*.5+.58,1.265),Vector3(.042,h,.043),STEEL)


func _bar() -> void:
	var bar := Street.anchor(self,"OrchidBar",Vector2(7.042,15.77),0.)
	var k := Kit.new(bar)
	Street.solid(bar,Vector3(4.803,1.,1.116))
	k.box(Vector3(0,.497,0),Vector3(4.814,.985,1.176),"391936")
	for i in 26:
		k.box(Vector3(-2.294+i*.183,.412,.608),Vector3(.108,.662,.058),"833657" if i%2 else "673154")
	for y in [.167,.856]:
		k.box(Vector3(0,y,.662),Vector3(4.819,.04,.06),ROSE,Vector3.ZERO,true)
	k.box(Vector3(0,.993,.0),Vector3(4.93,.129,1.36),STEEL)
	k.box(Vector3(0,1.065,0),Vector3(4.883,.039,1.324),INK)
	for i in 13:
		var at := Vector3(-2.123+.344*i,1.078,-.157+sin(i*13.419)*.262)
		var height := k.rng.randf_range(.184,.543)
		var tint: String = [ROSE,"ffa741",CYAN,"3d6586","a86ab8"][i%5]
		k.box(at+Vector3.UP*height*.5,Vector3(.134,height,.154),tint)
		k.box(at+Vector3.UP*height,Vector3(.087,height*.42,.087),tint)
		k.box(at+Vector3.UP*height*.44,Vector3(.142,.102,.164),PEARL if i%2 else ROSE,Vector3.ZERO,true)
	k.box(Vector3(0,.539,.682),Vector3(2.681,.527,.071),INK)
	k.banner("ORCHID",Vector3(0,.529,.73),.373,CYAN)
	k.lamp(Vector3(0,2.05,.34),ROSE,4.,1.27)
	k.finish()
	bar.set_meta("meal",["Orchid fizz",8,2])
	var service := _interact(bar,"Orchid fizz  /  $8",Vector3(4.42,1.45,1.3),GameState.buy_meal.bind("Orchid fizz",8,2))
	service.set_meta("approach",Vector3(.467,0,1.081))
	service.tap_surfaces(bar,[AABB(Vector3(-2.43,.02,-.6),Vector3(4.86,1.479,1.31))])
	Street.resident(bar,"regular",Vector3(.426,.14,-1.05),.231)


func _lounge() -> void:
	var k := Kit.new(self,525)
	for i in 3:
		var p := Vector3(12.1+2.147*i,.0,16.76)
		k.box(p+Vector3.UP*.232,Vector3(2.082,.418,1.32),"46224f")
		k.box(p+Vector3(.0,.197,-.65),Vector3(2.066,.071,.047),VIOLET,Vector3.ZERO,true)
		k.box(p+Vector3(.0,.68,.481),Vector3(2.082,.671,.342),"85325c")
		k.box(p+Vector3(.0,.503,-.172),Vector3(2.002,.175,.866),"bd4279")
		_collider(Vector2(p.x,p.z),Vector3(2.08,.88,1.321))
		if i!=1:
			var table := p+Vector3(.0,0,-1.697)
			k.pod(table+Vector3.UP*.503,Vector3(1.044,.096,1.044),CYAN,Vector3.ZERO,true)
			k.box(table+Vector3.UP*.245,Vector3(.246,.463,.238),STEEL)
			k.pod(table+Vector3.UP*.658,Vector3(.174,.245,.173),ROSE)
			_collider(Vector2(table.x,table.z),Vector3(.768,.711,.742))
	for j in 3:
		var p := Vector3(16.931,0,4.78+j*1.31)
		k.box(p+Vector3.UP*.452,Vector3(.91,.853,1.038),INK)
		for i in 4:
			k.box(p+Vector3(-.464,.196+i*.119,0),Vector3(.027,.064,.912),STEEL)
		var trim := ROSE if j==1 else CYAN
		k.box(p+Vector3.UP*.912,Vector3(.958,.082,1.097),STEEL)
		k.box(p+Vector3(-.473,.927,0),Vector3(.055,.058,1.054),trim,Vector3.ZERO,true)
		k.box(p+Vector3(.0,.968,0),Vector3(.91,.044,1.03),INK)
		# Three road cases become the lighting desk. The same spectrum as
		# the DJ's mixer runs on the angled centre monitor.
		for i in 6:
			var fader := p+Vector3(-.217,.996,-.382+i*.152)
			k.box(fader,Vector3(.313,.018,.033),STEEL)
			k.box(fader+Vector3(.11*sin(float(i*7+j)),.037,.0),Vector3(.068,.063,.118),PEARL)
			for pad in 2:
				k.box(fader+Vector3(.284+.146*pad,.017,0),Vector3(.122,.032,.123),trim if (i+j*3+pad)%4 else VIOLET,Vector3.ZERO,true)
		if j==1:
			var screen := QuadMesh.new()
			screen.size = Vector2(.939,.481)
			var monitor := _screen(self,screen,preload("res://assets/nightline/tide/equalizer.gdshader"),p+Vector3(.365,1.272,.0))
			monitor.rotation = Vector3(-.239,-PI*.5,0.)
			k.box(monitor.position+Vector3(.062,0,0),Vector3(1.02,.566,.104),INK,monitor.rotation)
		_collider(Vector2(p.x,p.z),Vector3(.911,1.,1.04))
	k.finish()


func _refresh() -> void:
	_keepsake.visible = GameState.tide.get("ending","")=="private"
	_pose(1.34)
	set_process(not GameState.reduced_motion)


func _dance() -> void:
	if GameState.is_ui_locked() or is_instance_valid(_show): return
	if GameState.trace_active:
		GameState.notify("Lose the patrol first.",GameState.COL_WARN)
		return
	_show = FloorShow.new()
	main.get_node("UILayer").add_child(_show)
	_show.changed.connect(_change_lights)
	_show.stopped.connect(_leave_floor)
	_show.open(main,_floor,_move)


func _change_lights(move: int, a: String, b: String, guests: int) -> void:
	_crowd.stage(true,guests)
	_move = move
	for mat in _shaders:
		var fan := _fans.find(mat)
		if fan>=0:
			mat.set_shader_parameter("tint",Color(a if fan==0 else b))
		else:
			mat.set_shader_parameter("ink_a",Color(a))
			mat.set_shader_parameter("ink_b",Color(b))
	_tiles.set_shader_parameter("solo",1.)
	_bell.tint(a)
	_pose(1.34 if GameState.reduced_motion else Audio.record_beat())


func _leave_floor() -> void:
	_show = null
	_tiles.set_shader_parameter("solo",0.)
	if is_inside_tree() and _floor.is_inside_tree():
		_crowd.stage(false)
		_pose(1.34 if GameState.reduced_motion else Audio.record_beat())
		main.frame_side_stop()


func _process(_delta: float) -> void:
	_pose(Audio.record_beat())


func _pose(beat: float) -> void:
	for mat in _shaders: mat.set_shader_parameter("beat",beat)
	_crowd.pose(beat)
	if _show: _show.pose(beat)
	for record in _turntables: record.rotation.y = beat*.785398
	_halo.rotation.y = beat*.392699
	_halo.rotation.x = .27+.082*cos(beat*.785398)
	_bell.display_at(beat*.37399)
	var sway := sin(beat*PI*.5)
	_rook.get_node("Body").rotation.y = .217*sway
	_rook.get_node("Body/Head").rotation.x = .284+.11*cos(beat*PI*2.)
	for i in 2:
		var arm: Node3D = _rook.get_node("Body/Arm"+("R" if i else "L"))
		arm.rotation.x = -.979+sway*.253 if i else -1.223
		arm.position = Vector3(.321 if i else -.321,.146,0)+arm.basis*Vector3(0,-.15,0)
