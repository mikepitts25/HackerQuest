extends Node3D
## Six small businesses beside the line. The counter, shopkeeper and pavement
## have separate footprints so you can speak to someone while passing through.
const Kit := preload("res://scripts/nightline/scenery.gd")
const Print := preload("res://scripts/nightline/print.gd")
const Wardrobe := preload("res://scripts/nightline/wardrobe.gd")
const Salvage := preload("res://scripts/nightline/rail_salvage.gd")
const Sightlines := preload("res://scripts/nightline/sightlines.gd")
const LOCATIONS := {
	"plaza":Vector3(21.69,26,40.08),
	"market":Vector3(61.27,29,18.48),
	"underpass":Vector3(45.08,23,13.91),
	"corp_row":Vector3(11.4,28,19.5),
	"darknet":Vector3(15.97,31,19.39),
	"drowned_quarter":Vector3(14.21,0,11.679),
}
const SIGNS := ["NIA  /  RADIO","BAO’S BUNS","BRAM’S GARAGE","FIN  /  KOI","TEMPO  /  45 RPM","SULA  /  DIVE"]
const LIGHTS := ["74efd3","ff9c43","ffb935","7cfafb","ff5dc8","ffac55"]
const SIDING := ["126274","a63039","28465f","19556a","482956","674033"]
const INK := "111e2f"
const IRON := "394d62"
const COPPER := "bb5a37"
const YELLOW := "ffbf52"
const PEARL := "ffebbd"
const MINT := "64f5d7"

var _resident: Node3D
var _player: Node3D
var _stall: Node3D
var _prop: Node3D
var _hand: Node3D
var _clock := 0.
var _kind := 0
var _light := ""
var _steam: Array[Node3D] = []


func install(district: Node3D, zone: String) -> void:
	var person: Dictionary = Salvage.NEIGHBORS[zone]
	_kind = person.portrait
	_light = LIGHTS[_kind]
	var point: Vector3 = LOCATIONS[zone]
	name = "Neighbors"
	position = Vector3(point.x,0,point.z)
	rotation.y = deg_to_rad(point.y)
	district.add_child(self)
	_player = district.main.player
	_stall = Node3D.new()
	_stall.name = "Storefront"
	add_child(_stall)
	Sightlines.mark_box(_stall,Vector3(4.52,4.14,1.69))
	var body := StaticBody3D.new()
	var shape := CollisionShape3D.new()
	shape.shape = BoxShape3D.new()
	shape.shape.size = Vector3(4.257,2.4,1.4)
	shape.position = Vector3(.0,1.2,.017)
	body.add_child(shape)
	add_child(body)
	var k := Kit.new(_stall,2098+_kind)
	_front(k)
	_prop = Node3D.new()
	_prop.name = "MovingParts"
	_stall.add_child(_prop)
	match _kind:
		0: _radio(k)
		1: _kitchen(k)
		2: _garage(k)
		3: _koi(k)
		4: _records(k)
		5: _diver(k)
	k.finish()
	Kit.contact(_stall,5.51,2.67)
	_resident = load(district.CITIZEN_SCENE).instantiate()
	_resident.name = person.name
	add_child(_resident)
	_resident.position = Vector3(-.821,0,1.362)
	_resident.rotation.y = .37
	_resident.scale = Vector3.ONE*1.081
	Wardrobe.dress(_resident,person.id)
	_hand = _resident.get_node_or_null("Body/ArmR")
	_resident.set_meta("supplier",zone)
	_resident.set_meta("waypoint","salvage_"+zone)
	var counter: Area3D = district._interact(_resident,"Talk to "+person.name,Vector3(.78,1.64,.72),
			district.main.hud.meet_supplier.bind(zone))
	# Approach Fin from the right to clear the contractor terminal.
	var offset := .894 if zone=="corp_row" else -.622
	counter.set_meta("approach",global_basis*Vector3(offset,0,.808))
	counter.tap_surfaces(_stall,[AABB(Vector3(-2.2,0,-.376),Vector3(4.4,3.065,1.607))])


