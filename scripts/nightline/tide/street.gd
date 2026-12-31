extends RefCounted
## A small, walkable address for each contact. Actors and their props stay
## in world space. Only the public side of a counter is a route destination.
const Meet := preload("res://scripts/nightline/tide/meetings.gd")
const Story := preload("res://scripts/nightline/tide/story.gd")
const Kit := preload("res://scripts/nightline/scenery.gd")
const Wardrobe := preload("res://scripts/nightline/wardrobe.gd")
const Sight := preload("res://scripts/nightline/sightlines.gd")
const CITIZEN := preload("res://assets/iso/characters/char_citizen.tscn")
const BLUE := "295771"
const INK := "11152b"
const MINT := "51ffe7"
const GOLD := "ffbf47"
const ROSE := "ff428a"
const IVORY := "ffdeb3"
const SPOTS := {"plaza":Vector2(24.6,34.4),"market":Vector2(27.5,26.2),
	"underpass":Vector2(21.3,7.3),"corp_row":Vector2(13.45,28.6),
	"darknet":Vector2(32.3,19.),"drowned_quarter":Vector2(26.,18.5),
	"low_tide":Vector2(14.9,11.4),"kite_pier":Vector2(12.,14.9)}
const PORTS := {
	"plaza":["paz",Vector2(8.9,36.4),"Charging rack","Borrow a board or catch up on the last delivery."],
	"market":["dove",Vector2(19.,23.4),"Dove’s tapes","Reel repairs, recordings and scraps of the last lift log."],
	"underpass":["otis",Vector2(36.8,7.7),"Flood pumps","The paper drum keeps a record of every trip."],
}


static func install(district: Node3D, zone: String) -> void:
	if PORTS.has(zone):
		var place: Array = PORTS[zone]
		var holder := anchor(district,place[0],place[1])
		var desk := anchor(holder,"Stall",Vector2(0,-.93),0.)
		Sight.mark_box(desk,Vector3(3.92,2.77,1.04))
		solid(desk,Vector3(3.62,1.6,.89))
		var k := Kit.new(desk)
		match zone:
			"plaza": _charge(k)
			"market": _tapes(k)
			"underpass": _pumps(k)
		k.finish()
		resident(holder,place[0],Vector3(-.25,0,.01),.31)
		contact(district,holder,place[0],place[2],place[3])
	var offer := Meet.at(zone,GameState.day,GameState.street_seed)
	if not offer.is_empty(): _visitor(district,offer.who,SPOTS[zone],offer.scene[0])


static func anchor(parent: Node3D, title: String, p: Vector2, yaw := PI*.25) -> Node3D:
	var node := Node3D.new()
	node.name = title
	node.position = Vector3(p.x,0,p.y)
	node.rotation.y = yaw
	parent.add_child(node)
	return node


static func solid(parent: Node3D, size: Vector3, pos := Vector3.ZERO) -> void:
	var collider := StaticBody3D.new()
	collider.position = pos+Vector3.UP*(size.y*.5)
	var cs := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = size
	cs.shape = shape
	collider.add_child(cs)
	parent.add_child(collider)


static func resident(parent: Node3D, who: String, pos := Vector3.ZERO, yaw := 0., idle := true) -> Node3D:
	var ch: Node3D = CITIZEN.instantiate()
	ch.position = pos
	ch.rotation.y = yaw
	ch.scale = Vector3.ONE*1.14
	var anim: AnimationPlayer = ch.get_node("AnimationPlayer")
	anim.autoplay = ""
	parent.add_child(ch)
	Wardrobe.dress(ch,who)
	if idle:
		var update := func() -> void: _motion(anim)
		GameState.stats_changed.connect(update)
		anim.tree_exiting.connect(GameState.stats_changed.disconnect.bind(update),CONNECT_ONE_SHOT)
		_motion(anim)
	else:
		anim.stop()
	return ch


static func _motion(anim: AnimationPlayer) -> void:
	if not is_instance_valid(anim): return
	if GameState.reduced_motion: anim.stop()
	elif not anim.is_playing(): anim.play("idle")


static func contact(district: Node3D, stand: Node3D, who: String, title: String, note: String, size := Vector3(1.,1.54,.9)) -> Area3D:
	var key := "tide_"+who
	var place := who=="array"
	var tag := "Aerial" if place else who.capitalize()
	stand.set_meta("waypoint",key)
	stand.set_meta("tide_entry",{"face":"" if place else who,"tag":tag,"title":title,"note":note})
	var prompt := "Tune aerial" if place else "Talk to "+tag
	var area: Area3D = district._interact(stand,prompt,size,district.main.open_tide.bind(key))
	area.set_meta("approach",stand.global_basis*Vector3(.685,0,size.z*.5+.273))
	area.tap_surfaces(stand,[AABB(Vector3(-size.x*.5,0,-size.z*.5),size)])
	return area


