extends Node3D
## Three jobs at night. Keep the interaction and its reach on the ground
## while the ferry floats, the window lift travels and Kettle boils.
const Street := preload("res://scripts/nightline/tide/street.gd")
const Kitchen := preload("res://scripts/nightline/tide/kitchen.gd")
const Skylark := preload("res://scripts/nightline/tide/skylark.gd")
const Kit := preload("res://scripts/nightline/scenery.gd")
const Sight := preload("res://scripts/nightline/sightlines.gd")
const Print := preload("res://scripts/nightline/print.gd")
const NAVY := "14213a"
const PEARL := "ffe9be"
const ORANGE := "f64a23"
const GOLD := "ffad36"
const STEEL := "384867"
const MINT := "3af7dd"
const POSITIONS := {"drowned_quarter":Vector2(26.963,12.686),"darknet":Vector2(24.853,29.153),"corp_row":Vector2(34.443,14.864)}
const SIGNS := {
	"teo":["The Skylark","Paz’s brother runs the galley on a harbour ferry."],
	"kettle":["Kettle’s counter","An old soup machine that still accepts deposits."],
	"aya":["Window crew","A night cleaner on a break between floors."],
}
var _zone: String
var _moving: Node3D
var _time := 0.
var _counter: Node3D
var _closed: Node3D
var _person: Area3D
var _id: String
var _smoke: Array[ShaderMaterial] = []


static func install(district: Node3D, zone: String) -> void:
	if not POSITIONS.has(zone): return
	var place := new()
	place.name = "NightKitchen"
	district.add_child(place)
	place._build(district,zone)


func _build(district: Node3D, zone: String) -> void:
	_zone = zone
	_id = Kitchen.PEOPLE.find_key(zone)
	var dock := Street.anchor(self,_id,POSITIONS[zone],0. if _id=="teo" else PI*.25)
	var size := Vector3(1.,1.54,.9)
	var k := Kit.new(dock,123)
	match _id:
		"teo":
			Street.resident(dock,_id,Vector3.ZERO,.59)
			_moving = Street.anchor(dock,"Skylark",Skylark.BERTH,0.)
			Skylark.build(_moving)
			Skylark.moor(k)
			_steam(_moving,Vector3(-1.899,2.733,.42),1.87,.78,"87a7bf")
			_steam(_moving,Vector3(-1.899,2.733,-.42),1.27,.78,"88adc1")
			_counter_at(dock,Vector2(-1.536,.186),.0)
		"aya":
			Street.resident(dock,_id,Vector3.ZERO,.094)
			_window(dock)
			_counter_at(dock,Vector2(-1.58,-.32),.0)
		"kettle":
			_kettle(dock,k)
			size = Vector3(1.293,2.26,1.391)
	k.finish()
	_person = Street.contact(district,dock,_id,SIGNS[_id][0],SIGNS[_id][1],size)
	if _id=="teo":
		_person.set_meta("approach",Vector3(1.272,0,.287))
		_person.tap_surfaces(dock,[AABB(Vector3(-.5,0,-.58),Vector3(1.,1.54,1.1)),
			AABB(Vector3(-4.239,.0,-3.974),Vector3(5.533,2.711,2.119))])
	else:
		# Stand beside the counter so that the courier's helmet can't cover
		# Aya's face or the brass lid on Kettle.
		_person.set_meta("approach",dock.global_basis*Vector3(1.196,0,.719))
	GameState.stats_changed.connect(_refresh)
	_refresh()