func _front(k: Kit) -> void:
	var paint: String = SIDING[_kind]
	k.box(Vector3(0,1.323,-.236),Vector3(4.43,2.69,.881),paint)
	k.print_quad(Print.scene(_kind,Print.Lanes),Vector3(0,1.368,.218),Vector2(4.26,1.966),0,.989)
	k.box(Vector3(0,.248,.239),Vector3(4.44,.491,.684),INK)
	k.box(Vector3(0,.607,.453),Vector3(4.491,.131,.645),COPPER if _kind!=3 else IRON)
	k.box(Vector3(0,.586,.795),Vector3(4.403,.029,.041),_light,Vector3.ZERO,true)
	for j in 17:
		k.box(Vector3(-2.093+.26*j,.267,.596),Vector3(.202,.349,.039),paint)
	for side in [-1,1]:
		var x: float = side*2.153
		k.box(Vector3(x,1.496,.249),Vector3(.157,2.983,.194),IRON)
		k.box(Vector3(x,1.485,.351),Vector3(.055,2.867,.026),_light,Vector3.ZERO,true)
		for y in [.2,2.177,2.371]:
			k.box(Vector3(x,y,.213),Vector3(.263,.079,.26),COPPER)
		k.line(Vector3(x,1.936,.228),Vector3(x,2.938,.924),.075,IRON)
		k.box(Vector3(x*1.029,1.054,-.157),Vector3(.12,1.238,.726),INK)
		for i in 9:
			k.box(Vector3(x*1.065,.663+.092*i,-.168),Vector3(.064,.046,.654),IRON)
	k.box(Vector3(0,2.963,.127),Vector3(4.69,.137,1.916),INK)
	k.box(Vector3(0,2.918,1.103),Vector3(4.68,.034,.057),_light,Vector3.ZERO,true)
	var sign := Vector3(.163,2.682,1.106)
	k.box(sign,Vector3(3.716,.609,.117),INK)
	k.box(sign+Vector3.UP*.27,Vector3(3.71,.033,.165),_light,Vector3.ZERO,true)
	k.banner(SIGNS[_kind],sign+Vector3.BACK*.071,.327,_light)
	k.lamp(Vector3(-.762,2.171,1.287),_light,3.82,1.687)
	if _kind in [0,1,3]:
		var mascot := {0:6,1:7,3:8}
		k.box(Vector3(-1.908,2.666,1.108),Vector3(.904,.937,.226),paint)
		k.print_quad(Print.tile(Print.Neighbors,mascot[_kind],3),Vector3(-1.908,2.678,1.236),Vector2(.791,.797))


func _radio(k: Kit) -> void:
	# A battery of old shortwave receivers and a roof aerial.
	for j in 3:
		var at := Vector3(-1.619+.673*j,3.157,.041)
		k.box(at,Vector3(.611,.309,1.017),"295461")
		for i in 6:
			k.box(at+Vector3(-.241+.094*i,.154,0),Vector3(.043,.061,.861),IRON)
		k.box(at+Vector3(0,.026,.519),Vector3(.441,.088,.028),MINT,Vector3.ZERO,true)
	for j in 2:
		k.line(Vector3(-2.272,3.091,.752+.181*j),Vector3(2.281,3.091,.752+.181*j),.059,COPPER)
	for j in 2:
		var pole := Vector3(1.727-.421*j,3.051,.119)
		var tip := pole+Vector3(.167,1.505-j*.358,0)
		k.line(pole,tip,.052,IRON)
		k.pod(tip,Vector3(.111,.145,.111),"ff4939",Vector3.ZERO,true)
		for i in (4-j):
			k.box(pole+Vector3(.14,.69+i*.174-.217*j,0),Vector3(1.087-i*.149,.038,.049),IRON,Vector3(0,.12*i,.095))
	for side in [-1,1]:
		var x: float = side*1.53
		k.box(Vector3(x,1.018,.594),Vector3(.848,.67,.417),INK)
		for i in 7:
			k.box(Vector3(x,.845+i*.056,.81),Vector3(.667,.021,.036),IRON)
		for i in 4:
			k.pod(Vector3(x-.235+i*.151,.75,.832),Vector3(.066,.065,.044),MINT if i==0 else YELLOW,Vector3.ZERO,true)
	var cat := preload("res://scripts/nightline/null_cat.gd").new()
	cat.build(_prop,true)
	_prop.position = Vector3(1.52,1.35,.544)
	_prop.rotation.y = -.278
	GameState.stats_changed.connect(_place_null)
	_place_null()


func _place_null() -> void:
	# Leave the radio shop for the brass bell, then ride along with
	# the operator if they pick Null as their companion.
	var by_bell := GameState.line_history.has("plaza") and not GameState.night_bells.has("plaza")
	_prop.visible = GameState.active_pet != "cat" and not by_bell


