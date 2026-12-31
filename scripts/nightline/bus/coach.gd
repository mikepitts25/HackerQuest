extends Node3D
## A short-wheelbase electric tram with ferry windows. The slab remains a
## permanent dock. Passengers leave via two working doors on the public side.
const Kit := preload("res://scripts/nightline/scenery.gd")
const M := preload("res://scripts/nightline/models.gd")
const Sight := preload("res://scripts/nightline/sightlines.gd")
const Veil := preload("res://assets/nightline/bus/window.gdshader")
const Seats := preload("res://scripts/nightline/bus/seats.gd")
const Livery := preload("res://scripts/nightline/bus/livery.gd")
const DARK := "171728"
const TYRE := "20324a"
const CREAM := "ffe0a3"
const GOLD := "ffb42b"
const RED := "b12b35"
const BLUE := "115f73"
const MINT := "54f9e3"
const ROSE := "ff4373"
const FRONT := .731
const BASE := Vector3(0,0,-1.343)

var lift := false
var cab: Node3D
var shutters: Array[Node3D] = []
var enamel: ShaderMaterial
var _heat: Node3D
var _pennant: Label3D
var _sign: Label3D
var _notches: Node3D
var _accent := ""
var _stamp := -1


func build(platform: Node3D, zone: String, accent: String, number: int) -> void:
	name = "Coach"
	platform.add_child(self)
	_accent = accent
	enamel = ShaderMaterial.new()
	enamel.shader = Veil
	enamel.set_shader_parameter("ink",Color(accent).lerp(Color(MINT),.61))
	if zone in ["low_tide","darknet","underpass"] or GameState.daybreak: enamel.set_shader_parameter("rain",.0)
	position = BASE
	lift = zone in ["low_tide","darknet"]
	# Only cut away the body behind its threshold. An operator inside
	# the open doors should disappear into the bus, not erase the bus.
	Sight.mark_box(self,Vector3(2.754 if lift else 4.99,3.151,.927))
	if not lift: _dock(number)
	cab = Node3D.new()
	cab.name = "Cab"
	add_child(cab)
	if lift:
		_lift(number)
	else:
		_shell()
		_faces(number)
	for s in [-1,1]: _door(s)
	if not lift: _illuminate()
	seats(GameState.bus)


func _glass(root: Node3D, at: Vector3, size: Vector2) -> void:
	var panel := MeshInstance3D.new()
	var quad := QuadMesh.new()
	quad.size = size
	panel.mesh = quad
	panel.material_override = enamel
	panel.position = at
	root.add_child(panel)


func _dock(number: int) -> void:
	var k := Kit.new(self)
	k.box(Vector3(.0,.04,0),Vector3(4.95,.094,1.71),TYRE)
	for i in 22:
		k.box(Vector3(i*.214-2.248,.092,.0),Vector3(.191,.024,1.705),"2b4157")
	for s in [-1,1]:
		k.box(Vector3(0,.097,.807*s),Vector3(4.93,.031,.062),MINT,Vector3.ZERO,true)
		k.box(Vector3(2.42*s,.179,0),Vector3(.136,.274,1.86),BLUE)
		k.box(Vector3(2.42*s,.331,0),Vector3(.148,.042,1.84),GOLD)
		k.box(Vector3(2.42*s,.246,.928),Vector3(.093,.131,.036),_accent,Vector3.ZERO,true)
	k.box(Vector3(.0,.086,.836),Vector3(1.47,.137,.29),TYRE)
	for i in 7: k.box(Vector3(-.57+i*.19,.156,.895),Vector3(.082,.016,.155),GOLD,Vector3(0,-.31,0),true)
	# A separate kerb and sign stay behind after the bus leaves.
	k.box(Vector3(-2.324,1.041,.682),Vector3(.097,1.902,.108),DARK)
	k.box(Vector3(-2.324,.663,.744),Vector3(.086,.755,.021),GOLD,Vector3.ZERO,true)
	var crown := Vector3(-2.324,1.991,.777)
	k.pod(crown,Vector3(.611,.611,.131),CREAM)
	k.pod(crown+Vector3.BACK*.029,Vector3(.551,.551,.154),RED)
	k.pod(crown+Vector3.BACK*.067,Vector3(.439,.439,.132),DARK)
	k.banner("%02d"%(number+1),crown+Vector3.BACK*.15,.224,CREAM)
	k.box(Vector3(-2.322,1.363,.793),Vector3(.423,.625,.102),BLUE)
	for i in 4:
		k.box(Vector3(-2.32,1.182+i*.113,.849),Vector3(.345 if i!=1 else .27,.039,.018),CREAM)
	k.finish()
	Kit.contact(self,6.41,2.86)