func _counter_at(host: Node3D, at: Vector2, yaw: float) -> void:
	var positioner := Street.anchor(host,"Worktop",at,yaw)
	Street.solid(positioner,Vector3(1.793,1.044,.761))
	_closed = Street.anchor(positioner,"Supplies",Vector2.ZERO,0.)
	var wood := Kit.new(_closed)
	for i in 2:
		var p := Vector3(-.438+i*.902,.32,0)
		var c := "2a5263" if i else "803c37"
		wood.box(p,Vector3(.833,.644,.698),c)
		for j in 4:
			wood.box(p+Vector3(-.352+j*.227,0,.373),Vector3(.054,.623,.059),STEEL)
		wood.box(p+Vector3.UP*.326,Vector3(.866,.086,.734),STEEL)
		wood.box(p+Vector3.BACK*.402,Vector3(.354,.151,.039),GOLD if i else PEARL)
	if _id=="teo":
		wood.pod(Vector3(-.41,.7,0),Vector3(.618,.632,.192),ORANGE,Vector3(-.4,0,0))
		wood.pod(Vector3(-.41,.7,.095),Vector3(.291,.304,.102),NAVY,Vector3(-.4,0,0))
	else:
		wood.box(Vector3(.387,.879,0),Vector3(.512,.439,.522),"1a9dba")
		wood.line(Vector3(.447,.735,0),Vector3(.654,1.729,0),.059,PEARL)
		wood.box(Vector3(.649,1.716,0),Vector3(.511,.085,.085),STEEL,Vector3(0,0,-.206))
	wood.finish()
	_counter = Street.anchor(positioner,"NightStove",Vector2.ZERO,0.)
	var k := Kit.new(_counter)
	k.box(Vector3(0,.394,0),Vector3(1.917,.769,.808),"bd3731")
	k.box(Vector3(0,.821,0),Vector3(2.013,.16,.929),"ffba66")
	k.box(Vector3(0,.475,.419),Vector3(1.771,.394,.071),NAVY)
	k.banner("S E C O N D S",Vector3(0,.471,.47),.224,PEARL)
	# Counter, two burners, a stack of enamel bowls and split curtains.
	for s in [-1,1]:
		k.box(Vector3(s*.911,1.464,-.314),Vector3(.061,1.341,.069),GOLD)
		k.pod(Vector3(s*.947,1.797,.21),Vector3(.285,.441,.272),ORANGE,Vector3.ZERO,true)
		for j in [-1,1]:
			k.box(Vector3(s*.947,1.796+j*.211,.21),Vector3(.162,.069,.168),NAVY)
	for i in 5:
		var p := Vector3(-.764+.381*i,1.878,-.071)
		k.box(p,Vector3(.36,.456,.034),ORANGE if i%2 else "c02533")
		k.pod(p+Vector3.BACK*.042,Vector3(.196,.201,.039),PEARL,Vector3.ZERO,true)
		k.box(p+Vector3.UP*.297,Vector3(.399,.093,.86),STEEL,Vector3(.121,0,0))
	k.box(Vector3(.0,2.114,.353),Vector3(2.145,.052,.059),GOLD,Vector3.ZERO,true)
	for j in 2:
		var x := -.556+.57*j
		k.pod(Vector3(x,.937,.077),Vector3(.499,.084,.5),MINT,Vector3.ZERO,true)
		k.pod(Vector3(x,1.088,.077),Vector3(.543,.402,.543),STEEL)
		k.pod(Vector3(x,1.233,.077),Vector3(.522,.067,.526),PEARL)
		k.pod(Vector3(x,1.266,.077),Vector3(.449,.051,.451),GOLD,Vector3.ZERO,true)
		_steam(_counter,Vector3(x,1.245,.077),.688,.431,PEARL)
	for i in 4:
		k.pod(Vector3(.63,.961+.083*i,.096),Vector3(.384,.139,.388),PEARL if i%2 else "dd442e")
	k.lamp(Vector3(0,1.594,.561),GOLD,2.51,1.25)
	k.finish()


