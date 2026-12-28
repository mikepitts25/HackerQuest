extends Node3D
## Static dioramas built around a camera-facing slice of the old line. The
## canopy cuts away from behind. Concrete footprints stay in the route grid.
const Print := preload("res://scripts/nightline/print.gd")
const Kit := preload("res://scripts/nightline/scenery.gd")
const Line := preload("res://scripts/nightline/line.gd")
const Ink := "112437"
const Saffron := "ffaf3d"
const White := "ffe9bd"
const Mint := "39ebda"
const Colors := ["ce4430","c1323d","3452a4","236184","5d458b","286077"]

var kit: Kit
var _player: Node3D
var _station: int
var _span: float
var _built: Node3D
var reopened := false


func install(district: Node3D, i: int) -> void:
	_station = i
	reopened = GameState.line_projects.has(Line.ORDER[i])
	var at: Vector2 = Line.CHAPTERS[i].at
	var offset := [Vector2(.86,-4.55), Vector2(.42,-4.68), Vector2(.33,-4.9),
		Vector2(1.42,-4.1), Vector2(1.72,-3.96), Vector2(-1.6,-4.38)][i] as Vector2
	name = "Platform"
	district.add_child(self)
	rotation.y = PI / 4
	position = Vector3(at.x,0,at.y) + basis * Vector3(offset.x, 0, offset.y)
	_player = district.main.player
	_built = Node3D.new()
	add_child(_built)
	kit = Kit.new(_built,i+413)
	_span = 5.85 if i in [0,1] else (3.4 if i != 5 else 3.9)
	if reopened:
		if i in [0,5]: _carriage()
		var reborn := preload("res://scripts/nightline/reopened.gd").new()
		_built.add_child(reborn)
		reborn.install(kit,i)
		if i == 4 and district.main.has_method("open_arcade"):
			var machines := Node3D.new()
			machines.name = "Cabinets"
			machines.position = Vector3(0,0,1.96)
			add_child(machines)
			district._interact(machines,"Play One Credit",Vector3(5.96,2.18,1.13),district.main.open_arcade)
	else:
		match i:
			0: _carriage()
			1: _night_stall()
			2: _pump_house()
			3: _office()
			4: _exchange()
			5: _carriage(true)
	_forecourt()
	kit.finish()
	if i != 5:
		var body := StaticBody3D.new()
		var hit := CollisionShape3D.new()
		var size := BoxShape3D.new()
		var extension := .49 if reopened else 0.
		size.size = Vector3(_span*2, 2.4, 2.24+extension)
		hit.position.z = extension*.5
		hit.shape = size
		hit.position.y = 1.2
		body.add_child(hit)
		add_child(body)
	elif not reopened:
		# The flooded car sits in the impassable basin, behind the path.
		_built.rotation.z = .11
		_built.position.y = -.73


func _physics_process(_dt: float) -> void:
	if not is_instance_valid(_player):
		return
	var p := to_local(_player.global_position)
	_built.visible = not (p.z < -.72 and p.z > -7.3 and absf(p.x) < _span+.43)