func _shell() -> void:
	# Round corners on the main silhouette, rigid trim batched by finish.
	M.block(cab,Vector3(0,.79,0),Vector3(4.53,.842,1.472),GOLD,.193)
	M.block(cab,Vector3(0,.496,0),Vector3(4.379,.306,1.438),RED,.132)
	M.block(cab,Vector3(0,1.568,-.024),Vector3(4.36,1.138,1.392),CREAM,.186)
	M.block(cab,Vector3(0,2.078,-.027),Vector3(4.534,.235,1.573),RED,.096)
	M.block(cab,Vector3(.0,2.16,-.022),Vector3(4.18,.181,1.461),GOLD,.078)
	var k := Kit.new(cab)
	k.box(Vector3(0,.38,0),Vector3(4.17,.24,1.207),DARK)
	for s in [-1,1]:
		# Turbine nacelles and exposed ceramic bands read as a hover vehicle.
		var mount := Vector3(1.49*s,.354,.0)
		k.pod(mount,Vector3(1.128,.48,1.391),TYRE)
		for j in 3:
			k.box(mount+Vector3(0,.113*j-.069,.625),Vector3(.74,.051,.172),MINT if j==0 else DARK,Vector3.ZERO,j==0)
		k.box(Vector3(2.121*s,1.485,.0),Vector3(.116,.944,1.161),TYRE)
		k.box(Vector3(2.186*s,1.486,.0),Vector3(.03,.78,.966),BLUE)
		k.box(Vector3(2.237*s,.627,.0),Vector3(.172,.227,1.231),CREAM)
		k.box(Vector3(2.255*s,.593,.0),Vector3(.193,.114,1.151),TYRE)
		for i in range(-1,2):
			k.pod(Vector3(2.276*s,.848,i*.392),Vector3(.082,.189,.251),ROSE if s<0 else CREAM,Vector3.ZERO,true)
		var vent := Vector3(1.294*s,2.257,-.162)
		k.box(vent,Vector3(.82,.151,.702),RED)
		k.box(vent+Vector3.UP*.08,Vector3(.724,.076,.606),TYRE)
		for j in 6:
			k.box(vent+Vector3(-.289+j*.115,.117,0),Vector3(.047,.031,.603),BLUE)
	k.box(Vector3(0,2.296,.041),Vector3(1.689,.164,1.193),TYRE)
	k.box(Vector3(0,2.432,.47),Vector3(2.218,.529,.422),DARK)
	k.box(Vector3(0,2.711,.466),Vector3(2.337,.068,.536),GOLD)
	k.box(Vector3(0,2.712,.738),Vector3(2.341,.021,.04),CREAM,Vector3.ZERO,true)
	_sign = k.banner("NIGHT BUS",Vector3(0,2.451,.695),.341,CREAM)
	k.finish(true)