func _window(dock: Node3D) -> void:
	var face := Street.anchor(dock,"CurtainWall",Vector2(.046,-1.868),0.)
	Sight.mark_box(face,Vector3(5.169,5.428,2.071))
	Street.solid(face,Vector3(4.977,4.954,1.553))
	var k := Kit.new(face,832)
	k.box(Vector3(0,2.558,0),Vector3(4.935,5.16,1.006),NAVY)
	for i in 6:
		for j in 4:
			var p := Vector3(-2.01+.804*i,.723+j*1.243,.512)
			var color: String = ["35568e","256481","5667ae","17567a","4a7aae"][k.rng.randi()%5]
			k.box(p,Vector3(.779,1.189,.046),color)
			for a in 2:
				k.box(p+Vector3(a*.205-.115,0,.034),Vector3(.143 if a else .054,1.154,.013),"458baa",Vector3(0,0,-.25))
			if i==0 or (i+j*3)%8==0:
				for a in 8:
					k.box(p+Vector3(.0,.44-a*.139,.041),Vector3(.759,.099,.034),GOLD if a%2 else PEARL,Vector3.ZERO,true)
		k.box(Vector3(-2.424+i*.808,2.61,.539),Vector3(.041,5.14,.061),STEEL)
	for j in 5:
		k.box(Vector3(.0,1.241*j+.135,.572),Vector3(4.924,.056,.076),STEEL)
	k.box(Vector3(0,5.226,.123),Vector3(5.114,.212,1.328),STEEL)
	k.box(Vector3(0,5.223,.794),Vector3(5.077,.062,.032),MINT,Vector3.ZERO,true)
	for s in [-1,1]:
		k.line(Vector3(s*1.43,.068,.968),Vector3(s*1.43,5.493,.968),.034,NAVY)
		k.box(Vector3(s*1.43,5.357,.441),Vector3(.139,.201,1.217),ORANGE)
		k.pod(Vector3(s*1.43,5.544,.952),Vector3(.184,.19,.197),GOLD,Vector3.ZERO,true)
	k.lamp(Vector3(.821,2.543,1.216),MINT,3.813,1.56)
	k.finish()
	_moving = Street.anchor(face,"WindowLift",Vector2(0,.913),0.)
	var lift := Kit.new(_moving)
	lift.box(Vector3(0,0,0),Vector3(3.128,.261,.686),ORANGE)
	for i in 13:
		lift.box(Vector3(-1.373+i*.23,0,.354),Vector3(.106,.239,.062),NAVY,Vector3(0,0,-.418))
	for i in 5:
		lift.box(Vector3(-1.46+i*.73,.43,.305),Vector3(.053,.774,.049),GOLD)
	lift.box(Vector3(.0,.794,.309),Vector3(3.068,.064,.057),GOLD)
	lift.box(Vector3(.0,.123,.35),Vector3(3.098,.041,.044),PEARL,Vector3.ZERO,true)
	for i in 3:
		lift.box(Vector3(-.756+.57*i,.313,.0),Vector3(.446,.341,.358),STEEL)
		lift.box(Vector3(-.756+.57*i,.493,.0),Vector3(.46,.036,.375),MINT)
	lift.box(Vector3(1.012,.629,.0),Vector3(.054,1.02,.051),PEARL,Vector3(0,0,-.329))
	lift.box(Vector3(1.164,1.07,0),Vector3(.643,.104,.09),NAVY,Vector3(0,0,-.329))
	lift.finish()