func _carriage(wreck := false) -> void:
	var l := _span
	var red := "ad3029" if not wreck else "204755"
	var cream := "dacea5" if not wreck else "4c7b86"
	kit.box(Vector3(0,.27,0), Vector3(2*l-.4,.44,1.67), Ink)
	kit.box(Vector3(0,.76,0), Vector3(2*l,.72,2.0), red)
	kit.box(Vector3(0,1.87,0), Vector3(2*l,1.52,2.0), cream)
	kit.box(Vector3(0,2.73,0), Vector3(2*l+.06,.22,2.07), "182b40")
	kit.box(Vector3(0,2.9,0), Vector3(2*l-.1,.28,1.91), "25465b")
	for j in range(3 if _station==5 else 5):
		var x := j * 2.2 - (2.2 if _station==5 else 4.4)
		kit.box(Vector3(x,3.102,0),Vector3(1,.16,1.1),"456073")
		for fin in 5:
			kit.box(Vector3(x-.36+fin*.185,3.19,0),Vector3(.048,.047,1.02),Ink)
	for y in [.48,.93,1.05,2.56]:
		kit.box(Vector3(0,y,1.018),Vector3(2*l,.046,.048),cream if y < 1.1 else red)
	var n := 6 if _station==5 else 9
	var width := (2*l-.26)/n
	for i in n:
		var x := -l + .13 + (i+.5)*width
		if i in [2,n-2]:
			kit.box(Vector3(x,1.56,1.024),Vector3(width*.989,2.26,.07),Ink)
			for s in [-1,1]:
				kit.box(Vector3(x+s*width*.24,1.52,1.066),Vector3(width*.46,2.125,.03),red)
				kit.box(Vector3(x+s*width*.24,1.86,1.091),Vector3(width*.33,1.02,.03),Ink)
				kit.box(Vector3(x+s*width*.24,1.86,1.11),Vector3(width*.274,.942,.025),Mint if wreck else "faae50",Vector3.ZERO,true)
				kit.box(Vector3(x+s*width*.068,1.063,1.128),Vector3(.046,.27,.036),White)
			kit.box(Vector3(x,.33,1.14),Vector3(width,.085,.38),"94afae")
			continue
		kit.box(Vector3(x,1.894,1.029),Vector3(width*.932,1.147,.074),Ink)
		kit.poster(5 if wreck else (1 if i%2 else 4), Vector3(x,1.89,1.068),Vector2(width*.85,1.05),0,1.14)
		kit.box(Vector3(x,2.251,1.083),Vector3(width*.935,.047,.05),Ink)
		kit.box(Vector3(x,2.335,1.081),Vector3(width*.819,.061,.03),Mint if wreck else "ffcb7a",Vector3.ZERO,true)
		kit.box(Vector3(x-.12,1.898,1.083),Vector3(.035,1.09,.018),Ink)
		for s in [-1,1]:
			kit.box(Vector3(x+s*.36,.26,.84),Vector3(.29,.434,.19),Ink)
			kit.pod(Vector3(x+s*.36,.286,.934),Vector3(.268,.257,.136),"46576b")
		if not wreck:
			kit.banner("09",Vector3(x,.737,1.048),.234,White)
	if wreck:
		for i in 16:
			var x := kit.rng.randf_range(-l,l)
			kit.line(Vector3(x,.65,1.11),Vector3(x+.2,kit.rng.randf_range(.8,2.8),1.24),.03,Mint,true)
		kit.lamp(Vector3(0,2,2.3),Mint,4.0,2.3)
		return
	kit.garland(Vector3(.2-l,3.95,1.21),Vector3(l-.2,3.65,1.21),.68,16,"ffc457")
	for s in [-1,1]:
		kit.box(Vector3(s*(l-.2),1.96,1.21),Vector3(.106,4.17,.102),Ink)
		kit.lamp(Vector3(s*2.85,1.94,1.76),"ff9045",4.87,3.25)
	kit.box(Vector3(0,2.76,1.185),Vector3(3.43,.636,.212), Ink)
	kit.banner("09    /    NIGHT LINE",Vector3(0,2.765,1.304),.427,Saffron)


func _night_stall() -> void:
	kit.box(Vector3(0,1.18,-.56),Vector3(11.6,2.36,1.16),"5e2837")
	kit.box(Vector3(0,.554,.755),Vector3(11.5,1.074,.695),"932e2b")
	kit.box(Vector3(0,1.091,.75),Vector3(11.7,.12,.87),"b16444")
	kit.box(Vector3(0,2.61,0),Vector3(11.75,.28,2.43),Ink)
	for j in 17:
		var x := -5.44+.68*j
		kit.box(Vector3(x,2.411,.938),Vector3(.672,.116,1.23),"cc4731" if j%2 else "ffc864",Vector3(.41,0,0))
		kit.box(Vector3(x,.54,1.106),Vector3(.052,1.05,.061),"bf623e")
		if j%4 == 2:
			kit.box(Vector3(x,1.199,.483),Vector3(.09,2.416,.09),"773638")
			kit.poster(1,Vector3(x,1.761,.086),Vector2(2.46,1.116))
		if j%2:
			self._lantern(Vector3(x,1.942,1.48),"ff6434")
		for k in 3:
			kit.pod(Vector3(x+kit.rng.randf_range(-.24,.24),1.23+k*.07,.86),Vector3(.307,.166,.28),"ffd989")
	kit.lamp(Vector3(-3.17,1.645,1.979),"ff683c",5,3.51)
	kit.lamp(Vector3(3.05,1.632,1.954),"ff8632",5,3.51)
	kit.banner("JUN’S     /     NIGHT MARKET",Vector3(0,2.718,1.29),.372)


func _lantern(p: Vector3, color: String) -> void:
	kit.pod(p,Vector3(.397,.598,.397),color,Vector3.ZERO,true)
	for j in [-1,1]:
		kit.box(p+Vector3.UP*(.284*j),Vector3(.223,.055,.219),Ink)
	kit.line(p+Vector3(0,.311,0),p+Vector3(0,.592,0),.026,Ink)