static func _charge(k: Kit) -> void:
	k.box(Vector3(0,.27,0),Vector3(3.6,.54,.91),BLUE)
	k.box(Vector3(0,.53,.0),Vector3(3.68,.083,.92),"ef6521")
	for i in 4:
		var x := -1.31+i*.864
		var paint: String = [MINT,"ff692f",IVORY,"e03566"][i]
		k.box(Vector3(x,1.29,-.079),Vector3(.699,1.67,.275),INK,Vector3(-.2,0,0))
		k.pod(Vector3(x,1.348,.103),Vector3(.426,1.456,.246),paint,Vector3(-.21,0,0))
		for s in [-1,1]:
			var p := Vector3(x,1.365+.435*s,.236-.071*s)
			k.pod(p,Vector3(.346,.337,.11),BLUE)
			k.pod(p+Vector3.BACK*.05,Vector3(.22,.227,.072),MINT,Vector3.ZERO,true)
		for j in 4:
			k.box(Vector3(x-.18+.117*j,.31,.463),Vector3(.093,.128,.03),MINT if j<4-i else INK,Vector3.ZERO,j<4-i)
	k.box(Vector3(0,2.31,-.282),Vector3(3.54,.444,.157),INK)
	k.banner("PAZ   /   CHARGE",Vector3(0,2.309,-.181),.297,"ffb457")
	k.lamp(Vector3(.17,1.72,.416),MINT,2.6,.76)


static func _tapes(k: Kit) -> void:
	k.box(Vector3(0,.44,0),Vector3(3.61,.881,.886),"5c384b")
	k.box(Vector3(0,.913,0),Vector3(3.735,.089,.959),"c4805d")
	for i in 38:
		var color: String = [IVORY,"519ba2","212037","e25c42","efab4b"][k.rng.randi()%5]
		k.box(Vector3(-1.61+i*.087,.627,.424),Vector3(.071,k.rng.randf_range(.33,.51),.111),color)
	for s in [-1,1]:
		k.box(Vector3(s*1.69,1.27,-.32),Vector3(.09,2.554,.092),BLUE)
		k.box(Vector3(s*.99,1.46,0),Vector3(1.184,1.033,.416),INK)
		for side in [-1,1]:
			var c := Vector3(s*.99+side*.259,1.628,.256)
			k.pod(c,Vector3(.478,.478,.197),IVORY)
			k.pod(c+Vector3.BACK*.064,Vector3(.153,.153,.102),"744337")
			for i in 3:
				var p := c+Vector3(.129*cos(2.094*i),.129*sin(2.094*i),.085)
				k.pod(p,Vector3(.123,.123,.052),INK)
		k.box(Vector3(s*.98,1.156,.223),Vector3(.902,.103,.057),GOLD,Vector3.ZERO,true)
	k.box(Vector3(.0,2.57,.087),Vector3(3.823,.103,1.242),"5d2750",Vector3(.128,0,0))
	k.box(Vector3(.0,2.326,.619),Vector3(3.806,.414,.135),"221837")
	k.banner("DOVE   /   TAPE EXCHANGE",Vector3(0,2.322,.704),.227,"ffbac6")
	k.box(Vector3(.0,2.107,.604),Vector3(3.791,.034,.116),ROSE,Vector3.ZERO,true)
	k.lamp(Vector3(0,1.97,.83),ROSE,3.8,1.23)


static func _pumps(k: Kit) -> void:
	k.box(Vector3(.0,1.12,-.32),Vector3(3.68,2.349,.276),BLUE)
	for i in 3:
		var x := -1.129+i*1.129
		k.box(Vector3(x,.965,.01),Vector3(.844,1.851,.617),INK)
		k.box(Vector3(x,1.943,.0),Vector3(.912,.26,.7),"bf522a")
		k.banner("ABC"[i],Vector3(x,1.919,.364),.215,IVORY)
		for j in 4:
			k.box(Vector3(x,1.042+.201*j,.342),Vector3(.513,.146,.069),BLUE)
		var at := Vector3(x,.506,.414)
		for j in 12:
			var a := j*TAU/12
			k.line(at+Vector3(cos(a),sin(a),0)*.243,at+Vector3(cos(a+.524),sin(a+.524),0)*.243,.056,"ee5339")
		k.box(at,Vector3(.457,.048,.045),"ee5339")
		k.box(at,Vector3(.048,.457,.045),"ee5339")
		k.pod(at,Vector3.ONE*.138,GOLD)
	k.box(Vector3(0,2.424,-.09),Vector3(3.63,.357,.293),INK)
	k.banner("PUMPS    /    BAY  3",Vector3(0,2.42,.091),.23,GOLD)
	# All six markers share one draw. Keep the hardware in sync when the
	# operator leaves the console or completes the repair without travelling.
	var lights := MultiMeshInstance3D.new()
	lights.name = "Gauges"
	lights.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var lamps := MultiMesh.new()
	lamps.transform_format = MultiMesh.TRANSFORM_3D
	lamps.use_colors = true
	lamps.mesh = Kit._primitive(1)
	lamps.instance_count = 6
	for i in 6: lamps.set_instance_color(i,Color(MINT))
	lights.multimesh = lamps
	k.host.add_child(lights)
	var refresh := _levels.bind(lamps)
	GameState.quest_changed.connect(refresh)
	lights.tree_exiting.connect(GameState.quest_changed.disconnect.bind(refresh),CONNECT_ONE_SHOT)
	refresh.call()