func _kettle(dock: Node3D, k: Kit) -> void:
	Street.solid(dock,Vector3(1.437,1.892,1.289))
	var canopy := Street.anchor(dock,"NoodleStand",Vector2(0.,-.925),0.)
	Sight.mark_box(canopy,Vector3(4.25,2.96,1.252))
	Street.solid(canopy,Vector3(3.889,1.841,.693))
	var shop := Kit.new(canopy)
	shop.box(Vector3(0,1.334,0),Vector3(3.862,2.636,.683),"651f37")
	for i in 15:
		shop.box(Vector3(-1.832+.262*i,1.368,.381),Vector3(.084,2.543,.077),"a14638")
	for s in [-1,1]:
		shop.print_quad(Print.tile(Print.Kitchen,3,2),Vector3(1.368*s,1.293,.44),Vector2(.946,.926),0.,1.148)
		for i in 4:
			shop.pod(Vector3(1.365*s,.562+i*.084,.494),Vector3(.563,.198,.39),PEARL if i%2 else ORANGE)
		shop.pod(Vector3(s*1.684,2.157,.664),Vector3(.416,.586,.397),GOLD,Vector3.ZERO,true)
		for j in [-1,1]: shop.box(Vector3(s*1.684,2.157+j*.269,.664),Vector3(.243,.068,.225),NAVY)
	shop.box(Vector3(0,2.632,.52),Vector3(4.186,.152,1.223),NAVY)
	shop.box(Vector3(0,2.583,1.146),Vector3(4.136,.056,.077),ORANGE,Vector3.ZERO,true)
	shop.box(Vector3(0,2.926,.43),Vector3(3.078,.527,.138),NAVY)
	shop.banner("K E T T L E",Vector3(0,2.921,.527),.387,PEARL)
	shop.lamp(Vector3(.52,1.766,1.556),GOLD,4.14,1.651)
	shop.finish()
	k.box(Vector3(0,.36,0),Vector3(1.086,.714,.976),ORANGE)
	k.box(Vector3(0,.381,.472),Vector3(.855,.543,.124),GOLD)
	k.box(Vector3(0,.386,.539),Vector3(.568,.375,.084),NAVY)
	for i in 3: k.pod(Vector3(.0,.211+i*.082,.575),Vector3(.422,.115,.294),PEARL if not i%2 else ORANGE)
	k.pod(Vector3(0,1.079,0),Vector3(1.503,1.227,1.49),"d83818")
	k.pod(Vector3(0,1.105,.517),Vector3(1.274,.558,.541),NAVY)
	for s in [-1,1]:
		k.pod(Vector3(s*.243,1.125,.744),Vector3(.224,.233,.09),MINT,Vector3.ZERO,true)
		k.pod(Vector3(s*.743,1.185,0),Vector3(.446,.589,.206),GOLD)
		k.pod(Vector3(s*.773,1.19,.079),Vector3(.249,.371,.086),NAVY)
	k.pod(Vector3(0,.669,0),Vector3(1.426,.109,1.391),GOLD)
	_moving = Street.anchor(dock,"Lid",Vector2.ZERO,0.)
	var lid := Kit.new(_moving)
	lid.pod(Vector3.ZERO,Vector3(1.411,.433,1.418),"e69053")
	lid.pod(Vector3(0,-.102,0),Vector3(1.565,.152,1.563),PEARL)
	lid.pod(Vector3(0,.245,0),Vector3(.364,.249,.358),GOLD)
	lid.finish()
	for s in [-1,1]: _steam(dock,Vector3(.639*s,1.461,0),1.138,.65,PEARL)
	Kit.contact(dock,2.367,1.944)


func _steam(host: Node3D, p: Vector3, height: float, width: float, color: String) -> void:
	var piece := MeshInstance3D.new()
	var shape := QuadMesh.new()
	shape.size = Vector2(width,height)
	piece.mesh = shape
	piece.position = p+Vector3.UP*(height*.49)
	piece.rotation.y = PI*.25 if _id=="teo" else 0.
	piece.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var steam := ShaderMaterial.new()
	steam.shader = preload("res://assets/nightline/tide/steam.gdshader")
	steam.set_shader_parameter("ink",Color(color))
	piece.material_override = steam
	host.add_child(piece)
	_smoke.append(steam)


func _refresh() -> void:
	if _counter:
		_counter.visible = Kitchen.operating(GameState.tide,_zone)
		_closed.visible = not _counter.visible
		var active := _counter.visible and not Kitchen.served(GameState)
		_person.prompt_text = "Cook with "+_id.capitalize() if active else "Talk to "+_id.capitalize()
	set_process(not GameState.reduced_motion)
	_update(1.123 if GameState.reduced_motion else _time)


func _process(delta: float) -> void:
	_time += delta
	_update(_time)


func _update(t: float) -> void:
	match _id:
		"teo":
			_moving.position.y = .047*sin(t*1.76)
			_moving.rotation = Vector3(.018*cos(t*1.75),0,.017*sin(t*1.39))
		"aya": _moving.position.y = 2.533+1.404*sin(t*.418)
		"kettle":
			_moving.position.y = 1.587+.046*pow(.5+.5*sin(t*5.),2.)
			_moving.rotation.z = .04*sin(t*5.22)
	for i in _smoke.size(): _smoke[i].set_shader_parameter("drift",t*1.834+i*2.432)