func _pump_house() -> void:
	kit.box(Vector3(0,1.4,-.23),Vector3(6.76,2.8,1.52),"33475a")
	for i in 16:
		kit.box(Vector3(0,.23+.141*i,.583),Vector3(4.5,.117,.095),"586a80")
	for sign in [-1,1]:
		kit.box(Vector3(sign*2.76,1.5,.73),Vector3(.65,3.01,.71),"4a5d74")
		for j in 6:
			kit.box(Vector3(sign*2.756,.284+.321*j,1.108),Vector3(.628,.13,.048),Saffron,Vector3(0,0,.39))
		kit.box(Vector3(sign*2.251,1.36,.71),Vector3(.084,2.615,.101),"818ffe",Vector3.ZERO,true)
	kit.box(Vector3(0,2.691,.828),Vector3(6.916,.533,.523),Ink)
	kit.banner("BAY    /    PUMP    03",Vector3(0,2.715,1.132),.365,"b0daff")
	kit.poster(2,Vector3(0,1.33,.68),Vector2(2.19,1.181))
	kit.lamp(Vector3(0,1.79,1.9),"788bff",5.5,3.5)


func _office() -> void:
	kit.box(Vector3(0,1.59,0),Vector3(6.8,3.18,1.72),"183a50")
	kit.poster(3,Vector3(0,1.69,.872),Vector2(5.95,2.45))
	for j in 7:
		kit.box(Vector3(j-3,1.56,.949),Vector3(.098,3.05,.167),"678699")
	for j in 3:
		kit.box(Vector3(0,.35+1.33*j,1.05),Vector3(6.52,.053,.13),"5feaff",Vector3.ZERO,true)
	kit.box(Vector3(0,.58,1.104),Vector3(4.44,.968,.122),"204559")
	kit.banner("AXIOM   /   REGISTRY",Vector3(0,.594,1.179),.426)
	kit.lamp(Vector3(0,2,1.9),"4adefa",5.7,3.3)


func _exchange() -> void:
	kit.box(Vector3(0,1.442,0),Vector3(6.7,2.85,1.85),"281d3a")
	for k in 3:
		var row:Array[Vector3] = []
		for j in 5:
			var p := Vector3((j-2)*1.291,.461+k*.892,.946)
			kit.box(p,Vector3(1.25,.856,.24),"56536a")
			row.append(p+Vector3(0,0,.132))
			kit.box(p+Vector3(.546,-.378,.131),Vector3(.04,.04,.027),Mint,Vector3.ZERO,true)
		var source := Print.face("riot") if k==1 else Print.scene(4 if k==0 else 1)
		kit.screen_row(source,row,Vector2(1.073,.698),1.11)
	kit.garland(Vector3(-3.432,3.184,1.393),Vector3(3.412,3.104,1.393),.291,11,"ff6999")
	kit.lamp(Vector3(0,1.35,1.9),"ef4aa5",4.7,3.0)


func _forecourt() -> void:
	if _station == 5:
		return
	var l := _span
	for side in [-1,1]:
		kit.plant(Vector3(side*(l-.76),.05,1.48),(.82 if reopened else 1.59),_station == 2)
		kit.plant(Vector3(side*(l-1.42),.051,1.455),.81)
		var x: float = side*(l-.22)
		kit.box(Vector3(x,.757,1.39),Vector3(.16,1.52,.16),Ink)
		kit.box(Vector3(x,1.232,1.39),Vector3(.17,.335,.17),Saffron,Vector3.ZERO,true)
	kit.box(Vector3(0,.038,1.305),Vector3(l*2.0,.03,1.52),"415166")
	kit.box(Vector3(0,.051,2.116),Vector3(l*2.0,.017,.081),Saffron)
	for j in int(l*4.76):
		kit.box(Vector3(j*.42-l+.21,.053,2.396),Vector3(.278,.019,.212),"e2ab63")
	kit.box(Vector3(0,.05,2.695),Vector3(l*2,.026,.057),White)
	for j in 88:
		var x := kit.rng.randf_range(-l,l)
		var z := kit.rng.randf_range(2.88,7.3)
		kit.box(Vector3(x,.036,z),Vector3(kit.rng.randf_range(.066,.317),.009,.025),"617276",Vector3(0,kit.rng.randf_range(-.32,.32),0))