func _kitchen(k: Kit) -> void:
	# A curved striped awning and a row of scallops over the steamer.
	for i in 13:
		var x := (i-6)*.365
		var fabric := "d13924" if i%2==0 else "ffb04e"
		k.box(Vector3(x,3.301,-.228),Vector3(.366,.097,1.236),fabric,Vector3(-.276,0,0))
		k.box(Vector3(x,3.265,.748),Vector3(.366,.098,1.026),fabric,Vector3(.438,0,0))
		k.pod(Vector3(x,3.049,1.203),Vector3(.372,.274,.087),fabric)
	k.line(Vector3(-2.403,3.514,.296),Vector3(2.403,3.514,.296),.067,COPPER)
	for side in [-1,1]:
		var anchor := Vector3(1.876*side,2.1,.929)
		k.line(anchor,anchor+Vector3.UP*.827,.026,INK)
		k.pod(anchor,Vector3(.402,.494,.386),"ff6333",Vector3.ZERO,true)
		for j in 4:
			k.box(anchor+Vector3(0,-.153-.039*j,0),Vector3(.146,.035,.15),YELLOW)
	for x: float in [.34,1.29]:
		for i in (2 if x<1. else 4):
			var at := Vector3(x,.758+.159*i,.651)
			k.pod(at,Vector3(.807,.33,.711),"c3722f")
			k.pod(at+Vector3.UP*.096,Vector3(.795,.126,.683),YELLOW)
			for j in 4:
				k.pod(at+Vector3((j%2-.5)*.229,.156,.218*(j/2-.5)),Vector3(.232,.211,.211),PEARL)
	# Steam curls in front of the lanterns.
	for i in 5:
		var cloud := Node3D.new()
		_prop.add_child(cloud)
		var steam := Kit.new(cloud)
		for j in 3:
			steam.pod(Vector3(.081*j,.064*j,0),Vector3(.119,.201,.105),"ffe6b7")
		steam.finish()
		_steam.append(cloud)
		cloud.position = Vector3(.29+i%2,1.263+i*.074,.715)
		cloud.scale = Vector3.ONE*.37


func _garage(k: Kit) -> void:
	for i in 17:
		var metal := "34546a" if i%2 else IRON
		k.box(Vector3((i-8)*.271,3.095,-.047),Vector3(.276,.091,1.527),metal,Vector3(-.093,0,.118 if i%2 else -.118))
		k.box(Vector3((i-8)*.267,3.079,.911),Vector3(.133,.054,.4),YELLOW,Vector3(0,-.453,0))
	for i in 4:
		k.box(Vector3(.448,3.296,-.594+.275*i),Vector3(1.391,.074,.29),INK,Vector3(-.488,0,0))
		k.box(Vector3(.456,3.303,-.502+.275*i),Vector3(1.303,.092,.03),IRON)
	for i in 9:
		var color := IRON if i%3 else YELLOW
		k.box(Vector3(.321+i*.188,.853,.616),Vector3(.099,.354,.168),color)
	for side in [-1,1]:
		var root := Vector3(side*1.54,3.012,-.249)
		k.box(root+Vector3.UP*.343,Vector3(.35,.677,.364),COPPER)
		k.box(root+Vector3.UP*.76,Vector3(.442,.148,.427),IRON)
		k.box(root+Vector3.UP*.672,Vector3(.411,.049,.401),YELLOW,Vector3.ZERO,true)
	_prop.position = Vector3(-1.165,1.595,.462)
	var fan := Kit.new(_prop)
	for i in 8:
		var a := PI*i*.25
		fan.pod(Vector3(cos(a),sin(a),0)*.339,Vector3(.504,.151,.078),IRON,Vector3(.387,0,a+.316))
		for j in 3:
			var u := a+j*PI/12.
			var v := u+PI/12.
			k.line(_prop.position+Vector3(cos(u),sin(u),0)*.624,
					_prop.position+Vector3(cos(v),sin(v),0)*.624,.078,YELLOW if i%2 else IRON)
	fan.pod(Vector3.ZERO,Vector3.ONE*.237,COPPER)
	fan.finish()