func _faces(number: int) -> void:
	var k := Kit.new(cab)
	for s in [-1,1]:
		var sill := Vector3(1.304*s,1.55,FRONT)
		k.box(sill,Vector3(1.574,1.048,.081),TYRE)
		for j in 2:
			var pane := sill+Vector3((j-.5)*.732,0,.052)
			_glass(cab,pane,Vector2(.684,.841))
			k.box(pane+Vector3(0,.32,.017),Vector3(.677,.027,.02),CREAM)
			k.box(pane+Vector3(0,.372,.012),Vector3(.677,.031,.023),GOLD,Vector3.ZERO,true)
		k.box(sill+Vector3(0,-.483,.052),Vector3(1.583,.057,.061),_accent,Vector3.ZERO,true)
		k.box(sill+Vector3(0,.49,.063),Vector3(1.602,.054,.051),CREAM)
		k.box(Vector3(s*1.308,.703,.755),Vector3(1.593,.126,.041),RED)
		k.box(Vector3(s*1.308,.651,.781),Vector3(1.593,.028,.041),CREAM)
		k.box(Vector3(s*.597,1.151,.815),Vector3(.042,1.529,.041),GOLD)
		k.pod(Vector3(2.044*s,.833,.728),Vector3(.19,.168,.141),DARK)
		k.pod(Vector3(2.044*s,.839,.782),Vector3(.129,.113,.108),ROSE if s<0 else CREAM,Vector3.ZERO,true)
		for i in 5: k.box(Vector3(s*(.755+i*.269),.898,.757),Vector3(.177,.083,.045),DARK)
		k.box(Vector3(2.21*s,1.793,.518),Vector3(.073,.092,.592),TYRE)
		k.box(Vector3(2.21*s,1.716,.833),Vector3(.158,.24,.082),RED)
		k.pod(Vector3(2.044*s,2.214,.35),Vector3(.146,.159,.246),MINT,Vector3.ZERO,true)
	k.box(Vector3(.0,1.19,.785),Vector3(1.178,1.738,.073),DARK)
	for i in 3:
		k.box(Vector3(.0,.316+i*.13,.797-i*.015),Vector3(1.113,.113,.236),TYRE)
		k.box(Vector3(.0,.368+i*.13,.919-i*.015),Vector3(1.077,.026,.022),CREAM,Vector3.ZERO,true)
	_glass(cab,Vector3(0,1.57,.832),Vector2(.915,.796))
	_pennant = k.banner("B%02d"%(number+1),Vector3(0,.851,.839),.235,MINT)
	k.finish(true)


func _door(side: int) -> void:
	var leaf := Node3D.new()
	cab.add_child(leaf)
	shutters.append(leaf)
	leaf.name = "DoorL" if side<0 else "DoorR"
	var k := Kit.new(leaf)
	k.box(Vector3.ZERO,Vector3(.561,1.661,.055),BLUE)
	k.box(Vector3(0,.338,.033),Vector3(.463,.863,.041),DARK)
	_glass(leaf,Vector3(0,.337,.062),Vector2(.377,.772))
	k.box(Vector3(0,-.189,.048),Vector3(.481,.068,.071),_accent,Vector3.ZERO,true)
	for j in 4: k.box(Vector3(0,-.727+.099*j,.039),Vector3(.375,.054,.04),TYRE)
	k.box(Vector3(-.25*side,-.101,.078),Vector3(.043,1.381,.031),GOLD)
	k.finish()


func _illuminate() -> void:
	_heat = Node3D.new()
	cab.add_child(_heat)
	var k := Kit.new(_heat)
	for s in [-1,1]:
		var p := Vector3(s*1.525,.0,0)
		k.pod(p+Vector3.UP*.15,Vector3(.813,.226,1.052),MINT,Vector3.ZERO,true)
		for i in 4:
			k.box(p+Vector3(i*.153-.23,.076,.0),Vector3(.085,.075,.681),MINT,Vector3.ZERO,true)
	k.finish(true)


func seats(data: Dictionary) -> void:
	var mandate := Seats.mandate(data)
	var stamp := mandate+1
	for who: String in Seats.JOBS: stamp = stamp*3+1+Seats.mark(data,who)
	if _stamp==stamp: return
	_stamp = stamp
	if _notches:
		_notches.hide()
		_notches.queue_free()
	_notches = Node3D.new()
	_notches.name = "Seats"
	cab.add_child(_notches)
	var k := Kit.new(_notches)
	# Keep the illuminated slots fixed. A completed ticket at a different
	# stop is always the same colour, even when the order of play changes.
	var height := 3.224 if lift else 2.972
	var spacing := .239 if lift else .407
	var count := Seats.done(data)
	var pin := 0
	for i in Seats.JOBS.size():
		var who: String = Seats.JOBS.keys()[i]
		var choice := Seats.mark(data,who)
		if choice==-1: continue
		var s := -1 if i<5 else 1
		var loc := Vector3(s*(.755+i%5*.269),.898,.784)
		if lift: loc = Vector3(s*.911,.624+i%5*.101,.846)
		var enamel := MINT if choice==0 else GOLD
		k.box(loc,Vector3(.143,.069,.027),enamel,Vector3.ZERO,true)
		var p := Vector3((pin-(count-1)*.5)*spacing,height,.429)
		k.box(p-Vector3.UP*.172,Vector3(.052,.396,.049),GOLD)
		k.box(p,Vector3(.956,.837,.24)*spacing,enamel,Vector3.ZERO,true)
		k.box(p+Vector3.BACK*.024,Vector3(.9,.783,.188)*spacing,DARK)
		Livery.new(k,p+Vector3.BACK*.076,spacing*.943).souvenir(who,choice)
		pin+=1
	if mandate!=-1:
		var post := Vector3(1.235,2.973,.862) if lift else Vector3(2.045,2.496,.623)
		k.box(post-Vector3.UP*.297,Vector3(.057,.615,.058),GOLD)
		k.pod(post,Vector3(.663,.663,.21),DARK)
		var sign := Livery.new(k,post+Vector3.BACK*.132,.821)
		if mandate==0: sign.dial(0,0,.681)
		else: sign.bell(0,0,.997,RED)
	k.finish(true)