static func _levels(lamps: MultiMesh) -> void:
	var levels: Array = Story.Instrument.RESET.pumps
	if GameState.tide.get("route","")=="pumps":
		levels = [2,2,2] if Story.step(GameState.tide)>=4 else GameState.tide.dials
	if lamps.get_meta("pressure",[])==levels: return
	lamps.set_meta("pressure",levels.duplicate())
	var idx := 0
	for i in 3:
		for j in int(levels[i]):
			var p := Vector3((i-1)*1.129,1.042+.201*j,.388)
			lamps.set_instance_transform(idx,Transform3D(Basis.from_scale(Vector3(.513,.146,.024)),p))
			idx += 1


static func _visitor(district: Node3D, who: String, p: Vector2, scene: String) -> void:
	var stand := anchor(district,who,p)
	var k := Kit.new(stand,252)
	if who=="buoy":
		_buoy(k)
		Kit.contact(stand,1.4,1.1)
	else:
		var actor := resident(stand,who,Vector3(-.176,0,0),.284)
		var gear := Kit.new(actor.get_node("Body"))
		match who:
			"jin":
				gear.box(Vector3(-.037,.04,.29),Vector3(.349,.247,.143),INK)
				gear.pod(Vector3(.012,.036,.375),Vector3(.191,.191,.167),BLUE)
				gear.pod(Vector3(.012,.036,.437),Vector3(.116,.116,.067),MINT,Vector3.ZERO,true)
				gear.box(Vector3(-.123,.109,.364),Vector3(.074,.042,.024),IVORY,Vector3.ZERO,true)
			"orla":
				k.box(Vector3(.669,.316,-.173),Vector3(.866,.565,.683),"864034")
				for j in 5: k.plant(Vector3(.48+.114*j,.576,-.19+.152*sin(2*j)),.593+.191*sin(4*j),j%2==0)
				k.box(Vector3(.669,.42,.172),Vector3(.849,.073,.038),GOLD)
			"mako":
				gear.box(Vector3(0,.053,-.284),Vector3(.355,.558,.281),"396385")
				for s in [-1,1]:
					gear.line(Vector3(s*.161,.216,.139),Vector3(s*.17,-.193,.179),.039,IVORY)
					gear.pod(Vector3(s*.151,.02,-.26),Vector3(.172,.69,.198),GOLD)
		gear.finish()
	k.finish()
	var area := contact(district,stand,who,scene,"Tonight   /   Talk to "+who.capitalize())
	var badge := Node3D.new()
	stand.add_child(badge)
	var active := Kit.new(badge)
	for i in 4:
		active.box(Vector3(-.147+i*.098,1.814,0),Vector3(.054,.101+.074*sin(3.87*i),.055),GOLD,Vector3.ZERO,true)
	active.finish()
	var refresh := func() -> void:
		if not is_instance_valid(area): return
		badge.visible = Meet.picked(GameState,who)<0
		area.prompt_text = who.capitalize()+("   /   Tonight" if badge.visible else "   /   Catch up")
	GameState.quest_changed.connect(refresh)
	area.tree_exiting.connect(GameState.quest_changed.disconnect.bind(refresh),CONNECT_ONE_SHOT)
	refresh.call()


static func _buoy(k: Kit) -> void:
	k.pod(Vector3(0,.75,0),Vector3(.913,.971,.836),"148d98")
	k.pod(Vector3(0,.516,0),Vector3(1.015,.264,.926),BLUE)
	k.pod(Vector3(0,.813,.317),Vector3(.679,.712,.341),INK)
	k.pod(Vector3(0,.818,.426),Vector3(.511,.518,.232),GOLD,Vector3.ZERO,true)
	k.pod(Vector3(.02,.826,.511),Vector3(.214,.239,.116),"e45223")
	k.pod(Vector3(-.091,.94,.523),Vector3.ONE*.092,IVORY,Vector3.ZERO,true)
	for s in [-1,1]:
		k.box(Vector3(s*.472,.704,0),Vector3(.317,.138,.404),"27757c",Vector3(0,0,.524*s))
		k.pod(Vector3(s*.573,.771,0),Vector3(.128,.128,.428),MINT,Vector3.ZERO,true)
		k.box(Vector3(s*.208,.278,0),Vector3(.199,.384,.296),BLUE)
		k.box(Vector3(s*.228,.106,.066),Vector3(.316,.174,.47),"298887")
	k.line(Vector3(0,1.14,0),Vector3(.161,1.462,0),.044,BLUE)
	k.pod(Vector3(.161,1.462,0),Vector3.ONE*.151,ROSE,Vector3.ZERO,true)