func _koi(k: Kit) -> void:
	# The aquarium roof curls up at each end. Two lit copper spines
	# trace the eaves and support a fan of turquoise fins.
	for side in [-1,1]:
		for i in 10:
			var t := i*.1
			var a := Vector3(2.45*t*side,3.053+.629*pow(t,3),0)
			var b := Vector3(2.45*(t+.1)*side,3.053+.629*pow(t+.1,3),0)
			var angle: float = atan2(b.y-a.y,absf(b.x-a.x))*side
			k.box((a+b)*.5,Vector3(a.distance_to(b)+.01,.108,1.704),"106580",Vector3(0,0,angle))
			k.line(a+Vector3(0,.109,.826),b+Vector3(0,.109,.826),.081,YELLOW)
			k.line(a+Vector3(0,.062,.926),b+Vector3(0,.062,.926),.045,MINT,true)
		for i in 4:
			k.pod(Vector3(side*(.343+i*.226),3.327,.074),Vector3(.18,.875-i*.12,.391),
					MINT if i==0 else "31a6aa",Vector3(.134,0,-.432*side),i==0)
	# Two pivot points let the fins and tail trail the fish on the turns.
	var fish := Kit.new(_prop)
	fish.pod(Vector3.ZERO,Vector3(.895,.308,.28),"ff5c2c",Vector3.ZERO,true)
	for j in [-1,1]:
		fish.pod(Vector3(.091,.0,j*.113),Vector3(.247,.236,.127),PEARL)
		fish.pod(Vector3(.341,.035,j*.079),Vector3(.08,.084,.039),INK)
		fish.pod(Vector3(.045,-.066,j*.214),Vector3(.355,.068,.207),MINT,Vector3(0,j*.621,0),true)
	fish.pod(Vector3(-.059,.126,0),Vector3(.537,.174,.038),MINT,Vector3(0,0,.156),true)
	fish.finish()
	var tail := Node3D.new()
	tail.name = "Tail"
	tail.position.x = -.386
	_prop.add_child(tail)
	var fins := Kit.new(tail)
	for side in [-1,1]:
		fins.pod(Vector3(-.212,side*.091,0),Vector3(.573,.183,.059),MINT,Vector3(0,0,-.441*side),true)
	fins.finish()
	_prop.position = Vector3(.516,1.716,.536)
	for side in [-1,1]:
		k.plant(Vector3(1.776*side,.681,.629),.79)
	for i in 19:
		k.pod(Vector3(k.rng.randf_range(-1.86,1.86),.744,.593),Vector3(.209,.149,.22),PEARL if i%3 else MINT)


func _records(k: Kit) -> void:
	# A giant half record with concentric neon grooves.
	var center := Vector3(-1.18,3.131,.18)
	for j in 5:
		var size: float = [2.116,1.974,1.544,1.434,.697][j]
		k.pod(center+Vector3.BACK*.06*j,Vector3(size,size,.19),[_light,INK,"7d4295",INK,_light][j],Vector3.ZERO,j%4==0)
	k.pod(center+Vector3.BACK*.386,Vector3.ONE*.157,PEARL,Vector3.ZERO,true)
	for j in 13:
		var h := .186+.587*absf(sin(.693*j))
		k.box(Vector3(.027+.157*j,3.046+h*.5,.262),Vector3(.089,h,.196),
				"bf62fe" if j%3 else _light,Vector3.ZERO,true)
	_prop.position = Vector3(.858,.842,.592)
	var tables := Kit.new(_prop)
	for x: float in [.312,1.454]:
		k.box(Vector3(x,.762,.597),Vector3(.967,.154,.789),IRON)
	for i in 3:
		tables.pod(Vector3(0,i*.015,0),Vector3(.846-.276*i,.039,.846-.276*i),
				[INK,"302145","fb48a8"][i])
	tables.box(Vector3(.151,.054,0),Vector3(.24,.026,.037),PEARL,Vector3.ZERO,true)
	tables.finish()
	for side in [-1,1]:
		var x: float = side*1.812
		k.box(Vector3(x,1.546,.429),Vector3(.618,1.426,.451),INK)
		for y in [1.209,1.967]:
			k.pod(Vector3(x,y,.636),Vector3(.547,.534,.142),"8e2689")
			k.pod(Vector3(x,y,.676),Vector3(.437,.428,.133),INK)
			k.pod(Vector3(x,y,.731),Vector3(.176,.169,.088),_light,Vector3.ZERO,true)
	k.garland(Vector3(-1.468,2.597,.539),Vector3(1.484,2.573,.554),.244,8,_light)