func pose(sec: float, still: bool) -> void:
	var t := 38. if still else sec
	var off := 1.-smoothstep(.0,3.,t)+smoothstep(68.,72.,t)
	var fly := off*off
	if not lift:
		cab.visible = off<.94
		cab.position = Vector3((3.3 if t>50. else -3.3)*fly,6.*off+.034*sin(t*3.),-1.6*fly)
		cab.rotation.z = off*(.087 if t>50. else -.087)
		_heat.scale.y = .87+.206*sin(t*17.)+off
	enamel.set_shader_parameter("run_time",t)
	var open := smoothstep(2.75,3.54,t)-smoothstep(7.21,8.06,t)+smoothstep(61.,62.,t)-smoothstep(66.86,67.92,t)
	for i in 2:
		shutters[i].position = Vector3((.281+open*.553)*(i*2-1),1.213,.886)


# The two indoor venues connect to the rooftop bus by lift. Leave the
# dance floor, both exits and the view of the DJ clear during boarding.
func _lift(number: int) -> void:
	var k := Kit.new(cab)
	M.block(cab,Vector3(0,1.475,-.046),Vector3(2.52,2.931,1.471),TYRE,.176)
	M.block(cab,Vector3(0,2.105,.207),Vector3(2.339,1.34,.755),BLUE,.123)
	k.box(Vector3(0,.116,0),Vector3(2.86,.241,1.939),DARK)
	k.box(Vector3(0,.166,.976),Vector3(2.733,.054,.03),MINT,Vector3.ZERO,true)
	k.box(Vector3(0,1.241,.705),Vector3(2.279,1.937,.194),DARK)
	_glass(cab,Vector3(0,1.411,.823),Vector2(1.11,1.222))
	for s in [-1,1]:
		var side := Vector3(1.21*s,1.48,.63)
		k.box(side,Vector3(.218,2.711,.327),BLUE)
		k.box(side+Vector3(0,0,.191),Vector3(.061,2.526,.037),_accent,Vector3.ZERO,true)
		k.box(Vector3(.629*s,1.277,.817),Vector3(.059,1.906,.071),GOLD)
		k.pod(Vector3(s*.924,1.599,.825),Vector3(.262,.239,.062),GOLD)
		for j in 5: k.box(Vector3(s*.911,.624+.101*j,.809),Vector3(.176,.081,.05),TYRE)
		for j in 3:
			var p := Vector3(0,2.704+.135*j,.804)
			k.line(p,p+Vector3(.232*s,-.104,0),.067,_accent,j!=1)
		for j in 5:
			k.box(Vector3(s*.723,2.727+.113*sin(j),.791)+Vector3(s*(j-2.)*.133,0,0),Vector3(.073,.164+.241*absf(sin(1.72*j)),.066),MINT,Vector3.ZERO,true)
	k.box(Vector3(0,2.36,.688),Vector3(2.62,.534,.223),DARK)
	k.box(Vector3(0,2.116,.814),Vector3(2.571,.046,.023),_accent,Vector3.ZERO,true)
	k.banner("NIGHT BUS",Vector3(0,2.375,.811),.336,CREAM)
	k.banner("B%02d"%(number+1),Vector3(0,.876,.817),.224,CREAM)
	k.finish(true)
	Kit.contact(cab,3.782,2.783)