func _diver(k: Kit) -> void:
	# The spare diving bell doubles as a roof sign.
	var center := Vector3(.993,3.415,.129)
	k.pod(center,Vector3(1.59,1.631,1.378),"94532a")
	for i in 3:
		var diameter := 1.174-i*.157
		k.pod(center+Vector3.BACK*(.491+i*.083),Vector3(diameter,diameter,.319),[YELLOW,INK,"28bbb5"][i])
	for i in 12:
		var a := TAU*i/12.
		k.pod(center+Vector3(cos(a)*.553,sin(a)*.553,.55),Vector3.ONE*.082,PEARL)
	for side in [-1,1]:
		k.line(center+Vector3(.141*side,.379,.823),center+Vector3(.141*side,-.374,.823),.056,INK)
		k.line(center+Vector3(-.375,.141*side,.817),center+Vector3(.375,.141*side,.817),.054,INK)
	for j in 5:
		var y := 3.153+.387*absf(cos(j*1.03))
		k.line(Vector3(-2.+j*.357,3.,0),Vector3(-2.+j*.357,y,0),.232,COPPER)
		k.box(Vector3(-2.+j*.357,y,.0),Vector3(.301,.073,.308),YELLOW)
	# Salvage pontoon rests on the water. Only Sula stands on dry pavement.
	for i in 12:
		k.box(Vector3(-2.187+i*.392,.091,.149),Vector3(.372,.138,1.988),"875038")
	for x: float in [-2.229,2.248]:
		k.box(Vector3(x,.422,.746),Vector3(.156,.976,.14),COPPER)
		k.box(Vector3(x,.94,.746),Vector3(.177,.163,.178),_light,Vector3.ZERO,true)
		for j in 3:
			k.box(Vector3(x,.687+j*.067,.746),Vector3(.233,.041,.201),PEARL)
	k.box(Vector3(1.526,1.414,.526),Vector3(.946,1.321,.384),INK)
	for i in 3:
		k.pod(Vector3(1.524,1.591,.747+i*.011),Vector3(.812-.183*i,.815-.183*i,.024),MINT if i==0 else "124956",Vector3.ZERO,i==0)
	_prop.position = Vector3(1.524,1.59,.817)
	var sonar := Kit.new(_prop)
	sonar.line(Vector3.ZERO,Vector3(0,.35,0),.034,MINT,true)
	sonar.pod(Vector3(0,.267,.015),Vector3.ONE*.057,PEARL,Vector3.ZERO,true)
	sonar.finish()
	for i in 20:
		var a := TAU*i/20.
		var b := TAU*(i+1)/20.
		var p := Vector3(-1.548,1.53,.677)
		k.line(p+Vector3(cos(a),sin(a),0)*.376,p+Vector3(cos(b),sin(b),0)*.376,.134,PEARL if i%5<2 else "ef462a")


func _process(delta: float) -> void:
	if not is_instance_valid(_player): return
	var visitor := to_local(_player.global_position)-_resident.position
	if visitor.length_squared()>160.: return
	var still := GameState.reduced_motion
	var nearby := visitor.length_squared()<11.6 and visitor.z>-.33
	_resident.get_node("AnimationPlayer").speed_scale = 0. if still else 1.
	if still:
		_hand.rotation.z = 0.
		return
	_clock += delta
	var heading := clampf(atan2(visitor.x,visitor.z),-.623,1.01) if nearby else .37
	_resident.rotation.y = lerp_angle(_resident.rotation.y,heading,minf(1.,delta*5.1))
	_hand.rotation.z = .79+.28*sin(_clock*4.) if nearby else 0.
	match _kind:
		1:
			for i in _steam.size():
				var progress := fmod(_clock*.49+i*.21,1.)
				_steam[i].position = Vector3(.297+i%2+.156*sin(progress*5.+i),1.187+.42*(i%2)+progress,.715)
				_steam[i].scale = Vector3.ONE*maxf(.014,.655*sin(progress*PI))
		2: _prop.rotation.z = -_clock*1.56
		3:
			_prop.position = Vector3(sin(_clock*.79)*1.207,1.48+cos(_clock*1.43)*.193,.561)
			_prop.rotation.y = atan2(.302*sin(_clock*.79),cos(_clock*.79))
			_prop.get_node("Tail").rotation.y = sin(_clock*5.)*.396
		4: _prop.rotation.y = _clock*3.47
		5: _prop.rotation.z = -_clock*1.13
